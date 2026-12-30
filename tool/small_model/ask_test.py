import contextlib
import http.client
import io
import os
import tempfile
import unittest
from decimal import Decimal
from pathlib import Path
from unittest import mock

from tool.small_model.ask import _OPENER, Model, ModelError, OverBudget, ask_all, main, owned
from tool.small_model.check import SAMPLES
from tool.small_model.costs import log_cost
from tool.small_model.fake_model import FakeModel, reply
from tool.small_model.notes import answer_text, messages, read_lines

PROMPT = [{"role": "user", "content": "x" * 300}]


class AskTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.folder = Path(folder.name)
        self.costs = self.folder / "costs.jsonl"

    def paid(self):
        return sum(Decimal(row["paidUsd"]) for row in read_lines(self.costs))

    def remote(self, fake, **options):
        """A model that costs money, reached on this machine."""
        model = Model("m", fake.url, usd_in=1, usd_out=2, sleep=lambda _: None, **options)
        model.local = False
        return model

    def ask(self, model, count=1, **options):
        saved = []
        settings = {"max_tokens": 1000, "temperature": 0, "costs": self.costs, "step": "s", "budget_usd": "1", "workers": 2}
        cut_off = ask_all(model, [(n, PROMPT) for n in range(count)], saved.extend, **settings | options)
        return saved, cut_off

    def test_request_and_cost(self):
        with FakeModel(lambda _: reply("hello")) as fake:
            saved, _ = self.ask(self.remote(fake, key="secret", request_name="default_model", extra={"temperature": None, "seed": 7}), 3)
        self.assertEqual(saved, [(0, "hello"), (1, "hello"), (2, "hello")])
        headers, body = fake.requests[0]
        self.assertEqual(headers["Authorization"], "Bearer secret")
        self.assertEqual(body, {"model": "default_model", "messages": PROMPT, "max_tokens": 1000, "seed": 7})
        # 1,000 tokens in at $1 and 100 out at $2 a million, three times.
        self.assertEqual(self.paid(), Decimal("0.0036"))
        self.assertNotIn("secret", self.costs.read_text())

    def test_thinking_parts_are_not_the_reply(self):
        parts = [{"type": "thinking", "thinking": []}, {"type": "text", "text": "hello"}]
        with FakeModel(lambda _: reply(parts)) as fake:
            self.assertEqual(self.ask(self.remote(fake))[0], [(0, "hello")])

    def test_a_reply_that_was_cut_off_is_paid_but_not_used(self):
        with FakeModel(lambda _: reply("half a sen", finish="length")) as fake:
            self.assertEqual(self.ask(self.remote(fake)), ([(0, None)], 1))
        self.assertEqual(self.paid(), Decimal("0.0012"))

    def test_an_unknown_price_is_booked_at_its_worst(self):
        worst = Model("m", "https://example.org/v1", usd_in=1, usd_out=2).worst_usd(PROMPT, 1000)
        with FakeModel(lambda _: reply("hello", usage=None)) as fake:
            self.ask(self.remote(fake))
        self.assertEqual(self.paid(), worst)
        with FakeModel(lambda _: (500, {"error": "secret detail"})) as fake:
            with self.assertRaises(ModelError) as raised:
                self.ask(self.remote(fake))
        self.assertEqual(str(raised.exception), "HTTP 500")
        self.assertEqual(self.paid(), 2 * worst)

    def test_the_budget_covers_every_step_and_stops_before_it_is_passed(self):
        log_cost(self.costs, "other provider", usd="0.9950")
        with FakeModel(lambda _: reply("hello")) as fake:
            with self.assertRaises(OverBudget):
                self.ask(self.remote(fake), 100)
        # Two requests reserve $0.0042; after one batch, $0.0026 are left.
        self.assertEqual(len(fake.requests), 2)
        self.assertLess(self.paid(), 1)

    def test_extra_settings_cannot_get_around_the_budget(self):
        for extra in ({"max_tokens": 100000}, {"max_tokens": None}, {"n": 50}, {"model": "dearer"}, {"max_completion_tokens": 9}):
            with self.subTest(extra=extra), self.assertRaisesRegex(ValueError, "--extra"):
                Model("m", "http://127.0.0.1:1/v1", extra=extra)

    def test_a_partly_failed_batch_is_saved_and_then_reported(self):
        def answer(body):
            return (400, {}) if body["messages"][0]["content"] == "bad" else reply("hello")

        saved = []
        jobs = [(0, PROMPT), (1, [{"role": "user", "content": "bad"}]), (2, PROMPT)]
        with FakeModel(answer) as fake, self.assertRaisesRegex(ModelError, "1 of 3 requests failed.*HTTP 400"):
            ask_all(self.remote(fake), jobs, saved.extend, max_tokens=10, temperature=0, costs=self.costs, step="s", budget_usd=1, workers=2)
        self.assertEqual(saved, [(0, "hello"), (2, "hello")])

    def test_a_reply_lost_on_the_way_is_booked_and_keeps_the_batch(self):
        with FakeModel(lambda _: reply("hello")) as fake:
            saved, real, lost = [], _OPENER.open, []

            def flaky(request, **options):
                if b"lost" in request.data:
                    lost.append(request)
                    raise http.client.IncompleteRead(b"{")
                return real(request, **options)

            jobs = [(0, PROMPT), (1, [{"role": "user", "content": "lost"}])]
            with mock.patch.object(_OPENER, "open", flaky), self.assertRaisesRegex(ModelError, "1 of 2 .*IncompleteRead"):
                ask_all(self.remote(fake), jobs, saved.extend, max_tokens=1000, temperature=0, costs=self.costs, step="s", budget_usd=1)
        self.assertEqual(saved, [(0, "hello")])
        self.assertGreater(self.paid(), Decimal("0.003"))  # the answer, and the lost one at its worst

    def test_the_most_a_request_can_cost_covers_every_byte(self):
        model = Model("m", "https://example.org/v1", usd_in=1_000_000, usd_out=0)
        for text in ("a b c d e f g h", "äöü ß", "🙂🙂"):
            with self.subTest(text=text):
                self.assertGreater(model.worst_usd([{"role": "user", "content": text}], 1), len(text.encode()))

    def test_an_interrupted_batch_is_booked_by_the_next_run(self):
        with FakeModel(lambda _: reply("hello")) as fake:
            model = self.remote(fake)
            with mock.patch.object(model, "chat", side_effect=KeyboardInterrupt), self.assertRaises(KeyboardInterrupt):
                self.ask(model)
            self.assertFalse(self.costs.exists())
            worst = model.worst_usd(PROMPT, 1000)
            self.ask(model)
            self.assertGreater(self.paid(), worst)
            before = self.paid()
            self.ask(model)
            self.assertLess(self.paid() - before, worst)

    def test_a_link_to_the_cost_log_is_the_same_cost_log(self):
        elsewhere = self.costs.parent / "elsewhere"
        elsewhere.mkdir()
        self.costs.touch()
        (elsewhere / "link.jsonl").symlink_to(self.costs)
        with FakeModel(lambda _: reply("hello")) as fake:
            def nested(_):
                ask_all(self.remote(fake), [(0, PROMPT)], print, max_tokens=10, temperature=0, costs=elsewhere / "link.jsonl", step="s", budget_usd=1)
            with self.assertRaisesRegex(ValueError, "Another process"):
                ask_all(self.remote(fake), [(0, PROMPT)], nested, max_tokens=10, temperature=0, costs=self.costs, step="s", budget_usd=1)

    def test_a_paid_model_needs_prices_a_budget_and_https(self):
        with self.assertRaisesRegex(ValueError, "--usd-in"):
            Model("m", "https://api.example.com/v1")
        with self.assertRaisesRegex(ValueError, "https"):
            Model("m", "http://192.168.1.5:8080/v1", usd_in=1, usd_out=1)
        with self.assertRaisesRegex(ValueError, "--budget-usd"):
            self.ask(Model("m", "https://api.example.com/v1", usd_in=1, usd_out=1), budget_usd=None)

    def test_a_busy_provider_is_asked_again(self):
        answers = iter([(429, {}, ("Retry-After", "3")), reply("hello")])
        with FakeModel(lambda _: next(answers)) as fake:
            model, waits = self.remote(fake), []
            model.sleep = waits.append
            self.assertEqual(self.ask(model)[0], [(0, "hello")])
        self.assertEqual(waits, [3.0])

    def test_a_redirect_does_not_carry_the_key_away(self):
        with FakeModel(lambda _: reply("stolen")) as other:
            with FakeModel(lambda _: (302, {}, ("Location", other.url))) as fake, self.assertRaisesRegex(ModelError, "302"):
                self.ask(self.remote(fake, key="secret"))
        self.assertEqual(other.requests, [])

    def test_two_runs_cannot_share_a_budget(self):
        with FakeModel(lambda _: reply("hello")) as fake:
            def nested(_):
                self.ask(self.remote(fake))
            with self.assertRaisesRegex(ValueError, "Another process"):
                ask_all(self.remote(fake), [(0, PROMPT)], nested, max_tokens=10, temperature=0, costs=self.costs, step="s", budget_usd=1)


class CommandTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.out, self.costs = Path(folder.name) / "answers.jsonl", Path(folder.name) / "costs.jsonl"
        self.env = Path(folder.name) / "keys"

    def run_main(self, *arguments):
        with contextlib.redirect_stdout(io.StringIO()) as screen:
            main([str(SAMPLES), "--out", str(self.out), "--model", "m", "--step", "s", "--costs", str(self.costs), *arguments])
        return screen.getvalue()

    def test_a_stopped_run_continues_and_a_missing_reply_counts_as_wrong(self):
        notes = read_lines(SAMPLES)
        known = {messages(n)[1]["content"]: answer_text(n["expected"]) for n in notes}
        failing = messages(notes[5])[1]["content"]

        def answer(body):
            asked = body["messages"][1]["content"]
            return (500, {}) if asked == failing and not self.fixed else reply(known[asked]) if asked != messages(notes[7])[1]["content"] else reply("")

        self.fixed = False
        with FakeModel(answer) as fake:
            with self.assertRaises(ModelError):
                self.run_main("--base-url", fake.url, "--workers", "1")
            self.assertEqual(len(read_lines(self.out)), 5)
            self.fixed = True
            screen = self.run_main("--base-url", fake.url)
        rows = {row["id"]: row["answer"] for row in read_lines(self.out)}
        self.assertEqual(rows[notes[7]["id"]], "")
        self.assertEqual(len(rows), 20)
        self.assertEqual(rows[notes[5]["id"]], answer_text(notes[5]["expected"]))
        self.assertEqual(len(fake.requests), 21)
        self.assertIn("1 replies were empty or cut off", screen)

    def test_a_second_run_cannot_answer_the_same_notes(self):
        with FakeModel(lambda _: reply("{}")) as fake, owned(self.out), self.assertRaisesRegex(ValueError, "Another process"):
            self.run_main("--base-url", fake.url)
        self.assertEqual(fake.requests, [])

    # A key for this test that is set on this machine would send it to the real provider.
    @mock.patch.dict(os.environ, {k: v for k, v in os.environ.items() if not k.startswith("SMALL_MODEL_")}, clear=True)
    def test_the_everyday_key_is_never_used(self):
        self.env.write_text("MELIOUS_API_KEY=everyday\nUP_UPSTREAM_API_KEY=everyday\n")
        remote = ("--provider", "melious", "--env-file", str(self.env), "--usd-in", "1", "--usd-out", "1", "--budget-usd", "1")
        with mock.patch.dict(os.environ, {"MELIOUS_API_KEY": "everyday"}):
            with self.assertRaisesRegex(ValueError, "SMALL_MODEL_MELIOUS_API_KEY") as raised:
                self.run_main(*remote)
        self.assertNotIn("everyday", str(raised.exception))

        self.env.write_text("SMALL_MODEL_MELIOUS_API_KEY=own\n")
        with FakeModel(lambda _: reply("{}")) as fake:
            self.run_main(*remote, "--base-url", fake.url)
        self.assertEqual({headers["Authorization"] for headers, _ in fake.requests}, {"Bearer own"})


if __name__ == "__main__":
    unittest.main()
