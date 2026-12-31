#!/usr/bin/env python3
"""Judge two models on your own notes without knowing which answer is whose.

python3 -m tool.small_model.blind notes TEXT --out NOTES
python3 -m tool.small_model.blind judge NOTES ANSWERS_A ANSWERS_B --names A B --out CHOICES

TEXT holds the transcripts, each below a line with the date it was spoken:

    2026-02-03
    um so the bike, I need to get the bike ready for spring

Collect the answers of each model to NOTES with tool.small_model.ask. Judging
can stop and go on at any note; the result is shown once all are judged.
"""

import argparse
import random
import re
import sys
from collections import Counter
from datetime import date
from hashlib import sha256
from pathlib import Path

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent.parent))

from tool.small_model.language import resolve_date
from tool.small_model.notes import PRIORITIES, InvalidAnswer, append_lines, parse_answer, private_path, read_lines
from tool.small_model.score import difference, valid_items, whole_minutes

UNUSABLE = "(no usable answer)"
QUESTION = "Better: 1 or 2?  s = equally good, n = neither is usable, q = stop here: "


def own_notes(text):
    """The notes in a text file. An id follows from the note, so an answer never lands on another one."""
    start, *parts = re.split(r"^(\d{4}-\d\d-\d\d)[ \t]*$", text.removeprefix("\ufeff"), flags=re.M)
    if start.strip() or not parts:
        raise ValueError("The text must start with a line that holds only a date, such as 2026-02-03")
    notes = {}
    for today, transcript in zip(parts[::2], parts[1::2], strict=True):
        date.fromisoformat(today)
        transcript = " ".join(transcript.split())
        if not transcript:
            raise ValueError(f"No text below {today}")
        key = "own-" + sha256(f"{today}\n{transcript}".encode()).hexdigest()[:12]
        if key in notes:
            raise ValueError(f"A note of {today} is there twice")
        notes[key] = {"id": key, "split": "own", "today": today, "transcript": transcript}
    return list(notes.values())


def _plain(text):
    """One line, without the control characters a reply could steer the terminal with."""
    return "".join(c for c in " ".join(text.split()) if c.isprintable())


def readable(reply, today):
    """An answer as a person reads it. Two answers that mean the same look the same, so the form gives nothing away."""
    try:
        answer = parse_answer(reply)
    except InvalidAnswer:
        return UNUSABLE
    title, minutes = answer["title"], whole_minutes(answer["minutes"])
    if not isinstance(title, str) or not title.strip() or not valid_items(answer["items"]):
        return UNUSABLE
    lines = [_plain(title), *(f"  [{'x' if i.get('isChecked') else ' '}] {_plain(i['title'])}" for i in answer["items"])]
    due, priority = resolve_date(answer["dueDate"], today), answer["priority"]
    if due is None and answer["dueDate"] is not None:
        return UNUSABLE
    if priority not in (None, *PRIORITIES) or not (minutes is None or type(minutes) is int and 1 <= minutes <= 1440):
        return UNUSABLE
    lines += [f"  due {'Mon Tue Wed Thu Fri Sat Sun'.split()[due.weekday()]} {due}"] if due else []
    lines += [f"  priority {priority}"] if priority else []
    lines += [f"  {minutes} minutes"] if minutes is not None else []
    return "\n".join(lines)


def judge(notes, answers, out, ask=input, show=print, rng=random):
    """Ask for a choice on every note that has none; returns all choices, or None when stopped before the end."""
    names = list(answers)
    ids = [note["id"] for note in notes]
    replies = {name: {row["id"]: row["answer"] for row in rows} for name, rows in answers.items()}
    if len(names) != 2 or not ids or len(set(ids)) != len(ids) or any(set(r) != set(ids) for r in replies.values()):
        raise ValueError("Two names are needed, and answers of both to exactly these notes")
    if any(note["split"] == "sealed" for note in notes):
        raise ValueError("Sealed notes stay unread")
    done = {row["id"]: row for row in read_lines(out)} if out.exists() else {}
    if any(row["answers"] != {name: replies[name].get(key) for name in names} for key, row in done.items()):
        raise ValueError(f"{out} holds choices on other answers; choose a new file")
    for number, note in enumerate(notes, 1):
        key = note["id"]
        if key in done:
            continue
        order = rng.sample(names, 2)
        texts = [readable(replies[name][key], date.fromisoformat(note["today"])) for name in order]
        if texts[0] == texts[1]:
            better = "neither" if texts[0] == UNUSABLE else "same"
        else:
            show(f"\n{'=' * 72}\nNote {number} of {len(notes)}, spoken on {note['today']}\n\n{note['transcript']}")
            for place, text in enumerate(texts, 1):
                show(f"\n--- {place} ---\n{text}")
            choices = {"1": order[0], "2": order[1], "s": "same", "n": "neither"}
            while (typed := ask("\n" + QUESTION).strip().lower()) not in choices:
                if typed == "q":
                    return None
            better = choices[typed]
        done[key] = {"id": key, "better": better, "answers": {name: replies[name][key] for name in names}}
        append_lines(out, [done[key]])
    return list(done.values())


def summary(choices, old, new):
    count = Counter(row["better"] for row in choices)
    row = difference(count[new], count[old], len(choices))
    return "\n".join([
        f"{len(choices)} notes judged",
        f"{new} better: {count[new]}",
        f"{old} better: {count[old]}",
        f"equally good: {count['same']}",
        f"neither usable: {count['neither']}",
        f"{new} against {old}: {row['points']:+.1f} points ({row['low']:+.1f} to {row['high']:+.1f}, 95% range)",
    ])


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest="command", required=True)
    make = commands.add_parser("notes")
    make.add_argument("text", type=Path)
    make.add_argument("--out", type=Path, required=True)
    pair = commands.add_parser("judge")
    pair.add_argument("notes", type=Path)
    pair.add_argument("old", type=Path)
    pair.add_argument("new", type=Path)
    pair.add_argument("--names", nargs=2, required=True, metavar=("OLD", "NEW"))
    pair.add_argument("--out", type=Path, required=True)
    args = parser.parse_args(argv)
    out = private_path(args.out)
    if args.command == "notes":
        if out.exists():
            raise ValueError(f"{out} exists; choose a new file")
        notes = own_notes(private_path(args.text).read_text(encoding="utf-8"))
        append_lines(out, notes)
        print(f"{len(notes)} notes in {out}")
        return 0
    if {"same", "neither"} & set(args.names):
        raise ValueError("A model cannot be called same or neither")
    old, new = args.names
    try:
        choices = judge(read_lines(args.notes), {old: read_lines(args.old), new: read_lines(args.new)}, out)
    except (EOFError, KeyboardInterrupt):
        choices = None
    print(summary(choices, old, new) if choices else f"\nStopped. Your choices are in {out}; the same command goes on from here.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
