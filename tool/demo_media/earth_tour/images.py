"""Draw and publish the photos of the demo world's Earth tour.

    images.py draw    --out DIR [--only SLUG ...]   # Gemini -> DIR/*.webp
    images.py publish --out DIR                     # DIR/*.webp -> R2 + digest map

``draw`` renders the cast of ``shots.json`` first and hands those portraits to
every shot as reference, so the characters look the same on every photo. A file
that exists is kept: delete one to draw it again. ``publish`` never overwrites
an object: a photo that changed after publishing needs a new version prefix.
Then run ``make demo_media_thumb_hashes``.

Reads GEMINI_KEY and the R2_* values from ``--env-file``. Needs Pillow and
boto3 (see PR_SCREENSHOT_PYTHON in the Makefile).
"""

from __future__ import annotations

import argparse
import base64
import io
import json
import sys
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tool"))

import pr_screenshot_publish as r2  # noqa: E402

SHOTS = Path(__file__).with_name("shots.json")
DIGESTS = ROOT / "lib/features/demo/media/generated/demo_earth_tour_digests.g.dart"
R2_PREFIX = "demo/earth-tour/v1"
MODEL = "gemini-3.1-flash-image"
URL = f"https://generativelanguage.googleapis.com/v1beta/models/{MODEL}:generateContent"
PHOTO_SIZE = (1280, 720)
PORTRAIT_SIZE = (512, 512)
ATTEMPTS = 5


def cast_in(prompt: str, cast: dict[str, str]) -> list[str]:
    """The characters a shot shows: all of them for a group, or those it names."""
    text = prompt.lower()
    if "five penguins" in text or "the penguins" in text:
        return list(cast)
    return [name for name in cast if name in text]


def shot_prompt(prompt: str, names: list[str], cast: dict[str, str], style: str) -> str:
    if not names:
        return f"{style}\n\nScene: {prompt}"
    who = " ".join(cast[name] for name in names)
    return (
        f"{style}\n\nThe attached portraits show the characters. Keep each one's "
        f"species, colours and accessories exactly. {who}\n\nScene: {prompt}"
    )


def digest_map(folder: Path) -> str:
    """The Dart source mapping each photo's file name to its SHA-256."""
    rows = "".join(
        f"  '{path.name}':\n      '{r2._sha256(path)}',\n"
        for path in sorted(folder.glob("*.webp"))
    )
    return (
        "// GENERATED CODE - DO NOT MODIFY BY HAND\n//\n"
        "// Written by tool/demo_media/earth_tour/images.py publish.\n\n"
        "/// SHA-256 of every published Earth-tour photo, by file name.\n"
        "const Map<String, String> demoEarthTourDigests = <String, String>{\n"
        f"{rows}}};\n"
    )


def _gemini_key(env_path: Path) -> str:
    for line in env_path.read_text(encoding="utf-8").splitlines():
        key, _, value = line.strip().removeprefix("export ").partition("=")
        if key.strip() == "GEMINI_KEY" and value:
            return value.strip().strip("'\"")
    raise SystemExit(f"No GEMINI_KEY in {env_path}")


def _draw(key: str, prompt: str, references: list[Path], ratio: str) -> bytes:
    parts: list[dict[str, Any]] = [
        {
            "inlineData": {
                "mimeType": "image/webp",
                "data": base64.b64encode(path.read_bytes()).decode(),
            }
        }
        for path in references
    ]
    body = {
        "contents": [{"role": "user", "parts": [*parts, {"text": prompt}]}],
        "generationConfig": {
            "responseModalities": ["IMAGE"],
            "imageConfig": {"aspectRatio": ratio, "imageSize": "1K"},
        },
    }
    request = urllib.request.Request(
        URL,
        data=json.dumps(body).encode(),
        headers={"Content-Type": "application/json", "x-goog-api-key": key},
    )
    problem = ""
    for attempt in range(ATTEMPTS):
        if attempt:
            time.sleep(5 * 2**attempt)
        try:
            with urllib.request.urlopen(request, timeout=180) as response:
                answer = json.load(response)
        except urllib.error.HTTPError as error:
            problem = f"HTTP {error.code}: {error.read()[:300]!r}"
            if error.code != 429 and error.code < 500:
                break
            continue
        except OSError as error:
            problem = str(error)
            continue
        for candidate in answer.get("candidates", []):
            for part in candidate.get("content", {}).get("parts", []):
                if "inlineData" in part:
                    return base64.b64decode(part["inlineData"]["data"])
        problem = f"no image in the answer: {json.dumps(answer)[:300]}"
    raise RuntimeError(problem)


def _save(raw: bytes, target: Path, size: tuple[int, int]) -> None:
    from PIL import Image, ImageOps

    image = Image.open(io.BytesIO(raw)).convert("RGB")
    ImageOps.fit(image, size, Image.Resampling.LANCZOS).save(
        target, "WEBP", quality=80, method=6
    )


def draw(out: Path, env_path: Path, only: list[str]) -> int:
    key = _gemini_key(env_path)
    shots = json.loads(SHOTS.read_text(encoding="utf-8"))
    style, cast = shots["style"], shots["cast"]
    out.mkdir(parents=True, exist_ok=True)

    def portrait(name: str) -> Path:
        return out / f"portrait-{name}.webp"

    def run(job: tuple[Path, str, list[Path], str, tuple[int, int]]) -> str | None:
        target, prompt, references, ratio, size = job
        try:
            _save(_draw(key, prompt, references, ratio), target, size)
        except Exception as error:  # One failed photo must not stop the rest.
            return f"{target.name}: {error}"
        print(f"drew {target.name}", flush=True)
        return None

    portraits = [
        (
            portrait(name),
            f"{style}\n\nSquare head-and-shoulders portrait, plain soft pale-blue "
            f"background, looking at the camera. {description}",
            [],
            "1:1",
            PORTRAIT_SIZE,
        )
        for name, description in cast.items()
    ]
    photos = []
    for slug, prompts in shots["events"].items():
        for number, prompt in enumerate(prompts, start=1):
            if only and slug not in only:
                continue
            names = cast_in(prompt, cast)
            photos.append(
                (
                    out / f"{slug}-{number}.webp",
                    shot_prompt(prompt, names, cast, style),
                    [portrait(name) for name in names],
                    "16:9",
                    PHOTO_SIZE,
                )
            )

    failures = []
    for jobs in (portraits, photos):
        with ThreadPoolExecutor(max_workers=6) as pool:
            missing = [job for job in jobs if not job[0].exists()]
            failures += [problem for problem in pool.map(run, missing) if problem]
        if failures:
            break
    print("\n".join(failures) or "all drawn", flush=True)
    return 1 if failures else 0


def expected_names(shots: dict) -> set[str]:
    """The file of every portrait and photo that shots.json asks for."""
    return {f"portrait-{name}.webp" for name in shots["cast"]} | {
        f"{slug}-{number}.webp"
        for slug, prompts in shots["events"].items()
        for number in range(1, len(prompts) + 1)
    }


def publish(out: Path, env_path: Path) -> int:
    # The digest map is replaced as a whole, and the app needs every photo in it.
    shots = json.loads(SHOTS.read_text(encoding="utf-8"))
    missing = expected_names(shots) - {path.name for path in out.glob("*.webp")}
    if missing:
        raise SystemExit(f"not drawn yet: {', '.join(sorted(missing))}")
    values = r2._read_env(env_path)
    client = r2._default_client_factory(values)
    bucket = values["R2_BUCKET_NAME"]
    for path in sorted(out.glob("*.webp")):
        key, digest = f"{R2_PREFIX}/{path.name}", r2._sha256(path)
        existing = r2._existing_sha256(client, bucket=bucket, key=key)
        if existing == digest:
            continue
        if existing is not None:
            raise SystemExit(f"{key} is published with other content")
        client.put_object(
            Bucket=bucket,
            Key=key,
            Body=path.read_bytes(),
            ContentType="image/webp",
            CacheControl=r2.CACHE_CONTROL,
            Metadata={"sha256": digest},
            IfNoneMatch="*",
        )
        print(f"published {key}", flush=True)
    DIGESTS.write_text(digest_map(out), encoding="utf-8")
    print(f"wrote {DIGESTS.relative_to(ROOT)}")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("draw", "publish"))
    parser.add_argument("--out", required=True, type=Path)
    parser.add_argument("--env-file", type=Path, default=Path(".env"))
    parser.add_argument("--only", nargs="*", default=[], metavar="SLUG")
    args = parser.parse_args()
    if args.action == "draw":
        return draw(args.out, args.env_file, args.only)
    return publish(args.out, args.env_file)


if __name__ == "__main__":
    raise SystemExit(main())
