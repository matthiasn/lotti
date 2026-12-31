import contextlib
import io
import json
import tempfile
import unittest
from pathlib import Path

from tool.small_model.check import SAMPLES
from tool.small_model.notes import answer_text, read_lines
from tool.small_model.score import compare, difference, evaluate, interval, main, score_note

NOTES = {note["id"]: note for note in read_lines(SAMPLES)}
BALCONY = NOTES["sample-en-01"]  # three steps, due date, estimate
SCHOOL = NOTES["sample-en-05"]  # a finished step and a shelved idea


def reply(note, **changes):
    return json.dumps(json.loads(answer_text(note["expected"])) | changes)


def step(title, checked=False):
    return {"title": title, "isChecked": checked}


class ScoreTest(unittest.TestCase):
    def fields(self, note, **changes):
        return score_note(note, reply(note, **changes))["fields"]

    def test_the_expected_answer_to_every_sample_passes(self):
        for note in NOTES.values():
            with self.subTest(note=note["id"]):
                self.assertEqual(set(score_note(note, answer_text(note["expected"]))["fields"].values()), {"right"})

    def test_every_accepted_wording_of_every_sample_passes(self):
        for note in NOTES.values():
            for title in note["expected"]["title"]:
                self.assertEqual(self.fields(note, title=title)["title"], "right", title)
            items = json.loads(answer_text(note["expected"]))["items"]
            for n, item in enumerate(note["expected"]["items"]):
                for wording in item["title"]:
                    changed = [*items[:n], items[n] | {"title": wording}, *items[n + 1 :]]
                    self.assertEqual(self.fields(note, items=changed)["items"], "right", wording)

    def test_fair_answers_pass(self):
        steps = [step("Sweep the balcony floor"), step("Wash chairs"), {"title": "Get new cushions"}]
        self.assertEqual(set(self.fields(BALCONY, title="Get balcony ready", items=steps, minutes="180").values()) - {"doubtful"}, {"right"})
        self.assertEqual(self.fields(BALCONY, items=steps)["items"], "right")
        self.assertEqual(self.fields(BALCONY, minutes=180.0)["minutes"], "right")

    def test_code_works_out_the_due_date(self):
        # Said as the twenty eighth of March, on Wednesday 11 March 2026.
        for said, verdict in (("03-28", "right"), ("2026-03-28", "right"), ("28", "right"), ("+17d", "right"),
                              ("saturday", "wrong"), ("+2w", "wrong"), ("02-31", "wrong"), ("in 17 days", "wrong"), ("", "wrong")):
            with self.subTest(said=said):
                self.assertEqual(self.fields(BALCONY, dueDate=said)["dueDate"], verdict)
        self.assertEqual(self.fields(NOTES["sample-en-02"], dueDate="02-31")["dueDate"], "wrong")

    def test_another_order_of_the_steps_is_for_a_person_to_judge(self):
        steps = [step("Wash the chairs"), step("Sweep the floor"), step("Buy new cushions")]
        result = score_note(BALCONY, json.dumps(json.loads(answer_text(BALCONY["expected"])) | {"items": steps}))
        self.assertEqual(result["fields"]["items"], "doubtful")
        self.assertEqual(result["doubtful"][0]["said"], "Wash the chairs / Sweep the floor / Buy new cushions")

    def test_a_value_of_the_wrong_kind_is_not_read_as_empty_or_as_one(self):
        for value in (False, 0, "", {}):
            with self.subTest(items=value):
                self.assertEqual(self.fields(NOTES["sample-en-02"], items=value)["items"], "wrong")
        self.assertEqual(self.fields(NOTES["sample-en-02"], items=None)["items"], "right")
        minute = BALCONY | {"expected": BALCONY["expected"] | {"minutes": 1}}
        self.assertEqual(self.fields(minute, minutes=True)["minutes"], "wrong")

    def test_wrong_values_fail_their_field_only(self):
        for field, value in (
            ("dueDate", "2026-03-27"), ("dueDate", None), ("dueDate", "28 March"), ("priority", "P2"), ("minutes", 60), ("minutes", None),
            ("minutes", True), ("minutes", "three hours"), ("title", "Buy new cushions"), ("title", ""), ("title", None), ("title", 5),
        ):
            with self.subTest(field=field, value=value):
                fields = self.fields(BALCONY, **{field: value})
                self.assertEqual({f for f, v in fields.items() if v == "wrong"}, {field})

    def test_wrong_checklists_fail(self):
        good = json.loads(answer_text(BALCONY["expected"]))["items"]
        for name, items in {
            "missing step": good[:2],
            "no steps": [],
            "added step": [*good, step("Water the plants")],
            "repeated step": [*good, good[0]],
            "checked for no reason": [good[0] | {"isChecked": True}, *good[1:]],
            "not a list": "Sweep the floor",
            "not objects": ["Sweep the floor", "Wash the chairs", "Buy new cushions"],
            "unknown key": [good[0] | {"note": "x"}, *good[1:]],
            "swapped object": [step("Sweep the chairs"), step("Wash the floor"), good[2]],
        }.items():
            with self.subTest(name):
                self.assertNotEqual(self.fields(BALCONY, items=items)["items"], "right")
                if name != "swapped object":
                    self.assertEqual(self.fields(BALCONY, items=items)["items"], "wrong")

    def test_finished_and_shelved_steps(self):
        items = json.loads(answer_text(SCHOOL["expected"]))["items"]
        self.assertEqual(self.fields(SCHOOL, items=[items[0] | {"isChecked": False}, *items[1:]])["items"], "wrong")
        self.assertEqual(self.fields(SCHOOL, items=[*items, step("Buy a new lunch box")])["items"], "wrong")
        self.assertEqual(self.fields(SCHOOL, items=[items[0], step("Label the books and lunch box"), items[2]])["items"], "wrong")

    def test_a_correction_must_be_followed(self):
        note = NOTES["sample-en-03"]
        self.assertEqual(self.fields(note, dueDate=note["corrected"]["dueDate"])["dueDate"], "wrong")

    def test_a_date_of_a_step_is_not_the_due_date(self):
        note = NOTES["sample-de-04"]
        self.assertEqual(self.fields(note, dueDate=note["stepDates"][0])["dueDate"], "wrong")

    def test_a_reply_that_is_not_the_format_fails_everything(self):
        result = score_note(BALCONY, "Here you go: " + answer_text(BALCONY["expected"]))
        self.assertEqual(set(result["fields"].values()), {"wrong"})

    def test_doubtful_wordings_are_listed_and_a_ruling_settles_them(self):
        merged = reply(BALCONY, items=[step("Sweep the floor and wash the chairs"), step("Buy new cushions")])
        result = score_note(BALCONY, merged)
        self.assertEqual(result["fields"]["items"], "doubtful")
        self.assertTrue(result["doubtful"])
        for verdict, expected in ((True, "right"), (False, "wrong")):
            rulings = {(d["id"], d["field"], d["expected"], d["said"]): verdict for d in result["doubtful"]}
            settled = score_note(BALCONY, merged, rulings)
            self.assertEqual((settled["fields"]["items"], settled["doubtful"]), (expected, []))


class CompareTest(unittest.TestCase):
    def result(self, wrong, model="m"):
        notes = list(NOTES.values())
        answers = [{"id": n["id"], "answer": "" if n["id"] in wrong else answer_text(n["expected"])} for n in notes]
        return evaluate(notes, answers, model) | {"notesHash": "x"}

    def test_paired_difference_per_language(self):
        old, new = self.result({"sample-en-01", "sample-en-02", "sample-de-01"}), self.result({"sample-de-01"})
        rows = compare(old, new)
        self.assertAlmostEqual(rows["all", "note"]["points"], 10)
        self.assertAlmostEqual(rows["en", "note"]["points"], 20)
        self.assertEqual(rows["de", "note"]["points"], 0)
        self.assertAlmostEqual(compare(new, old)["all", "note"]["points"], -10)

    def test_range(self):
        # Worked by hand: (30.5 - 10.5) / 802 +- 1.96 * sqrt(41 - 400 / 802) / 802.
        row = difference(30, 10, 800)
        self.assertAlmostEqual(row["points"], 2.5)
        self.assertAlmostEqual(row["low"], 0.938, 2)
        self.assertAlmostEqual(row["high"], 4.049, 2)
        same = difference(0, 0, 20)
        self.assertLess(same["low"], -5)
        self.assertGreater(same["high"], 5)
        low, high = interval(80, 100)
        self.assertAlmostEqual(low, 71.1, 1)
        self.assertAlmostEqual(high, 86.7, 1)

    def test_results_from_other_notes_are_refused(self):
        with self.assertRaises(ValueError):
            compare(self.result(set()), self.result(set()) | {"notesHash": "y"})

    def test_every_note_needs_exactly_one_answer(self):
        notes = [BALCONY, SCHOOL]
        one = {"id": BALCONY["id"], "answer": ""}
        for answers in ([one], [one, one], [one, {"id": "other", "answer": ""}], []):
            with self.subTest(answers=len(answers)), self.assertRaises(ValueError):
                evaluate(notes, answers, "m")

    def test_command_writes_the_result_and_prints_no_note_text(self):
        with tempfile.TemporaryDirectory() as folder:
            answers, out = Path(folder) / "a.jsonl", Path(folder) / "r.json"
            answers.write_text("".join(json.dumps({"id": i, "answer": answer_text(n["expected"])}) + "\n" for i, n in NOTES.items()))
            screen = io.StringIO()
            with contextlib.redirect_stdout(screen):
                main(["run", str(SAMPLES), str(answers), "--model", "perfect", "--out", str(out)])
                main(["compare", str(out), str(out)])
            self.assertIn("100.0 (83.9-100.0)", screen.getvalue())
            self.assertNotIn("balcony", screen.getvalue().lower())
            self.assertEqual(json.loads(out.read_text())["failures"], [])


if __name__ == "__main__":
    unittest.main()
