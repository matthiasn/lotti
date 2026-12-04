"""Verify complete billing across response formats, retries and worker failure."""

import contextlib
import gzip
import http.client
import json
import socket
import tempfile
import threading
import unittest
import urllib.error
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from unittest.mock import Mock, patch

from tool import lotti_gym as gym
from tool.lotti_gym_billing import (
    BillingRelay,
    response_billing,
    safe_response_headers,
    summarize_billing,
)


@contextlib.contextmanager
def provider(responses, received):
    class Handler(BaseHTTPRequestHandler):
        def log_message(self, *_args):
            pass

        def do_POST(self):
            received.append((self.path, dict(self.headers),
                             self.rfile.read(int(self.headers["Content-Length"]))))
            status, content_type, body, *extra = responses[len(received) - 1]
            self.send_response(status)
            for key, value in (extra[0] if extra else {}).items():
                self.send_header(key, value)
            self.send_header("Content-Type", content_type)
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

    server = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
    thread = threading.Thread(target=server.serve_forever,
                              kwargs={"poll_interval": 0.05}, daemon=True)
    thread.start()
    try:
        yield f"http://127.0.0.1:{server.server_port}/v1"
    finally:
        server.shutdown()
        server.server_close()
        thread.join()


class BillingTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.directory = Path(directory.name)

    def test_http_attempts_and_helper_models_are_billed_even_when_worker_fails(self):
        responses = [
            (500, "application/json", b'{"billing_cost":{"credits":"0.00000001","paid_with":"credits"}}'),
            (200, "application/json", b'{"billing_cost":{"credits":"0.20000002","energy":"2000.0002","paid_with":"energy"},"choices":[{"message":{"content":"PRIVATE OUTPUT"}}]}'),
        ]
        received = []
        ledger = self.directory / "billing.jsonl"
        with provider(responses, received) as upstream:
            with self.assertRaisesRegex(RuntimeError, "artifact failed"):
                with BillingRelay(upstream, ledger) as relay:
                    for model in ["candidate", "report-editor"]:
                        body = json.dumps({"model": model, "messages": ["PRIVATE PROMPT"]}).encode()
                        request = urllib.request.Request(
                            relay.base_url + "/chat/completions", data=body,
                            headers={"Authorization": "Bearer PRIVATE KEY", "Content-Type": "application/json"},
                        )
                        try:
                            with urllib.request.urlopen(request) as response:
                                self.assertEqual(response.read(), responses[1][2])
                        except urllib.error.HTTPError as error:
                            self.assertEqual(error.code, 500)
                            self.assertEqual(error.read(), responses[0][2])
                    raise RuntimeError("artifact failed")
        result = summarize_billing([ledger])
        self.assertTrue(result["complete"])
        self.assertEqual(result["requests"], 2)
        self.assertEqual(result["totalCostEur"], "0.20000003")
        self.assertEqual(result["chargedCredits"], "1E-8")
        self.assertEqual(result["chargedEnergy"], "2000.0002")
        self.assertEqual(result["costEurByModel"], {"candidate": "1E-8", "report-editor": "0.20000002"})
        self.assertEqual(received[0][0], "/v1/chat/completions")
        self.assertEqual(received[0][1]["Authorization"], "Bearer PRIVATE KEY")
        self.assertEqual(json.loads(received[1][2])["messages"], ["PRIVATE PROMPT"])
        self.assertNotIn("PRIVATE", ledger.read_text())

    @contextlib.contextmanager
    def failing_provider(self, upstream, method, failures):
        """Raise [failures] from [method], only on connections to the provider.

        The test's own request to the relay uses http.client too, so a global
        patch would break the client side instead of the relay's upstream hop.
        """
        port = int(upstream.split(":")[2].split("/")[0])
        real = getattr(http.client.HTTPConnection, method)

        def flaky(connection, *args, **kwargs):
            if connection.port == port and failures:
                raise failures.pop(0)
            return real(connection, *args, **kwargs)

        with patch.object(http.client.HTTPConnection, method, flaky):
            yield

    def post(self, relay):
        request = urllib.request.Request(relay.base_url + "/chat/completions",
                                         data=b'{"model":"candidate"}')
        try:
            with urllib.request.urlopen(request) as response:
                return response.status, response.read()
        except urllib.error.HTTPError as error:
            return error.code, error.read()

    def test_connection_failures_are_retried_before_the_request_is_sent(self):
        failures = [socket.gaierror("temporary DNS failure"), ConnectionRefusedError()]
        received = []
        sleep = Mock()
        ledger = self.directory / "billing.jsonl"
        body = b'{"billing_cost":{"credits":"0.1","paid_with":"credits"}}'
        with provider([(200, "application/json", body)], received) as upstream:
            with self.failing_provider(upstream, "connect", failures):
                with BillingRelay(upstream, ledger, sleep=sleep) as relay:
                    self.assertEqual(self.post(relay), (200, body))
        self.assertEqual(len(received), 1)
        self.assertEqual(sleep.call_args_list, [((1.0,),), ((2.0,),)])
        retries = [json.loads(line) for line in ledger.read_text().splitlines()
                   if '"connect_retry"' in line]
        self.assertEqual([(r["attempt"], r["error"]) for r in retries],
                         [(1, "gaierror"), (2, "ConnectionRefusedError")])
        result = summarize_billing([ledger])
        self.assertTrue(result["complete"])
        self.assertEqual((result["requests"], result["totalCostEur"]), (1, "0.1"))

    def test_a_connection_that_never_opens_fails_after_the_last_attempt(self):
        received = []
        sleep = Mock()
        ledger = self.directory / "billing.jsonl"
        with provider([], received) as upstream:
            with self.failing_provider(upstream, "connect",
                                       [socket.gaierror("no DNS")] * 6):
                with BillingRelay(upstream, ledger, sleep=sleep) as relay:
                    status, _ = self.post(relay)
        self.assertEqual(status, 502)
        self.assertEqual(received, [])
        self.assertEqual([call.args[0] for call in sleep.call_args_list],
                         [1.0, 2.0, 4.0, 8.0, 16.0])
        finished = [json.loads(line) for line in ledger.read_text().splitlines()
                    if '"request_finished"' in line]
        self.assertEqual([record["error"] for record in finished], ["gaierror"])

    def test_a_failure_after_the_request_is_sent_is_not_retried(self):
        received = []
        sleep = Mock()
        ledger = self.directory / "billing.jsonl"
        with provider([(200, "application/json", b"{}")], received) as upstream:
            with self.failing_provider(upstream, "getresponse",
                                       [http.client.RemoteDisconnected("closed")]):
                with BillingRelay(upstream, ledger, sleep=sleep) as relay:
                    status, _ = self.post(relay)
        self.assertEqual(status, 502)
        self.assertEqual(len(received), 1)
        sleep.assert_not_called()

    def test_connecting_is_bounded_separately_from_the_response(self):
        received = []
        seen = []
        real_connect = http.client.HTTPConnection.connect

        def connect(connection):
            seen.append(connection.timeout)
            return real_connect(connection)

        ledger = self.directory / "billing.jsonl"
        with provider([(200, "application/json", b"{}")], received) as upstream:
            relay = BillingRelay(upstream, ledger, timeout=600, connect_timeout=7)
            with patch.object(http.client.HTTPConnection, "connect", connect):
                connection = relay.connect("request")
            try:
                self.assertEqual(seen, [7])
                self.assertEqual(connection.timeout, 600)
                self.assertEqual(connection.sock.gettimeout(), 600)
            finally:
                connection.close()

    def test_an_unbilled_provider_refusal_is_retried_until_it_succeeds(self):
        overloaded = (503, "application/json", b'{"error":"The model provider encountered an error."}')
        body = b'{"billing_cost":{"credits":"0.2","paid_with":"credits"}}'
        received = []
        sleep = Mock()
        ledger = self.directory / "billing.jsonl"
        with provider([overloaded, overloaded, (200, "application/json", body)],
                      received) as upstream:
            with BillingRelay(upstream, ledger, sleep=sleep) as relay:
                self.assertEqual(self.post(relay), (200, body))
        self.assertEqual(len(received), 3)
        self.assertEqual([call.args[0] for call in sleep.call_args_list], [1.0, 2.0])
        retries = [json.loads(line) for line in ledger.read_text().splitlines()
                   if '"provider_retry"' in line]
        self.assertEqual([(r["attempt"], r["httpStatus"]) for r in retries],
                         [(1, 503), (2, 503)])
        # The refusals were never charged, so the run's price stays complete.
        result = summarize_billing([ledger])
        self.assertTrue(result["complete"])
        self.assertEqual((result["requests"], result["totalCostEur"]), (1, "0.2"))

    def test_retry_after_is_honoured_and_capped(self):
        body = b'{"billing_cost":{"credits":"0.1","paid_with":"credits"}}'
        responses = [
            (429, "application/json", b"{}", {"Retry-After": "7"}),
            (503, "application/json", b"{}", {"Retry-After": "3600"}),
            (529, "application/json", b"{}", {"Retry-After": "soon"}),
            (200, "application/json", body),
        ]
        sleep = Mock()
        with provider(responses, []) as upstream:
            with BillingRelay(upstream, self.directory / "billing.jsonl", sleep=sleep) as relay:
                self.assertEqual(self.post(relay), (200, body))
        self.assertEqual([call.args[0] for call in sleep.call_args_list], [7.0, 30.0, 4.0])

    def test_retry_after_accepts_an_http_date_and_rejects_non_finite_values(self):
        from datetime import datetime, timezone
        from tool.lotti_gym_billing import retry_delay
        now = datetime(2026, 9, 17, 12, 0, 0, tzinfo=timezone.utc)
        self.assertEqual(retry_delay("Thu, 17 Sep 2026 12:00:12 GMT", 1.0, now=now), 12.0)
        self.assertEqual(retry_delay("Thu, 17 Sep 2026 13:00:00 GMT", 1.0, now=now), 30.0)
        self.assertEqual(retry_delay("Thu, 17 Sep 2026 11:00:00 GMT", 1.0, now=now), 0.0)
        for value in ["NaN", "inf", "-inf", "", "not a date"]:
            self.assertEqual(retry_delay(value, 4.0, now=now), 4.0, msg=value)
        self.assertEqual(retry_delay(None, 2.0), 2.0)

    def test_gateway_errors_are_not_replayed(self):
        # A 502 or 504 may follow a request the provider accepted and billed.
        for status in (502, 504):
            received = []
            sleep = Mock()
            gateway = (status, "text/html", b"<html>gateway</html>")
            with provider([gateway, (200, "application/json", b"{}")], received) as upstream:
                with BillingRelay(upstream, self.directory / f"{status}.jsonl",
                                  sleep=sleep) as relay:
                    self.assertEqual(self.post(relay), (status, gateway[2]))
            self.assertEqual(len(received), 1, msg=status)
            sleep.assert_not_called()

    def test_a_billed_refusal_is_forwarded_not_paid_for_twice(self):
        billed = (503, "application/json",
                  b'{"billing_cost":{"credits":"0.05","paid_with":"credits"}}')
        received = []
        sleep = Mock()
        ledger = self.directory / "billing.jsonl"
        with provider([billed, (200, "application/json", b"{}")], received) as upstream:
            with BillingRelay(upstream, ledger, sleep=sleep) as relay:
                self.assertEqual(self.post(relay), (503, billed[2]))
        self.assertEqual(len(received), 1)
        sleep.assert_not_called()
        self.assertEqual(summarize_billing([ledger])["totalCostEur"], "0.05")

    def test_persistent_refusals_and_permanent_errors_reach_the_caller(self):
        overloaded = (503, "application/json", b'{"error":"overloaded"}')
        received = []
        sleep = Mock()
        with provider([overloaded] * 6, received) as upstream:
            with BillingRelay(upstream, self.directory / "a.jsonl", sleep=sleep) as relay:
                self.assertEqual(self.post(relay), (503, overloaded[2]))
        self.assertEqual(len(received), 6)
        self.assertEqual(sleep.call_count, 5)

        rejected = (400, "application/json", b'{"error":"bad request"}')
        received = []
        sleep = Mock()
        with provider([rejected, (200, "application/json", b"{}")], received) as upstream:
            with BillingRelay(upstream, self.directory / "b.jsonl", sleep=sleep) as relay:
                self.assertEqual(self.post(relay), (400, rejected[2]))
        self.assertEqual(len(received), 1)
        sleep.assert_not_called()

    def test_connect_requires_at_least_one_attempt(self):
        relay = BillingRelay("http://127.0.0.1:9/v1", self.directory / "unused.jsonl",
                             connect_attempts=0)
        with self.assertRaisesRegex(ValueError, "at least 1"):
            relay.connect("request")

    def test_stream_is_forwarded_unchanged_and_final_billing_counted_once(self):
        body = (
            b'data: {"id":"completion-1","choices":[{"delta":{"content":"hello"}}]}\n\n'
            b'data: {"id":"completion-1","billing_cost":{"credits":"0.001","paid_with":"credits"}}\n\n'
            b'data: {"id":"completion-1","billing_cost":{"credits":"0.001","paid_with":"credits"}}\n\n'
            b'data: [DONE]\n\n'
        )
        ledger = self.directory / "billing.jsonl"
        with provider([(200, "text/event-stream", body)], []) as upstream:
            with BillingRelay(upstream, ledger, stage="judge") as relay:
                request = urllib.request.Request(relay.base_url + "/chat/completions",
                                                 data=b'{"model":"judge","stream":true}')
                with urllib.request.urlopen(request) as response:
                    self.assertEqual(response.read(), body)
        result = summarize_billing([ledger])
        self.assertEqual(result["totalCostEur"], "0.001")
        self.assertEqual(result["costEurByStage"], {"judge": "0.001"})

    def test_failed_worker_and_resumed_attempt_contribute_to_the_same_run_bill(self):
        suite = {"id": "goals", "adapter": "agent", "cases": ["one"],
                 "entryPoint": "synthetic.dart", "prefix": "GOAL_AGENT_EVAL",
                 "gate": "LOTTI_GOAL_AGENT_EVAL_LIVE", "environment": {},
                 "grouped": False, "dependencies": []}
        response = (200, "application/json", b'{"billing_cost":{"credits":"0.05","paid_with":"credits"}}')
        jobs = gym.make_jobs([suite], 1, 1)
        processes = Mock()
        with provider([response, response], []) as upstream:
            manifest = {"model": "candidate", "provider": "melious", "baseUrl": upstream,
                        "suites": [suite], "scope": "partial", "revision": {},
                        "coverageGaps": {}, "excludedEntryPoints": {}}

            def worker(command, env, log, timeout, **kwargs):
                request = urllib.request.Request(env["GOAL_AGENT_EVAL_BASE_URL"] + "/chat/completions",
                                                 data=b'{"model":"candidate"}')
                with urllib.request.urlopen(request) as response:
                    response.read()
                if not jobs[0]["attempts"]:
                    return 1  # A billed inference whose artifact writer failed.
                Path(env["GOAL_AGENT_EVAL_JSON"]).write_text(json.dumps({
                    "results": [{"scenarioId": "one", "providerModelId": "candidate",
                                 "passed": True, "credits": 0.05}],
                }))
                log.write_text('{"type":"done","success":true}\n')
                return 0

            processes.run.side_effect = worker
            with patch.object(gym, "worker_project", return_value=self.directory):
                for _ in range(2):
                    attempt = gym.run_job(suite, jobs[0], manifest, self.directory,
                                          "synthetic", processes, None, "0")
                    jobs[0]["attempts"].append(attempt)
                    jobs[0]["state"] = attempt["state"]
        summary = gym.checkpoint(self.directory, manifest, jobs)
        self.assertEqual(jobs[0]["attempts"][0]["state"], "error")
        self.assertEqual(summary["cost"]["totalCostEur"], "0.10")
        self.assertEqual(summary["cost"]["requests"], 2)
        self.assertIn("EUR 0.10", (self.directory / "report.html").read_text())

    def test_gzip_and_numeric_decimal_preserve_exact_price(self):
        body = b'{"billing_cost":{"credits":0.1234567890123456789012345678,"paid_with":"credits"}}'
        result = response_billing(gzip.compress(body), "application/json", "gzip")
        self.assertEqual(result["billingCost"]["credits"], "0.1234567890123456789012345678")

    def test_http_metadata_is_case_insensitive(self):
        body = b'data: {"billing_cost":{"credits":"0.125","paid_with":"credits"}}\n\n'
        result = response_billing(
            gzip.compress(body),
            "Text/Event-Stream; Charset=UTF-8",
            "GZip",
        )
        self.assertEqual(result["billingCost"]["credits"], "0.125")

    def test_response_billing_discards_private_and_unvalidated_metadata(self):
        body = json.dumps({
            "id": "PRIVATE RESPONSE ID",
            "billing_cost": {
                "credits": "0.25",
                "energy": "PRIVATE ENERGY",
                "paid_with": "PRIVATE PAYMENT SOURCE",
                "memo": "PRIVATE MEMO",
            },
        }).encode()
        result = response_billing(body, "application/json")
        self.assertEqual(result, {"billingCost": {"credits": "0.25"}})
        self.assertNotIn("PRIVATE", json.dumps(result))

    def test_response_headers_are_allowlisted_and_reject_line_breaks(self):
        result = safe_response_headers([
            ("Content-Type", "application/json"),
            ("Content-Length", "12"),
            ("Retry-After", "5\r\nX-Injected: yes"),
            ("X-Private-Metadata", "secret"),
        ])
        self.assertEqual(result, [
            ("Content-Type", "application/json"),
            ("Content-Length", "12"),
        ])

    def test_unknown_and_cancelled_calls_never_become_a_full_price(self):
        path = self.directory / "billing.jsonl"
        records = [
            {"event": "session_started", "sessionId": "s"},
            {"event": "request_started", "sessionId": "s", "requestId": "priced", "model": "candidate"},
            {"event": "request_finished", "sessionId": "s", "requestId": "priced", "billingCost": {"credits": "0.2", "paid_with": "credits"}},
            {"event": "request_started", "sessionId": "s", "requestId": "cancelled"},
            {"event": "request_started", "sessionId": "s", "requestId": "unpriced"},
            {"event": "request_finished", "sessionId": "s", "requestId": "unpriced", "billingCost": None},
        ]
        path.write_text("\n".join(json.dumps(r) for r in records) + '\n{"partial":')
        result = summarize_billing([path], untracked_attempts=1)
        self.assertEqual(result["knownCostEur"], "0.2")
        self.assertIsNone(result["totalCostEur"])
        self.assertEqual(result["requestsWithUnknownCost"], 2)
        self.assertEqual(result["openSessions"], 1)
        self.assertEqual(result["invalidRecords"], 1)
        self.assertFalse(result["complete"])

    def test_zero_price_is_known_but_invalid_amounts_are_not(self):
        for amount, complete in [("0", True), (None, False), (True, False),
                                 ("NaN", False), ("-1", False), ("Infinity", False)]:
            with self.subTest(amount=amount):
                path = self.directory / "billing.jsonl"
                records = [
                    {"event": "session_started", "sessionId": "s"},
                    {"event": "request_started", "sessionId": "s", "requestId": "r"},
                    {"event": "request_finished", "sessionId": "s", "requestId": "r", "billingCost": {"credits": amount}},
                    {"event": "session_finished", "sessionId": "s"},
                ]
                path.write_text("\n".join(json.dumps(r) for r in records))
                result = summarize_billing([path])
                self.assertEqual(result["complete"], complete)
                self.assertEqual(result["totalCostEur"], "0" if complete else None)


if __name__ == "__main__":
    unittest.main()
