#!/usr/bin/env python3
"""Ask one model for its answer to every note, on this machine or in the cloud.

python3 -m tool.small_model.ask NOTES --out ANSWERS --model NAME --base-url URL --step NAME --costs LOG

An address on this machine is free. Any other needs --usd-in, --usd-out and
--budget-usd; the run stops before the cost log could pass that budget. A
stopped run continues where it left off when started again.

For `mlx_lm.server` add --request-name default_model: any other name makes the
server load, and possibly download, that model without the trained adapter.
"""

import argparse
import http.client
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from decimal import Decimal
from pathlib import Path
from urllib.parse import urlsplit

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent.parent))

from tool.lotti_gym import DEFAULT_BASE_URLS, atomic_json, connection, positive, provider_variable, read_json, run_lock
from tool.lotti_gym_billing import RETRYABLE_PROVIDER_STATUSES, retry_delay
from tool.small_model.costs import amount, log_cost
from tool.small_model.notes import append_lines, messages, private_path, read_lines

ATTEMPTS = 4
TEMPLATE_TOKENS = 100  # what a chat template may add to a message, generously
# The budget is reckoned from these, so --extra may not change them.
RESERVED = frozenset({"model", "messages", "max_tokens", "max_completion_tokens", "n", "best_of", "stream"})


class ModelError(Exception):
    """The model gave no usable reply. Never carries the provider's own text."""


class OverBudget(Exception):
    """The next requests could cost more than the budget allows."""


class _NoRedirect(urllib.request.HTTPRedirectHandler):
    """A redirect would carry the key to another host."""

    def redirect_request(self, *_args):
        return None


_OPENER = urllib.request.build_opener(_NoRedirect)


def _text(content):
    """A model that thinks first may send its reply in parts; only the text parts are the reply."""
    if isinstance(content, list):
        content = "".join(part["text"] for part in content if part.get("type") == "text")
    return content or None


class Model:
    """One OpenAI-compatible chat endpoint and what it costs."""

    def __init__(self, name, base_url, *, request_name=None, key=None, usd_in=None, usd_out=None, extra=None, sleep=time.sleep):
        address = urlsplit(base_url)
        self.local = address.hostname in ("127.0.0.1", "localhost", "::1")
        if address.scheme != "https" and not (self.local and address.scheme == "http"):
            raise ValueError("The address must use https, or http on this machine")
        if not self.local and (usd_in is None or usd_out is None):
            raise ValueError("A model that is not on this machine needs --usd-in and --usd-out")
        if RESERVED & set(extra or {}):
            raise ValueError(f"--extra may not set {', '.join(sorted(RESERVED & set(extra)))}")
        self.name, self.request_name = name, request_name or name
        self.url = base_url.rstrip("/") + "/chat/completions"
        self.key, self.extra, self.sleep = key, extra or {}, sleep
        self.usd_in, self.usd_out = amount(usd_in or 0), amount(usd_out or 0)

    def usd(self, tokens_in, tokens_out):
        return (tokens_in * self.usd_in + tokens_out * self.usd_out) / 1_000_000

    def worst_usd(self, prompt, max_tokens):
        """Never too low: no tokenizer makes more tokens of a text than it has bytes."""
        return self.usd(sum(len(m["content"].encode()) + TEMPLATE_TOKENS for m in prompt), max_tokens)

    def chat(self, prompt, max_tokens, temperature):
        """(reply or None, dollars). None means no complete reply came back."""
        body = {"model": self.request_name, "messages": prompt, "max_tokens": max_tokens, "temperature": temperature}
        body = {k: v for k, v in (body | self.extra).items() if v is not None}
        headers = {"Content-Type": "application/json"}
        if self.key:
            headers["Authorization"] = f"Bearer {self.key}"
        request = urllib.request.Request(self.url, json.dumps(body).encode(), headers)
        for attempt in range(1, ATTEMPTS + 1):
            try:
                with _OPENER.open(request, timeout=600) as response:
                    reply = json.load(response)
                break
            except urllib.error.HTTPError as error:
                error.close()
                if error.code not in RETRYABLE_PROVIDER_STATUSES or attempt == ATTEMPTS:
                    raise ModelError(f"HTTP {error.code}") from None
                self.sleep(retry_delay(error.headers.get("Retry-After"), 2**attempt))
            except (OSError, ValueError, http.client.HTTPException) as error:
                raise ModelError(type(error).__name__) from None
        try:
            choice, usage = reply["choices"][0], reply.get("usage") or {}
            text = _text(choice["message"].get("content")) if choice.get("finish_reason") != "length" else None
            if "prompt_tokens" in usage and "completion_tokens" in usage:
                usd = self.usd(usage["prompt_tokens"], usage["completion_tokens"])
            else:
                usd = self.worst_usd(prompt, max_tokens)
        except (KeyError, IndexError, TypeError, AttributeError):
            raise ModelError("unexpected reply") from None
        return text, usd


def owned(path):
    """Lock a private file at its real place, so that a link to it is the same file."""
    path = private_path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    return run_lock(path.parent, f".{path.name}.lock")


def ask_all(model, jobs, save, *, max_tokens, temperature, costs, step, budget_usd=None, workers=4):
    """Send every (key, prompt), a batch at a time; returns how many replies were cut off.

    `save` receives each finished batch as (key, reply) pairs, so a crash loses
    at most one batch. A request without a usable reply may have been billed,
    so it is booked at the most it could have cost. So is a batch during which
    the run was killed: a file beside the cost log says it was on its way.
    """
    if not model.local and budget_usd is None:
        raise ValueError("A model that is not on this machine needs --budget-usd")
    costs = private_path(costs)
    pending = costs.with_name(costs.name + ".pending")
    cut_off, failed = 0, []

    def one(job):
        try:
            return model.chat(job[1], max_tokens, temperature)
        except ModelError as error:
            return error, model.worst_usd(job[1], max_tokens)

    # One run at a time per cost log: two would each count on the same budget.
    with owned(costs), ThreadPoolExecutor(workers) as pool:
        if pending.exists():
            lost = read_json(pending)
            log_cost(costs, lost["step"], usd=lost["usd"], note="interrupted; booked at the most it could have cost")
            pending.unlink()
        spent = sum((amount(row["paidUsd"]) for row in read_lines(costs)), Decimal(0)) if costs.exists() else Decimal(0)
        for start in range(0, len(jobs), workers):
            batch = jobs[start : start + workers]
            most = sum(model.worst_usd(p, max_tokens) for _, p in batch)
            if budget_usd is not None and spent + most > amount(budget_usd):
                raise OverBudget(f"${spent:.2f} spent; the next requests could pass ${budget_usd}")
            if most:
                atomic_json(pending, {"step": step, "usd": str(most)})
            clock = time.monotonic()
            replies = list(pool.map(one, batch))
            usd = sum((usd for _, usd in replies), Decimal(0))
            spent += usd
            hours = (time.monotonic() - clock) / 3600 if model.local else 0
            log_cost(costs, step, usd=usd, gpu_hours=f"{hours:.6f}", note=f"{len(batch)} requests to {model.name}")
            pending.unlink(missing_ok=True)
            usable = [(key, text) for (key, _), (text, _) in zip(batch, replies) if not isinstance(text, ModelError)]
            failed += [text for text, _ in replies if isinstance(text, ModelError)]
            cut_off += sum(text is None for _, text in usable)
            save(usable)
            if not usable:
                raise replies[0][0]
    if failed:
        raise ModelError(f"{len(failed)} of {len(jobs)} requests failed, the last with {failed[-1]}; run the same command again to retry them")
    return cut_off


def add_model_arguments(parser, *, max_tokens):
    parser.add_argument("--max-tokens", type=positive, default=max_tokens, help="raise it for a model that thinks first")
    parser.add_argument("--model", required=True, help="the model's real name, as it goes on record")
    parser.add_argument("--request-name", help="the name the server expects, if it differs")
    parser.add_argument("--base-url", help="for example http://127.0.0.1:8080/v1")
    parser.add_argument("--provider", help="melious, mistral, ...; its key is read from SMALL_MODEL_<PROVIDER>_API_KEY")
    parser.add_argument("--env-file", type=Path, help="a file with that key, which is never shown")
    parser.add_argument("--usd-in", help="dollars per million input tokens")
    parser.add_argument("--usd-out", help="dollars per million output tokens")
    parser.add_argument("--budget-usd", help="most the whole cost log may reach")
    parser.add_argument("--costs", type=Path, required=True, help="the cost log")
    parser.add_argument("--step", required=True, help="name of this step in the cost log")
    parser.add_argument("--workers", type=positive, default=4)
    parser.add_argument("--extra", type=json.loads, default={}, help="JSON merged into each request; null removes a field")


def model_from(args):
    if args.provider and not re.fullmatch(r"[a-z][A-Za-z]*", args.provider):
        raise ValueError("Provider must be a name such as mistral")
    found = {"apiKey": None, "baseUrl": None}
    if args.provider:
        # Names of its own, so that a run never spends on the everyday key.
        own = "smallModel" + args.provider[0].upper() + args.provider[1:]
        found = connection(os.environ, args.env_file, own)
        if not found["apiKey"]:
            raise ValueError(f"Set {provider_variable(own)}_API_KEY")
    base_url = args.base_url or found["baseUrl"] or DEFAULT_BASE_URLS.get(args.provider)
    if not base_url:
        raise ValueError("Set --base-url")
    return Model(args.model, base_url, request_name=args.request_name, key=found["apiKey"],
                 usd_in=args.usd_in, usd_out=args.usd_out, extra=args.extra)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("notes", type=Path)
    parser.add_argument("--out", type=Path, required=True)
    add_model_arguments(parser, max_tokens=400)
    args = parser.parse_args(argv)
    out = private_path(args.out)
    # From reading what is there to the last write: a second run would order the same again.
    with owned(args.out):
        done = {row["id"] for row in read_lines(out)} if out.exists() else set()
        jobs = [(note["id"], messages(note)) for note in read_lines(args.notes) if note["id"] not in done]
        cut_off = ask_all(
            model_from(args), jobs,
            # A reply that was cut off is a wrong answer, not a missing one.
            lambda replies: append_lines(out, [{"id": key, "answer": text or ""} for key, text in replies]),
            max_tokens=args.max_tokens, temperature=0, costs=args.costs, step=args.step,
            budget_usd=args.budget_usd, workers=args.workers,
        )
        print(f"{len(read_lines(out)) if out.exists() else 0} answers in {out}")
        if cut_off:
            print(f"{cut_off} replies were empty or cut off and will count as wrong; consider a higher --max-tokens")
    return 0


if __name__ == "__main__":
    sys.exit(main())
