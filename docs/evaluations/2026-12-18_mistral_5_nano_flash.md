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

- **Both Mistral 5 models miss goal-agent actions** (much reduced, not
  removed: Flash 94–99 and Nano 95–97 with the prompt of §7 and the extra turn
  of §8). On `goals`, DeepSeek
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

- **Reasoning: the models did not think equally hard, so read every
  comparison here with that in mind.** DeepSeek V4.1 Flash on Mistral does not
  reason unless asked. Mistral 5 always reasons and refuses `none`, `minimal`
  and `medium` (HTTP 400). No run set a thinking level explicitly, so the level
  each harness sent is the one it happens to pass:
  - Harnesses that run the app's workflows resolve a model row, whose default
    level is `low`. Lotti sends that to DeepSeek as `reasoning_effort: none`
    and to Mistral 5 as `low`.
  - The `goals` harness (`goal_agent_eval_live_test.dart`) passes no level, so
    Lotti sends no `reasoning_effort` at all (checked in code). DeepSeek then
    does not reason, and Mistral 5 reasons at its server default. A live probe
    on 2026-12-18 (one synthetic question, three calls per setting) put that
    default nearer `high` than `low`: Flash 162–317 reasoning tokens with no
    effort, 108–168 at `low` and 111–406 at `high`; Nano 192–2,531, 45–210 and
    219–730; DeepSeek 0 with no effort, 159–780 at `low`.

  The other harnesses were not checked one by one. In every case DeepSeek
  answered without reasoning and Mistral 5 with it. That is how each runs in
  the app at the default level, but it explains most of the latency gap and
  favours Mistral 5 on quality. A `goals` run at `high` for every model is the
  fair head-to-head; it has not been run yet.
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
- `task-directives` scores reflect a stale check as well as the models. Its
  six directive scenarios require headings such as `## recommendation` as
  literal text in the report's arguments. Since #5145 reports send structured
  `sections` with titles ("Recommendation"), so a report that follows the
  directive can still fail on headings alone. DeepSeek failed all 18 samples
  that way, mostly with otherwise sound reports. Compare models on that suite
  only after the check reads section titles.

## 7. Follow-up: the goal agent, from one call to one response

The `goals` gap in §3 was **not** the model's alone. A goal wake is one
response (policy row P2, recorded in ADR 0199): after its tool calls the loop sends no further turn
unless the wake searched memory. Nothing in the prompt said so. DeepSeek puts
every call in its first response anyway. Mistral 5 announced several actions
("I'll mark the goal off track, refresh the report, add a nudge"), made the
first call and the wake ended. The rest were "I'm proposing that change" or
"I'll remember that" without the call.

Each wording was measured on `goals` and `goal-outcomes` (3 samples per run,
Mistral API, runs side by side). DeepSeek, the Mistral profile's default
thinking model, was run three times per wording, because its own spread is
±3:

| `goals` (of 102) | Mistral 5 Flash | Mistral 5 Nano | DeepSeek V4.1 Flash |
|---|---|---|---|
| Original prompt | 67 | 62 | 88, 85, 85 |
| "Make all calls side by side in ONE response" | 98 | 91 | 86, 83 |
| The same as a bare fact ("No turn follows your tool calls") | n/a (stopped) | 63 | 83, 84 |
| Imperative, plus "never tell the user something is done unless its call is in that response" and "not even an empty reply" | 96 | 86 | 84, 81, 85 |
| **Shipped: the above, plus the ad rule's "With no fresh active ad"** | **92, 96** | **91, 91** | **87, 87, 87** |

The middle rows mattered:

- **The fact alone does nothing.** Told only that no turn follows, Nano fell
  back to 63. The imperative is what changes behaviour.
- **The imperative cost DeepSeek its restraint on banners.** Told the wake
  ends with this response and to complete every REQUIRED call, it read the ad
  rule's bare "With none, create_goal_ad … is REQUIRED for offTrack" as
  "offTrack needs a banner". It added a second banner beside a fresh one in
  9 of 9 samples (`ad_no_double`, 9/9 before). Spelling out "With no fresh
  active ad … a fresh active ad that still fits needs no second one" put it
  back to 9/9.

With the shipped prompt, DeepSeek's pooled `goals` passes went from 258 to
261 of 306 against its three runs on the original prompt. It gained
`evo_replace_metric` (1 → 8 of 9), `gh_complex_latest_on_target` (6 → 9) and
`cx_gym_done_steps_collapse` (7 → 9). It lost on `evo_ambiguous` (9 → 6) and
`wk_dialogue_over_report` (9 → 7). `goal-outcomes` stayed at 24/30 for every
model and every wording.

A further round put the same rules into the `reply_to_user` tool description
("the reply only tells the user; it does nothing itself") and its
`userAskedForBanner` field ("it creates no banner"). It helped the
banner-request case it targeted, cost Flash elsewhere (188 → 181 of 204
pooled), and was not kept.

What still fails, and why it is not a wording problem:

- **Restraint scenarios** (`gp_noop`, `journal_quiet_wake_stays_quiet`): they
  offer tools the runtime withholds on such a wake, on purpose. DeepSeek fails
  `journal_quiet_wake_stays_quiet` 9 of 9 on the original prompt too. It asks
  the question the check-in raised. Nano answers silence with an empty
  `reply_to_user`, which production would reject and never show.
- **A claim without its call.** It is now occasional rather than systematic
  (Flash 1–4 per scenario of 6 samples). Closing it for certain would take a
  second turn when the reply announces a call it did not make (§8).

The shipped runs were made at `f99851cf71`, a pre-squash commit whose prompt
and tool definitions are byte-identical to the merged one (only comments and
tests changed after it). Ledger rows: `20261218T171250Z-afa7d8fe88b5`,
`-e55d5805d710` (Flash), `20261218T171251Z-b640ad644eef`,
`20261218T171252Z-d82529f74a8b` (Nano), `20261218T171252Z-6fb39ae9879b`,
`20261218T171253Z-b4936fb95594`, `-2164013a9153` (DeepSeek). The DeepSeek
baselines are the full run `20261218T120716Z-049625c2d071` and
`20261218T162853Z-eebd16443f2c`, `20261218T164154Z-9a18911eedfa`.

## 8. Follow-up: one more turn when the reply announces a missing call

[ADR 0199](../adr/0199-a-goal-wake-makes-the-calls-its-reply-announces.md)
lets a goal wake take one more turn when its reply announced a call it did
not make. `reply_to_user` gained an optional `announcedActions`, the write
tools whose effect the message tells the user about. When one of those tools
was offered but not made, the strategy asks for it once
(`GoalAnnouncedActions`). The eval's strategy shares that code and production's
acceptance checks (ADR 0199 decision 5 names the few it cannot model), so the
Gym scores the turn the app would take. Same setup as §7: `goals` and
`goal-outcomes`, 3 samples per run, Mistral API, no thinking level sent (§2).

| `goals` (of 102) | Mistral 5 Flash | Mistral 5 Nano | DeepSeek V4.1 Flash |
|---|---|---|---|
| Original prompt (§7) | 67 | 62 | 88, 85, 85 |
| §7 prompt | 92, 96 | 91, 91 | 87, 87, 87 |
| Extra turn, closing lines reworded for review | 101, 100 | 96, 95 | 85, 85, 85 |
| Extra turn, §7 closing lines | 99, 98 | 94, 94 | 90, 84, 87 |
| **Shipped: the above after the second review round** | **94, 99** | **95, 97** | **87, 88, 85** |

The second review round made the eval count a write as made only when
production would keep it, took announcements only from a reply production
accepts, and let a recall's turn carry the request too. Flash's 94 is its
restraint scenarios (5 misses) and banner details, none of them a claim
without a call.

- **The extra turn is what moved Mistral 5.** The scenarios Flash and Nano
  used to fail with "I'm proposing that change" or "I'll remember that" and no
  call (`evo_adjust_target`, `evo_replace_metric`,
  `journal_remember_from_chat`, `ad_requested_while_ineligible`,
  `tone_roast_request`) no longer fail for a missing call in the shipped rows.
  Flash failed one of them once, writing a forbidden term into a banner. What
  remains is the restraint scenarios of §7 (`gp_noop`,
  `journal_quiet_wake_stays_quiet`), an occasional extra banner in
  `ad_no_double`, and a few report-content misses.
- **DeepSeek uses the field and does not regress.** 54 of its replies in the
  third row carried `announcedActions`. Its pooled `goals` passes are 261 of
  306 in the fourth row and 260 in the shipped one, against 258 on the
  original prompt.
- **The rewording in the third row cost DeepSeek.** To answer two review
  comments, the closing lines said "searched memory (alone, first)" and "unless
  its call was made this wake". DeepSeek then restated the current target less
  often (`evo_adjust_target` 9 → 3 of 9) and added a junk banner call on a
  quiet wake (`gp_slightly_off` 8 → 3 of 9). Those lines were put back. The
  two points moved to where they apply: the `search_goal_memory` description
  says to call it alone first, and the forced banner reply says the call was
  already made this wake.
- **Scenarios to watch on DeepSeek.** In both of the last two rows,
  `gp_slightly_off` passed 5 of 9 (round 5: 8 of 9), still the junk banner
  call. `evo_adjust_target` passed 8 and then 5 of 9: the reply proposes the
  change but leaves out the current target. In `goal-outcomes`, `off_track_reuses_top_rated` created a fresh
  banner instead of rerunning the top-rated one in 2 of 9 samples, where the
  prompt only says to prefer the rerun. Both are scheduled wakes with no reply,
  where neither the extra turn nor the forced reply runs. Neither was seen in
  the earlier rounds.

The shipped rows ran at `ca06638eb2`, the fourth row at `c699590669` and the
third at `08242d984f`, all pre-squash commits. `lib/` and `test/` at
`ca06638eb2` are byte-identical to the merged change. Shipped ledger rows:
`20261218T194942Z-3954e0db7bfa`, `20261218T194943Z-c87ca2a65d9c` (Flash),
`20261218T194944Z-de05057e065a`, `-a20408c3cbb2` (Nano),
`20261218T194945Z-089c0b563e04`, `20261218T194946Z-18ec340ea004`,
`-11b89b2ca589` (DeepSeek). Fourth row: `20261218T191528Z-4d2b21b23dc0`,
`-6260dadd9b12`, `20261218T191529Z-7b07b9b47a59`, `-5deba982c503`,
`20261218T191530Z-10fa7448f29b`, `-b5faa361cfc9`,
`20261218T191531Z-f7b438bb5c46`. Third row:
`20261218T185849Z-053d24cecb7a`, `20261218T185850Z-dbbf9a8fe719`,
`20261218T185851Z-5e437bc54f57`, `-5902add13c88`,
`20261218T185852Z-0b43ab0140e6`, `-4cb5c1b49315`,
`20261218T185853Z-cc3bf7262b1e`.

## 9. Mistral 5 Flash at `low` thinking

The `goals` runs above sent no thinking level, so Flash reasoned at Mistral's
server default (§2). The app sends the model row's level, `low` by default. So
these three runs, with the Gym's new `--thinking-level low`, are closer to what
users get. Each run's manifest and every artifact record `low`. Same code as the
shipped rows of §8, `goals` only, 3 samples per run.

| Mistral 5 Flash, `goals` | Passed (of 102) | Median latency per case | Mean reasoning tokens per case |
|---|---|---|---|
| Server default (§8 shipped rows, 2 runs) | 94, 99 | 10.6 s | 1,838 |
| `low` (3 runs) | 99, 99, 97 | 4.8 s | 760 |

At `low` Flash scored at least as well, answered in half the time and spent
less than half the reasoning tokens. Its misses were the restraint scenarios of
§7 (`journal_quiet_wake_stays_quiet` 3, `gp_noop` 2 of 9), `tone_roast_ad`
(4 of 9, against 1 of 6 at the default), and one each of `ad_reuse_top_rated`
and `ad_no_double`. Five runs cannot separate the two levels on score, but the
latency and token difference is large and consistent. Nano and DeepSeek have
not been run at an explicit level yet.

Runs at `16f4e1dc18`, a pre-squash commit whose `lib/` is identical to the
shipped rows' (only eval and Gym code changed): `20261218T201133Z-65fbba68b03f`, `-159914f8e938`,
`-ebbaa682def8`.

