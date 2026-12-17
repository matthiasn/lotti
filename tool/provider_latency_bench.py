#!/usr/bin/env python3
"""Time one task-agent wake directly against inference providers.

Answers one question: when a wake is slow on one provider and fast on
another, is that the provider or the way Lotti calls it? The same request
bodies go to every target, straight from this script, with nothing of the app
in between.

  run     replays a recorded wake against each --target, alternating between
          them, and reports time to first token, total time, token counts and
          output speed per request.
  record  is a pass-through proxy that writes down what the app really sends:
          point a provider's base URL at it, run a wake, and the log holds the
          exact bodies, headers and timings. `run --workload <log>.jsonl`
          then replays the last wake in that log.

A target is `provider=model`, optionally followed by request-body overrides:
`melious=deepseek-v4.1-flash-1017?reasoning_effort="none"&stream=false`.
Override values are JSON; `null` removes the field.

Keys come from `<PROVIDER>_API_KEY` (Melious also from `UP_UPSTREAM_API_KEY`)
and base URLs from `<PROVIDER>_BASE_URL`, in the environment first and the
repo's .env second. A key is never printed or logged. Nothing is retried: a
failed request is a result.
"""

from __future__ import annotations

import argparse
import http.client
import json
import os
import shlex
import statistics
import sys
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid
from concurrent.futures import ThreadPoolExecutor
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_WORKLOAD = ROOT / "tool" / "benchmarks" / "task_agent_wake_workload.json"
PROVIDERS = {
    "melious": ("https://api.melious.ai/v1", ("MELIOUS_API_KEY", "UP_UPSTREAM_API_KEY")),
    "mistral": ("https://api.mistral.ai/v1", ("MISTRAL_API_KEY",)),
}
# Response headers that say where and how fast a request was served.
KEPT_HEADERS = (
    "x-request-id",
    "mistral-correlation-id",
    "x-envoy-upstream-service-time",
    "x-kong-upstream-latency",
    "x-kong-proxy-latency",
    "server-timing",
    "cf-ray",
    "retry-after",
    "server",
)
SECRET_HEADERS = {"authorization", "x-api-key", "cookie", "set-cookie"}


def read_env(path):
    """The dotenv file's values; shell quoting and trailing comments allowed."""
    values = {}
    if path and Path(path).exists():
        for line in Path(path).read_text(encoding="utf-8").splitlines():
            name, sep, value = line.strip().removeprefix("export ").partition("=")
            if sep and not name.startswith("#"):
                tokens = shlex.split(value, comments=True)
                values[name.strip()] = tokens[0] if tokens else ""
    return values


def parse_target(text):
    """`provider=model?field=json&...` as provider, model and body overrides."""
    provider, sep, rest = text.partition("=")
    model, _, query = rest.partition("?")
    if not sep or provider not in PROVIDERS or not model:
        raise argparse.ArgumentTypeError(
            f'Expected provider=model with provider in {sorted(PROVIDERS)}, got "{text}".'
        )
    overrides = {}
    for field, value in urllib.parse.parse_qsl(query, keep_blank_values=True):
        try:
            overrides[field] = json.loads(value)
        except ValueError:
            overrides[field] = value
    return {"label": text, "provider": provider, "model": model, "overrides": overrides}


def connection(provider, environment):
    """The provider's chat-completions URL and key, or exits naming the key."""
    base, key_names = PROVIDERS[provider]
    base = environment.get(f"{provider.upper()}_BASE_URL") or base
    key = next((environment[name] for name in key_names if environment.get(name)), None)
    if not key:
        sys.exit(f"Missing key for {provider}: set {' or '.join(key_names)}.")
    return base.rstrip("/") + "/chat/completions", key


def load_workload(path):
    """A workload file, or the last wake in a `record` log (`.jsonl`): every
    logged chat request the final one grew out of, each with its own tools and
    tool choice, which a forced report retry changes between turns."""
    text = Path(path).read_text(encoding="utf-8")
    if Path(path).suffix != ".jsonl":
        return json.loads(text)
    requests = [
        exchange["request"]
        for exchange in map(json.loads, text.splitlines())
        if exchange["path"].endswith("/chat/completions") and exchange["request"]
    ]
    if not requests:
        sys.exit(f"No chat completion request in {path}.")
    last = requests[-1]["messages"]
    # Keyed by length: the same wake recorded twice sends the same opening
    # request twice, and the later recording wins.
    turns = {
        len(request["messages"]): request
        for request in requests
        if request["messages"] == last[: len(request["messages"])]
    }
    return {"requests": [turns[count] for count in sorted(turns)]}


def turn_bodies(workload, target, cold=False):
    """One request body per turn of the recorded wake, for [target].

    A workload either lists every turn's request (`requests`), or holds the
    wake's last request and the message count of each turn (`request`,
    `turns`): an earlier turn is then the same request with fewer messages,
    which is how a wake with one tool list grows. With [cold], a fresh marker
    at the head of the first tool and of the system prompt makes every request
    miss the provider's prompt cache.
    """
    requests = workload.get("requests") or [
        {**workload["request"], "messages": workload["request"]["messages"][:count]}
        for count in workload["turns"]
    ]
    bodies = []
    for request in requests:
        body = dict(request)
        body.update(model=target["model"], **target["overrides"])
        body = {field: value for field, value in body.items() if value is not None}
        if cold:
            marker = f"[bench {uuid.uuid4().hex}] "
            first, *rest = body["messages"]
            body["messages"] = [{**first, "content": marker + first["content"]}, *rest]
            if body.get("tools"):
                tool, *others = body["tools"]
                function = tool["function"]
                described = {**function, "description": marker + function.get("description", "")}
                body["tools"] = [{**tool, "function": described}, *others]
        bodies.append(body)
    return bodies


def read_payload(payload, result):
    """Copy usage, finish reason and serving location out of a response body
    or stream chunk; a field a chunk does not carry is left as it was. An
    `error` object fails the measurement even under HTTP 200, which is how a
    provider reports a generation that broke mid-stream."""
    if payload.get("error"):
        result["error"] = json.dumps(payload["error"])[:500]
    usage = payload.get("usage")
    if usage:
        prompt_details = usage.get("prompt_tokens_details") or {}
        completion_details = usage.get("completion_tokens_details") or {}
        result["promptTokens"] = usage.get("prompt_tokens")
        result["completionTokens"] = usage.get("completion_tokens")
        result["cachedTokens"] = prompt_details.get("cached_tokens", usage.get("cached_tokens"))
        result["reasoningTokens"] = completion_details.get(
            "reasoning_tokens", usage.get("reasoning_tokens")
        )
    impact = payload.get("environment_impact")
    if impact:
        result["servedBy"] = f"{impact.get('provider_id')}/{impact.get('location')}"
    if payload.get("model"):
        result["servedModel"] = payload["model"]
    for choice in payload.get("choices") or []:
        if choice.get("finish_reason"):
            result["finishReason"] = choice["finish_reason"]


def read_stream(lines, started, result, clock=time.perf_counter):
    """Read an SSE stream, timing the first token of any kind and the first
    token of the answer (text or a tool call, as opposed to reasoning)."""
    for raw in lines:
        line = raw.decode("utf-8", "replace").strip()
        if not line.startswith("data:"):
            continue
        data = line[5:].strip()
        if data == "[DONE]":
            break
        chunk = json.loads(data)
        elapsed = clock() - started
        for choice in chunk.get("choices") or []:
            delta = choice.get("delta") or {}
            content = delta.get("content")
            # Mistral streams reasoning as typed content parts.
            thinking = delta.get("reasoning_content") or delta.get("reasoning")
            if isinstance(content, list):
                parts = content
                content = [part for part in parts if part.get("type") != "thinking"]
                thinking = thinking or len(content) < len(parts)
            answer = content or delta.get("tool_calls")
            if thinking or answer:
                result.setdefault("firstTokenSeconds", elapsed)
            if answer:
                result.setdefault("firstAnswerSeconds", elapsed)
        read_payload(chunk, result)


def kept_headers(headers):
    return {
        name.lower(): value
        for name, value in headers.items()
        if name.lower() in KEPT_HEADERS or name.lower().startswith("x-ratelimit")
    }


def measure(url, key, body, timeout=300.0, opener=urllib.request.urlopen, clock=time.perf_counter):
    """Send [body] once and time it. Never raises for a provider failure: the
    status, the error text and the time it took are the measurement."""
    data = json.dumps(body).encode()
    streaming = bool(body.get("stream"))
    request = urllib.request.Request(
        url,
        data=data,
        headers={
            "Authorization": f"Bearer {key}",
            "Content-Type": "application/json",
            "Accept": "text/event-stream" if streaming else "application/json",
            "User-Agent": "lotti-provider-latency-bench/1",
        },
    )
    result = {"requestBytes": len(data), "stream": streaming}
    started = clock()
    try:
        with opener(request, timeout=timeout) as response:
            result["status"] = response.status
            result["headers"] = kept_headers(response.headers)
            result["headersSeconds"] = clock() - started
            if streaming:
                read_stream(response, started, result, clock)
            else:
                read_payload(json.load(response), result)
            # A reply cut short is quick, and must not pass for a fast one.
            # Mistral also ends a failed generation with the reason `error`.
            if "finishReason" not in result:
                result.setdefault("error", "reply ended without a finish reason")
            elif result["finishReason"] == "error":
                result.setdefault("error", "reply finished with the reason `error`")
    except urllib.error.HTTPError as error:
        result["status"] = error.code
        result["headers"] = kept_headers(error.headers)
        result["error"] = error.read().decode("utf-8", "replace")[:500]
    except (OSError, ValueError, http.client.HTTPException) as error:
        result["error"] = f"{type(error).__name__}: {error}"
    result["totalSeconds"] = clock() - started
    return result


def tokens_per_second(row):
    """Completion tokens over the whole request, waiting for the first token
    included. Time after the first token is no divisor: Melious sends a tool
    call's arguments in one burst, and a non-streamed reply has no first
    token at all."""
    tokens = row.get("completionTokens")
    return tokens / row["totalSeconds"] if tokens and row["totalSeconds"] > 0 else None


def succeeded(row):
    return row.get("status") == 200 and "error" not in row


def summary(rows):
    """A Markdown table: one line per target and turn, plus the whole wake."""

    def median(values):
        values = [value for value in values if value is not None]
        return statistics.median(values) if values else None

    def cell(value, digits=2):
        return "–" if value is None else f"{value:.{digits}f}"

    lines = [
        "| target | turn | ok | first token s | first answer s | total s (min–max) "
        "| prompt | cached | completion | reasoning | tok/s |",
        "|---|---|---|---|---|---|---|---|---|---|---|",
    ]
    groups = {}
    for row in rows:
        groups.setdefault(row["target"], {}).setdefault(row["turn"], []).append(row)
    for target, turns in groups.items():
        for turn, group in turns.items():
            good = [row for row in group if succeeded(row)]
            totals = [row["totalSeconds"] for row in good]
            span = f" ({min(totals):.2f}–{max(totals):.2f})" if totals else ""
            lines.append(
                f"| `{target}` | {turn} | {len(good)}/{len(group)} "
                f"| {cell(median(row.get('firstTokenSeconds') for row in good))} "
                f"| {cell(median(row.get('firstAnswerSeconds') for row in good))} "
                f"| {cell(median(totals))}{span} "
                f"| {cell(median(row.get('promptTokens') for row in good), 0)} "
                f"| {cell(median(row.get('cachedTokens') for row in good), 0)} "
                f"| {cell(median(row.get('completionTokens') for row in good), 0)} "
                f"| {cell(median(row.get('reasoningTokens') for row in good), 0)} "
                f"| {cell(median(tokens_per_second(row) for row in good), 0)} |"
            )
        # A wake is every turn of one run; a run with a failed turn has none.
        runs = {}
        for group in turns.values():
            for row in group:
                runs.setdefault(row["run"], []).append(row)
        wakes = [
            sum(row["totalSeconds"] for row in run)
            for run in runs.values()
            if len(run) == len(turns) and all(succeeded(row) for row in run)
        ]
        span = f" ({min(wakes):.2f}–{max(wakes):.2f})" if wakes else ""
        lines.append(
            f"| `{target}` | **wake** | {len(wakes)}/{len(runs)} | | "
            f"| **{cell(median(wakes))}**{span} | | | | | |"
        )
    return "\n".join(lines)


def run(args, measure=measure, sleep=time.sleep, out=print):
    environment = {**read_env(args.env_file), **os.environ}
    workload = load_workload(args.workload)
    connections = {
        target["label"]: connection(target["provider"], environment) for target in args.target
    }
    rows = []

    def wake(target, run_id):
        url, key = connections[target["label"]]
        return [
            {
                "target": target["label"],
                "run": run_id,
                "turn": turn,
                **measure(url, key, body, args.timeout),
            }
            for turn, body in enumerate(turn_bodies(workload, target, args.cold), 1)
        ]

    for index in range(args.runs):
        # Rotate who goes first, so no target always meets the cold cache.
        shift = index % len(args.target)
        for target in args.target[shift:] + args.target[:shift]:
            # With --concurrency the same wake runs that many times at once,
            # which is what several agents waking together look like.
            run_ids = [
                f"{index + 1}.{copy + 1}" if args.concurrency > 1 else index + 1
                for copy in range(args.concurrency)
            ]
            with ThreadPoolExecutor(args.concurrency) as pool:
                wakes = list(pool.map(lambda run_id: wake(target, run_id), run_ids))
            for row in (row for wake_rows in wakes for row in wake_rows):
                rows.append(row)
                first = row.get("firstTokenSeconds")
                out(
                    f"run {row['run']} {row['target']} turn {row['turn']}: "
                    f"status={row.get('status')} "
                    f"first={'–' if first is None else f'{first:.2f}'}s "
                    f"total={row['totalSeconds']:.2f}s "
                    f"completion={row.get('completionTokens')} "
                    f"reasoning={row.get('reasoningTokens')} "
                    f"cached={row.get('cachedTokens')} {row.get('error', '')}".rstrip()
                )
            sleep(args.pause)
    table = summary(rows)
    if args.output:
        report = {
            "startedAt": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
            "workload": args.workload.name,
            "cold": args.cold,
            "concurrency": args.concurrency,
            "rows": rows,
        }
        args.output.write_text(json.dumps(report, indent=1) + "\n", encoding="utf-8")
    out("\n" + table)
    return rows


def recording_handler(upstream, log_path):
    """A request handler that forwards to [upstream] and logs each exchange."""
    lock = threading.Lock()
    dropped = {"host", "accept-encoding", "connection", "content-length", "transfer-encoding"}

    class Handler(BaseHTTPRequestHandler):
        protocol_version = "HTTP/1.0"  # close-delimited, so a stream passes through

        def log_message(self, *args):
            pass

        def _body(self):
            if "chunked" in (self.headers.get("Transfer-Encoding") or "").lower():
                body = b""
                while size := int(self.rfile.readline().split(b";")[0].strip() or b"0", 16):
                    body += self.rfile.read(size)
                    self.rfile.readline()
                self.rfile.readline()
                return body
            return self.rfile.read(int(self.headers.get("Content-Length") or 0))

        def _forward(self):
            body = self._body()
            try:
                request = json.loads(body) if body else None
            except ValueError:
                request = {"_raw": body.decode("utf-8", "replace")}
            record = {
                "host": upstream.netloc,
                "method": self.command,
                "path": self.path,
                "requestHeaders": {
                    k: "<redacted>" if k.lower() in SECRET_HEADERS else v
                    for k, v in self.headers.items()
                },
                "requestBytes": len(body),
                "request": request,
            }
            headers = {k: v for k, v in self.headers.items() if k.lower() not in dropped}
            headers["Accept-Encoding"] = "identity"
            first = None
            chunks = []
            started = time.perf_counter()
            connection = http.client.HTTPSConnection(upstream.netloc, timeout=900)
            # A failed exchange is logged too: the one that timed out is the
            # one worth reading.
            try:
                connection.request(self.command, self.path, body=body or None, headers=headers)
                response = connection.getresponse()
                record["status"] = response.status
                record["responseHeaders"] = {
                    k: v for k, v in response.getheaders() if k.lower() not in SECRET_HEADERS
                }
                self.send_response(response.status)
                for name, value in response.getheaders():
                    if name.lower() not in ("transfer-encoding", "connection", "content-length"):
                        # One header per line, whatever the upstream sent.
                        self.send_header(name, value.replace("\r", "").replace("\n", ""))
                self.end_headers()
                while chunk := response.read1(65536):
                    first = first or time.perf_counter() - started
                    chunks.append(chunk)
                    self.wfile.write(chunk)
                    self.wfile.flush()
            except (OSError, http.client.HTTPException) as error:
                record["error"] = f"{type(error).__name__}: {error}"
                if "status" not in record:
                    self.send_error(502, "Upstream request failed")
            finally:
                connection.close()
                record["firstByteSeconds"] = first
                record["totalSeconds"] = time.perf_counter() - started
                record["response"] = b"".join(chunks).decode("utf-8", "replace")
                with lock, open(log_path, "a", encoding="utf-8") as log:
                    log.write(json.dumps(record) + "\n")
                print(
                    f"{self.command} {self.path} {record.get('status', record.get('error'))} "
                    f"first byte {first or 0:.2f}s total {record['totalSeconds']:.2f}s",
                    flush=True,
                )

        do_GET = do_POST = _forward

    return Handler


def record(args):
    upstream = urllib.parse.urlsplit(args.upstream)
    if upstream.scheme != "https" or not upstream.netloc:
        sys.exit("--upstream must be an https:// origin, e.g. https://api.melious.ai")
    server = ThreadingHTTPServer(("127.0.0.1", args.port), recording_handler(upstream, args.log))
    print(
        f"Recording http://127.0.0.1:{args.port} -> {args.upstream} into {args.log}.\n"
        f"Set the provider's base URL to http://127.0.0.1:{args.port}/v1. "
        "The log holds prompts and replies in clear text: keep it out of Git.",
        flush=True,
    )
    server.serve_forever()


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    commands = parser.add_subparsers(dest="command", required=True)

    bench = commands.add_parser("run", help="Replay a wake against each target.")
    bench.add_argument("--target", type=parse_target, action="append", required=True)
    bench.add_argument("--workload", type=Path, default=DEFAULT_WORKLOAD)
    bench.add_argument("--runs", type=int, default=5)
    bench.add_argument("--pause", type=float, default=1.0, help="Seconds between wakes.")
    bench.add_argument("--timeout", type=float, default=300.0)
    bench.add_argument("--cold", action="store_true", help="Defeat the prompt cache.")
    bench.add_argument("--concurrency", type=int, default=1, help="Wakes sent at once.")
    bench.add_argument("--env-file", type=Path, default=ROOT / ".env")
    bench.add_argument("--output", type=Path, help="Write every measurement as JSON.")
    bench.set_defaults(handler=run)

    recorder = commands.add_parser("record", help="Log what the app sends a provider.")
    recorder.add_argument("--upstream", required=True)
    recorder.add_argument("--port", type=int, default=18081)
    recorder.add_argument("--log", type=Path, required=True)
    recorder.set_defaults(handler=record)

    args = parser.parse_args(argv)
    args.handler(args)


if __name__ == "__main__":
    main()
