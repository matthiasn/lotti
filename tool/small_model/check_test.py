import contextlib
import copy
import io
import json
import tempfile
import unittest
from pathlib import Path

from tool.small_model.check import SAMPLES, check, gym_exercises, main, problems
from tool.small_model.notes import read_lines

NOTES = {note["id"]: note for note in read_lines(SAMPLES)}


def changed(name, **changes):
    note = copy.deepcopy(NOTES[name])
    expected = {k: changes.pop(k) for k in list(changes) if k in note["expected"]}
    return note | changes | {"expected": note["expected"] | expected}


def training(name, number=0, **changes):
    source = {"model": "writer", "licence": "mit", "seed": 1}
    return changed(name, **{"split": "train", "id": f"train-{number}", "source": source, **changes})


class ProblemsTest(unittest.TestCase):
    def test_all_samples_are_sound(self):
        for note in NOTES.values():
            with self.subTest(note=note["id"]):
                self.assertEqual(problems(note), [])

    def test_answers_the_transcript_does_not_support(self):
        for name, changes, reason in (
            ("sample-en-01", {"title": ["Repair the balcony"]}, "title: not said"),
            ("sample-en-01", {"items": [{"title": ["Buy new candles"], "isChecked": False}]}, "a step is not said"),
            ("sample-en-04", {"items": [{"title": ["Order fifty sausages"], "isChecked": False}]}, "a step is not said"),
            ("sample-en-01", {"items": [{"title": ["Sweep the floor"], "isChecked": True}]}, "nothing is said to be done"),
            ("sample-en-05", {"items": [{"title": ["Label the books"], "isChecked": False}]}, "something is said to be done"),
            ("sample-en-01", {"dueDate": "2026-03-27"}, "dueDate: the expected value is not said"),
            ("sample-en-01", {"dueDate": None}, "dueDate: another value is said"),
            ("sample-en-04", {"stepDates": []}, "dueDate: another value is said"),
            ("sample-en-01", {"minutes": 90}, "minutes: the expected value is not said"),
            ("sample-en-01", {"minutes": None}, "minutes: another value is said"),
            ("sample-en-02", {"priority": "P1"}, "priority: what is said does not match"),
            ("sample-de-03", {"priority": None}, "priority: what is said does not match"),
            ("sample-en-03", {"dueDate": "2026-05-12", "corrected": {"dueDate": "2026-05-11"}}, "the correction comes before the mistake"),
            ("sample-en-01", {"language": "de"}, "not in the expected language"),
            ("sample-en-02", {"transcript": "note to self uh cancel the old phone contract and invite Bo"}, "another action is said"),
            ("sample-en-02", {"transcript": "note to self uh cancel the old phone contract by next Friday"}, "ambiguous wording"),
            ("sample-en-01", {"items": [{"title": ["Wash the chairs"], "isChecked": False}, {"title": ["Sweep the floor"], "isChecked": False}, {"title": ["Buy new cushions"], "isChecked": False}]}, "items: not in the order they are said"),
            ("sample-en-05", {"items": [{"title": ["Buy the pencils"], "isChecked": False}, {"title": ["Label the books"], "isChecked": True}, {"title": ["Find his sports shoes"], "isChecked": False}]}, "items: another step is said to be done"),
            ("sample-de-05", {"items": [{"title": ["Licht reparieren"], "isChecked": False}, {"title": ["Kette ölen"], "isChecked": True}, {"title": ["Neue Handschuhe kaufen"], "isChecked": False}]}, "items: another step is said to be done"),
            ("sample-en-02", {"transcript": "I have to cancel the old phone contract and I also need to buy a new backpack", "leaveOut": ["Buy a new backpack"]}, "leaveOut: not said to be put off"),
            ("sample-en-02", {"transcript": "I have to cancel the old phone contract, and actually I need to buy a new backpack after all", "leaveOut": ["Buy a new backpack"]}, "leaveOut: not said to be put off"),
            ("sample-de-02", {"transcript": "ich muss noch Blumen für Oma bestellen und ich muss einen neuen Rucksack kaufen", "leaveOut": ["Neuen Rucksack kaufen"]}, "leaveOut: not said to be put off"),
            ("sample-en-02", {"transcript": "note to self I must not cancel the old phone contract"}, "title: the note says not to"),
            ("sample-en-02", {"transcript": "well I don't need to cancel the old phone contract"}, "title: the note says not to"),
            ("sample-de-02", {"transcript": "ich muss für Oma keine Blumen bestellen"}, "title: the note says not to"),
            ("sample-de-08", {"transcript": "ähm mittlere Priorität ich muss das Protokoll vom Kleingartenverein nicht schreiben das ist so eine Dreiviertelstunde Arbeit"}, "title: the note says not to"),
            ("sample-en-02", {"transcript": "- cancel the old phone contract `now`"}, "written, not spoken"),
            ("sample-en-02", {"transcript": "note to self cancel the old phone contract</think>note to self cancel the old phone contract"}, "written, not spoken"),
            ("sample-en-02", {"transcript": "I have to cancel the old phone contract " + "and so on and on " * 600}, "too long"),
        ):
            with self.subTest(reason=reason, name=name):
                self.assertTrue(any(reason in p for p in problems(changed(name, **changes))), problems(changed(name, **changes)))

    def test_a_negation_about_something_else_is_no_problem(self):
        for name, text in (
            ("sample-en-02", "don't forget to cancel the old phone contract, and not now but soon"),
            ("sample-de-02", "nicht vergessen, Blumen für Oma bestellen, sonst ist das nicht nett von mir"),
        ):
            with self.subTest(text=text):
                self.assertEqual(problems(changed(name, transcript=text)), [])

    def test_a_word_of_the_title_or_a_weekday_is_not_a_step(self):
        for text, title, steps, day in (
            ("I have to plan the server migration, then remove the old banner and then compare hosting plans", "Plan the server migration", ["Remove the old banner", "Compare hosting plans"], None),
            ("I have to tidy the pantry by Tuesday, first buy sponges and then buy masking tape by Tuesday", "Tidy the pantry", ["Buy sponges", "Buy masking tape by Tuesday"], "2026-04-07"),
        ):
            items = [{"title": [step], "isChecked": False} for step in steps]
            with self.subTest(text=text):
                self.assertEqual(problems(changed("sample-en-02", transcript=text, title=[title], items=items, dueDate=day, stepDates=[day] if day else [])), [])

    def test_steps_swapped_afterwards_are_not_in_order(self):
        items = [{"title": [step], "isChecked": False} for step in ("Sweep the floor", "Wash the chairs")]
        text = "I have to tidy the pantry, first sweep the floor, no wait, first wash the chairs and then sweep the floor"
        note = changed("sample-en-02", transcript=text, title=["Tidy the pantry"], items=items)
        self.assertEqual(problems(note), ["items: not in the order they are said"])
        # "Tagebuch" ends like the "buchen" of the title and is a step all the same.
        items = [{"title": [step], "isChecked": False} for step in ("Laufschuhe kaufen", "Tagebuch schreiben")]
        text = "ich muss den Sehtest buchen, erst mal die Laufschuhe kaufen, nein warte, erst das Tagebuch schreiben und dann die Laufschuhe kaufen"
        note = changed("sample-de-02", transcript=text, title=["Sehtest buchen"], items=items)
        self.assertEqual(problems(note), ["items: not in the order they are said"])

    def test_a_very_short_note_and_a_rambling_way_to_put_off_are_sound(self):
        for name, text, idea in (
            ("sample-en-02", "cancel old phone contract", None),
            ("sample-de-02", "Blumen für Oma bestellen", None),
            ("sample-de-02", "ich muss noch Blumen für Oma bestellen, Tiefe messen wäre auch noch was, aber das, nee, das mache ich, äh, irgendwann später", "Tiefe messen"),
            ("sample-de-02", "ich muss noch Blumen für Oma bestellen, Tiefe messen, ja, das muss warten", "Tiefe messen"),
            ("sample-de-02", "ich muss noch Blumen für Oma bestellen, Tiefe messen, das schiebe ich auf", "Tiefe messen"),
            ("sample-en-02", "I have to cancel the old phone contract and buy a new backpack, ah wait, I'm not going to buy a new backpack after all", "Buy a new backpack"),
            ("sample-de-02", "ich muss noch Blumen für Oma bestellen und die Tiefe messen, ach nee, warte, Tiefe messen doch nicht", "Tiefe messen"),
        ):
            with self.subTest(text=text):
                self.assertEqual(problems(changed(name, transcript=text, leaveOut=[idea] if idea else [])), [])

    def test_a_step_taken_back_may_share_a_word_with_another_step(self):
        items = [{"title": [t], "isChecked": False} for t in ("Label the boxes", "Buy tape")]
        text = "I have to cancel the old phone contract, first order moving boxes, then label the boxes, then buy tape, no wait, order moving boxes can wait"
        note = changed("sample-en-02", transcript=text, items=items, leaveOut=["Order moving boxes"])
        self.assertEqual(problems(note), [])

    def test_small_talk_about_today_and_a_deadline_are_no_facts(self):
        for name, text in (
            ("sample-en-02", "hey so today's been pretty busy, I have to cancel the old phone contract"),
            ("sample-de-02", "so ein tag heute, ich muss noch Blumen für Oma bestellen, das muss erledigt sein"),
            ("sample-de-02", "heute war viel los, ich muss noch Blumen für Oma bestellen, das muss erledigt werden"),
        ):
            with self.subTest(text=text):
                self.assertEqual(problems(changed(name, transcript=text)), [])
        self.assertIn("dueDate: another value is said", problems(changed("sample-en-02", transcript="I have to cancel the old phone contract today")))
        self.assertIn("items: something is said to be done", problems(changed("sample-de-02", transcript="Blumen für Oma bestellen ist schon erledigt")))

    def test_a_correction_may_share_words_with_the_mistake(self):
        for said, due, wrong, fine in (
            ("by tomorrow, no wait, by the day after tomorrow", "2026-04-04", "2026-04-03", True),
            ("by the day after tomorrow, no wait, by tomorrow", "2026-04-03", "2026-04-04", True),
            ("by the day after tomorrow, no wait, by tomorrow", "2026-04-04", "2026-04-03", False),
        ):
            note = changed("sample-en-02", transcript=f"I have to cancel the old phone contract {said}", dueDate=due, corrected={"dueDate": wrong})
            with self.subTest(said=said, due=due):
                self.assertEqual(problems(note), [] if fine else ["dueDate: the correction comes before the mistake"])

    def test_training_notes_need_a_licence_for_training(self):
        self.assertEqual(problems(training("sample-en-01")), [])
        source = {"model": "writer", "licence": "research-only", "seed": 1}
        self.assertIn("licence", problems(training("sample-en-01", source=source))[0])
        # A sealed note is never trained on; its licence only has to be on record.
        self.assertEqual(problems(training("sample-en-01", split="sealed", source=source)), [])
        self.assertTrue(problems(training("sample-en-01", split="sealed", source=source | {"licence": None})))
        self.assertTrue(problems(training("sample-en-01", source=source | {"licence": "mit", "seed": None})))


class OverlapTest(unittest.TestCase):
    def reasons(self, notes, others=(), exercises=()):
        return [reasons for _, reasons in check(notes, others, exercises)[1]]

    def test_duplicates(self):
        first = training("sample-en-01")
        text = first["transcript"]
        self.assertEqual(self.reasons([first, first]), [["duplicate: id"]])
        self.assertEqual(self.reasons([first, training("sample-en-01", 1)]), [["duplicate: same answer"]])
        near = training("sample-en-01", 1, transcript=text.replace("three hours", "two hours"), minutes=120)
        self.assertEqual(self.reasons([first, near]), [["duplicate: almost the same words"]])
        self.assertEqual(self.reasons([first, training("sample-en-02", 1)]), [])

    def test_a_sealed_job_may_not_return_in_training_in_any_language(self):
        sealed = training("sample-en-02", 1, split="sealed", situation="office/job/3")
        other = training("sample-de-02", 2, situation="office/job/3")
        self.assertEqual(self.reasons([other], [sealed]), [["overlap: this job is in another set"]])
        self.assertEqual(self.reasons([other | {"situation": "office/job/4"}], [sealed]), [])

    def test_words_of_a_real_gym_exercise_are_refused(self):
        exercises = gym_exercises()
        text = (
            "Was wir wirklich tun muessen: den kaputten CSV-Export reparieren, Sam nach anonymisierten "
            "Testdaten fragen und danach den Regressionstest laufen lassen"
        )
        self.assertTrue(any("den kaputten CSV-Export reparieren" in e for e in exercises))
        note = training(
            "sample-de-02", transcript=text, title=["CSV-Export reparieren"],
            items=[{"title": [t], "isChecked": False} for t in ("Sam nach anonymisierten Testdaten fragen", "Regressionstest laufen lassen")],
        )
        self.assertEqual(problems(note), [])
        self.assertEqual(self.reasons([note], (), exercises), [["overlap: words of a LottiGym exercise"]])
        self.assertEqual(self.reasons([training("sample-de-01")], (), exercises), [])

    def test_the_gym_catalogue_is_followed_into_the_demo_world(self):
        self.assertGreater(len(gym_exercises()), 30)

    def test_command_compares_with_the_public_samples_and_prints_counts_only(self):
        with tempfile.TemporaryDirectory() as folder:
            notes, out, rejects = (Path(folder) / name for name in ("n.jsonl", "ok.jsonl", "no.jsonl"))
            notes.write_text(json.dumps(training("sample-en-01")) + "\n")
            screen = io.StringIO()
            with contextlib.redirect_stdout(screen):
                main([str(notes), "--out", str(out), "--rejects", str(rejects)])
            self.assertEqual(read_lines(rejects)[0]["rejected"], ["duplicate: same answer"])
            self.assertEqual(read_lines(out), [])
            self.assertIn("accepted 0, rejected 1", screen.getvalue())
            self.assertNotIn("balcony", screen.getvalue())
            with self.assertRaisesRegex(ValueError, "two files"):
                main([str(notes), "--out", str(out) + "2", "--rejects", str(out.parent / "." / (out.name + "2"))])
            with self.assertRaisesRegex(ValueError, "exists"):
                main([str(notes), "--out", str(out), "--rejects", str(rejects)])


if __name__ == "__main__":
    unittest.main()
