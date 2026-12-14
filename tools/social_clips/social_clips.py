#!/usr/bin/env python3
"""A brief becomes a short avatar video for social media.

    uv run --with playwright tools/social_clips/social_clips.py tools/social_clips/briefs/walk_in_the_park.json
    ... --format square            # vertical (default), square or landscape
    ... --placeholder              # tones in place of a voice: no key, no network call to ElevenLabs
    ... --still 12.5               # one PNG of that second of the video, to judge a layout

The brief is a list of beats: what Lotti the grandmother says, whether she
fills the frame or stands beside a Lotti screen, her mood, a gesture, the
part of the screen she is talking about, and whether she is dictating.
Four steps, each a file in build/social_clips/<id>/:

1. voice     ElevenLabs reads all beats in one take, with character timestamps
2. lip sync  mouth shapes, beat start times and caption sentences from that take
3. stage     stage.html draws her and the screen for any moment of the video
4. video     the stage is stepped frame by frame in a headless Firefox and
             ffmpeg joins the frames with the voice

Nothing runs in real time, so the same brief gives the same video. An
unchanged script is not sent to ElevenLabs again.

shortcut: the narrator (JavaScript) and steps 1 and 2 are used in place from
the sibling checkout enablement_workshop/elearning (ELEARNING_DIR names
another place); copy them here once the clip format has settled.

Needs ffmpeg, Playwright's Firefox, and ELEVEN_LABS_API_KEY in the
environment or in the repository's .env.
"""

from __future__ import annotations

import argparse
import json
import math
import os
import re
import shutil
import subprocess
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
OUT = REPO / "build" / "social_clips"
KEY = "ELEVEN_LABS_API_KEY"
# The manual's screenshots of the penguin demo world, by case id (docs-site/metadata/screenshot-cases.json).
MANUAL = "https://pub-3df7bcf4b8ca493fa6acea182d69d9c7.r2.dev/manual/screenshots/development"

FORMATS = {"vertical": (1080, 1920), "square": (1080, 1080), "landscape": (1920, 1080)}
LAYOUTS = ("full", "corner")
CLOTHES = ("dress", "dressShade", "dressLight", "cardigan", "cardiganShade", "cardiganLight", "scarf", "scarfDot")
SCENES = ("park", "walk", "home")      # `walk` is the park going by: she is on her way
VOICES = ("user", "agent")      # whose doing a ring points out: teal for the user's hand, violet for the agent's
LEAD_IN = 0.4       # seconds of picture before the first word
TAIL = 0.8          # and after the last
END_CARD = 3.2      # or this long, when the brief has an end card
CARD_TAIL = 1.2     # or this long, when she speaks over the end card
CAPTION = 46        # characters a caption holds: two lines at the size the stage sets it
# The voice at the loudness the platforms play at, so a clip is not quieter than its neighbours in a feed.
# A moving screen's pictures a second, as the app draws them for a clip.
FRAME_RATE = 30
STORIES = Path(__file__).resolve().parent / "stories"
LOUDNESS = "loudnorm=I=-14:TP=-1.5:LRA=11"
# A phone's small speaker: no bass, little treble, each cut twice over for a steep edge, and the level it loses made up.
PHONE = ("highpass=f=450", "highpass=f=450", "lowpass=f=3000", "lowpass=f=3000", "volume=1.5")


def above(name: str) -> Path | None:
    """The nearest `name` beside or above this file: a worktree sits several folders below the real checkout."""
    return next((p / name for p in HERE.parents if (p / name).exists()), None)


def elearning():
    """The sibling repository's course, narrate and analyse modules, and its folder."""
    found = os.environ.get("ELEARNING_DIR") or above("enablement_workshop/elearning")
    if not found or not (Path(found) / "tools" / "narrate.py").is_file():
        sys.exit("enablement_workshop/elearning not found; set ELEARNING_DIR")
    sys.path.insert(0, str(Path(found) / "tools"))
    import analyse
    import course
    import narrate
    return course, narrate, analyse, Path(found)


def problems(brief: dict, moods: tuple, gestures: tuple) -> list[str]:
    """Everything wrong with a brief. The narrator takes an unknown mood or gesture silently, so it is caught here."""
    out = []
    if not re.fullmatch(r"[a-z0-9_]+", str(brief.get("id", ""))):
        out.append("id: lower-case letters, digits and _")
    beats = brief.get("beats") or []
    if not beats:
        out.append("beats: at least one")
    outfit = brief.get("outfit", {})
    if not (isinstance(outfit, dict) and all(k in CLOTHES and isinstance(v, str) and re.fullmatch(r"#[0-9A-Fa-f]{6}", v)
                                             for k, v in outfit.items())):
        out.append(f"outfit: colours like #8E5BA8 for any of {', '.join(CLOTHES)}")
    end = brief.get("end")
    if end is not None and not (isinstance(end, dict) and isinstance(end.get("title"), str) and end["title"].strip()):
        out.append("end: a card with at least a title")
    seen, runs = set(), set()
    for n, beat in enumerate(beats):
        at = f"beat {n + 1} ({beat.get('id', '?')})"
        if not beat.get("id") or beat["id"] in seen:
            out.append(f"{at}: needs an id of its own")
        seen.add(beat.get("id"))
        if not str(beat.get("say", "")).strip():
            out.append(f"{at}: says nothing")
        if beat.get("layout") not in LAYOUTS:
            out.append(f"{at}: layout is one of {', '.join(LAYOUTS)}")
        if beat.get("layout") == "corner" and not beat.get("ui"):
            out.append(f"{at}: a corner beat names the screen beside her in `ui`")
        if beat.get("scene") not in SCENES:
            out.append(f"{at}: scene is one of {', '.join(SCENES)}")
        if beat.get("mood", "calm") not in moods:
            out.append(f"{at}: mood is one of {', '.join(moods)}")
        if beat.get("gesture") and beat["gesture"] not in gestures:
            out.append(f"{at}: gesture is one of {', '.join(gestures)}")
        logos = beat.get("logos", [])
        if not (isinstance(logos, list) and all(isinstance(x, dict) and isinstance(x.get("image"), str)
                                                and isinstance(x.get("name"), str) for x in logos)):
            out.append(f"{at}: logos is a list of {{image, name}}")
        focus = beat.get("focus")
        if focus is not None and not (isinstance(focus, list) and len(focus) == 4
                                      and all(isinstance(x, (int, float)) and 0 <= x <= 1 for x in focus)):
            out.append(f"{at}: focus is [left, top, width, height] as shares of the screenshot, 0 to 1")
        if beat.get("voice", "user") not in VOICES:
            out.append(f"{at}: voice is one of {', '.join(VOICES)}")
        if "dictate" in beat and (beat["dictate"] is not True or beat.get("layout") != "full"):
            out.append(f"{at}: dictate is true, on a full beat")
        if "playback" in beat and (beat["playback"] is not True or beat.get("layout") != "corner"):
            out.append(f"{at}: playback is true, on a corner beat")
        if "frames" in beat and not (isinstance(beat["frames"], str) and re.fullmatch(r"[a-z0-9_]+", beat["frames"])
                                     and beat.get("layout") == "corner"):
            out.append(f"{at}: frames is a folder name in small letters, on a corner beat")
        elif "frames" in beat and beat["frames"] in runs and beats[n - 1].get("frames") != beat["frames"]:
            # Two runs in one folder would each need its own count of pictures there.
            out.append(f"{at}: frames `{beat['frames']}` is already a run of earlier beats; name a folder of its own")
        if "frames" in beat:
            runs.add(beat["frames"])
        if "card" in beat and (beat["card"] is not True or n + 1 < len(beats) or end is None):
            out.append(f"{at}: card is true, on the last beat of a brief with an end card")
    return out


def dictation(text: str, say: str, time_of, start: int = 0) -> tuple[list[dict], int]:
    """A beat's words, each with the moment it is spoken, and where the beat ends in `text`.

    `text` is the whole take and `say` the beat's line, found from `start` on
    whatever white space the take put between its words. Nothing found is an
    empty list: the take does not hold the line as the brief has it.
    """
    found = re.compile(r"\s+".join(re.escape(word) for word in say.split())).search(text, start)
    if not found:
        return [], start
    words = [{"t": round(time_of(m.start()), 3), "text": m.group()} for m in re.finditer(r"\S+", text[:found.end()])
             if m.start() >= found.start()]
    return words, found.end()


def captions(text: str, time_of, limit: int = CAPTION) -> list[dict]:
    """The narration as captions short enough to read at a glance, each with the moment it is spoken.

    A sentence that fits is one caption. A longer one is cut after its commas
    and colons, neighbours joined again while they fit; a clause still too
    long is cut at the space nearest its middle. `time_of(index)` is when the
    character at `index` of `text` is spoken.
    """
    def pieces(start: int, end: int) -> list[tuple[int, int]]:
        while end > start and text[end - 1].isspace():      # the space after a comma is not part of the caption
            end -= 1
        if end - start <= limit:
            return [(start, end)]
        cuts = [cut for cut in (m.end() + start for m in re.finditer(r"[,;:]\s+", text[start:end])) if cut < end]
        if not cuts:
            spaces = [m.start() + start for m in re.finditer(r"\s+", text[start:end])]
            if not spaces:
                return [(start, end)]
            middle = min(spaces, key=lambda i: abs(i - (start + end) / 2))
            return pieces(start, middle) + pieces(middle + 1, end)
        out, at = [], start
        for cut in cuts + [end]:
            # A clause joins the one before it while the two fit together.
            if out and len(text[out[-1][0]:cut].rstrip()) <= limit:
                out[-1] = (out[-1][0], cut)
            else:
                out.append((at, cut))
            at = cut
        return [piece for a, b in out for piece in pieces(a, b)]

    out = []
    for sentence in re.finditer(r"\S.*?(?:[.?!](?=\s|$)|$)", text, re.S):
        for a, b in pieces(sentence.start(), sentence.end()):
            if text[a:b].strip():
                out.append({"t": round(time_of(a), 3), "text": " ".join(text[a:b].split())})
    return out


def segment(brief: dict) -> dict:
    """The brief in the shape the e-learning tools read: one segment, a step per beat."""
    return {"id": brief["id"], "slides": [{"id": "clip", "steps": [{"id": b["id"], "say": b["say"]} for b in brief["beats"]]}]}


def screen(ref: str, brief_dir: Path, cache: Path) -> str:
    """A picture a beat shows, a screen beside her or a logo, as a file URI.

    A file beside the brief, a capture in the clip's own `ui` folder (where a
    widget test's LOTTI_SCREENSHOT_DIR puts it), or a case id of the manual.
    """
    for local in (brief_dir / ref, cache / ref):
        if local.is_file():
            return local.resolve().as_uri()
    kept = (cache / (ref.replace("/", "_") + ".webp")).resolve()      # --out may be relative, a file URI may not
    if not kept.is_file():
        cache.mkdir(parents=True, exist_ok=True)
        try:
            # The bucket refuses urllib's own user agent.
            ask = urllib.request.Request(f"{MANUAL}/{ref}/mobile-dark.webp", headers={"User-Agent": "social-clips"})
            kept.write_bytes(urllib.request.urlopen(ask, timeout=60).read())
        except OSError as err:
            sys.exit(f"picture `{ref}` is neither a file beside the brief nor a screenshot of the manual: {err}")
    return kept.as_uri()


def stage_config(brief: dict, timing: dict, lips: dict, screens: dict[str, str], lines: list[dict],
                 dictated: dict[str, list[dict]] | None = None, drawn=None) -> dict:
    """What stage.html needs: every beat with the moment it starts, the mouth shapes, the captions, the end card, her clothes.

    `dictated` holds, by beat id, the words of each beat she dictates.
    """
    starts = {cue["step"]: cue["t"] for cue in timing["cues"]}
    beats = [{**{k: v for k, v in b.items() if k != "say"}, "t": starts[b["id"]], "ui": screens.get(b.get("ui")),
              "words": (dictated or {}).get(b["id"], []),
              "logos": [{**logo, "image": screens[logo["image"]]} for logo in b.get("logos", [])]}
             for b in brief["beats"]]
    config = {"lead": LEAD_IN, "duration": timing["duration"], "beats": beats, "frameRate": FRAME_RATE}
    # A moving screen's pictures, from `drawn(run)`; without it (a still, a test) the screen stays a still.
    for run in moving(config, lips) if drawn else []:
        shots = drawn(run)
        for beat in beats:
            if beat.get("frames") == run["frames"] and run["from"] <= beat["t"] < run["until"]:
                beat.update(frames=shots, framesFrom=run["from"])
    for beat in beats:
        # A screen that moves is its own subject: nothing on it is ringed, drawn or not.
        beat["moving"] = "frames" in beat
        if isinstance(beat.get("frames"), str):
            del beat["frames"]
    return {**config, "visemes": listening(lips["visemes"], playbacks(config)), "captions": lines, "end": brief.get("end"), "outfit": brief.get("outfit", {})}


def tail(config: dict) -> float:
    """Seconds of picture after her last word: the end card's, unless she has spoken over it."""
    if not config["end"]:
        return TAIL
    return CARD_TAIL if any(b.get("card") for b in config["beats"]) else END_CARD


def moving(config: dict, lips: dict) -> list[dict]:
    """Every screen that moves: a run of beats naming the same `frames`, and what is spoken in it.

    The app draws such a screen picture by picture (FRAME_RATE a second, from the run's start), with
    its own figure speaking what Lotti reads aloud. `visemes` are that speech's mouth shapes, timed
    from the run's start; `count` is how many pictures the run takes.
    """
    beats, runs = config["beats"], []
    for n, beat in enumerate(beats):
        if not beat.get("frames"):
            continue
        until = beats[n + 1]["t"] if n + 1 < len(beats) else config["duration"]
        if runs and runs[-1]["until"] == beat["t"] and runs[-1]["frames"] == beat["frames"]:
            runs[-1]["until"] = until
        else:
            runs.append({"frames": beat["frames"], "from": beat["t"], "until": until})
    spans = playbacks(config)
    for run in runs:
        said = [(a, b) for a, b in spans if run["from"] <= a < run["until"]]
        shapes = [{"t": round(v["t"] - run["from"], 3), "shape": v["shape"]}
                  for v in lips["visemes"] if any(a <= v["t"] < b for a, b in said)]
        shapes += [{"t": round(b - run["from"], 3), "shape": "X"} for _, b in said]
        run.update(fps=FRAME_RATE, count=math.ceil((run["until"] - run["from"]) * FRAME_RATE),
                   speaking=[[round(a - run["from"], 3), round(b - run["from"], 3)] for a, b in said],
                   visemes=sorted(shapes, key=lambda v: v["t"]))
    return runs


def pictures_of(run: dict, ui: Path, story: str) -> list[str]:
    """The file URIs of a moving screen's pictures, in order; a stop when the app has not drawn them all.

    `ui/<frames>.json` is what the pictures are drawn for. A run that differs from it (other speech,
    another length) makes the pictures there stale: they are removed, and the new run written for the
    app to draw.
    """
    asked, wanted = ui / f"{run['frames']}.json", json.dumps(run)
    if not asked.is_file() or asked.read_text() != wanted:
        shutil.rmtree(ui / run["frames"], ignore_errors=True)
        ui.mkdir(parents=True, exist_ok=True)
        asked.write_text(wanted)
    found = sorted((ui / run["frames"]).glob("*.png"))
    if len(found) != run["count"]:
        sys.exit(f"`{run['frames']}` needs {run['count']} pictures in {ui / run['frames']} and has {len(found)}. "
                 f"The voice has changed or they were never drawn; draw them with:\n"
                 f"  LOTTI_CLIP_STORY={story} LOTTI_CLIP_SPEECH={ui / (run['frames'] + '.json')} \\\n"
                 f"  LOTTI_SCREENSHOT_DIR={ui} fvm flutter test \\\n"
                 f"  test/features/agents/ui/ai_summary_card/screenshots_test.dart --name \"pro clip companion speaking dark\"")
    return [f.resolve().as_uri() for f in found]


def analysed(folder: Path, brief: dict, method: str) -> bool:
    """Whether a kept voice already has its mouth shapes and timings, made the same way for these beats.

    Rhubarb does not give the same shapes twice for one recording. Reading a kept voice again would
    change what a moving screen is asked to show, and so throw away the pictures the app drew for it.
    """
    try:
        lips = json.loads((folder / f"{brief['id']}.lipsync.json").read_text())
        timing = json.loads((folder / f"{brief['id']}.timing.json").read_text())
        steps = [cue["step"] for cue in timing["cues"]]
        times = [cue["t"] for cue in timing["cues"]] + [timing["duration"]] + [v["t"] for v in lips["visemes"]]
        usable = (lips["source"] == method and (folder / timing["audio"]).is_file()
                  and all(isinstance(t, (int, float)) for t in times)
                  and all(isinstance(v["shape"], str) for v in lips["visemes"]))
    except (OSError, ValueError, KeyError, TypeError):      # missing, or not what the analysis writes
        return False
    return usable and steps == [b["id"] for b in brief["beats"]]


def lip_method(placeholder: bool, rhubarb: str | None) -> str:
    """How the mouth shapes are made: by Rhubarb Lip Sync from the voice, or not at all.

    The rig would guess them from the text, then from loudness, when Rhubarb is missing; a clip
    made that way looks worse and says nothing of it, so a missing Rhubarb stops the render.
    Tones in place of a voice have no speech to read: their mouth follows loudness, as asked for.
    """
    if placeholder:
        return "loudness"
    if not rhubarb or not (shutil.which(rhubarb) or Path(rhubarb).is_file()):
        sys.exit("Rhubarb Lip Sync is not installed: put `rhubarb` on the PATH or name it in RHUBARB "
                 "(https://github.com/DanielSWolf/rhubarb-lip-sync/releases). Nothing was sent to ElevenLabs.")
    return "rhubarb"


def playbacks(config: dict) -> list[tuple[float, float]]:
    """From when to when, in seconds of the voice, Lotti reads aloud: each `playback` beat, up to the next beat."""
    beats = config["beats"]
    return [(b["t"], beats[n + 1]["t"] if n + 1 < len(beats) else config["duration"])
            for n, b in enumerate(beats) if b.get("playback")]


def listening(visemes: list[dict], spans: list[tuple[float, float]]) -> list[dict]:
    """Her mouth shapes without the ones for what Lotti reads aloud: she listens with her mouth at rest."""
    out = [v for v in visemes if not any(a <= v["t"] < b for a, b in spans)]
    out += [{"t": a, "shape": "X"} for a, _ in spans]
    return sorted(out, key=lambda v: v["t"])


def sound(lead: float, spans: list[tuple[float, float]] = ()) -> str:
    """The ffmpeg filter for her voice: evened out, starting `lead` seconds in, then silence to the end.

    loudnorm leaves holes in the timestamps where it passes silence on, and a player that ignores
    them plays her voice early, ahead of her mouth. The resampler fills each hole with real silence.
    Over each of `spans`, where Lotti reads aloud, the voice is narrowed to what a phone's speaker gives.
    """
    phone = "".join(f",{band}:enable='between(t,{a + lead:.3f},{b + lead:.3f})'"
                    for a, b in spans for band in PHONE)
    return f"{LOUDNESS},adelay={round(lead * 1000)}:all=1,aresample=async=1:first_pts=0{phone},apad"


def render(config: dict, fmt: str, audio: Path, out: Path, narrator: Path, fps: int, still: float | None) -> None:
    """Steps the stage through the video and hands every frame to ffmpeg; with `still`, saves that one moment."""
    from playwright.sync_api import sync_playwright

    width, height = FORMATS[fmt]
    frames = math.ceil((config["lead"] + config["duration"] + tail(config)) * fps)
    errors: list[str] = []
    with sync_playwright() as p:
        # The stage reads the app's font from assets/, which a file: page may only do with this off.
        browser = p.firefox.launch(firefox_user_prefs={"security.fileuri.strict_origin_policy": False})
        page = browser.new_page(viewport={"width": width, "height": height})
        page.on("pageerror", lambda err: errors.append(str(err)))
        page.goto((HERE / "stage.html").as_uri())
        for script in sorted((narrator / "grandma").glob("*.js")):
            page.add_script_tag(path=str(script))
        page.evaluate("config => setup(config)", {**config, "format": fmt})
        if still is not None:
            # The springs need a run-up: a second of her clock before the moment itself.
            for n in range(fps + 1):
                page.evaluate("t => frame(t)", max(0.0, still - 1 + n / fps))
            out.write_bytes(page.screenshot(type="png"))
        else:
            ffmpeg = subprocess.Popen(
                ["ffmpeg", "-v", "error", "-y", "-f", "image2pipe", "-framerate", str(fps), "-c:v", "png", "-i", "-",
                 "-i", str(audio), "-af", sound(config["lead"], playbacks(config)), "-ar", "48000", "-t", f"{frames / fps:.3f}",
                 "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18", "-c:a", "aac", "-b:a", "192k",
                 "-movflags", "+faststart", str(out)], stdin=subprocess.PIPE)
            for n in range(frames):
                page.evaluate("t => frame(t)", n / fps)
                ffmpeg.stdin.write(page.screenshot(type="png"))
                if n % (fps * 5) == 0:
                    print(f"  frame {n} of {frames}", flush=True)
            ffmpeg.stdin.close()
            if ffmpeg.wait():
                sys.exit("ffmpeg failed")
        browser.close()
    if errors:
        sys.exit("the stage reported errors:\n  " + "\n  ".join(errors))


def api_key() -> None:
    """Puts the key from the repository's .env into the environment, where narrate.py looks for it."""
    env = above(".env")
    if not os.environ.get(KEY) and env:
        match = re.search(rf"^{KEY}=(.*)$", env.read_text(), re.M)
        if match:
            os.environ[KEY] = match.group(1).strip().strip("\"'")


def main() -> int:
    ap = argparse.ArgumentParser(description="A brief becomes a short avatar video.")
    ap.add_argument("brief", type=Path)
    ap.add_argument("--format", choices=sorted(FORMATS), default="vertical")
    ap.add_argument("--placeholder", action="store_true", help="tones in place of a voice, no key needed")
    ap.add_argument("--still", type=float, metavar="SECONDS", help="save one PNG of that moment instead of the video")
    ap.add_argument("--fps", type=int, default=30)
    ap.add_argument("--out", type=Path, default=OUT)
    args = ap.parse_args()

    course, narrate, analyse, found = elearning()
    brief = json.loads(args.brief.read_text())
    wrong = problems(brief, course.MOODS, course.GESTURES)
    if wrong:
        sys.exit(f"{args.brief}:\n  " + "\n  ".join(wrong))
    folder = args.out / brief["id"]
    seg = segment(brief)

    voice = narrate.PLACEHOLDER_VOICE if args.placeholder else brief.get("voice")
    if not voice:
        sys.exit("the brief names no voice")
    api_key()
    method = lip_method(args.placeholder, analyse.rhubarb())           # before the voice is paid for
    key = None if args.placeholder else narrate.api_key()
    if not args.placeholder and not key:
        sys.exit(f"{KEY} is not set (environment or .env); --placeholder needs none")
    spoken = narrate.narrate(seg, voice, folder, key)
    print(f"voice: {spoken} ({voice['name']})")
    if spoken == "kept" and analysed(folder, brief, method):
        print("lip sync: kept")
    else:
        print(f"lip sync: {analyse.analyse(seg, folder, method, brief.get('language', 'en'))}")

    timing = json.loads((folder / f"{brief['id']}.timing.json").read_text())
    lips = json.loads((folder / f"{brief['id']}.lipsync.json").read_text())
    pictures = [b["ui"] for b in brief["beats"] if b.get("ui")]
    pictures += [logo["image"] for b in brief["beats"] for logo in b.get("logos", [])]
    screens = {ref: screen(ref, args.brief.parent, folder / "ui") for ref in pictures}
    alignment = json.loads((folder / f"{brief['id']}.alignment.json").read_text())
    lines = captions(alignment["text"], lambda i: analyse.char_time(alignment, i))
    dictated, at = {}, 0
    for beat in brief["beats"]:
        words, at = dictation(alignment["text"], beat["say"], lambda i: analyse.char_time(alignment, i), at)
        if beat.get("dictate"):
            if not words:
                sys.exit(f"beat {beat['id']}: the take does not hold its words as the brief has them")
            dictated[beat["id"]] = words
    def drawn(run: dict) -> list[str]:
        return pictures_of(run, folder / "ui", STORIES / f"{brief.get('story', brief['id'])}.json")

    # Tones are not her take: their timings fit no pictures drawn for it, so a placeholder's screens stay still.
    config = stage_config(brief, timing, lips, screens, lines, dictated, None if args.placeholder else drawn)
    name = f"{brief['id']}_{args.format}"
    out = folder / (f"{name}_{args.still:g}s.png" if args.still is not None else f"{name}.mp4")
    render(config, args.format, folder / timing["audio"], out, found / "narrator", args.fps, args.still)
    print(f"OK: {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
