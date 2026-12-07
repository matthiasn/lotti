#!/usr/bin/env python3
"""A brief becomes a short avatar video for social media.

    uv run --with playwright tools/social_clips/social_clips.py tools/social_clips/briefs/walk_in_the_park.json
    ... --format square            # vertical (default), square or landscape
    ... --placeholder              # tones in place of a voice: no key, no network call to ElevenLabs
    ... --still 12.5               # one PNG of that second of the video, to judge a layout

The brief is a list of beats: what Lotti the grandmother says, whether she
fills the frame or stands beside a Lotti screen, her mood, a gesture, and the
part of the screen she is talking about.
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
SCENES = ("park", "home")
VOICES = ("user", "agent")      # whose doing a ring points out: teal for the user's hand, violet for the agent's
LEAD_IN = 0.4       # seconds of picture before the first word
TAIL = 0.8          # and after the last
END_CARD = 3.2      # or this long, when the brief has an end card
CAPTION = 46        # characters a caption holds: two lines at the size the stage sets it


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
    end = brief.get("end")
    if end is not None and not (isinstance(end, dict) and isinstance(end.get("title"), str) and end["title"].strip()):
        out.append("end: a card with at least a title")
    seen = set()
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
    return out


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


def stage_config(brief: dict, timing: dict, lips: dict, screens: dict[str, str], lines: list[dict]) -> dict:
    """What stage.html needs: every beat with the moment it starts, the mouth shapes, the captions, the end card."""
    starts = {cue["step"]: cue["t"] for cue in timing["cues"]}
    beats = [{**{k: v for k, v in b.items() if k != "say"}, "t": starts[b["id"]], "ui": screens.get(b.get("ui")),
              "logos": [{**logo, "image": screens[logo["image"]]} for logo in b.get("logos", [])]}
             for b in brief["beats"]]
    return {"lead": LEAD_IN, "duration": timing["duration"], "beats": beats,
            "visemes": lips["visemes"], "captions": lines, "end": brief.get("end")}


def render(config: dict, fmt: str, audio: Path, out: Path, narrator: Path, fps: int, still: float | None) -> None:
    """Steps the stage through the video and hands every frame to ffmpeg; with `still`, saves that one moment."""
    from playwright.sync_api import sync_playwright

    width, height = FORMATS[fmt]
    frames = math.ceil((config["lead"] + config["duration"] + (END_CARD if config["end"] else TAIL)) * fps)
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
                 "-i", str(audio), "-af", f"adelay={round(config['lead'] * 1000)}:all=1,apad", "-t", f"{frames / fps:.3f}",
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
    key = None if args.placeholder else narrate.api_key()
    if not args.placeholder and not key:
        sys.exit(f"{KEY} is not set (environment or .env); --placeholder needs none")
    print(f"voice: {narrate.narrate(seg, voice, folder, key)} ({voice['name']})")
    print(f"lip sync: {analyse.analyse(seg, folder, language=brief.get('language', 'en'))}")

    timing = json.loads((folder / f"{brief['id']}.timing.json").read_text())
    lips = json.loads((folder / f"{brief['id']}.lipsync.json").read_text())
    pictures = [b["ui"] for b in brief["beats"] if b.get("ui")]
    pictures += [logo["image"] for b in brief["beats"] for logo in b.get("logos", [])]
    screens = {ref: screen(ref, args.brief.parent, folder / "ui") for ref in pictures}
    alignment = json.loads((folder / f"{brief['id']}.alignment.json").read_text())
    lines = captions(alignment["text"], lambda i: analyse.char_time(alignment, i))
    config = stage_config(brief, timing, lips, screens, lines)
    name = f"{brief['id']}_{args.format}"
    out = folder / (f"{name}_{args.still:g}s.png" if args.still is not None else f"{name}.mp4")
    render(config, args.format, folder / timing["audio"], out, found / "narrator", args.fps, args.still)
    print(f"OK: {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
