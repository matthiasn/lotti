"""Deterministic checks for the provider latency bench; no live inference calls."""

import argparse
import io
import json
import os
import tempfile
import unittest
import urllib.error
from pathlib import Path
from unittest.mock import MagicMock, patch

from tool import provider_latency_bench as bench

WORKLOAD = {
    "turns": [2, 4],
    "request": {
        "stream": True,
        "temperature": 0.3,
        "tools": [{"type": "function", "function": {"name": "t", "description": "d"}}],
        "messages": [
            {"role": "system", "content": "sys"},
            {"role": "user", "content": "wake"},
            {"role": "assistant", "content": "", "tool_calls": []},
            {"role": "tool", "content": "ok"},
        ],
    },
}


def ticking_clock(step=1.0):
    """A clock that advances by [step] each time it is read."""
    state = {"now": 0.0}

    def clock():
        state["now"] += step
        return state["now"]

    return clock


def sse(*chunks):
    return [f"data: {json.dumps(chunk)}\n".encode() for chunk in chunks] + [b"data: [DONE]\n"]


def response(status=200, headers=None, lines=(), body=None):
    result = MagicMock()
    result.status = status
    result.headers = headers or {}
    result.__iter__.return_value = iter(lines)
    result.read.return_value = json.dumps(body or {}).encode()
    result.__enter__.return_value = result
    return result


class ProviderLatencyBenchTest(unittest.TestCase):
    def test_target_carries_json_overrides_and_keeps_a_routing_suffix(self):
        target = bench.parse_target(
            "melious=deepseek-v4.1-flash-1017:speed?reasoning_effort=none&stream=false&temperature=null"
        )

        self.assertEqual(target["provider"], "melious")
        self.assertEqual(target["model"], "deepseek-v4.1-flash-1017:speed")
        self.assertEqual(
            target["overrides"],
            {"reasoning_effort": "none", "stream": False, "temperature": None},
        )

    def test_target_rejects_an_unknown_provider_and_a_missing_model(self):
        for text in ("openai=gpt", "melious", "mistral="):
            with self.assertRaises(argparse.ArgumentTypeError):
                bench.parse_target(text)

    def test_connection_prefers_the_providers_own_key_and_base_url(self):
        self.assertEqual(
            bench.connection(
                "melious",
                {"UP_UPSTREAM_API_KEY": "old", "MELIOUS_API_KEY": "own", "MELIOUS_BASE_URL": "http://x/v1/"},
            ),
            ("http://x/v1/chat/completions", "own"),
        )
        self.assertEqual(
            bench.connection("melious", {"UP_UPSTREAM_API_KEY": "old"}),
            ("https://api.melious.ai/v1/chat/completions", "old"),
        )
        with self.assertRaises(SystemExit):
            bench.connection("mistral", {"MELIOUS_API_KEY": "own"})

    def test_env_file_takes_quotes_exports_and_comments(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / ".env"
            path.write_text('# note\nexport A="one two"\nB=three # tail\nC=\n')

            self.assertEqual(bench.read_env(path), {"A": "one two", "B": "three", "C": ""})
            self.assertEqual(bench.read_env(Path(directory) / "missing"), {})

    def test_a_record_log_replays_its_last_wake_only(self):
        messages = WORKLOAD["request"]["messages"]

        def exchange(path, request):
            return json.dumps({"path": path, "request": request})

        with tempfile.TemporaryDirectory() as directory:
            log = Path(directory) / "wake.jsonl"
            log.write_text(
                "\n".join(
                    [
                        exchange("/v1/models", None),
                        # An earlier wake about something else.
                        exchange("/v1/chat/completions", {"messages": [{"role": "user", "content": "old"}]}),
                        # The same wake recorded before, on another model.
                        exchange("/v1/chat/completions", {"model": "b", "messages": messages[:2]}),
                        exchange(
                            "/v1/chat/completions",
                            {"model": "a", "messages": messages[:2], "tools": ["all"], "tool_choice": "auto"},
                        ),
                        # A forced report retry narrows the tools on the last turn.
                        exchange(
                            "/v1/chat/completions",
                            {"model": "a", "messages": messages, "tools": ["report"], "tool_choice": "report"},
                        ),
                    ]
                )
            )
            empty = Path(directory) / "empty.jsonl"
            empty.write_text(exchange("/v1/models", None))

            workload = bench.load_workload(log)
            with self.assertRaises(SystemExit):
                bench.load_workload(empty)

        first, second = bench.turn_bodies(workload, bench.parse_target("mistral=m?tool_choice=null"))

        # One turn per length, the later recording of the opening request, and
        # each turn with the tools it was sent with.
        self.assertEqual([len(first["messages"]), len(second["messages"])], [2, 4])
        self.assertEqual((first["tools"], second["tools"]), (["all"], ["report"]))
        self.assertEqual((first["model"], second["model"]), ("m", "m"))
        self.assertNotIn("tool_choice", first)
        self.assertNotIn("tool_choice", second)

    def test_turns_are_prefixes_with_the_targets_model_and_overrides(self):
        target = bench.parse_target("mistral=m?stream=false&temperature=null&reasoning_effort=high")

        first, second = bench.turn_bodies(WORKLOAD, target)

        self.assertEqual([len(first["messages"]), len(second["messages"])], [2, 4])
        self.assertEqual(second["model"], "m")
        self.assertIs(second["stream"], False)
        self.assertEqual(second["reasoning_effort"], "high")
        self.assertNotIn("temperature", second)
        self.assertEqual(second["tools"], WORKLOAD["request"]["tools"])

    def test_cold_marks_the_prompt_head_differently_on_every_request(self):
        target = bench.parse_target("mistral=m")

        first, second = bench.turn_bodies(WORKLOAD, target, cold=True)

        systems = [body["messages"][0]["content"] for body in (first, second)]
        tools = [body["tools"][0]["function"]["description"] for body in (first, second)]
        self.assertTrue(all(text.startswith("[bench ") and text.endswith("sys") for text in systems))
        self.assertTrue(all(text.startswith("[bench ") and text.endswith("d") for text in tools))
        self.assertNotEqual(systems[0], systems[1])
        # The recorded workload itself is never touched.
        self.assertEqual(WORKLOAD["request"]["messages"][0]["content"], "sys")
        self.assertEqual(WORKLOAD["request"]["tools"][0]["function"]["description"], "d")

    def test_stream_times_reasoning_apart_from_the_answer(self):
        lines = sse(
            {"choices": [{"delta": {"role": "assistant", "content": ""}}]},
            {"choices": [{"delta": {"reasoning_content": "hm"}}]},
            {"choices": [{"delta": {"content": [{"type": "thinking", "thinking": []}]}}]},
            {"choices": [{"delta": {"tool_calls": [{"function": {"arguments": "{}"}}]}}]},
            {
                "model": "served",
                "choices": [{"delta": {}, "finish_reason": "tool_calls"}],
                "usage": {
                    "prompt_tokens": 100,
                    "completion_tokens": 40,
                    "prompt_tokens_details": {"cached_tokens": 64},
                    "completion_tokens_details": {"reasoning_tokens": 30},
                },
                "environment_impact": {"provider_id": "melious", "location": "FR"},
            },
        )
        result = {}

        bench.read_stream(lines + [b"data: {not json after done}\n"], 0.0, result, ticking_clock())

        self.assertEqual(result["firstTokenSeconds"], 2.0)
        self.assertEqual(result["firstAnswerSeconds"], 4.0)
        self.assertEqual(
            (result["promptTokens"], result["cachedTokens"]),
            (100, 64),
        )
        self.assertEqual((result["completionTokens"], result["reasoningTokens"]), (40, 30))
        self.assertEqual(result["finishReason"], "tool_calls")
        self.assertEqual(result["servedBy"], "melious/FR")
        self.assertEqual(result["servedModel"], "served")

    def test_measure_reads_a_plain_reply_with_flat_usage_and_keeps_headers(self):
        seen = {}

        def opener(request, timeout):
            seen["request"] = request
            seen["timeout"] = timeout
            return response(
                headers={"X-Request-ID": "r1", "X-RateLimit-Remaining": "9", "Set-Cookie": "s"},
                body={
                    "choices": [{"finish_reason": "stop"}],
                    "usage": {
                        "prompt_tokens": 10,
                        "completion_tokens": 20,
                        "cached_tokens": 5,
                        "reasoning_tokens": 7,
                    },
                },
            )

        row = bench.measure(
            "https://x/v1/chat/completions",
            "secret",
            {"model": "m", "stream": False},
            timeout=12,
            opener=opener,
            clock=ticking_clock(),
        )

        self.assertEqual(seen["request"].get_header("Authorization"), "Bearer secret")
        self.assertEqual(seen["request"].get_header("Accept"), "application/json")
        self.assertEqual(seen["timeout"], 12)
        self.assertEqual(row["status"], 200)
        self.assertEqual(row["headers"], {"x-request-id": "r1", "x-ratelimit-remaining": "9"})
        self.assertEqual((row["cachedTokens"], row["reasoningTokens"]), (5, 7))
        self.assertNotIn("firstTokenSeconds", row)
        self.assertEqual(row["totalSeconds"], 2.0)
        self.assertEqual(bench.tokens_per_second(row), 10.0)
        self.assertNotIn("secret", json.dumps(row))

    def test_measure_asks_for_a_stream_and_times_it(self):
        def opener(request, timeout):
            self.assertEqual(request.get_header("Accept"), "text/event-stream")
            return response(
                lines=sse(
                    {"choices": [{"delta": {"content": "hi"}}]},
                    {"choices": [{"delta": {}, "finish_reason": "stop"}]},
                )
            )

        row = bench.measure("https://x/v1", "k", {"stream": True}, opener=opener, clock=ticking_clock())

        self.assertEqual(row["firstTokenSeconds"], row["firstAnswerSeconds"])
        self.assertGreater(row["totalSeconds"], row["firstTokenSeconds"])
        self.assertTrue(bench.succeeded(row))

    def test_a_reply_that_breaks_under_http_200_is_not_a_fast_success(self):
        def measure(lines=(), body=None, stream=True):
            return bench.measure(
                "https://x/v1",
                "k",
                {"stream": stream},
                opener=lambda request, timeout: response(lines=lines, body=body),
                clock=ticking_clock(),
            )

        cut_short = measure(sse({"choices": [{"delta": {"content": "hi"}}]}))
        failed_stream = measure(sse({"error": {"message": "inference failed"}}))
        failed_body = measure(body={"error": {"message": "overloaded"}}, stream=False)
        error_reason = measure(body={"choices": [{"finish_reason": "error"}]}, stream=False)
        # Hitting the token limit is a complete, measurable reply.
        truncated = measure(body={"choices": [{"finish_reason": "length"}]}, stream=False)

        self.assertEqual(cut_short["error"], "reply ended without a finish reason")
        # The timing of the part that did arrive is kept.
        self.assertIn("firstTokenSeconds", cut_short)
        self.assertIn("inference failed", failed_stream["error"])
        self.assertIn("overloaded", failed_body["error"])
        self.assertEqual(error_reason["error"], "reply finished with the reason `error`")
        for row in (cut_short, failed_stream, failed_body, error_reason):
            self.assertEqual(row["status"], 200)
            self.assertFalse(bench.succeeded(row))
        self.assertTrue(bench.succeeded(truncated))

    def test_measure_reports_a_refusal_and_a_dead_connection_as_results(self):
        def refuse(request, timeout):
            raise urllib.error.HTTPError(
                "u", 429, "Too Many", {"Retry-After": "3"}, io.BytesIO(b'{"error":"slow down"}')
            )

        def drop(request, timeout):
            raise TimeoutError("timed out")

        refused = bench.measure("https://x/v1", "k", {}, opener=refuse, clock=ticking_clock())
        dropped = bench.measure("https://x/v1", "k", {}, opener=drop, clock=ticking_clock())

        self.assertEqual((refused["status"], refused["headers"]), (429, {"retry-after": "3"}))
        self.assertIn("slow down", refused["error"])
        self.assertEqual(dropped["error"], "TimeoutError: timed out")
        self.assertNotIn("status", dropped)
        self.assertFalse(bench.succeeded(refused) or bench.succeeded(dropped))
        self.assertIsNone(bench.tokens_per_second(dropped))

    def test_summary_takes_medians_of_good_rows_and_sums_whole_wakes_only(self):
        def row(run, turn, total, status=200, **extra):
            return {"target": "a=m", "run": run, "turn": turn, "status": status, "totalSeconds": total, **extra}

        table = bench.summary(
            [
                row(1, 1, 1.0, firstTokenSeconds=0.5, completionTokens=100, reasoningTokens=10),
                row(1, 2, 2.0, completionTokens=100),
                row(2, 1, 3.0, firstTokenSeconds=0.7, completionTokens=300, reasoningTokens=30),
                row(2, 2, 9.0, status=500, error="boom"),
            ]
        ).splitlines()

        self.assertIn("| `a=m` | 1 | 2/2 | 0.60 | – | 2.00 (1.00–3.00) | – | – | 200 | 20 | 100 |", table)
        self.assertIn("| `a=m` | 2 | 1/2 | – | – | 2.00 (2.00–2.00) | – | – | 100 | – | 50 |", table)
        # Run 2 lost a turn, so only run 1 counts as a wake: 1.0 + 2.0.
        self.assertIn("| `a=m` | **wake** | 1/2 | | | **3.00** (3.00–3.00) | | | | | |", table)

    def test_run_alternates_the_first_target_and_writes_every_row(self):
        calls = []

        def measure(url, key, body, timeout):
            calls.append((url, key, body["model"], len(body["messages"])))
            return {"status": 200, "totalSeconds": 1.0, "completionTokens": 5}

        with tempfile.TemporaryDirectory() as directory:
            workload = Path(directory) / "workload.json"
            workload.write_text(json.dumps(WORKLOAD))
            output = Path(directory) / "out.json"
            env_file = Path(directory) / ".env"
            env_file.write_text("MELIOUS_API_KEY=from-file\nMISTRAL_API_KEY=mk\n")
            printed = []
            args = argparse.Namespace(
                target=[bench.parse_target("melious=a"), bench.parse_target("mistral=b")],
                workload=workload,
                runs=2,
                pause=0.5,
                timeout=9.0,
                cold=False,
                concurrency=2,
                env_file=env_file,
                output=output,
            )
            pauses = []

            # No key or base URL of the developer's own reaches the run.
            with patch.dict(os.environ, {}, clear=True):
                rows = bench.run(args, measure=measure, sleep=pauses.append, out=printed.append)

            report = json.loads(output.read_text())

        # 2 runs x 2 targets x 2 simultaneous wakes x 2 turns.
        self.assertEqual(len(rows), 16)
        self.assertEqual(report["rows"], rows)
        self.assertEqual(report["concurrency"], 2)
        self.assertEqual([row["target"] for row in rows[::4]], ["melious=a", "mistral=b", "mistral=b", "melious=a"])
        self.assertEqual({row["run"] for row in rows}, {"1.1", "1.2", "2.1", "2.2"})
        self.assertEqual(pauses, [0.5] * 4)
        self.assertIn(("https://api.mistral.ai/v1/chat/completions", "mk", "b", 4), calls)
        self.assertTrue(printed[-1].lstrip().startswith("| target | turn |"))
        self.assertNotIn("from-file", json.dumps(report) + "".join(printed))


if __name__ == "__main__":
    unittest.main()
