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
                              ({"scene": "moon"}, "scene"), ({"say": "  "}, "says nothing"),
                              ({"focus": [0.1, 0.2, 1.5, 0.1]}, "focus"), ({"focus": [0.1, 0.2]}, "focus"),
                              ({"voice": "narrator"}, "voice"), ({"logos": ["claude.svg"]}, "logos"),
                              ({"logos": [{"image": "claude.svg"}]}, "logos")]:
            found = clips.problems(brief(**changes), MOODS, GESTURES)
            self.assertEqual(len(found), 1, changes)
            self.assertIn("beat 1 (a)", found[0])
            self.assertIn(word, found[0])

    def test_an_end_card_needs_a_title(self):
        self.assertEqual(clips.problems({**brief(), "end": {"title": "Lotti"}}, MOODS, GESTURES), [])
        for end in ({"link": "example.org"}, {"title": None}, {"title": "  "}, "Lotti"):
            with self.subTest(end=end):
                self.assertEqual(clips.problems({**brief(), "end": end}, MOODS, GESTURES),
                                 ["end: a card with at least a title"])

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


class CaptionsTest(unittest.TestCase):
    def lines(self, text: str, limit: int = 30) -> list[tuple[int, str]]:
        # Each character is spoken at its own index, so a caption's time is where it starts in the text.
        return [(c["t"], c["text"]) for c in clips.captions(text, lambda i: i, limit)]

    def test_a_sentence_that_fits_is_one_caption_timed_at_its_first_character(self):
        self.assertEqual(self.lines("I went for a walk. This got done."), [(0, "I went for a walk."), (19, "This got done.")])

    def test_a_long_sentence_is_cut_after_its_commas_and_short_clauses_stay_together(self):
        text = "Lotti has read it, shows me the before and after, and ticks it off."
        self.assertEqual(self.lines(text), [(0, "Lotti has read it,"), (19, "shows me the before and after,"), (50, "and ticks it off.")])
        self.assertEqual(self.lines("One, two, three, and then four and five."), [(0, "One, two, three,"), (17, "and then four and five.")])

    def test_a_clause_without_commas_is_cut_at_the_space_nearest_its_middle(self):
        self.assertEqual(self.lines("turn this into instructions for the programmer."),
                         [(0, "turn this into instructions"), (28, "for the programmer.")])

    def test_no_caption_is_longer_than_the_limit_and_no_word_is_lost(self):
        text = ("Then one more little message: turn this into instructions for the programmer. Copy. "
                "By the time the kettle's on, the work is waiting.")
        lines = self.lines(text, 46)
        self.assertTrue(all(len(line) <= 46 for _, line in lines), lines)
        self.assertEqual(" ".join(line for _, line in lines), text)


class StageConfigTest(unittest.TestCase):
    def test_a_beat_gets_its_start_and_its_screen_and_loses_its_text(self):
        two = {"id": "clip", "beats": [BEAT, {**BEAT, "id": "b", "layout": "corner", "ui": "tasks/detail"}]}
        self.assertEqual([s["id"] for s in clips.segment(two)["slides"][0]["steps"]], ["a", "b"])
        timing = {"duration": 5.0, "captions": [], "cues": [{"step": "a", "t": 0.0}, {"step": "b", "t": 2.5}]}
        end = {"title": "Lotti"}
        config = clips.stage_config({**two, "end": end}, timing, {"visemes": []}, {"tasks/detail": "file:///x.webp"},
                                    [{"t": 0.0, "text": "Hello, dear."}])
        self.assertEqual(config["captions"], [{"t": 0.0, "text": "Hello, dear."}])
        self.assertEqual(config["end"], end)
        self.assertEqual([(b["id"], b["t"], b["ui"]) for b in config["beats"]],
                         [("a", 0.0, None), ("b", 2.5, "file:///x.webp")])
        self.assertNotIn("say", config["beats"][0])

    def test_a_beats_logos_are_given_to_the_stage_as_files_with_their_names(self):
        one = {"beats": [{"id": "send", "say": "Send.", "logos": [{"image": "logos/a.svg", "name": "A"}]}]}
        timing = {"duration": 1.0, "cues": [{"step": "send", "t": 0.0}]}
        config = clips.stage_config(one, timing, {"visemes": []}, {"logos/a.svg": "file:///ui/logos/a.svg"}, [])
        self.assertEqual(config["beats"][0]["logos"], [{"image": "file:///ui/logos/a.svg", "name": "A"}])


if __name__ == "__main__":
    unittest.main()
