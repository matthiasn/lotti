"""Records the four-world tour as an MP4, frame by frame, so it is smooth on any machine.

uv run --with playwright tools/social_clips/worlds/render.py [--format landscape] [--world 2]
"""

import argparse
import base64
import functools
import http.server
import subprocess
import sys
import threading
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from social_clips import FORMATS, OUT  # noqa: E402

FRAME = """([t, samples, fps]) => {
  renderAt(t, { samples, fps });
  return document.querySelector('canvas').toDataURL('image/jpeg', 0.98);
}"""


class Quiet(http.server.SimpleHTTPRequestHandler):
    # Windows and some Linux installs map .js to text/plain, which modules refuse.
    extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map, ".js": "text/javascript"}

    def log_message(self, *args) -> None:
        pass


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--format", choices=sorted(FORMATS), default="vertical")
    ap.add_argument("--world", type=int, help="only this world and its way out, instead of the whole tour")
    ap.add_argument("--fps", type=int, default=30)
    ap.add_argument("--samples", type=int, default=4, help="moments per frame: motion blur; 1 is crisp and fastest")
    ap.add_argument("--still", type=float, metavar="SECONDS", help="save one JPEG of that second of the tour")
    ap.add_argument("--out", type=Path, default=OUT / "worlds")
    args = ap.parse_args()
    from playwright.sync_api import sync_playwright

    width, height = FORMATS[args.format]
    args.out.mkdir(parents=True, exist_ok=True)
    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Quiet, directory=str(HERE)))
    threading.Thread(target=server.serve_forever, daemon=True).start()
    errors: list[str] = []
    with sync_playwright() as p:
        # A real window: Firefox offers no WebGL 2 when headless.
        browser = p.firefox.launch(headless=False, firefox_user_prefs={"webgl.force-enabled": True})
        page = browser.new_page(viewport={"width": width, "height": height})
        page.on("pageerror", lambda err: errors.append(str(err)))
        page.on("console", lambda m: errors.append(m.text[:400]) if m.type == "error" else None)
        page.goto(f"http://127.0.0.1:{server.server_port}/index.html?capture")
        try:
            page.wait_for_selector("body[data-ready]", timeout=120_000)
        except Exception:
            sys.exit("the worlds did not load:\n  " + "\n  ".join(errors or ["no error was reported"]))
        tour = page.evaluate("tour")
        if args.world is not None and not 1 <= args.world <= len(tour["worlds"]):
            sys.exit(f"--world is 1 to {len(tour['worlds'])}: {', '.join(tour['worlds'])}")

        def picture(seconds: float) -> bytes:
            url = page.evaluate(FRAME, [seconds, args.samples, args.fps])
            return base64.b64decode(url.split(",", 1)[1])

        if args.still is not None:
            out = args.out / f"worlds_{args.format}_{args.still:g}s.jpg"
            out.write_bytes(picture(args.still))
        else:
            each = tour["seconds"] / len(tour["worlds"])
            start, length = (each * (args.world - 1), each) if args.world else (0, tour["seconds"])
            name = f"world_{args.world}" if args.world else "four_worlds"
            out = args.out / f"{name}_{args.format}.mp4"
            frames = round(length * args.fps)
            ffmpeg = subprocess.Popen(
                ["ffmpeg", "-v", "error", "-y", "-f", "image2pipe", "-framerate", str(args.fps), "-c:v", "mjpeg", "-i", "-",
                 # JPEG is full range; say what the file holds, or players wash it out.
                 "-vf", "scale=in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709,format=yuv420p",
                 "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709",
                 "-c:v", "libx264", "-preset", "slow", "-crf", "17", "-movflags", "+faststart", str(out)],
                stdin=subprocess.PIPE)
            for n in range(frames):
                ffmpeg.stdin.write(picture(start + n / args.fps))
                if n % (args.fps * 5) == 0:
                    print(f"  frame {n} of {frames}", flush=True)
            ffmpeg.stdin.close()
            if ffmpeg.wait():
                sys.exit("ffmpeg failed")
        browser.close()
    if errors:
        sys.exit("the page reported errors:\n  " + "\n  ".join(errors))
    print(out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
