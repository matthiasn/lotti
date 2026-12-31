# Spoken note to task: tools for small models

These tools measure how well a model turns the transcript of a spoken note into
a task, and train a small one on a Mac. The note is English or German. The
answer is one line of JSON with the app's own field names:

```json
{"title":"Get the bike ready for spring","items":[{"title":"Oil the chain","isChecked":false}],"dueDate":"saturday","priority":null,"minutes":null}
```

A field the note does not mention stays empty. The due date is written the way
it was said, such as `saturday`, `+2w`, `10-27` or `month end`, and
`resolve_date` in `language.py` works out the day: small models read a date well
and calculate it badly. A full date is accepted too. Python 3.11 or newer is enough;
only training needs more. Run everything from the repository root.

| Command | What it does |
|---|---|
| `python3 -m tool.small_model.generate` | Decides an answer by code, then asks a larger open model for the transcript |
| `python3 -m tool.small_model.check` | Rejects notes whose transcript does not carry the answer, repeats and overlaps |
| `python3 -m tool.small_model.ask` | Collects one model's answers to a file of notes |
| `python3 -m tool.small_model.score` | Scores the answers, compares two models |
| `python3 -m tool.small_model.blind` | Lets you judge two models on your own notes without knowing which is which |
| `python3 -m tool.small_model.costs` | Money, GPU time and Claude usage per step; price per point gained |
| `python3 -m tool.small_model.mac` | Speed test and training with Apple's `mlx-lm` |

Each command explains itself with `--help`.

## Rules the code keeps

- **Private files:** no command writes notes, answers or results inside a Git
  checkout. Screens show counts and scores, never the text of a note. Only
  `blind` shows notes, and it refuses sealed ones.
- **Sealed notes:** a quarter of the tasks and people is kept for them, the
  checker rejects overlaps, and training refuses any note that is not a
  training note.
- **Money:** a model that is not on this machine needs prices and a budget. The
  budget covers the whole cost log, and a request whose price is unknown is
  booked at the most it could have cost, as is one that was on its way when the
  run was killed. Keys are read only from `SMALL_MODEL_<PROVIDER>_API_KEY`.
- **Licence:** training notes are accepted only from a model whose licence
  allows training on its output. The terms of the provider that serves the model
  are not checked; read them first.
- **Downloads:** the Mac commands take a model folder on the disk, never a name.

## How a note is judged

A note passes when all five fields are right and nothing was added. Dates,
priority and estimate must match exactly. A title or step passes with another
common verb ("get" for "buy"), another inflection or extra words from the note.
A changed number or day, a negation, another action, or a missing, added or
shelved step is wrong. What code cannot decide, such as steps in another order,
is listed as doubtful and does not count as right until a person rules on it in
a rulings file.

A comparison uses the same notes for both models and gives the difference in
points with a 95% range. The range covers chance in the notes, not in training;
only a repeated training run shows that.

## Judging your own notes

Generated notes use the words of their answer, and a model trained on such notes
has an advantage on them. Real dictations have no known answer, so a person
compares two models:

1. Put the transcripts in a private text file, each below a line with its date.
   `blind notes TEXT --out NOTES` turns the file into notes.
2. Collect the answers of both models with `ask`. A model that is not on this
   machine is sent the full text of these notes.
3. `blind judge` shows each note with both answers in random order and saves
   every choice at once. Answers that read the same are not asked about. The
   result appears after the last note.

## Training on a Mac

Install `mlx-lm[train]` in a virtual environment and use that Python for the
commands. Training saves five states, measures each on all tuning notes and
copies the best one to `OUT/best`, because the loss can jump just before the
end. Then serve that state and collect its answers:

```sh
python -m mlx_lm server --model MODEL_FOLDER --adapter-path OUT/best --chat-template-args '{"enable_thinking":false}'
python -m tool.small_model.ask NOTES --out ANSWERS --model NAME --request-name default_model \
  --base-url http://127.0.0.1:8080/v1 --step STEP --costs LOG
```

`--request-name default_model` matters: with any other name the server loads that
model instead, without the training, and may download it.

`sample_notes.jsonl` holds 20 handwritten notes with invented people. They are
public, so the checker keeps them out of training and sealed notes alike.

More on evaluation in this repository:
[LottiGym and model evaluation](../../knowledge/features/ai/model-evaluation.md).
