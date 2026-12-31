#!/usr/bin/env python3
"""Score a model's answers against the notes, and compare two models.

python3 -m tool.small_model.score run NOTES ANSWERS --model NAME --out RESULT.json [--rulings FILE]
python3 -m tool.small_model.score compare RESULT_A.json RESULT_B.json

ANSWERS has one line per note: {"id": "...", "answer": "the model's raw reply"}.
A note passes only when every field is right and nothing was added. Doubtful
wordings do not count as right; they are listed in the result file. To settle
one, copy its line into the rulings file with "ok": true or false.
"""

import argparse
import math
import sys
from datetime import date
from pathlib import Path

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent.parent))

from tool.lotti_gym import atomic_json, file_hash, read_json
from tool.small_model.language import LANGUAGES, details, judge_wording, resolve_date
from tool.small_model.notes import FIELDS, InvalidAnswer, parse_answer, private_path, read_lines

ORDER = ("right", "doubtful", "wrong")


def worst(verdicts):
    return max(verdicts, key=ORDER.index, default="right")


def whole_minutes(value):
    """The app takes 90, 90.0 and "90" alike."""
    if isinstance(value, bool):
        return str(value)  # for Python, True is 1
    try:
        number = float(value)
        return int(number) if number == int(number) else value
    except (TypeError, ValueError, OverflowError):
        return value


def valid_items(items):
    return isinstance(items, list) and not any(
        not isinstance(i, dict)
        or not isinstance(i.get("title"), str)
        or not i["title"].strip()
        or not isinstance(i.get("isChecked", False), bool)
        or set(i) - {"title", "isChecked"}
        for i in items
    )


def _match(verdicts, wanted, free, level):
    """Pair as many expected steps as possible with answered ones at this level."""
    owner = {}

    def place(e, seen):
        for a in free:
            if verdicts[e][a] == level and a not in seen:
                seen.add(a)
                if a not in owner or place(owner[a], seen):
                    owner[a] = e
                    return True
        return False

    for e in wanted:
        place(e, set())
    return {e: a for a, e in owner.items()}


def _shelved(note):
    """Words that only the ideas the speaker put off use."""
    language, expected = note["language"], note["expected"]
    kept = [w for t in [expected["title"], *(i["title"] for i in expected["items"])] for one in t for w in details(one, language)]
    return [w for idea in note["leaveOut"] for w in details(idea, language) if w not in kept]


def _score_items(note, items):
    """Verdict on the checklist, and its doubtful pairs as (expected, said)."""
    language, expected = note["language"], note["expected"]["items"]
    if not valid_items(items):
        return "wrong", []
    shelved, own = _shelved(note), [details(i["title"][0], language) for i in expected]
    title = details(note["expected"]["title"][0], language)

    def judge(e, item, elsewhere):
        if expected[e]["isChecked"] != item.get("isChecked", False):
            return "wrong"
        return judge_wording(expected[e]["title"], item["title"], note["transcript"], language, shelved, elsewhere)

    verdicts = []
    for e in range(len(expected)):
        others = [w for o, step in enumerate(own) if o != e for w in step if w not in own[e] and w not in title]
        verdicts.append([judge(e, item, others) for item in items])
    pairs = _match(verdicts, range(len(expected)), range(len(items)), "right")
    left = [e for e in range(len(expected)) if e not in pairs]
    free = [a for a in range(len(items)) if a not in pairs.values()]
    unsure = _match(verdicts, left, free, "doubtful")
    if len(pairs) + len(unsure) < len(items):
        return "wrong", []  # a step nobody asked for
    doubtful = [(expected[e]["title"][0], items[a]["title"]) for e, a in unsure.items()]
    for e in left:
        if e in unsure:
            continue
        # Two steps folded into one line may still be fair; a dropped step is not.
        merged = next((i for i in items if judge(e, i, ()) == "right"), None)
        if merged is None:
            return "wrong", []
        doubtful.append((expected[e]["title"][0], merged["title"]))
    owner = pairs | unsure
    placed = [owner[e] for e in sorted(owner)]
    if placed != sorted(placed):
        # "First ... then" makes the order matter, a shopping list does not.
        doubtful.append((" / ".join(i["title"][0] for i in expected), " / ".join(i["title"] for i in items)))
    return ("doubtful" if doubtful else "right"), doubtful


def score_note(note, reply, rulings=None):
    """Verdict per field. Code alone decides; `rulings` settles doubtful wordings."""
    rulings = rulings or {}
    try:
        answer = parse_answer(reply)
    except InvalidAnswer as error:
        return {"fields": dict.fromkeys(FIELDS, "wrong"), "doubtful": [], "problem": str(error)}
    expected, language = note["expected"], note["language"]
    title = answer["title"]
    if not isinstance(title, str) or not title.strip():
        fields = {"title": "wrong"}
    else:
        fields = {"title": judge_wording(expected["title"], title, note["transcript"], language, _shelved(note))}
    open_pairs = [("title", expected["title"][0], title)] if fields["title"] == "doubtful" else []
    fields["items"], pairs = _score_items(note, answer["items"])
    open_pairs += [("items", wanted, said) for wanted, said in pairs]
    due = answer["dueDate"]
    # A form that names no day is wrong, also where no date is expected.
    due = due and str(resolve_date(due, date.fromisoformat(note["today"])))
    fields["dueDate"] = "right" if due == expected["dueDate"] else "wrong"
    fields["priority"] = "right" if answer["priority"] == expected["priority"] else "wrong"
    fields["minutes"] = "right" if whole_minutes(answer["minutes"]) == expected["minutes"] else "wrong"

    doubtful = []
    for field in ("title", "items"):
        if fields[field] != "doubtful":
            continue
        ruled = {pair: rulings.get((note["id"], *pair)) for pair in open_pairs if pair[0] == field}
        if False in ruled.values():
            fields[field] = "wrong"
        elif all(ruled.values()):
            fields[field] = "right"
        else:
            doubtful += [
                {"id": note["id"], "field": f, "expected": e, "said": s}
                for (f, e, s), ok in ruled.items() if ok is None
            ]
    return {"fields": fields, "doubtful": doubtful}


def evaluate(notes, answers, model, rulings=()):
    """Score every note once; a missing or repeated answer stops the run."""
    replies = {row["id"]: row["answer"] for row in answers}
    ids = [note["id"] for note in notes]
    if not ids or len(set(ids)) != len(ids) or len(replies) != len(answers) or set(replies) != set(ids):
        raise ValueError("Notes and answers must hold the same ids, each exactly once")
    settled = {(r["id"], r["field"], r["expected"], r["said"]): r["ok"] for r in rulings}
    if any(not isinstance(ok, bool) for ok in settled.values()):
        raise ValueError('A ruling needs "ok": true or false')
    scored, doubtful, failures = {}, [], []
    for note in notes:
        result = score_note(note, replies[note["id"]], settled)
        verdict = worst(result["fields"].values())
        scored[note["id"]] = {"language": note["language"], "note": verdict, **result["fields"]}
        doubtful += result["doubtful"]
        if verdict == "wrong":
            wrong = [f for f, v in result["fields"].items() if v == "wrong"]
            failures.append({"id": note["id"], "wrong": wrong, "expected": note["expected"], "answer": replies[note["id"]]})
    return {"model": model, "notes": scored, "doubtful": doubtful, "failures": failures}


def interval(passed, total):
    """95% Wilson interval of a pass rate, in points."""
    z, rate = 1.96, passed / total
    middle = rate + z * z / (2 * total)
    spread = z * math.sqrt(rate * (1 - rate) / total + z * z / (4 * total * total))
    return tuple(100 * (middle + sign * spread) / (1 + z * z / total) for sign in (-1, 1))


def difference(better, worse, total):
    """Points gained on the same notes, with a 95% range.

    `better` and `worse` count the notes only one of the two got right. Half a
    note is added to each outcome (Agresti and Min, 2005), so two models that
    never disagree on 20 notes still get an honest range.
    """
    up, down, count = better + 0.5, worse + 0.5, total + 2
    middle = (up - down) / count
    spread = 1.96 * math.sqrt((up + down) - (up - down) ** 2 / count) / count
    return {
        "points": 100 * (better - worse) / total,
        "low": 100 * max(-1, middle - spread),
        "high": 100 * min(1, middle + spread),
    }


def compare(old, new):
    """How many points `new` gains over `old`, overall and per language and field."""
    if old["notesHash"] != new["notesHash"] or old["notes"].keys() != new["notes"].keys():
        raise ValueError("The two results are not from the same notes")
    rows = {}
    for language in ("all", *LANGUAGES):
        ids = [i for i, row in new["notes"].items() if language in ("all", row["language"])]
        for field in ("note", *FIELDS) if ids else ():
            before, after = ([r["notes"][i][field] == "right" for i in ids] for r in (old, new))
            gained = sum(a and not b for a, b in zip(after, before))
            lost = sum(b and not a for a, b in zip(after, before))
            rows[language, field] = difference(gained, lost, len(ids))
    return rows


def table(result):
    """Pass rates per language and field. Holds no note text, so it is safe to show."""
    lines = [f"{'':8}{'notes':>6}{'all right':>22}" + "".join(f"{f:>10}" for f in FIELDS) + f"{'doubtful':>10}"]
    for language in ("all", *LANGUAGES):
        rows = [r for r in result["notes"].values() if language in ("all", r["language"])]
        if not rows:
            continue
        passed = sum(r["note"] == "right" for r in rows)
        low, high = interval(passed, len(rows))
        rates = [100 * sum(r[f] == "right" for r in rows) / len(rows) for f in FIELDS]
        unsure = sum(r["note"] == "doubtful" for r in rows)
        whole = f"{100 * passed / len(rows):.1f} ({low:.1f}-{high:.1f})"
        lines.append(f"{language:8}{len(rows):>6}{whole:>22}" + "".join(f"{r:>10.1f}" for r in rates) + f"{unsure:>10}")
    return "\n".join(lines)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest="command", required=True)
    run = commands.add_parser("run")
    run.add_argument("notes", type=Path)
    run.add_argument("answers", type=Path)
    run.add_argument("--model", required=True)
    run.add_argument("--out", type=Path, required=True)
    run.add_argument("--rulings", type=Path)
    pair = commands.add_parser("compare")
    pair.add_argument("old", type=Path)
    pair.add_argument("new", type=Path)
    args = parser.parse_args(argv)
    if args.command == "run":
        out = private_path(args.out)  # it quotes the notes
        rulings = read_lines(args.rulings) if args.rulings else []
        result = evaluate(read_lines(args.notes), read_lines(args.answers), args.model, rulings)
        atomic_json(out, result | {"notesHash": file_hash(args.notes)})
        print(table(result))
        print(f"{len(result['doubtful'])} doubtful wordings to judge, in {out}")
    else:
        old, new = read_json(args.old), read_json(args.new)
        print(f"{new['model']} against {old['model']}, in points with a 95% range:")
        for (language, field), row in compare(old, new).items():
            print(f"{language:4}{field:10}{row['points']:+7.1f}  ({row['low']:+.1f} to {row['high']:+.1f})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
