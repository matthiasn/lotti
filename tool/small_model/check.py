#!/usr/bin/env python3
"""Reject notes whose transcript does not carry the expected answer, and notes that repeat others.

python3 -m tool.small_model.check NOTES --out ACCEPTED --rejects REJECTED [--against OTHER_NOTES ...]

Notes are always compared with the LottiGym exercises and the public sample
notes too. Check the sealed notes first, then the training notes with
--against the accepted sealed ones. Only counts are printed: sealed notes stay
unread.
"""

import argparse
import re
import sys
from collections import Counter, defaultdict
from datetime import date
from pathlib import Path

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent.parent))

from tool.lotti_gym import ROOT
from tool.small_model.language import (
    LANGUAGES,
    WEEKDAYS,
    action_group,
    details,
    find_dates,
    find_minutes,
    find_priorities,
    looks_like,
    negated,
    same_verb,
    same_word,
    supported,
    unexplained_actions,
    words,
)
from tool.small_model.notes import (
    FIELDS,
    MAX_ANSWER_TOKENS,
    MAX_INPUT_TOKENS,
    PRIORITIES,
    SPLITS,
    answer_text,
    append_lines,
    estimate_tokens,
    messages,
    private_path,
    read_lines,
)
from tool.small_model.score import score_note

SAMPLES = Path(__file__).with_name("sample_notes.jsonl")
# Neither puts a condition on what the model's output is used for.
TRAINING_LICENCES = frozenset({"apache-2.0", "mit"})
# "It should be done by Friday" is a deadline, not a finished step.
_DONE = {
    "en": r"\balready\b|(?<!\bbe )(?<!\bget )\b(?:done|finished)\b(?! by\b)",
    "de": r"\b(?:schon|bereits|erledigt(?! (?:sein|werden|haben)))\b",
}
_SURELY_DONE = {"en": r"\balready\b", "de": r"\b(?:bereits|erledigt(?! (?:sein|werden|haben)))\b"}
SHINGLE = 4
NEAR_COPY = 0.35  # share of four-word runs two notes may have in common
GYM_COPY = 0.2  # the same for a whole file of exercises, which has far more text


# How speakers put an idea off or take a step back, and how many words may lie between that and the idea.
_PUT_OFF = {
    "en": r"\b(?:not (?:now|yet|today|this time)|later|another (?:time|day)|some ?day|some other time|at some point|eventually|one day"
          r"|for now|(?:leave|skip|drop|forget) (?:that|it|this|about)|(?:can|has to|must) wait|(?:put|putting) (?:that|it|this) off|next time|(?:not|won't)(?: \S+){1,9} after all|don't need to)\b",
    "de": r"\b(?:nicht (?:jetzt|heute|diesmal)|jetzt (?:noch |aber )?nicht|(?:noch|erst ?mal) nicht|später|irgendwann|ein ?andermal|ein anderes mal"
          r"|nächstes mal|lassen wir|lasse? ich|(?:kann|muss) (?:doch )?(?:noch )?warten|doch nicht|(?:ver)?schieb\w*)\b",
}
PUT_OFF_WORDS = 15


def _corrected_in_order(wrong, right, find, text):
    """Whether the text can be cut in two so that the wrong value comes first and the right one after it.

    Cutting keeps "tomorrow" and "the day after tomorrow" apart, which share a word.
    """
    spoken = text.split()
    for n in range(1, len(spoken)):
        before, after = (find(" ".join(part))[0] for part in (spoken[:n], spoken[n:]))
        if wrong in before and right not in before and right in after and wrong not in after:
            return True
    return False


def _mentions(wording, others, said, language):
    """Word positions that speak of this action and of none of the others."""
    own = [w for w in details(wording, language) if not any(same_word(w, o, language) for o in others)]
    return [n for n, word in enumerate(said) if any(same_word(w, word, language) for w in own)]


def _cues(pattern, said):
    """Word positions where a cue starts; one that follows at once is the same cue."""
    spoken = " ".join(said)
    at = [spoken.count(" ", 0, m.start()) for m in re.finditer(pattern, spoken, re.IGNORECASE)]
    return [n for i, n in enumerate(at) if not i or n - at[i - 1] > 2]


def _check_steps(note):
    """The order of the steps, which ones are done, and that ideas are put off. In doubt a note is refused."""
    language, items = note["language"], note["expected"]["items"]
    said = words(note["transcript"], language)
    all_details = [details(i["title"][0], language) for i in items]
    # A step taken back is named again out of turn, so the words it shares with another step place neither.
    elsewhere = [*words(" ".join([note["expected"]["title"][0], *note["leaveOut"]]), language), *WEEKDAYS[language]]
    mentions = [
        _mentions(i["title"][0], [w for o, step in enumerate(all_details) if o != n for w in step] + elsewhere, said, language)
        for n, i in enumerate(items)
    ]
    # Both: "first the floor, no wait, first the chairs, then the floor" names them again.
    orders = [[at[end] for at in mentions if at] for end in (0, -1)]
    if any(order != sorted(order) for order in orders):
        yield "items: not in the order they are said"

    # "Licht hab ich schon repariert": beside the cue stands the verb.
    groups = [action_group(i["title"][0], language) for i in items]
    verbs = [
        [at for at, word in enumerate(said) if [any(same_verb(v, word, language) for v in g) for g in groups] == [o == n for o in range(len(items))]]
        for n in range(len(items))
    ]

    def about(cues):
        """The step each cue is nearest to."""
        near = [(n, at + verbs[n]) for n, at in enumerate(mentions) if at]
        return {min(near, key=lambda step: min(abs(at - cue) for at in step[1]))[0] for cue in cues if near}

    checked = {n for n, i in enumerate(items) if i["isChecked"]}
    if checked and not (
        about(_cues(_SURELY_DONE[language], said)) <= checked <= about(_cues(_DONE[language], said)) | {n for n in checked if not mentions[n]}
    ):
        yield "items: another step is said to be done"
    for idea in note["leaveOut"]:
        at = _mentions(idea, (), said, language)
        if at and not any(abs(n - cue) <= PUT_OFF_WORDS for n in at for cue in _cues(_PUT_OFF[language], said)):
            yield "leaveOut: not said to be put off"


def _check_said(name, find, expected, corrected, others, text):
    """The transcript must name the expected value and nothing unaccounted for."""
    said, vague = find(text)
    if vague:
        yield f"{name}: ambiguous wording"
    if expected is not None and expected not in said:
        yield f"{name}: the expected value is not said"
    if said - {expected, corrected, *others}:
        yield f"{name}: another value is said"
    if corrected in said and expected in said and not _corrected_in_order(corrected, expected, find, text):
        yield f"{name}: the correction comes before the mistake"


def problems(note):
    """Why this note cannot be used; empty when its answer follows from its transcript."""
    language, text, expected = note["language"], note["transcript"], note["expected"]
    if language not in LANGUAGES or note["split"] not in SPLITS or set(expected) != set(FIELDS):
        return ["malformed note"]
    found = []
    source = note["source"]
    if note["split"] != "sample" and not (source.get("model") and source.get("licence") and source.get("seed") is not None):
        found.append("source: model, licence or seed is missing")
    if note["split"] == "train" and source.get("licence") not in TRAINING_LICENCES:
        found.append("source: the licence does not allow training on the output")
    if expected["priority"] not in (None, *PRIORITIES):
        found.append("priority: not one of P0 to P3")
    if expected["minutes"] is not None and not 1 <= expected["minutes"] <= 1440:
        found.append("minutes: outside 1 to 1440")
    if not text.strip() or re.search(r"[{}<>`*#]|\n\s*[-\d]|\d{4}-\d{2}-\d{2}|\bP[0-3]\b", text):
        found.append("transcript: written, not spoken")
    if not looks_like(text, language):
        found.append("transcript: not in the expected language")
    if sum(estimate_tokens(m["content"]) for m in messages(note)) > MAX_INPUT_TOKENS:
        found.append("transcript: too long")
    if estimate_tokens(answer_text(expected)) > MAX_ANSWER_TOKENS:
        found.append("answer: too long")

    if not any(supported(t, text, language) for t in expected["title"]):
        found.append("title: not said")
    if negated(expected["title"][0], text, language):
        found.append("title: the note says not to")
    for item in expected["items"]:
        if not any(supported(t, text, language) for t in item["title"]):
            found.append("items: a step is not said")
        if negated(item["title"][0], text, language):
            found.append("items: the note says not to do a step")
    finished = any(i["isChecked"] for i in expected["items"])
    if finished and not re.search(_DONE[language], text, re.I):
        found.append("items: nothing is said to be done")
    if not finished and re.search(_SURELY_DONE[language], text, re.I):
        found.append("items: something is said to be done")
    found += _check_steps(note)
    known = [*expected["title"], *(t for i in expected["items"] for t in i["title"]), *note["leaveOut"]]
    if unexplained_actions(text, known, language):
        found.append("items: another action is said")

    today, corrected = date.fromisoformat(note["today"]), note["corrected"]
    day = lambda value: value and date.fromisoformat(value)
    found += _check_said(
        "dueDate", lambda t: find_dates(t, today, language), day(expected["dueDate"]),
        day(corrected.get("dueDate")), map(day, note["stepDates"]), text,
    )
    found += _check_said(
        "minutes", lambda t: find_minutes(t, language), expected["minutes"], corrected.get("minutes"), (), text,
    )
    if find_priorities(text, language) != {expected["priority"]} - {None}:
        found.append("priority: what is said does not match")
    if not found and set(score_note(note, answer_text(expected))["fields"].values()) != {"right"}:
        found.append("answer: the scorer does not accept it")
    return found


def _runs(text, language):
    spoken = words(text, language)
    return {tuple(spoken[i : i + SHINGLE]) for i in range(len(spoken) - SHINGLE + 1)}


class Seen:
    """What a new note may not repeat."""

    def __init__(self, exercises=()):
        self.exercises = {code: [_runs(text, code) for text in exercises] for code in LANGUAGES}
        self.runs, self.answers, self.situations = defaultdict(set), set(), defaultdict(set)

    def add(self, note):
        for run in _runs(note["transcript"], note["language"]):
            self.runs[run].add(note["id"])
        self.answers.add(answer_text(note["expected"]).casefold())
        self.situations[note.get("situation")].add(note["split"])

    def overlap(self, note):
        runs = _runs(note["transcript"], note["language"])
        shared = Counter(other for run in runs for other in self.runs.get(run, ()))
        if answer_text(note["expected"]).casefold() in self.answers:
            return ["duplicate: same answer"]
        if shared and shared.most_common(1)[0][1] >= NEAR_COPY * len(runs):
            return ["duplicate: almost the same words"]
        # Holds across languages: the same job in German is the same job.
        if note.get("situation") and self.situations[note["situation"]] - {note["split"]}:
            return ["overlap: this job is in another set"]
        if any(runs and len(runs & exercise) >= GYM_COPY * len(runs) for exercise in self.exercises[note["language"]]):
            return ["overlap: words of a LottiGym exercise"]
        return []


def gym_exercises():
    """Raw text of every file the Gym catalogue takes its exercises from.

    Comparing words needs no Dart parsing, and following the catalogue's own
    imports picks up a new suite by itself.
    """
    todo, texts = [ROOT / "tool/lotti_gym_catalog.dart"], {}
    while todo:
        path = todo.pop().resolve()
        if path in texts or not path.is_file():
            continue
        texts[path] = path.read_text(encoding="utf-8")
        for target in re.findall(r"^(?:import|part) '([^']+\.dart)'", texts[path], re.M):
            if target.startswith("package:lotti/features/demo/"):
                todo.append(ROOT / "lib" / target.removeprefix("package:lotti/"))
            elif ":" not in target:
                todo.append(path.parent / target)
    todo = sorted((ROOT / "lib/features/demo/seed").glob("*.dart"))
    return [*texts.values(), *(p.read_text(encoding="utf-8") for p in todo if p.resolve() not in texts)]


def check(notes, others=(), exercises=()):
    """Split notes into accepted ones and (note, reasons) pairs."""
    seen, accepted, rejected = Seen(exercises), [], []
    for note in others:
        seen.add(note)
    ids = {note["id"] for note in others}
    for note in notes:
        reasons = ["duplicate: id"] if note["id"] in ids else problems(note) or seen.overlap(note)
        if reasons:
            rejected.append((note, reasons))
        else:
            accepted.append(note)
            seen.add(note)
            ids.add(note["id"])
    return accepted, rejected


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("notes", type=Path)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--rejects", type=Path, required=True)
    parser.add_argument("--against", type=Path, action="append", default=[])
    args = parser.parse_args(argv)
    if private_path(args.out) == private_path(args.rejects):
        raise ValueError("--out and --rejects must be two files")
    for path in (args.out, args.rejects):
        if path.exists():
            raise ValueError(f"{path} exists; choose a new file")
    others = [note for path in (SAMPLES, *args.against) for note in read_lines(path)]
    accepted, rejected = check(read_lines(args.notes), others, gym_exercises())
    append_lines(args.out, accepted)
    append_lines(args.rejects, [note | {"rejected": reasons} for note, reasons in rejected])
    print(f"accepted {len(accepted)}, rejected {len(rejected)}")
    for reason, count in Counter(r for _, reasons in rejected for r in reasons).most_common():
        print(f"{count:6}  {reason}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
