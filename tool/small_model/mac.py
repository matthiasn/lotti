#!/usr/bin/env python3
"""Train on an Apple silicon Mac with Apple's mlx-lm. Run these on the Mac yourself.

python3 -m tool.small_model.mac speed --model FOLDER
python3 -m tool.small_model.mac train --model FOLDER --notes TRAIN.jsonl --count 2000 --out FOLDER --step NAME --costs LOG

FOLDER is a model already on the disk. Nothing is downloaded: a name that is
not a folder is refused, because mlx-lm would fetch it without asking.
"""

import argparse
import json
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent.parent))

from tool.lotti_gym import positive
from tool.small_model.check import SAMPLES
from tool.small_model.costs import log_cost
from tool.small_model.notes import append_lines, messages, private_path, read_lines, training_answer

BATCH = 4
PASSES = 3
SPEED_STEPS = 60
TUNING_NOTES = 500

# mlx-lm 0.28 logs "Tokens/sec 250.1, Trained Tokens 1234"; 0.32 a table row "10  2.100 ▼  250  1.2k".
_LINE = re.compile(r"Iter \d+: Train.*Tokens/sec ([\d.]+), Trained Tokens (\d+)")
_ROW = re.compile(r"^\s*\d+\s+[\d.]+ [▲▼]\s+([\d,]+)\s+([\d.]+)k\s*$")


# The tuning loss, as "Iter 200: Val loss 0.147, ..." or as a table row "200  val 0.147  79.28s".
_TUNING = re.compile(r"^\s*(?:Iter )?(\d+):?\s+[Vv]al (?:loss )?([\d.]*\d)", re.M)
STATES = 5


def command(model, data, adapters, steps, *, seed=0, mask=True):
    """The speed test runs exactly what training runs, except for the mask."""
    return [
        sys.executable, "-m", "mlx_lm", "lora", "--train", "--model", str(model), "--data", str(data),
        "--adapter-path", str(adapters), "--iters", str(steps), "--batch-size", str(BATCH),
        "--num-layers", "-1", "--learning-rate", "1e-4", "--seed", str(seed),
        *(["--mask-prompt"] if mask else []),
    ]


def pick_state(out, log, steps, every):
    """Copy the saved state with the lowest tuning loss to out/best; the later one on a tie. Returns its step.

    The loss can jump at any step, so the end of a run is not always its best.
    """
    losses = {int(step): float(loss) for step, loss in _TUNING.findall(re.sub(r"\x1b\[[\d;]*m", "", log))}
    saved = [step for step in losses if step == steps or step % every == 0]
    if not saved:
        raise ValueError(f"No tuning loss in the training log; every saved state is in {out / 'adapters'}")
    best = min(saved, key=lambda step: (losses[step], -step))
    (out / "best").mkdir()
    shutil.copy(out / "adapters/adapter_config.json", out / "best")
    shutil.copy(out / "adapters" / ("adapters.safetensors" if best == steps else f"{best:07d}_adapters.safetensors"), out / "best/adapters.safetensors")
    return best


def example(note):
    """One training example: what the model will be sent, and the answer it should give."""
    return {"messages": [*messages(note), {"role": "assistant", "content": training_answer(note)}]}


def read_speed(log):
    """(median tokens per second, tokens trained in all) from mlx-lm's log."""
    found = []
    for line in re.sub(r"\x1b\[[\d;]*m", "", log).splitlines():
        if match := _LINE.search(line):
            found.append((float(match[1]), int(match[2])))
        elif match := _ROW.match(line):
            found.append((float(match[1].replace(",", "")), round(float(match[2]) * 1000)))
    if len(found) < 2:
        raise ValueError("No speed in the training log; this mlx-lm version may log it differently")
    # The first report includes compiling the model.
    speeds = sorted(speed for speed, _ in found[1:])
    return speeds[len(speeds) // 2], found[-1][1]


def model_folder(value):
    folder = Path(value).expanduser().resolve()
    if not (folder / "config.json").is_file():
        raise argparse.ArgumentTypeError(f"{value} is not a model folder on this disk")
    return folder


def run(arguments):
    """Run mlx-lm, show its output as it comes, and return it."""
    lines = []
    with subprocess.Popen(arguments, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8") as process:
        for line in process.stdout:
            print(line, end="", flush=True)
            lines.append(line)
    if process.returncode:
        raise SystemExit(f"mlx-lm stopped with exit code {process.returncode}")
    return "".join(lines)


def speed(args):
    with tempfile.TemporaryDirectory() as folder:
        # The public samples are about as long as the real notes.
        rows = [example(note) for note in read_lines(SAMPLES)]
        for name in ("train.jsonl", "valid.jsonl"):
            append_lines(Path(folder) / name, rows)
        # Unmasked: with a mask, mlx-lm counts the answer's tokens only, though
        # it computes them all, and the speed would look about ten times too low.
        log = run(command(args.model, folder, Path(folder) / "adapters", SPEED_STEPS, mask=False))
    tokens_per_second, trained = read_speed(log)
    hours = 1000 * PASSES * trained / (SPEED_STEPS * BATCH) / tokens_per_second / 3600
    print(f"\n{tokens_per_second:.0f} tokens per second: about {hours:.1f} hours for every 1,000 training notes")


def train(args):
    out = private_path(args.out)
    if out.exists():
        raise ValueError(f"{out} exists; choose a new folder")
    private_path(args.costs)
    notes = read_lines(args.notes)
    if any(note["split"] != "train" for note in notes):
        raise ValueError("Only training notes may be trained on")
    if len(notes) < args.count + TUNING_NOTES:
        raise ValueError(f"{args.count} notes to train on and {TUNING_NOTES} for tuning are needed, found {len(notes)}")
    # The smaller runs use the first part of the larger ones, and all tune on the same notes.
    append_lines(out / "data/train.jsonl", [example(n) for n in notes[: args.count]])
    append_lines(out / "data/valid.jsonl", [example(n) for n in notes[-TUNING_NOTES:]])
    steps = args.count * PASSES // BATCH
    every = max(1, steps // STATES)
    clock = time.monotonic()
    try:
        log = run([
            *command(args.model, out / "data", out / "adapters", steps, seed=args.seed),
            # Each saved state is judged on all tuning notes: on a sample of them, chance decides.
            "--save-every", str(every), "--steps-per-eval", str(every), "--val-batches", "-1",
        ])
    finally:
        # A failed run used the machine as well.
        hours = (time.monotonic() - clock) / 3600
        log_cost(args.costs, args.step, gpu_hours=f"{hours:.4f}", note=f"{args.model.name}, {args.count} notes, seed {args.seed}")
    best = pick_state(out, log, steps, every)
    serve = [sys.executable, "-m", "mlx_lm", "server", "--model", str(args.model), "--adapter-path", str(out / "best"),
             "--chat-template-args", json.dumps({"enable_thinking": False})]
    print(f"\n{hours:.1f} hours. Kept as the best: step {best} of {steps}. To try it:\n  {shlex.join(serve)}")


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("speed").set_defaults(run=speed)
    commands.add_parser("train").set_defaults(run=train)
    for name in ("speed", "train"):
        commands.choices[name].add_argument("--model", type=model_folder, required=True)
    training = commands.choices["train"]
    training.add_argument("--notes", type=Path, required=True)
    training.add_argument("--count", type=positive, required=True)
    training.add_argument("--out", type=Path, required=True)
    training.add_argument("--seed", type=int, default=0)
    training.add_argument("--costs", type=Path, required=True)
    training.add_argument("--step", required=True)
    args = parser.parse_args(argv)
    args.run(args)
    return 0


if __name__ == "__main__":
    sys.exit(main())
