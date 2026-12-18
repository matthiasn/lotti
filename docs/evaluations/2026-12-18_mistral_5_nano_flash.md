# Mistral 5 Nano and Flash against DeepSeek V4.1 Flash

*Evaluation, 2026-12-18. Three full LottiGym runs on the Mistral API, one per
model, from the same commit (`93c6eb25ab`), started at the same minute and run
side by side. Every number below comes from those runs' artifacts; nothing
was judged by a model. Mistral announced both models on 2026-12-17 as
previews ([announcement](https://mistral.ai/news/mistral-5/)); its benchmark
claims are vendor claims and were not re-measured here.*

**Short version.** Over 670 scored results each (224 exercises × 3 samples),
**Mistral 5 Flash passed 565 (84.3%), DeepSeek V4.1 Flash 550 (82.1%) and
Mistral 5 Nano 533 (79.6%)**. Those totals are within a few points of each
other, from one run per model, and should not be read as a ranking. What does
show up consistently across all three samples:

- **Both Mistral 5 models miss goal-agent actions.** On `goals`, DeepSeek
  passed 88/102, Flash 67 and Nano 62. 33 of the Mistral misses are
  `missingExpectedToolCall`, and they fail 3 out of 3 samples on the same
  scenarios. The model says what it will do ("mark the goal off track, refresh
  the report, add a nudge"), then calls only the first tool. The goal agent
  takes one turn per wake (as `GoalAgentStrategy` does), so the other
  actions never happen. Asked directly, both models do emit parallel calls,
  and the stream parser reads them (§4).
- **Flash is stronger on planning and task directives.** In `day-planning`
  Flash passed 23/24 against DeepSeek's 19. In `task-directives` it passed
  10/21 against 3/21 for both DeepSeek and Nano. On `relationships` both Mistral
  models passed 83–84/87 against DeepSeek's 75.
- **Nano can run away while reasoning.** Five day-chat turns spent the whole
  8,192-token output budget on reasoning and failed
  (`DayAgentOutputLimitExceededException`), at `reasoning_effort: low`, the
  lowest the model takes. Ten traced Nano wakes in all hit that ceiling.
  Flash and DeepSeek hit it on no wake.
- **Both Mistral 5 models are much slower here.** Mean latency per exercise
  was 2–6× DeepSeek's on most suites, and the runs took 108 min (Nano) and
  146 min (Flash) against DeepSeek's 32. They cannot switch reasoning off,
  and DeepSeek ran with it off (§2).

## 1. Setup

| | |
|---|---|
| Suite | LottiGym, all 19 registered suites: 224 exercises, 670 expected results per model (the `query-reports` preparation job runs once) |
| Data | The suites' own synthetic fixtures (`test/`, the penguin demo world). No user or journal data was sent anywhere |
| Provider | Mistral API (`https://api.mistral.ai/v1`) for all three models, key from `MISTRAL_API_KEY` in the untracked `.env` |
| Models | `mistral-5-0-nano`, `mistral-5-0-flash` (the pinned ids behind the `mistral-5-nano`/`mistral-5-flash` aliases in the live `/v1/models` catalog), `deepseek-v4-1-flash-1017` |
| Samples, workers | 3 samples, 2 workers, batch size 8 (Gym defaults apart from samples) |
| Judge | None. The task-report rubric needs a Melious judge, so it was not assessed, as in the 2026-12-04 Mistral baseline. `review_required` results are cases the Gym leaves to a person |
| Source | `93c6eb25ab` (this PR's model support, before the §5 fix), clean tree; every run's `revisionValid` is true |
| Host | Ubuntu 24.04 dev box, Flutter from `.fvmrc`, the three runs in separate detached worktrees so they never shared `build/lotti_gym_workers` |

Commands (each from a worktree at the commit above):

```bash
python3 tool/lotti_gym.py assess --provider mistral --model mistral-5-0-nano \
  --samples 3 --env-file /path/to/lotti/.env
python3 tool/lotti_gym.py assess --provider mistral --model mistral-5-0-flash \
  --samples 3 --env-file /path/to/lotti/.env
python3 tool/lotti_gym.py assess --provider mistral --model deepseek-v4-1-flash-1017 \
  --samples 3 --env-file /path/to/lotti/.env
```

Each run's record is in [`lotti-gym-runs.jsonl`](lotti-gym-runs.jsonl)
(`20261218T120716Z-6395f652b698` Nano, `-8a53eaa4d17c` Flash,
`-049625c2d071` DeepSeek). The raw artifacts, which hold every prompt, reply, tool
call, worker log and billing event, are kept in the runner's local output root
(`~/.local/share/lotti-gym/runs/<runId>/`) and are not committed.

## 2. Differences that could not be avoided

- **Reasoning.** DeepSeek V4.1 Flash on Mistral does not reason unless asked.
  The Gym's model rows carry the default thinking level (`low`), which Lotti
  sends DeepSeek as `reasoning_effort: none`. Mistral 5 always reasons and
  refuses `none`, `minimal` and `medium` (HTTP 400). It got `low`, its least. So DeepSeek
  answered without reasoning and the Mistral models with it. That is how
  each runs in the app, but it explains most of the latency gap.
- **Temperature.** Mistral 5 refuses any temperature but 1.0 ("temperature is
  controlled by reasoning_effort", HTTP 400 code 3051), so Lotti leaves it out
  and the server default applies. DeepSeek got each harness's temperature.
- **Cost.** Off Melious the Gym records no per-request price, so all three
  runs are "price incomplete". Token counts exist only for agent wakes (§3).
  Mistral lists Nano at $0.105/$0.30 and Flash at $0.21/$0.60 per million
  input/output tokens. No DeepSeek-on-Mistral price is cited here, so no cost
  comparison is made.

## 3. Results

| Model | Passed | Failed | Errors | Review | Pass rate | Active wall | Requests |
|---|---|---|---|---|---|---|---|
| Mistral 5 Nano | 533 | 100 | 6 | 30 | 79.6% | 107.8 min | 1,672 |
| Mistral 5 Flash | 565 | 69 | 0 | 35 | 84.3% | 145.7 min | 1,660 |
| DeepSeek V4.1 Flash | 550 | 87 | 0 | 32 | 82.1% | 31.8 min | 1,695 |

Per suite, passed/expected (F failed, R review required) and mean latency per
exercise:

| Suite | Mistral 5 Nano | Mistral 5 Flash | DeepSeek V4.1 Flash |
|---|---|---|---|
| task-conversation | 45/54 (9F), 9.0s | 49/54 (5F), 8.3s | 44/54 (10F), 2.7s |
| task-penguin | 3/3, 23.1s | 3/3, 17.2s | 3/3, 3.3s |
| task-directives | 3/21 (18F), 8.2s | 10/21 (11F), 10.4s | 3/21 (18F), 3.2s |
| task-workflow | 3/3, 11.2s | 3/3, 5.6s | 1/3 (2F), 4.0s |
| task-wake | 18/18, 15.1s | 18/18, 14.2s | 15/18 (3F), 4.5s |
| goals | 62/102 (40F), 6.3s | 67/102 (35F), 8.8s | 88/102 (14F), 1.9s |
| goal-outcomes | 23/30 (7F), 5.8s | 24/30 (6F), 6.4s | 24/30 (6F), 2.2s |
| relationships | 83/87 (3F, 1 error), 18.7s | 84/87 (3F), 11.8s | 75/87 (12F), 2.7s |
| query | 33/33, 4.7s | 33/33, 8.1s | 33/33, 1.5s |
| query-actions | 110/114 (4F), 3.1s | 111/114 (3F), 4.1s | 107/114 (7F), 2.0s |
| day-planning | 16/24 (8F), 13.7s | 23/24 (1F), 7.1s | 19/24 (5F), 3.1s |
| day-journey | 0/6 (6R), 9.1s | 0/6 (6R), 12.5s | 0/6 (6R), 7.2s |
| day-chat | 8/15 (2F, 5 errors), 33.7s | 15/15, 36.6s | 15/15, 19.6s |
| compaction | 0/30 (6F 24R), 28.6s | 0/30 (1F 29R), 46.7s | 0/30 (4F 26R), 8.0s |
| front-routing | 87/87, 2.9s | 87/87, 3.9s | 87/87, 1.2s |
| front-answers | 21/21, 4.3s | 21/21, 5.8s | 21/21, 2.4s |
| month-digests | 15/18 (3F) | 14/18 (4F) | 12/18 (6F) |
| log-summary | 3/3 | 3/3 | 3/3 |
| query-reports | prepared | prepared | prepared |

Agent-wake tokens, read from the `wake trace` lines in the workers' logs. These cover
the agent-wake suites only, not the per-call harnesses:

| Model | Wakes traced | Input | Output | of which reasoning | Median output/wake | Wakes at the output ceiling |
|---|---|---|---|---|---|---|
| Mistral 5 Nano | 46 | 1,012,197 | 225,122 | 195,141 | 4,768 | 10 |
| Mistral 5 Flash | 48 | 1,209,612 | 132,490 | 94,385 | 2,454 | 0 |
| DeepSeek V4.1 Flash | 48 | 1,819,524 | 83,963 | 0 | 1,707 | 0 |

For reference, the 2026-12-04 full DeepSeek run on Mistral (1 sample, 217
exercises, commit `a42ebce51c`) passed 172 (79.3%). The suite has grown since,
so that run is not comparable exercise for exercise.

## 4. Errors and their causes

- **Nano, 5 × `DayAgentOutputLimitExceededException`** (day-chat). The model
  spent 8,191 of 8,192 output tokens reasoning on a single turn. This is the
  model's own result. Lotti did what it should: it refused the truncated turn
  and recorded it.
- **Nano, 1 × HTTP 400 `invalid_request_assistant_message` (code 3240)**
  (relationships, `rc_recall_older_checkin`, after 10 minutes of turns). This
  one was **Lotti's**. A turn that was only reasoning left an empty assistant
  message in the history, and Mistral refuses an assistant message with
  neither content nor tool calls. It was confirmed on the live API and fixed
  in this PR (§5), after the runs.
- **The goal-agent misses are not a parser fault.** Asked for two tools at
  once, both Mistral 5 models stream two calls with distinct indices, the
  shape `MistralInferenceRepository`'s "should parse multiple tool calls" test
  covers. In the goal scenarios they chose to call one tool.

No run had a transport error, a 429 or a provider-side failure.

## 5. Changes this evaluation needed

Without them, Lotti could not run Mistral 5 at all. Every request would have been a 400.

- `mistral-5-0-nano` and `mistral-5-0-flash` are curated Mistral models
  (vision, tools, reasoning) with a 1,048,576-token window. No profile binds them.
- `mistralAlwaysReasoningModelIds`: these models get `reasoning_effort` `low`
  or `high`, never `none`/`medium`, and no temperature.
- `convertMessages` leaves out an assistant turn with neither text nor tool
  calls (code 3240 above). The same 400 could hit any Mistral model whose turn
  was only reasoning.

## 6. What this does not show

- One run per model with 3 samples each. Pass totals that differ by a few
  points are within run-to-run noise: Large 4 swung 13–17 passes between
  single runs on 2026-11-23. The suite-level patterns above held in all three
  samples, which the totals do not prove.
- Vision, speech and persisted relationship state are coverage gaps of the Gym
  itself (`coverageGaps` in each run's summary).
- Cost and energy are not measured off Melious.
- The Mistral models ran as previews on launch day, and their serving latency
  may change.
