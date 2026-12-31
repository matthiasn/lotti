import contextlib
import io
import tempfile
import unittest
from collections import Counter
from datetime import date
from pathlib import Path

from tool.small_model import check, generate
from tool.small_model.fake_model import FakeModel, reply, speak
from tool.small_model.generate import held_out, main, make_facts
from tool.small_model.language import LANGUAGES
from tool.small_model.notes import answer_text, read_lines
from tool.small_model.situations import DOMAINS


class FactsTest(unittest.TestCase):
    def notes(self, split, count, seed=1):
        return [make_facts(split, LANGUAGES[n % 2], seed, n)[0] for n in range(count)]

    def test_the_same_seed_gives_the_same_note_and_another_seed_does_not(self):
        self.assertEqual(make_facts("train", "en", 1, 4), make_facts("train", "en", 1, 4))
        self.assertNotEqual(make_facts("train", "en", 1, 4)[0]["expected"], make_facts("train", "en", 2, 4)[0]["expected"])

    def test_sealed_situations_never_appear_in_training(self):
        train, sealed = ({n["situation"] for n in self.notes(split, 2000)} for split in ("train", "sealed"))
        self.assertFalse(train & sealed)
        self.assertGreater(len(sealed), 50)

    def test_training_never_mentions_a_task_kept_for_sealed_notes(self):
        kept = {
            words[language] for jobs, steps in DOMAINS.values() for part in (jobs, steps)
            for n, words in enumerate(part) if held_out(n) for language in LANGUAGES if "{" not in words[language]
        }
        said = {t for n in self.notes("train", 2000) for t in (*n["expected"]["title"], *(i["title"][0] for i in n["expected"]["items"]), *n["leaveOut"])}
        self.assertFalse(kept & said)

    def test_notes_vary_and_optional_fields_are_often_empty(self):
        notes = self.notes("train", 1000)
        self.assertGreater(len({answer_text(n["expected"]) for n in notes}), 980)
        for field in ("items", "dueDate", "priority", "minutes"):
            empty = sum(not n["expected"][field] for n in notes)
            self.assertTrue(200 < empty < 700, (field, empty))
        self.assertEqual(set(Counter(n["expected"]["priority"] for n in notes)), {None, "P0", "P1", "P2", "P3"})
        for trap in ("corrected", "stepDates", "leaveOut"):
            self.assertGreater(sum(bool(n[trap]) for n in notes), 50, trap)
        self.assertTrue(all(date.fromisoformat(n["expected"]["dueDate"] or "9999-01-01") >= date.fromisoformat(n["today"]) for n in notes))

    def test_steps_are_taken_back_in_many_ways_that_the_checker_knows(self):
        used = Counter()
        for number in range(4000):
            language = LANGUAGES[number % 2]
            note, prompt = make_facts("train", language, 1, number)
            phrases = [p for p in generate._TAKEN_BACK[language] if repr(p) in prompt[0]["content"]]
            self.assertEqual(len(phrases), len(note["leaveOut"]))
            used.update((language, p) for p in phrases)
        for language in LANGUAGES:
            self.assertGreaterEqual(len(generate._TAKEN_BACK[language]), 10)
            for phrase in generate._TAKEN_BACK[language]:
                self.assertGreater(used[language, phrase], 10, phrase)
                self.assertRegex(phrase, check._PUT_OFF[language])


class PipelineTest(unittest.TestCase):
    """The real commands, against a model that says exactly what it is told."""

    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.folder = Path(folder.name)

    def generate(self, fake, split, count, *arguments):
        out = self.folder / f"{split}.jsonl"
        with contextlib.redirect_stdout(io.StringIO()):
            main(["--split", split, "--count", str(count), "--seed", "1", "--out", str(out), "--model", "fake", "--licence", "mit",
                  "--base-url", fake.url, "--costs", str(self.folder / "costs.jsonl"), "--step", split, *arguments])
        return read_lines(out)

    def test_generated_notes_pass_the_checker(self):
        with FakeModel(speak) as fake:
            sealed, train = self.generate(fake, "sealed", 100), self.generate(fake, "train", 200)
        self.assertEqual(train[0]["source"], {"model": "fake", "licence": "mit", "seed": 1})
        for notes in (sealed, train):
            unsound = {n["id"]: (check.problems(n), n["transcript"]) for n in notes if check.problems(n)}
            self.assertLess(len(unsound), len(notes) * 0.05, unsound)
        accepted, _ = check.check(train, sealed)
        self.assertGreater(len(accepted), 150)

    def test_a_model_that_drops_or_adds_facts_is_caught(self):
        def unfaithful(body):
            status, payload = speak(body)
            message = payload["choices"][0]["message"]
            german = "in German" in body["messages"][0]["content"]
            message["content"] += " und dann muss ich noch Oma anrufen" if german else " and I also have to call grandma"
            return status, payload

        with FakeModel(unfaithful) as fake:
            notes = self.generate(fake, "train", 60)
        caught = [n for n in notes if "items: another action is said" in check.problems(n)]
        # The rest already have a call among their steps, so another one is not noticed.
        self.assertGreater(len(caught), 40)

    def test_ordering_a_few_first_keeps_them(self):
        with FakeModel(speak) as fake:
            first = self.generate(fake, "train", 10)
            more = self.generate(fake, "train", 30)
        self.assertEqual(more[:10], first)
        self.assertEqual((len(more), len(fake.requests)), (30, 30))

    def test_an_empty_reply_is_not_saved_and_is_retried(self):
        replies = iter([reply(None), *[None] * 3])
        with FakeModel(lambda body: next(replies) or speak(body)) as fake:
            self.assertEqual(self.count(fake), 0)
            self.assertEqual(self.count(fake), 1)

    def count(self, fake):
        with contextlib.redirect_stdout(io.StringIO()):
            main(["--split", "train", "--count", "1", "--seed", "1", "--out", str(self.folder / "one.jsonl"), "--model", "fake",
                  "--licence", "mit", "--base-url", fake.url, "--costs", str(self.folder / "costs.jsonl"), "--step", "one"])
        path = self.folder / "one.jsonl"
        return len(read_lines(path)) if path.exists() else 0

    def test_training_notes_need_a_licence_that_allows_training(self):
        with FakeModel(speak) as fake:
            with self.assertRaisesRegex(ValueError, "not known to allow training"):
                self.generate(fake, "train", 1, "--licence", "proprietary")
            self.assertEqual(self.generate(fake, "sealed", 1, "--licence", "proprietary")[0]["source"]["licence"], "proprietary")
            self.assertEqual(len(fake.requests), 1)


if __name__ == "__main__":
    unittest.main()
