import contextlib
import io
import json
import random
import tempfile
import unittest
from datetime import date
from pathlib import Path

from tool.small_model.blind import UNUSABLE, judge, main, own_notes, readable, summary
from tool.small_model.notes import append_lines, messages, read_lines

WEDNESDAY = date(2026, 2, 4)
TEXT = """\
2026-02-03
um so buy gravel

for the drive

2026-02-04
Rasen mähen bis Freitag
2026-02-04
call the garage
"""


def reply(title, items=(), due=None, priority=None, minutes=None):
    return json.dumps({"title": title, "items": [{"title": i, "isChecked": False} for i in items], "dueDate": due, "priority": priority, "minutes": minutes})


class OwnNotesTest(unittest.TestCase):
    def test_every_transcript_gets_its_date_and_an_id_of_its_own(self):
        notes = own_notes(TEXT)
        self.assertEqual([n["today"] for n in notes], ["2026-02-03", "2026-02-04", "2026-02-04"])
        self.assertEqual(notes[0]["transcript"], "um so buy gravel for the drive")
        self.assertIn("Today is Tuesday, 2026-02-03.", messages(notes[0])[1]["content"])
        # A note put in front must not hand the old answers to other notes.
        self.assertEqual([n["id"] for n in own_notes("2026-01-01\nsweep the yard\n" + TEXT)[1:]], [n["id"] for n in notes])

    def test_a_text_that_would_lose_or_mix_up_notes_is_refused(self):
        for text, problem in (
            ("", "must start"), ("buy gravel\n" + TEXT, "must start"), ("2026-02-03\n\n2026-02-04\nbuy gravel", "No text"),
            ("2026-02-30\nbuy gravel", "day"), ("2026-02-03\nbuy gravel\n2026-02-03\nbuy  gravel", "twice"),
        ):
            with self.subTest(text=text), self.assertRaisesRegex(ValueError, problem):
                own_notes(text)


class ReadableTest(unittest.TestCase):
    def test_the_form_of_a_reply_gives_nothing_away(self):
        plain = reply("Buy gravel", ["Measure the drive"], "2026-02-06", "P1", 90)
        fenced = "```json\n" + json.dumps({"minutes": "90", "dueDate": "2026-02-06", "priority": "P1", "title": " Buy  gravel", "items": [{"title": "Measure the drive"}]}, indent=2) + "\n```"
        self.assertEqual(readable(plain, WEDNESDAY), "Buy gravel\n  [ ] Measure the drive\n  due Fri 2026-02-06\n  priority P1\n  90 minutes")
        self.assertEqual(readable(fenced, WEDNESDAY), readable(plain, WEDNESDAY))
        self.assertEqual(readable(reply("a", due="friday"), WEDNESDAY), readable(reply("a", due="2026-02-06"), WEDNESDAY))
        self.assertEqual(readable(reply("Buy gravel"), WEDNESDAY), readable('{"title": "Buy gravel"}', WEDNESDAY))

    def test_what_the_app_could_not_use_is_said_to_be_unusable(self):
        for text in ("", "Buy gravel", reply(""), reply("a", due="next friday"), reply("a", due=5), reply("a", priority="high"),
                     reply("a", priority=["P1"]), reply("a", minutes="soon"), reply("a", minutes=0), reply("a", minutes=1441), '{"title": "a", "items": ["b"]}'):
            with self.subTest(text=text):
                self.assertEqual(readable(text, WEDNESDAY), UNUSABLE)

    def test_the_shortest_and_longest_estimate_the_app_takes_are_shown(self):
        self.assertEqual([readable(reply("a", minutes=m), WEDNESDAY) for m in (1, 1440)], ["a\n  1 minutes", "a\n  1440 minutes"])

    def test_a_reply_cannot_steer_the_terminal(self):
        self.assertEqual(readable(reply("Buy\x1b[2J gravel\n--- 2 ---"), WEDNESDAY), "Buy[2J gravel --- 2 ---")


class JudgeTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.folder = Path(folder.name)
        self.out = self.folder / "choices.jsonl"
        self.notes = own_notes("\n".join(f"2026-02-03\nbuy thing {n}" for n in range(8)))
        self.answers = {name: [{"id": n["id"], "answer": reply(f"{name} {k}")} for k, n in enumerate(self.notes)] for name in ("old", "new")}

    def run_judge(self, choose, **changes):
        self.screen = []
        return judge(changes.get("notes", self.notes), changes.get("answers", self.answers), self.out,
                     ask=lambda _: choose(self.screen), show=self.screen.append, rng=random.Random(changes.get("seed", 1)))

    def test_a_choice_goes_to_the_model_that_stood_in_that_place(self):
        places = []

        def pick_new(screen):
            places.append("1" if "new" in screen[-2] else "2")
            return places[-1]

        choices = self.run_judge(pick_new)
        self.assertEqual({row["better"] for row in choices}, {"new"})
        self.assertEqual(set(places), {"1", "2"})
        self.assertIn("8 notes judged\nnew better: 8\nold better: 0\n", summary(choices, "old", "new"))
        self.assertIn("new against old: +100.0 points", summary(choices, "old", "new"))

    def test_judging_goes_on_where_it_stopped(self):
        typed = iter(["s", "what?", "n", "q"])
        self.assertIsNone(self.run_judge(lambda _: next(typed)))
        self.assertEqual([row["better"] for row in read_lines(self.out)], ["same", "neither"])
        choices = self.run_judge(lambda _: "s")
        self.assertIn("Note 3 of 8", self.screen[0])
        self.assertEqual([row["better"] for row in choices], ["same", "neither", *["same"] * 6])
        self.assertEqual(self.run_judge(lambda _: self.fail("asked again")), choices)

    def test_answers_that_read_the_same_are_not_asked_about(self):
        for name, texts in (("old", ("{}", '{"title":"Buy"}')), ("new", ("no", reply("Buy")))):
            for row, text in zip(self.answers[name], texts, strict=False):
                row["answer"] = text
        choices = self.run_judge(lambda _: "1")
        self.assertEqual([row["better"] for row in choices[:2]], ["neither", "same"])
        self.assertIn("Note 3 of 8", self.screen[0])

    def test_mixed_up_files_and_sealed_notes_are_refused(self):
        self.run_judge(lambda _: "s")
        changed = self.answers | {"new": [row | {"answer": reply("other")} for row in self.answers["new"]]}
        for problem, changes in (
            ("other answers", {"answers": changed}),
            ("exactly these notes", {"notes": self.notes[1:]}),
            ("Two names", {"answers": {"old": self.answers["old"]}}),
            ("Sealed", {"notes": [note | {"split": "sealed"} for note in self.notes]}),
        ):
            with self.subTest(problem=problem), self.assertRaisesRegex(ValueError, problem):
                self.run_judge(lambda _: "s", **changes)

    def test_the_commands_work_from_a_text_file_to_the_result(self):
        text, notes = self.folder / "own.txt", self.folder / "notes.jsonl"
        text.write_text(TEXT, encoding="utf-8")
        screen = io.StringIO()
        with contextlib.redirect_stdout(screen):
            main(["notes", str(text), "--out", str(notes)])
            for name in ("old", "new"):
                append_lines(self.folder / name, [{"id": n["id"], "answer": reply("Buy")} for n in read_lines(notes)])
            main(["judge", str(notes), str(self.folder / "old"), str(self.folder / "new"), "--names", "old", "new", "--out", str(self.out)])
        self.assertIn("3 notes in", screen.getvalue())
        self.assertIn("equally good: 3", screen.getvalue())
        with self.assertRaisesRegex(ValueError, "exists"):
            main(["notes", str(text), "--out", str(notes)])
        with self.assertRaisesRegex(ValueError, "Git checkout"):
            main(["notes", str(text), "--out", str(Path(__file__).with_name("notes.jsonl"))])


if __name__ == "__main__":
    unittest.main()
