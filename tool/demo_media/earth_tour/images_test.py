"""Tests for the parts of images.py that need no network."""

import hashlib
import json
import tempfile
import unittest
from pathlib import Path

import images

SHOTS = json.loads(images.SHOTS.read_text(encoding="utf-8"))


class CastTest(unittest.TestCase):
    CAST = {"pebble": "a round admiral", "pip": "a tall pilot"}

    def test_names_only_those_the_prompt_mentions(self) -> None:
        self.assertEqual(images.cast_in("Commander Pip at the wheel", self.CAST), ["pip"])
        self.assertEqual(images.cast_in("An empty beach", self.CAST), [])

    def test_the_whole_party_is_everyone(self) -> None:
        self.assertEqual(
            images.cast_in("The five penguins on a jetty", self.CAST), ["pebble", "pip"]
        )

    def test_a_prompt_describes_the_cast_it_names(self) -> None:
        prompt = images.shot_prompt("Commander Pip waves", ["pip"], self.CAST, "film still")
        self.assertIn("a tall pilot", prompt)
        self.assertNotIn("a round admiral", prompt)
        self.assertIn("film still", prompt)


class ShotsTest(unittest.TestCase):
    def test_every_event_has_two_to_four_different_photos(self) -> None:
        for slug, prompts in SHOTS["events"].items():
            self.assertIn(len(prompts), (2, 3, 4), slug)
            self.assertEqual(len(set(prompts)), len(prompts), slug)


class DigestMapTest(unittest.TestCase):
    def test_lists_the_sha256_of_each_photo(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            names = sorted(images.expected_names(SHOTS))
            for name in names:
                Path(folder, name).write_bytes(name.encode())
            dart = images.digest_map(Path(folder))
        for name in names:
            self.assertIn(name, dart)
            self.assertIn(hashlib.sha256(name.encode()).hexdigest(), dart)

    def test_an_incomplete_set_is_not_published(self) -> None:
        before = images.DIGESTS.read_bytes()
        with tempfile.TemporaryDirectory() as folder:
            Path(folder, "liftoff-1.webp").write_bytes(b"one")
            # Refused before the credentials in the env file are even read.
            with self.assertRaisesRegex(SystemExit, "not drawn yet"):
                images.publish(Path(folder), Path(folder, "no.env"))
        self.assertEqual(images.DIGESTS.read_bytes(), before)


if __name__ == "__main__":
    unittest.main()
