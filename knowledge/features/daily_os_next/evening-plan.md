---
type: Feature Module
title: Daily OS Evening Plan
description: The evening planning chat — a per-day plan register whose turns are an agent-led chat of A2UI planning cards, filled by taps and by one pinned model call per spoken or typed answer, the banners that offer it, and the planning goal a confirmed plan checks off.
resource: ../../../lib/features/daily_os_next/services/evening_plan_service.dart
tags: [daily-os, evening-plan, planning-chat, must-do, carry-over, banner, goal-follow]
status: draft
generated: { by: claude-code/fable-5.2, at: 2026-12-04T22:00:00Z }
stale_after: 2027-03-06
sources:
  - id: record
    resource: ../../../lib/classes/evening_plan.dart
    title: EveningPlanData, its items, carry-overs and turns
    last_modified: 2026-12-04
  - id: session
    resource: ../../../lib/features/daily_os_next/logic/evening_plan_session.dart
    title: Session steps, candidates, budget and the plan day
    last_modified: 2026-12-04
  - id: thread
    resource: ../../../lib/features/daily_os_next/logic/evening_plan_thread.dart
    title: The planning catalog's parts and a turn's stored surface
    last_modified: 2026-12-06
  - id: turn
    resource: ../../../lib/features/daily_os_next/logic/evening_plan_turn.dart
    title: Applying a model turn to the plan
    last_modified: 2026-12-04
  - id: tool
    resource: ../../../lib/features/daily_os_next/agents/tools/evening_plan_turn_tool.dart
    title: The record_planning_turn tool, system message and prompt
    last_modified: 2026-12-04
  - id: service
    resource: ../../../lib/features/daily_os_next/services/evening_plan_service.dart
    title: EveningPlanService
    last_modified: 2026-12-04
  - id: prompts
    resource: ../../../lib/features/daily_os_next/services/evening_plan_prompts.dart
    title: EveningPlanPrompts — banners and the planning goal
    last_modified: 2026-12-04
  - id: controller
    resource: ../../../lib/features/daily_os_next/state/evening_plan_controller.dart
    title: EveningPlanController
    last_modified: 2026-12-04
  - id: prompt-providers
    resource: ../../../lib/features/daily_os_next/state/evening_plan_prompt_providers.dart
    title: Settings, the evening reminder and the banner source
    last_modified: 2026-12-04
  - id: providers
    resource: ../../../lib/features/daily_os_next/state/evening_plan_providers.dart
    title: The turn model call and the service wiring
    last_modified: 2026-12-04
  - id: page
    resource: ../../../lib/features/front_agent/ui/evening_plan/evening_plan_page.dart
    title: EveningPlanPage — the front chat's AgentChatView over the plan's turns
    last_modified: 2026-12-06
  - id: catalog
    resource: ../../../lib/features/front_agent/ui/evening_plan/evening_plan_catalog.dart
    title: The planning catalog, with the front chat's quick replies
    last_modified: 2026-12-06
  - id: front-surfaces
    resource: ../../../lib/features/front_agent/ui/a2ui/front_reply_surfaces.dart
    title: FrontReplySurfaces — the one surface host both chats draw on
    last_modified: 2026-12-06
  - id: parts
    resource: ../../../lib/features/daily_os_next/ui/widgets/evening_plan_parts.dart
    title: What each part shows and does
    last_modified: 2026-12-06
  - id: glance
    resource: ../../../lib/features/daily_os_next/ui/widgets/evening_plan_glance_cards.dart
    title: Day shape, plan so far, quick replies
    last_modified: 2026-12-06
  - id: follow
    resource: ../../../lib/features/goals/service/goal_follow_service.dart
    title: GoalFollowService
    last_modified: 2026-12-04
  - id: adr-0180
    resource: ../../../docs/adr/0180-evening-plan-is-a-register-filled-by-taps.md
    title: ADR 0180 — The evening plan is a register that taps fill
    last_modified: 2026-12-04
  - id: adr-0181
    resource: ../../../docs/adr/0181-the-evening-plan-agent-leads-a-chat-of-planning-cards.md
    title: ADR 0181 — The evening plan agent leads a chat of planning cards
    last_modified: 2026-12-06
---

The evening plan is a short chat that ends in a confirmed plan for the next
day: one must-do, up to three further items, an estimate for each, and a start
cue with a first step for the must-do. Why it is built the way this page
describes is [ADR 0180](../../../docs/adr/0180-evening-plan-is-a-register-filled-by-taps.md)
for the register and [ADR 0181](../../../docs/adr/0181-the-evening-plan-agent-leads-a-chat-of-planning-cards.md)
for the chat.

# The record

One `AgentDomainEntity.eveningPlan` row per planned day:

- id `evening_plan:<dayId>` (`eveningPlanEntityId`), where `dayId` is
  `dayAgentIdForDate(planDate)` — the same day key the day plan uses
- owned by the Daily OS planner agent (`dailyOsPlannerAgentId`)
- a mutable register: concurrent versions resolve newest `updatedAt` wins
  (`agent_lww_timestamp.dart`), and `EveningPlanService.save` writes with the
  stored row's vector clock, so a write succeeds that row on every device

`EveningPlanData` holds the plan *and* the state of the session that makes it:

| Field | Meaning |
|-------|---------|
| `items` | The plan, in order. **The first item is the must-do.** Each has a title in the user's wording, an optional `taskId` or `goalId`, `estimateMinutes`, `startCue`, `firstStep` and an `outcome` (open, done, moved, dropped) |
| `candidates` | Things the user named that are not in the plan (yet) |
| `carryOvers` | What the day before left unfinished, each with the one decision made on it (tomorrow, move with `movedTo`, drop) |
| `freeMinutes` | The free time shown during planning: working hours less the day's appointments, null when working hours cannot be read |
| `confirmedAt` | Null on a draft. Set on every confirmation, so it is the time of the latest confirmed revision |
| `sessionId` | The run key the session's model calls are billed under |
| `turns` | The chat, in order: what the user said, the agent's words, and the app's own questions (`fromApp`), each tagged with the step it was said at. A turn's cards are its `surface`, an A2UI v1.0 `createSurface` of the planning catalog |
| `openerDone`, `furtherItemsDone` | The two answers a plan cannot show by its content |

# The session is a function of the record

There is no stored "current step". `eveningPlanStep(plan)` computes the first
step the plan has not settled, so resuming a draft and continuing a session are
the same computation, and a step the user's own words already answered is
skipped because its answer is in the plan.

```mermaid
stateDiagram-v2
    [*] --> opener
    opener --> leftovers: openerDone, an undecided carry-over
    opener --> mustDo: openerDone, none undecided
    leftovers --> mustDo: every carry-over decided
    mustDo --> estimates: a must-do without an estimate
    estimates --> furtherItems: must-do estimated
    furtherItems --> estimates: furtherItemsDone, an item without an estimate
    furtherItems --> startCue: furtherItemsDone, all estimated
    estimates --> startCue: all estimated
    startCue --> confirm: must-do has cue and first step
    confirm --> done: confirmedAt set
    done --> [*]
```

`estimates` appears twice on purpose: the must-do is estimated before the
further items are chosen, so their running total starts from a real number.

`EveningPlanChatState.step` is `reopened ?? eveningPlanStep(plan)`. `reopened`
is the one piece of state that is not in the record: an answered card opened
again from its line. It closes on the card's answer, except that

- the leftovers card stays open until its Done, and
- the confirm card of a saved plan stays open across its in-place edits and
  closes on Save alone.

# The chat

**The chat is the front chat's own, not a second one.** The page lives in
`front_agent/ui/evening_plan/` (only the shell routes to it, so the layer
order allows it) and draws `turns` with the same `AgentChatView` the front
chat uses — conversational, voice first, at the prose measure: the agent's
words as unboxed prose, the user's in the soft bubble, the typing dots, the
same composer and recorder. Each turn's cards are drawn through
`replyBodyBuilder` on the front chat's `FrontReplySurfaces`, given the
planning catalog in place of the reply catalog, inside a `FrontReplyScope`.
Quick replies are the front catalog's own component
(`frontQuickRepliesComponent`): the same chips, sent as the user's words, and
tappable only under the latest turn while nothing is in flight. Logic and
state stay in `daily_os_next`.

A card stores only its component and at most an item id or reply words; it
draws the plan as it stands (`EveningPlanPartBuilder`).

| Part | Settles | Shown |
|------|---------|-------|
| `Opener` | the opener | by the app only: the way straight to the cards |
| `Leftovers`, `MustDo`, `MoreItems`, `Estimate` (item), `StartCue`, `Review` | its step | by the agent, or by the app when the agent left it out |
| `DayShape` | — | the working day as a bar with its appointments, and the free time; the app shows it beside `MustDo` |
| `PlanSoFar`, `Budget` | — | the plan compactly; the meter alone |
| `QuickReplies` (options) | — | up to `eveningPlanQuickRepliesMax` answers, each sent as the user's words — a model turn. Dropped from a turn that also shows a step card, whose taps answer for free |

Only a step card's **latest showing** is live. There it is open while its
step is unanswered or opened again, and folds to its answered line with
Change otherwise. An earlier showing reads as answered without Change, or
shows nothing while unanswered. An estimate folds once picked; the Review card
changes it after that.

```mermaid
flowchart TD
  OPEN["session opens"] --> ASK
  TAP["a tap on a card"] --> ASK
  TURN["a model turn: say + show"] --> ASK
  ASK{"askOpenCard:<br/>was the open step's card<br/>the last card shown?"}
  ASK -- yes --> DONE["nothing added"]
  ASK -- no --> APP["the app's own turn:<br/>the step's question + its card"]
```

A model turn whose words changed the plan's items or leftovers but showed no
card gets `PlanSoFar`, so a decision made by voice is on screen as a fact and
not only in the agent's paraphrase.

`askOpenCard` runs in the controller on open, after every tap and after every
model turn, so the app asks whatever the agent left out without a model call
and a session cannot skip a step. Opening a session stores nothing until the
first change. Reopening a step whose card the chat never showed — a plan saved
by words alone — asks that card at the end (`askCard`).

# Two ways to answer, one of which costs

| Input | Path | Cost |
|-------|------|------|
| A tap on a card | `EveningPlanController` edits the plan and stores it | none |
| Spoken or typed words | `EveningPlanController.say` → `EveningPlanService.answer` → **one** model call | one request |

The model call is a one-shot generation, not an agent wake:

- **Model**: the Daily OS planner template's profile, its thinking model
  (`dayAgentProfileProvider`). Without one the call throws
  `EveningPlanUnavailableException`, the page says so, and the cards go on
  working.
- **Shape**: a static system message (one cacheable prefix for every turn of
  every session), a user message rendered from the plan, the day's appointments
  and suggestions, the last `eveningPlanTurnHistory` turns with the cards each
  showed, and the open card, and a single tool, `record_planning_turn`, pinned
  by tool choice. Its `say` is the agent's turn and `show` the cards under it;
  every other field is a card's answer.
  Temperature 0.2, at most `eveningPlanTurnMaxTokens` tokens, thinking turned
  down.
- **Reading the answer**: `applyEveningPlanTurn` trusts nothing the model names
  further than the plan can check. An item reference resolves against the
  plan's items, candidates and suggestions, by id and then by title. Malformed
  fields are skipped one by one, and so are cards it may not show: the
  opener, an unknown name, an estimate of no plan item, quick replies without
  words.
- **Billing**: attributed to the planner agent with the plan's `sessionId` as
  run key, which is what the cost pill in the page header totals.

After `eveningPlanTurnSoftCap` spoken or typed answers the composer asks
before another model call.

Something the user says that is not about the plan comes back as `note` and is
saved as a journal entry at once.

# Writes

Every change is stored as it is made, through one serialized write queue in the
controller, so leaving at any point loses nothing.

```mermaid
flowchart TD
  EDIT["a tap or a model turn changes the plan"] --> Q{"plan confirmed,<br/>or being confirmed now?"}
  Q -- no --> SAVE["EveningPlanService.save<br/>draft row"]
  Q -- yes --> CARRY["_applyCarryOvers<br/>decisions not yet applied:<br/>task re-placement, previous plan's outcomes"]
  CARRY --> STORE["save with confirmedAt = now"]
  STORE --> ON["EveningPlanPrompts.onConfirmed"]
  ON --> HABIT["first time, goal set up:<br/>planning habit checked off"]
  ON --> BANNERS["start and resume banners retired,<br/>morning banner brought up to date"]
```

- **A draft changes no task.** The carry-over decisions reach their tasks only
  in `confirm`, through `DayAgentShutdownService.recordCarryoverDecision`.
- **Task changes go before the confirmed row.** They are safe to repeat, so a
  failure in the middle leaves a draft whose next confirmation finishes the
  job, never a confirmed plan whose decisions were lost.
- **Every edit of a confirmed plan is a new confirmed revision**: checking an
  item off the next day goes through the same `confirm`. It writes only the
  carry-over decisions that differ from the stored confirmed plan's, so a
  revision that changes none touches no task, and one that changes a decision
  re-places that task alone.
- **The day before's plan is read after the task writes**, and the outcomes
  go onto what is stored then: a revision of it that synced in meanwhile is
  kept.
- **A session that saved the plan writes no draft again.** A tap queued while
  the first confirmation was still under way is stored as a revision of the
  saved plan (`_confirmed` in the controller), never as a draft over it.
- **No tap changes the plan while a model answer is on its way**: the answer
  was asked about the plan as it stood and replaces it whole.
- **A dropped task that is re-placed is opened again.** Dropping rejected
  the task; triage's `defer` opens a rejected task as it sets the date, so a
  drop changed to tomorrow or another day — on a saved plan, or after a
  confirmation that failed half way — leaves the task and the plan agreeing.
- **A task written by a confirmation that then failed to store** is written
  again by the next one, whatever the decision says then: the stored plan
  cannot vouch for it. The service remembers these in memory only, so a
  restart between the failure and the retry forgets them.
- **A note that was not stored fails the turn** (`saveNote` throws), so the
  words stay in the composer instead of being reported as kept.
- **Only a leftover with a task can be moved to another day.** An item in the
  user's own words has no date to move, so `decideCarryOver` ignores a move
  for it and the card offers it tomorrow or drop.
- **Further items are distinct and at most `eveningPlanFurtherItemLimit`**,
  from a tap or a model turn alike; what a model names beyond that stays among
  the candidates. An estimate said of a candidate is kept on it, and
  something new that a model turn names twice is one item.
- A write that fails sets `EveningPlanFailure.notSaved`; what the user chose
  stays on screen.

# Banners

The three banners are `goalNudge` rows owned by the planner agent, with ids
`evening_plan_nudge:<dayId>:<start|resume|morning>` — one per day and kind, the
same on every device. They are **not** the planning goal's banners: that goal's
own sweep would retire them the moment its day is done, and a goal banner opens
the goal rather than the chat.

```mermaid
stateDiagram-v2
    [*] --> start: raiseStart — reminder time, or a followed goal done
    start --> resume: a session left with a draft
    start --> morning: plan confirmed
    resume --> morning: plan confirmed
    start --> [*]: stale at plan-day midnight (04:00 when raised after midnight)
    resume --> [*]: stale the day after the plan day
    morning --> [*]: must-do no longer open, or stale the day after the plan day
```

- **One prompt per evening.** `raiseStart` does nothing when the evening
  already has its start banner, a draft or a confirmed plan.
- **The morning banner is written at confirmation and held back until its
  day.** `activeEveningPlanNudgesProvider` shows it only once the plan day has
  begun (`eveningPlanDateFor(now)` is past it), and arms a timer for that
  moment and for each `staleAt`.
- The must-do's title, cue and first step are the user's own wording, so they
  ride in the banner's private copy keys and show only while private entries
  do.
- A tap opens `/calendar/plan/<date>`.

`activeEveningPlanNudgesProvider` is the third entry of
`nudgeBannerSourcesProvider`, registered in `app_bootstrap.dart` — see
[banner nudges](../nudges.md).

# What raises the prompt

```mermaid
sequenceDiagram
    participant J as followed goal (Phase A)
    participant F as GoalFollowService
    participant W as WakeOrchestrator
    participant P as planning goal (Phase A)
    participant E as eveningPlanFollowedGoalDone
    J->>F: onTodayPortionMet(agentId)
    F->>W: enqueueManualWake(follower, token goal-followed-done:<agentId>)
    W->>P: wake
    P->>E: onFollowedGoalDone, only while its own day is open
    E->>E: prompt enabled? raiseStart(now)
```

Two triggers, both ending in `EveningPlanPrompts.raiseStart`:

1. **A followed goal's day is done.** The planning goal follows another goal —
   the journal goal, typically — through an `AgentLink.goalFollows`. The
   mechanism is generic and lives in goals: see
   [goal agents](../goals.md#goals-that-follow-goals).
2. **The evening reminder.** `eveningPlanReminderProvider` arms a timer for the
   configured time (default 20:30) and re-arms for the next evening. An app
   opened after that time raises the prompt at once.

The plan day of an evening is `eveningPlanDateFor(now)`: tomorrow, or today
while the clock is before `eveningPlanEveningEndHour` (04:00), so a session
that runs past midnight still plans the day it meant.

# The planning goal

`EveningPlanPrompts.setUp` creates, once, a habit (`evening_planning_habit`,
daily) and a goal agent (`evening_planning_goal`) whose single criterion is
that habit, with automatic report updates off. The ids are fixed so every
device sets up the same goal. A plan's first confirmation records the habit
for the evening the plan was made on, which is what makes the goal done for
the day.

The goal is created only on opt-in: the toggle in Daily OS settings, or the
"remind me every evening" offer the page shows after a confirmed plan while
the prompt is off. A plan can be made and used without it.

# Settings

| Setting | Where it lives | Synced |
|---------|----------------|--------|
| Prompt on or off | settings DB, `DAILY_OS_EVENING_PLAN_ENABLED` | no — per device |
| Reminder time, minutes after midnight | settings DB, `DAILY_OS_EVENING_PLAN_REMINDER_MINUTES` | no — per device |
| The goal the planning goal follows | `AgentLink.goalFollows` | yes |

# Gotchas

- **`onTodayPortionMet` fires on every persisted tick of a done day**, not only
  the first. It is safe here because `raiseStart` is idempotent per evening.
- **The banners are goal-kind banners, so they show where those do**: on the
  Tasks, Daily OS and Habits surfaces (`nudgeKindShowsOn`), not on People or
  in Settings. A journal goal completed elsewhere raises the row at once; the
  banner appears when the user reaches one of those surfaces.
- **The page does not re-read the record while open.** A change synced in from
  another device shows on the next open; the newer write wins.
- **A stored surface may be updated in place.** The front chat's host
  tries `updateDataModel` then `updateComponents` on a turn whose surface
  changed (a draft re-read after sync), and recreates it when that is
  refused; one the processor refuses outright is logged by its error code
  only, and the turn keeps its words.
- **An unknown component is not refused at create time.** The processor
  refuses a part whose properties break its schema, not one it has no
  builder for; `applyEveningPlanTurn` is what keeps unknown names out of the
  record.
- **A turn that is not taken keeps the user's words.** The page clears its
  draft only when `say` took the turn; a failure shows under the thread with
  Retry, which sends the same words again.
- **The thread is built lazily.** `AgentChatView` is a builder list: a turn
  scrolled far out of view is not built, so a test that looks for an early
  card gives the view the height to build it.

# Related

- [Shutdown](shutdown.md) — the carry-over decision this session reuses.
- [UI surfaces](ui-surfaces.md) — the Day page whose header menu starts a
  session.
- [Goal agents](../goals.md) — Phase A, and goals that follow goals.
- [Banner nudges](../nudges.md) — the dock the three banners show in.
