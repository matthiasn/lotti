"""python3 -m unittest tools/social_clips/test_social_clips.py"""

import json
import os
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import social_clips as clips

MOODS, GESTURES = ("calm", "bright"), ("wave",)
BEAT = {"id": "a", "say": "Hello, dear.", "layout": "full", "scene": "park"}


def brief(**changes) -> dict:
    return {"id": "clip", "beats": [{**BEAT, **changes}]}


class BriefTest(unittest.TestCase):
    def test_a_minimal_brief_has_no_problems(self):
        self.assertEqual(clips.problems(brief(), MOODS, GESTURES), [])

    def test_each_mistake_is_named_with_its_beat(self):
        for changes, word in [({"mood": "grumpy"}, "mood"), ({"gesture": "moonwalk"}, "gesture"),
                              ({"layout": "corner"}, "`ui`"), ({"layout": "side"}, "layout"),
                              ({"scene": "moon"}, "scene"), ({"say": "  "}, "says nothing")]:
            found = clips.problems(brief(**changes), MOODS, GESTURES)
            self.assertEqual(len(found), 1, changes)
            self.assertIn("beat 1 (a)", found[0])
            self.assertIn(word, found[0])

    def test_two_beats_cannot_share_an_id(self):
        twice = {"id": "clip", "beats": [BEAT, BEAT]}
        self.assertEqual(len(clips.problems(twice, MOODS, GESTURES)), 1)

    def test_the_shipped_brief_only_uses_what_the_narrator_knows(self):
        found = clips.above("enablement_workshop/elearning")
        if not found:
            self.skipTest("no enablement_workshop checkout beside this repository")
        sys.path.insert(0, str(found / "tools"))
        import course
        for path in (clips.HERE / "briefs").glob("*.json"):
            self.assertEqual(clips.problems(json.loads(path.read_text()), course.MOODS, course.GESTURES), [], path.name)


class ScreenTest(unittest.TestCase):
    def test_a_cached_screenshot_under_a_relative_out_folder_is_a_file_uri(self):
        with tempfile.TemporaryDirectory() as tmp:
            before = os.getcwd()
            os.chdir(tmp)
            self.addCleanup(os.chdir, before)
            Path("cache").mkdir()
            Path("cache/tasks_detail.webp").write_bytes(b"kept")
            uri = clips.screen("tasks/detail", Path("briefs"), Path("cache"))
        self.assertTrue(uri.startswith("file:///"), uri)
        self.assertTrue(uri.endswith("/cache/tasks_detail.webp"), uri)


class StageConfigTest(unittest.TestCase):
    def test_a_beat_gets_its_start_and_its_screen_and_loses_its_text(self):
        two = {"id": "clip", "beats": [BEAT, {**BEAT, "id": "b", "layout": "corner", "ui": "tasks/detail"}]}
        self.assertEqual([s["id"] for s in clips.segment(two)["slides"][0]["steps"]], ["a", "b"])
        timing = {"duration": 5.0, "captions": [], "cues": [{"step": "a", "t": 0.0}, {"step": "b", "t": 2.5}]}
        config = clips.stage_config(two, timing, {"visemes": []}, {"tasks/detail": "file:///x.webp"})
        self.assertEqual([(b["id"], b["t"], b["ui"]) for b in config["beats"]],
                         [("a", 0.0, None), ("b", 2.5, "file:///x.webp")])
        self.assertNotIn("say", config["beats"][0])


if __name__ == "__main__":
    unittest.main()
