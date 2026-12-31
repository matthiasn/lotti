"""The short answer format, and the files that hold notes.

Field names and limits follow the app's tools in
lib/features/agents/tools/task_field_tool_definitions.dart and
task_checklist_tool_definitions.dart; notes_test.py fails when they drift.
"""

import json
import math
import re
from datetime import date

from tool.small_model.language import date_forms, resolve_date

MAX_INPUT_TOKENS = 3000
MAX_ANSWER_TOKENS = 200
FIELDS = ("title", "items", "dueDate", "priority", "minutes")
PRIORITIES = ("P0", "P1", "P2", "P3")
SPLITS = ("train", "sealed", "sample")

INSTRUCTIONS = """\
You turn the transcript of a spoken note into one task. The note is in English or German, comes from speech recognition and can be messy.

Reply with one line of JSON and nothing else, always with these five fields:
{"title":"...","items":[{"title":"...","isChecked":false}],"dueDate":null,"priority":null,"minutes":null}

Use only what the note says. A field the note does not mention stays empty: null, or [] for items. Never guess and never add advice.

- title: what the task is about, as a short action in the language of the note.
- items: the checklist, one entry per separate step the speaker names, in the order they are to be done and in the language of the note. Keep names, numbers and dates that belong to a step in its text. Do not repeat the task itself as a step. isChecked is true only for a step the speaker says is already done.
- dueDate: when the whole task is due, in one of the forms below. A date that belongs to one step stays in that step and is not the due date.
- priority: only when the speaker says how urgent or important the task is. P0 urgent ("as soon as possible", "das eilt"), P1 high or important, P2 medium or normal, P3 low or no hurry ("no rush", "das eilt nicht").
- minutes: how long the speaker expects the whole task to take, as a whole number from 1 to 1440.

Write a date the way it was said and do not work out the day:
- a weekday: "sunday"
- today "+0d", tomorrow "+1d", the day after tomorrow "+2d", in five days "+5d", in two weeks "+2w"
- a day and month, month first: 27 October is "10-27", and "2027-10-27" when the year is said
- only a day, as in "by the 5th": "05"
- the end of this month: "month end"
When the speaker corrects themselves, only the correction counts. Leave out ideas the speaker puts off or rules out.

Example. Today is Tuesday, 2026-02-03.
Note: um so the bike, I need to get the bike ready for spring, so first uh pump up the tyres, then oil the chain, by Friday, no wait, by Saturday, and maybe a new bell some day but not now
{"title":"Get the bike ready for spring","items":[{"title":"Pump up the tyres","isChecked":false},{"title":"Oil the chain","isChecked":false}],"dueDate":"saturday","priority":null,"minutes":null}

Example. Today is Tuesday, 2026-02-03.
Note: also ich muss die Fenster putzen, das ist nicht so dringend, dauert ungefähr anderthalb Stunden
{"title":"Fenster putzen","items":[],"dueDate":null,"priority":"P3","minutes":90}"""


def messages(note):
    """What a model under test is sent for one note."""
    today = date.fromisoformat(note["today"])
    # strftime would follow the machine's locale.
    weekday = "Monday Tuesday Wednesday Thursday Friday Saturday Sunday".split()[today.weekday()]
    return [
        {"role": "system", "content": INSTRUCTIONS},
        {"role": "user", "content": f"Today is {weekday}, {today.isoformat()}.\nNote: {note['transcript']}"},
    ]


def estimate_tokens(text):
    """Deliberately high: a token of English or German prose averages about four characters.

    shortcut: counts characters, not tokens; use the chosen model's tokenizer once its files are here.
    """
    return math.ceil(len(text) / 3)


def answer_text(expected):
    """The expected answer as the one line a model should reply with."""
    return json.dumps(
        {
            "title": expected["title"][0],
            "items": [{"title": i["title"][0], "isChecked": i["isChecked"]} for i in expected["items"]],
            **{field: expected[field] for field in ("dueDate", "priority", "minutes")},
        },
        ensure_ascii=False,
        separators=(",", ":"),
    )


def training_answer(note):
    """The line a model learns to reply with: the due date as it was said, not worked out."""
    expected = note["expected"]
    if expected["dueDate"] is None:
        return answer_text(expected)
    today = date.fromisoformat(note["today"])
    forms = lambda text: {f for f in date_forms(text, today, note["language"])[0] if str(resolve_date(f, today)) == expected["dueDate"]}
    said = forms(note["transcript"])
    # "In four days" and a step "by Sunday" may be the same day.
    own = said - forms("\n".join(item["title"][0] for item in expected["items"])) or said
    if not own:
        raise ValueError("The due date is not said in the note")
    return answer_text(expected | {"dueDate": min(own)})


class InvalidAnswer(ValueError):
    """The reply is not the one JSON object that was asked for."""


def parse_answer(text):
    """Read a reply. Field values are left as they are, for the scorer to judge."""
    fenced = re.fullmatch(r"\s*```(?:json)?\s*(.*?)\s*```\s*", text, re.S)
    try:
        answer = json.loads(fenced[1] if fenced else text)
    except ValueError as error:
        raise InvalidAnswer("not a single JSON object") from error
    if not isinstance(answer, dict):
        raise InvalidAnswer("not a single JSON object")
    unknown = sorted(set(answer) - set(FIELDS))
    if unknown:
        raise InvalidAnswer(f"unknown fields: {', '.join(unknown)}")
    # A field left out is an empty field; the app reads both the same way.
    return {field: answer.get(field) for field in FIELDS} | {"items": [] if answer.get("items") is None else answer["items"]}


def private_path(path):
    """Refuse any place inside a Git checkout: this repository is public."""
    path = path.expanduser().resolve()
    if any((folder / ".git").exists() for folder in (path, *path.parents)):
        raise ValueError(f"{path} is inside a Git checkout; choose a private folder outside it")
    return path


def read_lines(path):
    with path.open(encoding="utf-8") as lines:
        return [json.loads(line) for line in lines if line.strip()]


def append_lines(path, rows):
    path = private_path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("a", encoding="utf-8") as output:
        output.writelines(json.dumps(row, ensure_ascii=False) + "\n" for row in rows)
