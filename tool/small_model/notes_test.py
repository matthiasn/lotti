import json
import re
import tempfile
import unittest
from datetime import date
from pathlib import Path

from tool.lotti_gym import ROOT
from tool.small_model.check import SAMPLES
from tool.small_model.language import resolve_date
from tool.small_model.notes import (
    FIELDS,
    INSTRUCTIONS,
    MAX_ANSWER_TOKENS,
    MAX_INPUT_TOKENS,
    PRIORITIES,
    InvalidAnswer,
    answer_text,
    append_lines,
    estimate_tokens,
    messages,
    parse_answer,
    private_path,
    read_lines,
    training_answer,
)

TOOLS = ROOT / "lib/features/agents/tools"


class FormatTest(unittest.TestCase):
    def test_names_and_limits_are_those_of_the_app(self):
        fields = (TOOLS / "task_field_tool_definitions.dart").read_text()
        checklist = (TOOLS / "task_checklist_tool_definitions.dart").read_text()
        for name in ("title", "minutes", "dueDate", "priority"):
            self.assertIn(f"'{name}': {{", fields)
        for name in ("items", "title", "isChecked"):
            self.assertIn(f"'{name}': {{", checklist)
        self.assertIn("(1–1440)", fields)
        self.assertIn("(P0, P1, P2, P3)", checklist)
        self.assertEqual(set(FIELDS), {"title", "items", "dueDate", "priority", "minutes"})
        self.assertEqual(PRIORITIES, ("P0", "P1", "P2", "P3"))

    def test_the_examples_in_the_instructions_are_valid_answers(self):
        answers = re.findall(r"^\{.*\}$", INSTRUCTIONS, re.M)
        self.assertEqual(len(answers), 3)
        for answer in answers:
            self.assertEqual(set(json.loads(answer)), set(FIELDS))

    def test_the_instructions_tell_apart_what_eilt_means(self):
        self.assertIn('"das eilt"', INSTRUCTIONS)
        self.assertIn('"das eilt nicht"', INSTRUCTIONS)

    def test_the_model_learns_the_date_as_it_was_said(self):
        notes = {note["id"]: note for note in read_lines(SAMPLES)}
        for note in notes.values():
            answer = json.loads(training_answer(note))
            said, today = answer["dueDate"], date.fromisoformat(note["today"])
            with self.subTest(note=note["id"], said=said):
                due = note["expected"]["dueDate"]
                self.assertEqual(said and resolve_date(said, today).isoformat(), due)
                self.assertEqual(answer | {"dueDate": due}, json.loads(answer_text(note["expected"])))
        self.assertEqual(json.loads(training_answer(notes["sample-en-01"]))["dueDate"], "03-28")
        self.assertEqual(json.loads(training_answer(notes["sample-en-03"]))["dueDate"], "monday")

    def test_a_date_that_belongs_to_a_step_is_not_taken_for_the_due_date(self):
        # Both mean Sunday; only one of them is the deadline.
        note = {"language": "en", "today": "2026-03-11", "transcript": "sell the sofa in four days and label the boxes by Sunday",
                "expected": {"title": ["Sell the sofa"], "items": [{"title": ["Label the boxes by Sunday"], "isChecked": False}],
                             "dueDate": "2026-03-15", "priority": None, "minutes": None}}
        self.assertEqual(json.loads(training_answer(note))["dueDate"], "+4d")
        note["expected"]["dueDate"] = "2026-03-20"
        with self.assertRaisesRegex(ValueError, "not said"):
            training_answer(note)

    def test_sample_notes_stay_well_within_the_limits(self):
        for note in read_lines(SAMPLES):
            self.assertLess(sum(estimate_tokens(m["content"]) for m in messages(note)), MAX_INPUT_TOKENS / 2)
            self.assertLess(estimate_tokens(answer_text(note["expected"])), MAX_ANSWER_TOKENS)

    def test_the_model_is_told_the_weekday(self):
        note = {"today": "2026-03-11", "transcript": "buy milk"}
        self.assertEqual(messages(note)[1]["content"], "Today is Wednesday, 2026-03-11.\nNote: buy milk")

    def test_parse(self):
        empty = dict.fromkeys(FIELDS) | {"items": []}
        self.assertEqual(parse_answer('{"title":"A"}'), empty | {"title": "A"})
        self.assertEqual(parse_answer('```json\n{"title":"A","items":null}\n```'), empty | {"title": "A"})
        for reply in ("", "Sure! {}", "[]", "null", '{"title":"A","status":"OPEN"}', '{"title":"A"'):
            with self.subTest(reply=reply), self.assertRaises(InvalidAnswer):
                parse_answer(reply)


class PrivateFilesTest(unittest.TestCase):
    def test_nothing_is_written_inside_a_checkout(self):
        for path in (ROOT / "notes.jsonl", ROOT / "tool/deep/er/notes.jsonl"):
            with self.subTest(path=path), self.assertRaisesRegex(ValueError, "Git checkout"):
                append_lines(path, [{}])
            self.assertFalse(path.exists())

    def test_a_link_into_the_checkout_is_refused(self):
        with tempfile.TemporaryDirectory() as folder:
            (Path(folder) / "link").symlink_to(ROOT)
            with self.assertRaises(ValueError):
                private_path(Path(folder) / "link/notes.jsonl")

    def test_lines_are_added_and_keep_umlauts(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "new/notes.jsonl"
            append_lines(path, [{"a": "Tür"}])
            append_lines(path, [{"a": 2}])
            self.assertEqual(read_lines(path), [{"a": "Tür"}, {"a": 2}])
            self.assertIn("Tür", path.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
