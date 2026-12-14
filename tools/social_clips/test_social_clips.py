"""python3 -m unittest tools/social_clips/test_social_clips.py"""

import array
import json
import os
import shutil
import subprocess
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
                              ({"logos": [{"image": "claude.svg"}]}, "logos"), ({"card": True}, "card"),
                              ({"dictate": "yes"}, "dictate"), ({"dictate": False}, "dictate"),
                              ({"dictate": True, "layout": "corner", "ui": "tasks/detail"}, "dictate"),
                              ({"playback": True}, "playback"),
                              ({"playback": "yes", "layout": "corner", "ui": "tasks/detail"}, "playback")]:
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

    def test_she_may_dictate_on_a_full_beat_and_walk_while_she_does(self):
        self.assertEqual(clips.problems(brief(dictate=True, scene="walk"), MOODS, GESTURES), [])

    def test_she_speaks_over_the_end_card_only_on_the_last_beat(self):
        end = {"title": "Lotti"}
        over = {**BEAT, "id": "b", "card": True}
        self.assertEqual(clips.problems({"id": "clip", "beats": [BEAT, over], "end": end}, MOODS, GESTURES), [])
        for beats in ([over, BEAT], [BEAT, {**over, "card": "yes"}]):
            with self.subTest(beats=beats):
                found = clips.problems({"id": "clip", "beats": beats, "end": end}, MOODS, GESTURES)
                self.assertEqual(len(found), 1)
                self.assertIn("card", found[0])

    def test_an_outfit_colours_her_clothes_and_nothing_else(self):
        self.assertEqual(clips.problems({**brief(), "outfit": {"cardigan": "#8E5BA8", "scarfDot": "#fff3d0"}}, MOODS, GESTURES), [])
        for outfit in ({"skin": "#8E5BA8"}, {"cardigan": "plum"}, {"cardigan": "#8E5"}, ["#8E5BA8"]):
            with self.subTest(outfit=outfit):
                found = clips.problems({**brief(), "outfit": outfit}, MOODS, GESTURES)
                self.assertEqual(len(found), 1)
                self.assertIn("outfit", found[0])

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


class DictationTest(unittest.TestCase):
    TAKE = "So I tell Lotti.\nThe club needs a sheet. A list I can print.\nA list, done."

    def words(self, say: str, start: int = 0) -> tuple[list[tuple[int, str]], int]:
        # Each character is spoken at its own index, so a word's time is where it starts in the take.
        found, end = clips.dictation(self.TAKE, say, lambda i: i, start)
        return [(w["t"], w["text"]) for w in found], end

    def test_each_word_of_the_beat_has_the_moment_it_is_spoken(self):
        words, end = self.words("The club needs a sheet. A list I can print.")
        self.assertEqual(words, [(17, "The"), (21, "club"), (26, "needs"), (32, "a"), (34, "sheet."),
                                 (41, "A"), (43, "list"), (48, "I"), (50, "can"), (54, "print.")])
        self.assertEqual(self.TAKE[end:], "\nA list, done.")

    def test_the_take_may_space_the_words_differently_from_the_brief(self):
        self.assertEqual(self.words("Lotti. The  club")[0], [(10, "Lotti."), (17, "The"), (21, "club")])

    def test_words_said_twice_are_found_after_the_beat_before(self):
        _, end = self.words("A list I can print.")
        self.assertEqual(self.words("A list,", end)[0], [(61, "A"), (63, "list,")])

    def test_a_line_the_take_does_not_hold_gives_no_words_and_stays_where_it_was(self):
        self.assertEqual(self.words("The club needs a form.", 5), ([], 5))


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
        self.assertEqual(config["outfit"], {})
        dressed = clips.stage_config({**two, "outfit": {"cardigan": "#8E5BA8"}}, timing, {"visemes": []},
                                     {"tasks/detail": "file:///x.webp"}, [])
        self.assertEqual(dressed["outfit"], {"cardigan": "#8E5BA8"})
        self.assertEqual([(b["id"], b["t"], b["ui"]) for b in config["beats"]],
                         [("a", 0.0, None), ("b", 2.5, "file:///x.webp")])
        self.assertNotIn("say", config["beats"][0])
        self.assertEqual([b["words"] for b in config["beats"]], [[], []])

    def test_a_dictated_beat_gets_its_words(self):
        one = {"beats": [{**BEAT, "dictate": True}]}
        timing = {"duration": 1.0, "cues": [{"step": "a", "t": 0.0}]}
        words = [{"t": 0.0, "text": "Hello,"}, {"t": 0.4, "text": "dear."}]
        config = clips.stage_config(one, timing, {"visemes": []}, {}, [], {"a": words})
        self.assertEqual(config["beats"][0]["words"], words)

    def test_the_picture_after_her_last_word_is_short_when_she_has_spoken_over_the_end_card(self):
        end = {"title": "Lotti"}
        self.assertEqual(clips.tail({"end": None, "beats": [{"id": "a"}]}), clips.TAIL)
        self.assertEqual(clips.tail({"end": end, "beats": [{"id": "a"}]}), clips.END_CARD)
        self.assertEqual(clips.tail({"end": end, "beats": [{"id": "a"}, {"id": "b", "card": True}]}), clips.CARD_TAIL)

    def test_while_lotti_reads_aloud_her_mouth_rests_and_the_voice_sounds_as_from_a_phone(self):
        read = {**BEAT, "id": "b", "layout": "corner", "ui": "tasks/detail", "playback": True}
        three = {"beats": [BEAT, read, {**BEAT, "id": "c"}]}
        self.assertEqual(clips.problems({"id": "clip", **three}, MOODS, GESTURES), [])
        timing = {"duration": 6.0, "cues": [{"step": "a", "t": 0.0}, {"step": "b", "t": 2.0}, {"step": "c", "t": 4.5}]}
        lips = {"visemes": [{"t": 0.0, "shape": "X"}, {"t": 0.5, "shape": "B"}, {"t": 2.0, "shape": "C"},
                            {"t": 3.1, "shape": "D"}, {"t": 4.5, "shape": "F"}, {"t": 5.0, "shape": "X"}]}
        config = clips.stage_config(three, timing, lips, {"tasks/detail": "file:///x.webp"}, [])
        self.assertEqual(clips.playbacks(config), [(2.0, 4.5)])
        self.assertEqual([(v["t"], v["shape"]) for v in config["visemes"]],
                         [(0.0, "X"), (0.5, "B"), (2.0, "X"), (4.5, "F"), (5.0, "X")])
        last = {"duration": 6.0, "beats": [{"id": "a", "t": 0.0}, {"id": "b", "t": 2.0, "playback": True}]}
        self.assertEqual(clips.playbacks(last), [(2.0, 6.0)])
        self.assertNotIn("highpass", clips.sound(0.4))
        for band in clips.PHONE:
            self.assertIn(f"{band}:enable='between(t,2.400,4.900)'", clips.sound(0.4, [(2.0, 4.5)]))

    def test_a_moving_screen_is_a_run_of_beats_with_the_speech_in_it_and_stops_without_its_pictures(self):
        read = {**BEAT, "id": "b", "layout": "corner", "ui": "tasks/detail", "playback": True, "frames": "stage"}
        after = {**BEAT, "id": "c", "layout": "corner", "ui": "tasks/detail", "frames": "stage"}
        brief = {"id": "clip", "beats": [BEAT, read, after, {**BEAT, "id": "d"}]}
        self.assertEqual(clips.problems(brief, MOODS, GESTURES), [])
        self.assertIn("frames", " ".join(clips.problems({"id": "clip", "beats": [{**BEAT, "frames": "stage"}]}, MOODS, GESTURES)))
        timing = {"duration": 8.0, "cues": [{"step": "a", "t": 0.0}, {"step": "b", "t": 2.0}, {"step": "c", "t": 4.5},
                                            {"step": "d", "t": 6.0}]}
        lips = {"visemes": [{"t": 0.5, "shape": "B"}, {"t": 2.0, "shape": "C"}, {"t": 3.1, "shape": "D"}, {"t": 4.5, "shape": "F"}]}
        screens = {"tasks/detail": "file:///x.webp"}
        runs = []

        def drawn(run):
            runs.append(run)
            return [f"file:///{n}.png" for n in range(run["count"])]

        config = clips.stage_config(brief, timing, lips, screens, [], drawn=drawn)
        self.assertEqual(len(runs), 1)
        self.assertEqual({k: runs[0][k] for k in ("frames", "from", "until", "fps", "count", "speaking")},
                         {"frames": "stage", "from": 2.0, "until": 6.0, "fps": 30, "count": 120, "speaking": [[0.0, 2.5]]})
        self.assertEqual([(v["t"], v["shape"]) for v in runs[0]["visemes"]], [(0.0, "C"), (1.1, "D"), (2.5, "X")])
        b, c = config["beats"][1], config["beats"][2]
        self.assertEqual((len(b["frames"]), b["framesFrom"], c["framesFrom"], c["frames"][0]), (120, 2.0, 2.0, "file:///0.png"))
        self.assertNotIn("frames", config["beats"][0])
        self.assertEqual([x["moving"] for x in config["beats"]], [False, True, True, False])
        # A still or a test draws nothing: the screen stays the still it names.
        self.assertNotIn("frames", clips.stage_config(brief, timing, lips, screens, [])["beats"][1])
        with tempfile.TemporaryDirectory() as tmp:
            ui = Path(tmp)
            (ui / "stage").mkdir()
            (ui / "stage" / "0001.png").write_bytes(b"")
            with self.assertRaises(SystemExit) as stop:
                clips.pictures_of(runs[0], ui, "stories/clip.json")
            self.assertIn("needs 120 pictures", str(stop.exception))
            self.assertIn("pro clip companion speaking dark", str(stop.exception))
            # The one picture there was drawn for nothing this run asked for.
            self.assertFalse((ui / "stage").exists())
            self.assertEqual(json.loads((ui / "stage.json").read_text()), runs[0])
            (ui / "stage").mkdir()
            for n in range(1, 121):
                (ui / "stage" / f"{n:04d}.png").write_bytes(b"")
            self.assertEqual(len(clips.pictures_of(runs[0], ui, "stories/clip.json")), 120)
            # Pictures drawn for other speech, even as many, are stale: drawn again, none kept.
            with self.assertRaises(SystemExit):
                clips.pictures_of({**runs[0], "speaking": []}, ui, "stories/clip.json")
            self.assertEqual(list((ui / "stage").glob("*.png")), [])

    def test_a_frames_folder_is_one_run_of_adjacent_beats(self):
        corner = {**BEAT, "layout": "corner", "ui": "tasks/detail", "frames": "stage"}
        beats = [{**corner, "id": "a"}, {**BEAT, "id": "b"}, {**corner, "id": "c"}]
        found = clips.problems({"id": "clip", "beats": beats}, MOODS, GESTURES)
        self.assertEqual(len(found), 1)
        self.assertIn("beat 3 (c): frames `stage` is already a run", found[0])
        self.assertEqual(clips.problems({"id": "clip", "beats": [beats[0], beats[2]]}, MOODS, GESTURES), [])

    def test_a_kept_voice_keeps_its_mouth_shapes_unless_the_beats_or_the_method_changed(self):
        brief = {"id": "clip", "beats": [BEAT, {**BEAT, "id": "b"}]}
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp)
            self.assertFalse(clips.analysed(folder, brief, "rhubarb"))
            good_lips = {"source": "rhubarb", "visemes": [{"t": 0.0, "shape": "X"}]}
            good_timing = {"audio": "clip.mp3", "duration": 2.0, "cues": [{"step": "a", "t": 0}, {"step": "b", "t": 1}]}
            (folder / "clip.lipsync.json").write_text(json.dumps(good_lips))
            (folder / "clip.timing.json").write_text(json.dumps(good_timing))
            self.assertFalse(clips.analysed(folder, brief, "rhubarb"), "the recording itself is missing")
            (folder / "clip.mp3").write_bytes(b"")
            self.assertTrue(clips.analysed(folder, brief, "rhubarb"))
            self.assertFalse(clips.analysed(folder, brief, "loudness"))
            self.assertFalse(clips.analysed(folder, {"id": "clip", "beats": [BEAT]}, "rhubarb"))
            without = lambda d, key: {k: v for k, v in d.items() if k != key}
            for lips, timing in ((good_lips, {}),
                                 ([], good_timing),
                                 (without(good_lips, "visemes"), good_timing),
                                 ({**good_lips, "visemes": [{"t": 0.0}]}, good_timing),
                                 ({**good_lips, "visemes": [{"shape": "X"}]}, good_timing),
                                 (good_lips, without(good_timing, "duration")),
                                 (good_lips, without(good_timing, "audio")),
                                 (good_lips, {**good_timing, "cues": [{"step": "a"}, {"step": "b"}]}),
                                 (good_lips, {**good_timing, "cues": [{"t": 0}, {"t": 1}]}),
                                 (good_lips, {**good_timing, "cues": [{"step": "a", "t": "0"}, {"step": "b", "t": 1}]})):
                (folder / "clip.lipsync.json").write_text(json.dumps(lips))
                (folder / "clip.timing.json").write_text(json.dumps(timing))
                self.assertFalse(clips.analysed(folder, brief, "rhubarb"), (lips, timing))
            (folder / "clip.lipsync.json").write_text("not json")
            self.assertFalse(clips.analysed(folder, brief, "rhubarb"))

    def test_without_rhubarb_a_render_stops_and_never_guesses_the_mouth(self):
        for missing in (None, "", "/no/such/rhubarb"):
            with self.assertRaises(SystemExit) as stop:
                clips.lip_method(False, missing)
            self.assertIn("Rhubarb Lip Sync is not installed", str(stop.exception))
        self.assertEqual(clips.lip_method(False, sys.executable), "rhubarb")
        self.assertEqual(clips.lip_method(True, None), "loudness")

    def test_a_beats_logos_are_given_to_the_stage_as_files_with_their_names(self):
        one = {"beats": [{"id": "send", "say": "Send.", "logos": [{"image": "logos/a.svg", "name": "A"}]}]}
        timing = {"duration": 1.0, "cues": [{"step": "send", "t": 0.0}]}
        config = clips.stage_config(one, timing, {"visemes": []}, {"logos/a.svg": "file:///ui/logos/a.svg"}, [])
        self.assertEqual(config["beats"][0]["logos"], [{"image": "file:///ui/logos/a.svg", "name": "A"}])


class SoundTest(unittest.TestCase):
    def test_her_voice_starts_after_the_lead_in_as_real_silence_with_no_hole_in_the_timestamps(self):
        if not (shutil.which("ffmpeg") and shutil.which("ffprobe")):
            self.skipTest("no ffmpeg")
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "voice.m4a"
            # A tone, a pause, a tone: loudnorm passes the pause on as a hole in the timestamps.
            tone = "sine=f=220:d=1,apad=pad_dur=1[a];sine=f=220:d=1[b];[a][b]concat=n=2:v=0:a=1"
            subprocess.run(["ffmpeg", "-v", "error", "-f", "lavfi", "-i", tone, "-af", clips.sound(0.4, [(2.0, 3.0)]), "-ar", "48000",
                            "-t", "4", "-c:a", "aac", str(out)], check=True)
            found = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "a", "-show_entries",
                                    "packet=pts_time,duration_time", "-of", "csv=p=0", str(out)],
                                   check=True, capture_output=True, text=True).stdout
            pcm = subprocess.run(["ffmpeg", "-v", "error", "-i", str(out), "-ac", "1", "-ar", "48000", "-f", "s16le", "-"],
                                 check=True, capture_output=True).stdout
        packets = [tuple(float(x) for x in line.split(",")[:2]) for line in found.split()]
        holes = [(a, b) for (a, length), (b, _) in zip(packets, packets[1:]) if b - a > length + 0.001]
        self.assertEqual(holes, [])
        samples = array.array("h", pcm)
        self.assertAlmostEqual(len(samples) / 48000, 4.0, delta=0.05)
        first = next(i for i, v in enumerate(samples) if abs(v) > 500) / 48000
        self.assertAlmostEqual(first, 0.4, delta=0.03)


if __name__ == "__main__":
    unittest.main()
