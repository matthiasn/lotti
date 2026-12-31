#!/usr/bin/env python3
"""Invent spoken notes: code decides the right answer, a larger open model writes the transcript.

python3 -m tool.small_model.generate --split train --count 2500 --seed 1 --out NOTES.jsonl \\
    --model NAME --licence mit --provider PROVIDER --env-file FILE \\
    --usd-in X --usd-out X --budget-usd X --step NAME --costs LOG

Half the notes are English, half German. A quarter of the tasks and people is
kept for the sealed notes alone, so they test situations no training note had.
A stopped run continues where it left off when started again, also with a higher
--count, so a first few notes can be read before the rest is ordered. Run
tool.small_model.check on the result: this writes everything the model said.
"""

import argparse
import random
import sys
from datetime import date, timedelta
from pathlib import Path

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent.parent))

from tool.lotti_gym import positive
from tool.small_model.ask import add_model_arguments, ask_all, model_from, owned
from tool.small_model.check import TRAINING_LICENCES
from tool.small_model.language import LANGUAGES, MONTHS, WEEKDAYS, find_dates, next_weekday, ordinal_words
from tool.small_model.notes import append_lines, private_path, read_lines
from tool.small_model.situations import DOMAINS, PEOPLE

_DURATIONS = {
    "en": (("a quarter of an hour", 15), ("twenty minutes", 20), ("half an hour", 30), ("forty five minutes", 45), ("an hour", 60),
           ("an hour and a half", 90), ("two hours", 120), ("two and a half hours", 150), ("three hours", 180), ("four hours", 240),
           ("five hours", 300), ("six hours", 360), ("eight hours", 480), ("an hour and twenty minutes", 80), ("ten minutes", 10)),
    "de": (("eine Viertelstunde", 15), ("zwanzig Minuten", 20), ("eine halbe Stunde", 30), ("eine Dreiviertelstunde", 45), ("eine Stunde", 60),
           ("anderthalb Stunden", 90), ("zwei Stunden", 120), ("zweieinhalb Stunden", 150), ("drei Stunden", 180), ("vier Stunden", 240),
           ("fünf Stunden", 300), ("sechs Stunden", 360), ("acht Stunden", 480), ("eine Stunde und zwanzig Minuten", 80), ("zehn Minuten", 10)),
}
_PRIORITY = {
    "en": {"P0": ("it's urgent", "this is really urgent", "it has top priority", "it needs doing as soon as possible"),
           "P1": ("high priority", "it's important", "this one is pretty important"),
           "P2": ("medium priority", "normal priority"),
           "P3": ("low priority", "no rush", "it's not urgent", "there's no hurry")},
    "de": {"P0": ("das ist dringend", "das ist echt dringend", "das eilt", "so schnell wie möglich"),
           "P1": ("hohe Priorität", "das ist wichtig", "das ist mir ziemlich wichtig"),
           "P2": ("mittlere Priorität", "normale Priorität"),
           "P3": ("niedrige Priorität", "keine Eile", "das ist nicht dringend", "das eilt nicht")},
}
# Nobody lists what they will not do: they name a step and take it back. Left to itself, a writing model
# says that the same way nearly every time, and a model trained on it knows no other.
_TAKEN_BACK = {
    "en": ("ah wait, I'm not going to … after all", "oh, actually I don't need to …", "hang on, forget about …, not now", "no wait, … can wait",
           "actually, I'll … later", "you know what, skip that, …, I don't need to", "hm, not … after all", "wait, I'd rather … another day",
           "oh no, I won't … after all", "actually, … some other time"),
    "de": ("ach nee, warte, … doch nicht", "Moment, … mache ich jetzt doch nicht", "ach nein, … brauche ich doch nicht", "warte, … lasse ich doch weg",
           "ach, … verschiebe ich doch lieber", "hm, … kann doch noch warten", "nee, … lassen wir mal", "ach Quatsch, … muss ich doch nicht",
           "Moment, … mache ich lieber später", "halt, … doch lieber ein andermal"),
}
_STYLES = (
    "calm and brief, with only a few filler words",
    "rambling, circles back to the topic, many filler words",
    "in a hurry, clipped half sentences",
    "thinking aloud, long pauses that show as fillers and restarts",
    "chatty, starts with a sentence about how things are going, without naming the day",
    "tired, trails off and picks the thread up again",
    "matter-of-fact, almost like dictating, but still spoken",
    "enthusiastic, run-on sentences joined with 'and'",
)
_PLACES = ("walking the street", "in the car", "in the kitchen", "on a train", "in the office", "in bed late at night", "in a shop", "on the balcony")
_RECOGNITION = (
    "no punctuation at all and everything in lower case",
    "commas but hardly any full stops",
    "normal punctuation with a word repeated here and there",
    "a restarted sentence and one small grammar slip",
)


def _date_phrase(rng, today, language):
    """A spoken date and the day it means. Ambiguous forms such as "next Friday" are left out."""
    en = language == "en"
    kind = rng.choice(("weekday", "weekday", "month day", "month day", "tomorrow", "after tomorrow", "weeks", "days", "month end"))
    if kind == "weekday":
        index = rng.choice([i for i in range(7) if i != today.weekday()])
        name = WEEKDAYS[language][index].capitalize()
        return (f"by {name}" if en else f"bis {name}"), next_weekday(today, index)
    if kind == "month day":
        day = today + timedelta(days=rng.randint(8, 120))
        month = MONTHS[language][day.month - 1].capitalize()
        if en:
            return rng.choice((f"by {month} {day.day}", f"by the {ordinal_words(day.day, 'en')} of {month}")), day
        return rng.choice((f"bis zum {day.day}. {month}", f"bis zum {ordinal_words(day.day, 'de')} {month}")), day
    if kind == "tomorrow":
        return ("by tomorrow" if en else "bis morgen"), today + timedelta(days=1)
    if kind == "after tomorrow":
        return ("by the day after tomorrow" if en else "bis übermorgen"), today + timedelta(days=2)
    if kind == "month end":
        return ("by the end of the month" if en else "bis Ende des Monats"), next(iter(find_dates("end of the month", today, "en")[0]))
    count = rng.randint(2, 4) if kind == "weeks" else rng.randint(3, 6)
    word = (["", "", "two", "three", "four", "five", "six"] if en else ["", "", "zwei", "drei", "vier", "fünf", "sechs"])[count]
    unit = {"weeks": ("weeks", "Wochen"), "days": ("days", "Tagen")}[kind][not en]
    return f"in {word} {unit}", today + timedelta(days=count * (7 if kind == "weeks" else 1))


def held_out(position):
    """Every fourth job and person belongs to the sealed notes alone."""
    return position % 4 == 3


def _before_verb(action, words):
    """German puts its verb last."""
    rest, verb = action.rsplit(" ", 1)
    return f"{rest} {words} {verb}"


def _open(steps, sealed):
    """Training must not even mention in passing what a sealed note is about."""
    return steps if sealed else [step for n, step in enumerate(steps) if not held_out(n)]


def make_facts(split, language, seed, number):
    """Decide one note's answer, and the brief the writing model gets for it."""
    note_id = f"{split}-{language}-{seed}-{number}"
    rng = random.Random(note_id)
    sealed = split == "sealed"
    domain = rng.choice(sorted(DOMAINS))
    jobs, steps = DOMAINS[domain]
    people = [p for n, p in enumerate(PEOPLE[language]) if held_out(n) == sealed]
    today = date(2026, 1, 1) + timedelta(days=rng.randrange(1095))
    # A fresh person each time, so that no two actions differ by a shared name only.
    person, *others = rng.sample(people, 6)
    step_count = rng.choice((0, 0, 1, 2, 2, 3, 3, 4, 5))
    small = step_count == 0 and rng.random() < 0.75
    source = steps if small else jobs
    job = rng.choice([n for n in range(len(source)) if held_out(n) == sealed])
    title = source[job][language].format(person=person)
    if not small and rng.random() < 0.3:
        title = f"{title} for {person}" if language == "en" else _before_verb(title, f"für {person}")
    chosen = [s[language].format(person=p) for s, p in zip(rng.sample(_open(steps, sealed), step_count), others)]
    durations = [d for d in _DURATIONS[language] if (d[1] <= 60 if small else d[1] >= 45)]
    brief, step_dates, corrected = [f"The task itself: {title}"], [], {}
    expected = {"title": [title], "items": [], "dueDate": None, "priority": None, "minutes": None}

    def with_correction(field, phrase, value, other):
        if rng.random() < 0.15:
            for _ in range(20):
                wrong_phrase, wrong = other()
                if wrong != value:
                    corrected[field] = wrong.isoformat() if isinstance(wrong, date) else wrong
                    return f"first says {wrong_phrase!r}, then takes it back and says {phrase!r}"
        return f"{phrase!r}"

    if rng.random() < 0.6:
        phrase, due = _date_phrase(rng, today, language)
        expected["dueDate"] = due.isoformat()
        said = with_correction("dueDate", phrase, due, lambda: _date_phrase(rng, today, language))
        brief.append(f"When the whole task must be finished: {said}")
    if rng.random() < 0.45:
        phrase, minutes = rng.choice(durations)
        expected["minutes"] = minutes
        said = with_correction("minutes", phrase, minutes, lambda: rng.choice(durations))
        brief.append(f"How long the whole task will take: {said}")
    if rng.random() < 0.45:
        expected["priority"] = rng.choice(sorted(_PRIORITY[language]))
        brief.append(f"How pressing it is: {rng.choice(_PRIORITY[language][expected['priority']])!r}")

    dated = rng.randrange(len(chosen)) if len(chosen) > 1 and rng.random() < 0.15 else None
    done = rng.randrange(len(chosen)) if len(chosen) > 1 and rng.random() < 0.15 else None
    lines = []
    for n, step in enumerate(chosen):
        if n == dated and n != done:
            index = rng.choice([i for i in range(7) if i != today.weekday()])
            name = WEEKDAYS[language][index].capitalize()
            step_dates.append(next_weekday(today, index).isoformat())
            step = f"{step} by {name}" if language == "en" else _before_verb(step, f"bis {name}")
        expected["items"].append({"title": [step], "isChecked": n == done})
        lines.append(step + (" (the speaker says this one is ALREADY DONE)" if n == done else ""))
    leave_out, taken_back = [], []
    unused = [s[language] for s in _open(steps, sealed) if "{" not in s[language] and s[language] not in chosen]
    if lines and unused and rng.random() < 0.25:
        leave_out = [rng.choice(unused)]
        lines.insert(rng.randint(0, len(lines)), leave_out[0])
        phrase = rng.choice(_TAKEN_BACK[language])
        taken_back = [f"Later, after the steps, the speaker takes one back: {leave_out[0]}. The sentence, with that step in place of the dots: {phrase!r}"]
    if lines:
        brief.append("The steps, all of them, in this order:\n" + "\n".join(f"  {n}. {line}" for n, line in enumerate(lines, 1)))
    head, rest = brief[:1], brief[1:]
    rng.shuffle(rest)
    note = {
        "id": note_id, "language": language, "split": split, "situation": f"{domain}/{'step' if small else 'job'}/{job}", "today": today.isoformat(),
        "expected": expected, "corrected": corrected, "stepDates": step_dates, "leaveOut": leave_out,
    }
    return note, _prompt(rng, language, head + rest + taken_back)


def _prompt(rng, language, brief):
    name = {"en": "English", "de": "German"}[language]
    facts = "\n".join(f"- {fact}" for fact in brief)
    return [{"role": "user", "content": f"""\
Write the raw transcript of a short voice memo in {name}, exactly as speech recognition would output it. One person talks to their own to-do app.

What they say:
{facts}

How they talk: {rng.choice(_STYLES)}. They are {rng.choice(_PLACES)}, but do not have to mention it. The transcript has {rng.choice(_RECOGNITION)}.

Rules:
- Everything listed above is said once, in natural spoken {name}. It is listed in shorthand: use the same verb, nouns, names and numbers, but say it as a person would, in real sentences with every article and ending in place.
- Say the steps in the order listed and do not change your mind about the order.
- Say every quoted phrase in the list of what they say with exactly those words. Where one has dots, fill them so that the sentence is good spoken {name}.
- Add nothing else to do, and no other date, weekday, length of time or word about urgency or importance.
- If no date, length of time or urgency is listed, do not mention any.
- Plain running text: no list, no headings, no quotation marks, no explanation. Output only the transcript."""}]


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--split", choices=("train", "sealed"), required=True)
    parser.add_argument("--count", type=positive, required=True)
    parser.add_argument("--seed", type=int, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--licence", required=True, help="the writing model's licence; for training notes one of "
                        f"{', '.join(sorted(TRAINING_LICENCES))}, which allow training on the output")
    add_model_arguments(parser, max_tokens=1500)
    args = parser.parse_args(argv)
    if args.split == "train" and args.licence not in TRAINING_LICENCES:
        raise ValueError(f"The licence {args.licence} is not known to allow training on the output")
    out, model = private_path(args.out), model_from(args)
    # From reading what is there to the last write: a second run would order the same again.
    with owned(args.out):
        done = {note["id"] for note in read_lines(out)} if out.exists() else set()
        notes, jobs = {}, []
        for number in range(args.count):
            note, prompt = make_facts(args.split, LANGUAGES[number % 2], args.seed, number)
            if note["id"] not in done:
                notes[note["id"]] = note
                jobs.append((note["id"], prompt))

        def save(replies):
            append_lines(out, [
                notes[key] | {
                    "transcript": text.strip().strip('"„“”').strip(),
                    "source": {"model": model.name, "licence": args.licence, "seed": args.seed},
                }
                for key, text in replies if text
            ])

        cut_off = ask_all(model, jobs, save, max_tokens=args.max_tokens, temperature=1, costs=args.costs,
                          step=args.step, budget_usd=args.budget_usd, workers=args.workers)
        print(f"{len(read_lines(out)) if out.exists() else 0} notes in {out}")
        if cut_off:
            print(f"{cut_off} replies were empty or cut off; run the same command again to retry them")
    return 0


if __name__ == "__main__":
    sys.exit(main())
