# The day-planning chat on DeepSeek V4.1 Flash

*Evaluation, 2026-12-07, on `deepseek-v4-1-flash-1017` over the Mistral API,
the owner's day-to-day model. Branch `feat/day-planner-chat-eval` on top of
#5305. Every number is a live run of the Gym's new `day-chat` suite or its
runner; the replies were judged by reading them, not by a model.*

**Short version.** The planning chat that #5305 shipped had never answered
a turn from a real model. Run live, it worked end to end, but the planner
planned blind: a chat wake saw no list of the user's work and `match_to_corpus`
returned no estimates, so it guessed durations (a 75-minute migration got
150), created duplicate tasks and left fixed appointments unlinked. "Plan
tomorrow for me" looped on `draft_day_plan` until its turns ran out and never
answered. With the first fixes, two Gym runs passed 17 of 24 conversations.
The rest failed on rules the prompt stated plainly and the model broke anyway:
a task due that day slipped into a day the user described, a time the user
gave moved, capacity overshot. Holding those rules in code, not prose
(§4), **the last two Gym runs pass 24 of 24**.

## 1. The suite

Four conversations (`test/features/daily_os_next/eval/day_planner_chat_eval_cases.dart`),
each a first turn that should draft the day and, once the day is committed,
a change request that should come back as a proposal:

| Case | First turn | Follow-up |
|---|---|---|
| `chat-morning-dense` | at 08:00, six named items with fixed times | the call moved to 14:00 |
| `chat-midday-overcommitted` | at 12:00, five items worth 255 min for 180 | start the board deck at 13:00 |
| `chat-evening-tomorrow` | at 20:00, tomorrow's six items with fixed times | move the walk to the end |
| `chat-evening-unnamed` | at 20:00, "Plan tomorrow for me." | keep the first hour free |

`passed` is objective: both turns answered, a plan drafted, the tasks that
must be placed placed, nothing unrelated placed, fixed times kept, work within
capacity where the planner chooses the amount, and a follow-up proposal that
touches the block the user asked about. The
runner keeps the conversation, the blocks, the proposals and every tool answer.

## 2. What the first live runs found

The first runs failed on things the unit tests could not see. Two were the
harness's, and fixed there:

- **One reply per conversation.** A manual wake's run key hashes its enqueue
  time; the frozen test clock gave both turns one key, so the second reply
  overwrote the first. The app's clock moves, so this cannot happen there.
- **`match_to_corpus` never matched.** The harness's full-text index answered
  nothing, and the id lookup behind it cast a `Set` to a `List`.

Four were the product's:

| Finding | Effect | Fix |
|---|---|---|
| A chat wake gets no task corpus | the planner knows only what it thinks to search for; "plan tomorrow for me" has nothing to plan from | `<day_chat>` carries `openTasks`, the capture wake's corpus snapshot |
| `match_to_corpus` results carry no estimate | durations guessed: migration 150 min for 75, board deck 60 for 90 | matches carry `estimateMinutes` |
| A wake that stops without `reply_to_user` | the user gets nothing (since #5305: Retry) | one forced `reply_to_user` round, as drafting wakes get for `draft_day_plan` |
| Moves that change nothing | "Move X from 11:00–11:45 to 11:00–11:45" as a card to accept | `propose_plan_diff` drops them, and refuses a proposal of nothing else |

The prompt's chat rules grew to match: plan named work as tasks sized by
their estimates; plan what the user named and nothing else, offering other
work in the one question; with nothing named, fill from `openTasks` up to
capacity; never invent a fixed time; draft once and say an overload rather
than redrafting to fit; and these rules win over the general guidance where
they disagree. Before "draft once", "plan tomorrow for me" redrafted eight
times trying to fit 400 minutes into 300 and never answered.

## 3. Results

Baseline is the first run with the harness fixed (three cases; the unnamed
case did not exist yet). The last two rows are Gym runs of three samples.

| Run | morning | overcommitted | evening | unnamed |
|---|---|---|---|---|
| baseline | ✗ no reply | ✗ guessed durations | ✗ unlinked tasks | – |
| after fixes, Gym ×3 | 2/3 | 3/3 | 0/3 | 3/3 |
| + chat rules win, Gym ×3 | 2/3 | 3/3 | 3/3 | 1/3 |
| + rules held in code (§4), Gym ×3, run 1 | 3/3 | 3/3 | 3/3 | 3/3 |
| same, run 2 | 3/3 | 3/3 | 3/3 | 3/3 |

Turns take 3–11 s each. The Gym prices Mistral requests as unknown.

## 4. Holding the rules in code

Rewording the prompt moved the failures around rather than removing them, so
the rules a chat draft must keep are now checked before it is written, and a
refused draft comes back to the model with the reason:

- **What fits is computed.** `<day_chat>` carries `fitsAvailable`, the open
  tasks that fit the day in priority order. "Plan tomorrow for me" plans
  exactly that list, and the model no longer adds up estimates.
- **The draft says what it answers** (`askedFor`: `named` or `dayPlanned`).
  - **Named:** every task block quotes the user's words that asked for it
    (`userWords`). The quote must occur in what they said and share a word with
    the task's title.
  - **Day planned:** every task block comes from `fitsAvailable`.

  The first version had no `askedFor` and no title match. The model then
  passed by quoting nothing, or by quoting "Let's plan tomorrow" for the
  security questionnaire.
- **A time the user gave stays.** A block with `userTime` must start then.
- **No reply announces a change that was not made.** One reply said "I've
  proposed a change" after no proposal. A reply that follows no plan change is
  now held once, and the model is told to make the change first.

Three of the second round's failures were the harness's or mine:

- The overcommitted case asked to drop a walk that is not always planned.
- Its task id was wrong.
- One run caught a real crash: the model sent `blocks` as a JSON string, the
  new check threw, and the round ended with the draft unexecuted. The check now
  reads blocks the way the writer does.

## 5. Judging the replies

The replies are the strongest part. In every run they are two or three
sentences in the user's terms, say what was drafted or proposed, flag an
overload with numbers ("255 minutes of work in a 180-minute afternoon") and
ask one question that moves the plan on — "drop the inbox, or shorten the
deck by 45 minutes?". A committed day's changes come back as proposals that
also carry the knock-on moves ("the break moves with the call"), and the reply
never claims they are applied.

Where it falls short in the replies themselves, now that the plan is right:

- **It counts lunch against capacity.** On an unplanned day it reported
  "335 minutes against 300" when the work was 290, and asked what to drop.
- **It invents an appointment time** when none is on record (the dentist at
  13:30) instead of asking.
- **It reports a clash instead of solving it.** A walk "after lunch" is left
  overlapping the 13:00 call, then raised as a question.
- **Small slips:** "drafted your afternoon" at 08:00, and "275 of 300" for 245
  scheduled.

Before §4, it also fell short in the plan:

- **A due task in a described day.** The security questionnaire, due that
  day, slips into a day the user described in full, and the reply then offers
  to drop it. A tap lost, not a plan; it is the most common failure.
- **Fixed times.** Once the 13:00 call was placed at 13:15, and the reply then
  misdescribed its own plan ("the walk overlaps the 13:00 call").
- **Capacity on an unnamed day.** It fills about 35 minutes past capacity and
  says so; once it called a 275-minute day "slightly over" 300.
- **The dentist without a time.** On the unnamed day it rightly asks when the
  dentist is, except once, when it placed it in the afternoon anyway.

**Verdict: good enough to plan a real day with.** The plan now holds what
was asked, at the times given, sized and linked to the user's tasks. What is
left to correct is in the wording of a reply, not in the plan: a false overload
alarm, an invented appointment time, a clash raised instead of solved.

## 6. Running it

```sh
python3 tool/lotti_gym.py assess --provider mistral \
  --model deepseek-v4-1-flash-1017 --suites day-chat --no-judge \
  --env-file .env
```

or the runner directly, as in the
[evaluation concept](../../knowledge/features/daily_os_next/evaluation.md#the-planning-chat-runner).
