import contextlib
import io
import json
import tempfile
import unittest
from decimal import Decimal
from pathlib import Path

from tool.small_model.costs import claude_usage, log_cost, main, price_per_point, totals
from tool.small_model.notes import read_lines


class CostsTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.folder = Path(folder.name)
        self.log = self.folder / "costs.jsonl"

    def run_main(self, *arguments):
        with contextlib.redirect_stdout(io.StringIO()) as screen:
            main([str(a) for a in arguments])
        return screen.getvalue()

    def test_own_hours_get_a_price_and_rented_hours_do_not_count_twice(self):
        log_cost(self.log, "notes", usd="0.1")
        log_cost(self.log, "notes", usd="0.2")
        log_cost(self.log, "train", gpu_hours=10)
        log_cost(self.log, "rented", usd=5, gpu_hours=10, rented=True)
        steps = totals(read_lines(self.log), usd_per_hour="0.5")
        self.assertEqual(steps["notes"]["paid"], Decimal("0.3"))
        self.assertEqual((steps["train"]["paid"], steps["train"]["value"]), (0, 5))
        self.assertEqual(steps["rented"]["value"], 5)

    def test_unknown_amounts_and_steps_are_refused(self):
        for amount in ("unknown", -1, None, float("nan")):
            with self.subTest(amount=amount), self.assertRaises(ValueError):
                log_cost(self.log, "s", usd=amount)
        self.assertFalse(self.log.exists())
        log_cost(self.log, "s")
        with self.assertRaisesRegex(ValueError, "typo"):
            totals(read_lines(self.log), ["s", "typo"])

    def test_claude_work_without_a_price_is_not_shown_as_free(self):
        log_cost(self.log, "s", claude_tokens={"input": 1, "cacheRead": 2, "output": 3})
        log_cost(self.log, "free")
        lines = {line.split()[0]: line for line in self.run_main("show", self.log).splitlines()}
        self.assertIn("not valued", lines["s"])
        self.assertNotIn("not valued", lines["free"])
        result = self.folder / "r.json"
        fields = ("note", "title", "items", "dueDate", "priority", "minutes")
        result.write_text(json.dumps({"model": "m", "notesHash": "x", "notes": {"1": dict.fromkeys(fields, "right") | {"language": "en"}}}))
        screen = self.run_main("price", self.log, "--steps", "s", "--before", result, "--after", result)
        self.assertIn("with Claude's work: not valued", screen)

    def test_a_loss_has_no_price(self):
        self.assertEqual(price_per_point(10, 4), 2.5)
        self.assertIsNone(price_per_point(10, 0))
        self.assertIsNone(price_per_point(10, -3))

    def test_claude_usage_counts_each_message_once_from_a_moment_on(self):
        def row(number, at, tokens):
            usage = {"input_tokens": 1, "cache_creation_input_tokens": 10, "cache_read_input_tokens": 100, "output_tokens": tokens}
            return {"type": "assistant", "timestamp": at, "message": {"id": number, "usage": usage, "content": "private"}}

        session = self.folder / "session.jsonl"
        rows = [row("a", "2027-01-05T07:59:00Z", 5), row("b", "2027-01-05T08:01:00Z", 6), row("b", "2027-01-05T08:01:01Z", 7), {"type": "user"}]
        session.write_text("".join(json.dumps(r) + "\n" for r in rows))
        self.assertEqual(claude_usage(session, "2027-01-05T09:00:00+01:00"), {"input": 11, "cacheRead": 100, "output": 7})
        with self.assertRaisesRegex(ValueError, "time zone"):
            claude_usage(session, "2027-01-05T09:00:00")
        self.run_main("add", self.log, "--step", "s", "--claude-session", session, "--since", "2027-01-05T09:00:00+01:00", "--claude-usd", "1.5")
        self.assertNotIn("private", self.log.read_text())
        self.assertIn("11 / 100 / 7", self.run_main("show", self.log))

    def test_price_of_the_points_between_two_results(self):
        ids = [str(n) for n in range(100)]

        def result(name, passed):
            notes = {i: dict.fromkeys(("note", "title", "items", "dueDate", "priority", "minutes"), "right" if int(i) < passed else "wrong") | {"language": "en"} for i in ids}
            path = self.folder / name
            path.write_text(json.dumps({"model": name, "notesHash": "x", "notes": notes}))
            return path

        log_cost(self.log, "train", usd=4, gpu_hours=20, claude_usd=6)
        log_cost(self.log, "unrelated", usd=100)
        before, after = result("before", 50), result("after", 60)
        screen = self.run_main("price", self.log, "--steps", "train", "--before", before, "--after", after, "--usd-per-hour", "0.5")
        self.assertIn("gained +10.0 points", screen)
        self.assertIn("own hours included: $1.40", screen)
        self.assertIn("money paid:         $0.40", screen)
        self.assertIn("Claude's work: $2.00", screen)
        worse = self.run_main("price", self.log, "--steps", "train", "--before", after, "--after", before)
        self.assertIn("no gain, no price", worse)
        self.assertIn("may be luck", worse)


if __name__ == "__main__":
    unittest.main()
