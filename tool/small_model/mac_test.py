import argparse
import contextlib
import io
import json
import shlex
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from tool.small_model import mac
from tool.small_model.check import SAMPLES
from tool.small_model.notes import MAX_INPUT_TOKENS, read_lines

OLD_LOG = "".join(
    f"Iter {n}: Train loss 2.1, Learning Rate 1.0e-04, It/sec 0.4, Tokens/sec {speed}, Trained Tokens {n * 4 * 900}, Peak mem 9.1 GB\n"
    for n, speed in ((10, 90.5), (20, 410.2), (30, 420.0), (40, 415.1), (50, 402.9), (60, 418.3))
)
NEW_LOG = (
    "     1    val 2.310    3.20s\n"
    "    10    2.100 ▼       90     36.0k\n"
    "\x1b[2m    20\x1b[0m    \x1b[1;32m1.900 ▼\x1b[0m    \x1b[1m1,410\x1b[0m    \x1b[2m 72.0k\x1b[0m\n"
    "    30    1.950 ▲    1,420    108.0k\n"
)


class SpeedTest(unittest.TestCase):
    def test_both_log_formats(self):
        self.assertEqual(mac.read_speed(OLD_LOG), (415.1, 216000))
        self.assertEqual(mac.read_speed(NEW_LOG), (1420, 108000))
        with self.assertRaisesRegex(ValueError, "No speed"):
            mac.read_speed("Loading pretrained model\n")

    def test_the_speed_test_is_unmasked_and_training_is_masked(self):
        # With a mask, mlx-lm counts the tokens of the answers only.
        self.assertNotIn("--mask-prompt", mac.command("m", "d", "a", 60, mask=False))
        self.assertIn("--mask-prompt", mac.command("m", "d", "a", 60))

    def test_a_model_name_is_refused_instead_of_downloaded(self):
        with self.assertRaisesRegex(argparse.ArgumentTypeError, "not a model folder"):
            mac.model_folder("Someone/Some-Model-4B")

    def test_speed_reports_hours(self):
        with tempfile.TemporaryDirectory() as folder, mock.patch.object(mac, "run", return_value=OLD_LOG) as run:
            (Path(folder) / "config.json").write_text("{}")
            with contextlib.redirect_stdout(io.StringIO()) as screen:
                mac.main(["speed", "--model", folder])
        self.assertNotIn("--mask-prompt", run.call_args[0][0])
        # 1,000 notes, three times, at 900 tokens and 415.1 tokens a second.
        self.assertIn("415 tokens per second: about 1.8 hours", screen.getvalue())


class TrainTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.folder = Path(folder.name)
        (self.folder / "config.json").write_text("{}")
        self.notes = [read_lines(SAMPLES)[n % 20] | {"split": "train", "id": str(n)} for n in range(700)]

    def train(self, notes, count, out="run", **mocked):
        path = self.folder / "notes.jsonl"
        path.write_text("".join(json.dumps(n) + "\n" for n in notes))
        with mock.patch.object(mac, "run", **mocked) as run, contextlib.redirect_stdout(io.StringIO()) as self.screen:
            mac.main(["train", "--model", str(self.folder), "--notes", str(path), "--count", str(count), "--out", str(self.folder / out),
                      "--costs", str(self.folder / "costs.jsonl"), "--step", "train"])
        return run

    def test_training_data(self):
        run = self.train(self.notes, 200)
        rows, tuning = (read_lines(self.folder / f"run/data/{name}.jsonl") for name in ("train", "valid"))
        self.assertEqual((len(rows), len(tuning)), (200, 500))
        self.assertEqual([m["role"] for m in rows[0]["messages"]], ["system", "user", "assistant"])
        self.assertEqual(json.loads(rows[0]["messages"][2]["content"])["dueDate"], "2026-03-28")
        self.assertLess(sum(len(m["content"]) for m in rows[0]["messages"]) / 3, MAX_INPUT_TOKENS)
        arguments = run.call_args[0][0]
        self.assertEqual(arguments[arguments.index("--iters") + 1], "150")
        self.assertEqual(read_lines(self.folder / "costs.jsonl")[0]["step"], "train")

    def test_the_command_to_serve_the_result_survives_spaces(self):
        self.train(self.notes, 200, out="my run")
        shown = shlex.split(self.screen.getvalue().splitlines()[-1])
        self.assertEqual(shown[shown.index("--adapter-path") + 1], str((self.folder / "my run/adapters").resolve()))
        self.assertEqual(json.loads(shown[shown.index("--chat-template-args") + 1]), {"enable_thinking": False})

    def test_sealed_notes_cannot_be_trained_on(self):
        with self.assertRaisesRegex(ValueError, "Only training notes"):
            self.train([*self.notes, self.notes[0] | {"split": "sealed"}], 200)
        self.assertFalse((self.folder / "run").exists())

    def test_tuning_notes_are_never_trained_on(self):
        with self.assertRaisesRegex(ValueError, "are needed"):
            self.train(self.notes, 201)

    def test_a_failed_run_is_logged_and_never_overwritten(self):
        with self.assertRaises(SystemExit):
            self.train(self.notes, 200, side_effect=SystemExit("stopped"))
        self.assertEqual(len(read_lines(self.folder / "costs.jsonl")), 1)
        with self.assertRaisesRegex(ValueError, "exists"):
            self.train(self.notes, 200)


if __name__ == "__main__":
    unittest.main()
