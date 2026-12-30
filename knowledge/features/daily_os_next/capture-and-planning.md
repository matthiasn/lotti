---
type: Feature Module
title: Capture and planning
description: The day agent's tool surface and wake modes, the draft and diff write paths, the recordings and transcription jobs Activity still reads, and the review fence that stops machine text overwriting the user's own words.
resource: ../../../lib/features/daily_os_next/agents/service
tags: [daily-os, capture, planning, transcription, tools]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-30T11:08:05Z }
stale_after: 2027-03-18
sources:
  - id: services
    resource: ../../../lib/features/daily_os_next/agents/service
    title: Capture and plan services
    last_modified: 2026-12-12
  - id: prompt-builder
    resource: ../../../lib/features/daily_os_next/agents/workflow/day_agent_prompt_builder.dart
    title: Day-agent prompt builder
    last_modified: 2026-10-06
  - id: workflow
    resource: ../../../lib/features/daily_os_next/agents/workflow
    title: Day-agent workflow and tool strategy
    last_modified: 2026-10-19
  - id: processing-runtime
    resource: ../../../lib/features/daily_os_next/services/day_processing_runtime.dart
    title: Durable processing runtime
    last_modified: 2026-12-13
  - id: state
    resource: ../../../lib/features/daily_os_next/state
    title: Controllers and runtime wiring
    last_modified: 2026-10-19
  - id: adr-0031
    resource: ../../../docs/adr/0031-batch-first-day-audio-capture.md
    title: ADR 0031 — Batch-first day audio capture
    last_modified: 2026-07-22
---

# The tool surface

A day is planned in its [planning chat](planning-chat.md): a chat wake calls
`draft_day_plan` or `propose_plan_diff` directly, then `reply_to_user`; what
either made waits on [a card](planning-chat.md#the-plan-card) for Save. The
older capture → parse → draft → refine wakes, their outbox jobs and their
tools are gone (ADR 0181); rows of those jobs left on a device are deleted at
start ([processing outbox](processing-outbox.md#rows-of-retired-kinds)).

`DayAgentStrategy` handles private observations itself and delegates the rest
through the workflow handler:

| Group | Tools |
|-------|-------|
| Scheduling | `set_next_wake` |
| Recall | `search_memory` |
| Knowledge | `propose_knowledge` |
| Matching | `match_to_corpus` |
| Planning | `draft_day_plan`, `propose_plan_diff`, `propose_task` |
| Week context | `write_day_summary` |
| Coordination | `issue_day_directive` (coordinator only), `raise_day_status` |
| Chat | `reply_to_user` and `propose_task` (chat wakes only) |

`DayAgentCaptureService` answers `match_to_corpus` and builds the task corpus.
A proposed task's `dueDate` is due at the last millisecond before the next local
date, even if a zone skips the final hour. Its ISO date fields must form a real
date before applying any explicit offset, and "today" or "tomorrow" is refused
([a proposed task](planning-chat.md#a-proposed-task)).

`DayAgentPlanService` writes the drafted plan as a `DayPlanEntity` under
`day_agent_plan:<dayId>`, plus `capture_to_plan` links, and persists
diffs as change sets and decisions.

# Wakes and their tools

A day agent wakes for a chat turn or on its own schedule; the coordinator is a
separate agent whose digest consumes status events and recent-day context in
the background, so it can revise the day's directive without making the day
agent own cross-day policy.

| Wake | Tools exposed |
|---|---|
| Planning chat | `draft_day_plan`, `propose_plan_diff`, `propose_task`, `write_day_summary`, `match_to_corpus`, `search_memory`, private observations, `propose_knowledge`, `raise_day_status`, and `reply_to_user`, which no other wake gets; see [planning chat](planning-chat.md) |
| Coordinator digest | Durable knowledge/recall, summaries, directives, status, and optional pre-warm scheduling — never plan mutation |
| Other coordinator wake | The matching, week, memory, directive and scheduling tools, but no planning ones: a plan it wrote would lock the day's own agent out ([identities](agent-identities.md#day-forward-cutover-no-migration)) |
| Other day-agent wake | The planning tools without the chat ones, plus the configured week, memory and scheduling capabilities |

The prompt is narrowed with the schema: the day chat rules reach only a chat
wake, and the digest contract only the digest
([wake prompt](wake-prompt.md)).

Inference has a per-wake **total** bound (`DayAgentInferenceTimeoutPolicy`):
90 seconds for a chat turn and 60 for any other wake, all well inside the
orchestrator's ten-minute run cap. Streamed reasoning does not extend it.
Crossing the bound cancels the provider stream inside the conversation, so a
late tool batch cannot mutate anything after the wake has failed.

# The transcription runtime never drops a signal

When an outbox
change arrives while `DayProcessingRuntime` is already draining, the runtime
must distinguish its own claim/status writes from genuinely new work. It
cancels the outbox subscription during the mutation phase, re-subscribes before
the due-work query, and lets that query schedule anything that arrived while
unsubscribed. A later change sets `_followUpNudgeRequested`, ensuring one immediate
follow-up within the same `_nudgeFuture`. Callers wait for that follow-up
without triggering a new drain for each internal status write. Disposal
rejects new requests and waits for active drains and network checks.

![The transcription runtime never drops a signal](diagrams/capture-and-planning-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Draining"]}
    [*] --> Idle
    Idle --> Draining: nudge sets _nudgeFuture
    Draining --> Draining: owned outbox writes while unsubscribed
    Draining --> Inspecting: drain returns, listener re-subscribed
    Draining --> Idle: drain throws — retry after failureRetryDelay (30 s)
    Inspecting --> FollowUpRequested: external change sets _followUpNudgeRequested
    Inspecting --> Idle: query schedules due work or finds none
    FollowUpRequested --> Draining: repeat within the active drain
    Idle --> Draining: due-work timer or external change
    Idle --> [*]: dispose
```

</details>

# What the write path enforces

The distinction matters for reading eval results and for trusting the model:

| Enforcement | Constraints |
|-------------|-------------|
| **Hard — throws `DayAgentCaptureException`**, rejecting the whole `draft_day_plan` call and handing the message back to the model, which retries | Day boundaries, `end > start`, allowed categories, committed-plan overwrite, model-authored `committed` blocks, `cal` blocks, unresolvable `taskId` |
| **Prompt contract only** | Block overlap, capacity, decided tasks actually being placed, blocker ordering |

So **the persisted plan is always *legal***, and inspecting it alone measures the
guards rather than the model. See [evaluation](evaluation.md).

Persisted capacity uses the `DayAgentConfig` attached to the executing
workflow, never a model-writable tool field. There are no working hours and no
past-start refusal: any hour of the plan day may hold a block, earlier hours of
today included, so the user can plan the morning in the afternoon or record
what they already did ([ADR 0183](../../../docs/adr/0183-any-hour-of-the-day-can-be-planned.md)).
Where work the model places *on its own* sits is a prompt rule, measured by the
evaluation's `notBeforeNow`.

## Three guards worth stating precisely

**Any hour of today may be planned, but new work defaults to after now.**
`draft_day_plan` and `propose_plan_diff` accept a block at any hour of the plan
day. What the planner is told is where work it places unasked goes: at or after
the wake's planning snapshot. The workflow captures that instant before
building the prompt and carries the same value through tool dispatch, after
memory, database, dependency and other context awaits, so the advertised start
cannot expire while context was loading.

The snapshot outlived the guard it was built for. Until ADR 0183, a block
planned before the snapshot was refused, and the threshold had moved between
rendering the prompt and enforcing it because the model thought in between —
13s to 152s in the eval. Every sampled `lateStart` cell started the day at the
instant the prompt read, `15:00:00.005877`, and lost by under six milliseconds.
The refusal is gone; the padded start still keeps the default honest.

The prompt therefore carries a top-level `<planning_window>` section —
`advertisedPlanningStart`, the first five-minute boundary at least three minutes
out — rather than the raw instant. It is **top-level on purpose**: the
constraint belongs to the day, not to a wake mode: nesting it under a mode's
section left every other wake deriving the threshold itself. Persistence validates against the same pre-inference
snapshot that produced this advertised start. Recomputing the padded boundary
after the model responds would otherwise judge the plan against a window the
model never saw.
Time-sensitive prompt inputs are built from that snapshot too: durable
knowledge staleness, digest periods, recent-week rollups, week context,
`<current_local_time>`, and `<planning_window>` must not disagree when an
earlier database or dependency await crosses a time boundary. Because those
context reads can themselves be slow, the workflow compares the day/window
projection again after they finish and rebuilds them from the fresh instant
when the projection changed. It performs the same check immediately before
inference, after persisting the user-message record and wake-template
provenance. If either write crosses a boundary, the workflow rebuilds the
time-sensitive sections and overwrites the same logical prompt entities, so
the model, persisted prompt, and writer all share the refreshed snapshot.

Late enough in the day, walking forward for that headroom runs past midnight,
and advertising 00:05 tomorrow would steer the model outside the plan day. So
the window then carries no `earliestStart` and `availableMinutes: 0`: nothing
is ahead, yet today's earlier hours stay plannable. Only a **past target day**
is `closed`, which keeps a wake that runs after midnight from treating
yesterday as a pristine future day. A draft for a closed day may persist
`blocks: []` over an empty baseline, and must repeat every block of a
non-empty one unchanged. The writer
rejects additions, removals, or edits against a non-empty baseline, so "closed"
cannot erase or rewrite work already on the day. A valid repeat is a true
no-op over the stored payload: labels, energy bands, budgets, pinned tasks, and
blocks are retained verbatim, even if a referenced task was deleted or moved
categories while inference ran; only the wake provenance and write timestamp
advance. The workflow also carries the exact baseline serialized into the
prompt through tool dispatch. The model's echo is validated against that
snapshot, including the section-tag neutralization applied during rendering,
while the accepted no-op still retains the original unsanitized stored payload.
This comparison decodes the historical stored shape rather than the current
block-creation contract, so a legacy block with a nullable title or AI reason
can still be repeated exactly without making those nulls valid for new blocks.
The writer re-reads the live plan inside the same transaction as the
no-op write, so an edit arriving during finalization wins too; a concurrent
deletion is reported as stale instead of being resurrected. The states are
deliberately distinct:

| `<planning_window>` | Meaning |
|---|---|
| `{"earliestStart": …, "availableMinutes": …}` | today — new work goes from here, and this is how much is left before midnight |
| `{"availableMinutes": 0}` | today with no five-minute slot left before midnight — nothing ahead, earlier hours still plannable; an empty draft is accepted |
| `{"closed": true}` | a past target day — add no block; a fresh draft may persist an empty plan |
| `+ {"capacityMinutes": …, "scheduledMinutes": …}` | added on a chat turn over a day that already has a plan — judge your *net* change against these, alongside whichever row above applies |
| `{"availableMinutes": …}` | the day has not begun |

Open drafts also require unique block IDs. Historical plans that already
contain duplicate IDs remain preservable in a closed-window no-op by comparing
the full block multiset, but no new draft can create another ambiguous plan.

`availableMinutes` is absent from the `closed` row deliberately: the day is
over, and a second signal saying so invites the model to reconcile two.

`advertisedPlanningStart` computes the day boundary with calendar arithmetic
(`DateTime(y, m, d + 1)`), not by adding 24 hours: on a DST transition day the
latter lands on 01:00 or 23:00 and would either advertise into tomorrow or
stop advertising an hour early. The write-path checks in `parsePlannedBlock`
and `parseEnergyBand` still add a fixed `Duration(days: 1)` to the day start,
so on a DST day the guard's boundary and the advertised one differ by an hour.

**The agent cannot create a `committed` block.** `committed` asserts that *the
user approved this block*, and exactly two things may say that: the user
committing the day through the UI, and `acceptPlanDiff` on an already-agreed
plan. So the only `committed` block the model may emit is a faithful repeat of
one the plan already had — same id, same start, same state — which is what a
re-draft over an agreed plan does. Anything else is rejected.

The guard is unconditional, not part of the former past-start rule, which is
why it was missed at first: guarding `committed` against *backdating* made the
hole look covered, while a forward-dated committed block persisted and projected to the UI
as agreed work. Observed in 4 of 9 archived eval runs, always a single 09:00
block titled "Already scheduled" — the model depicting the directive's
`alreadyScheduledMinutes` as existing commitments. That is a fair thing to want
to express; `drafted` expresses it without claiming a verdict the user never
gave. `committed` stays in the tool schema, unlike `cal`, because its
carry-forward use is real — removing it would force a re-draft to call approved
work `drafted` and silently un-commit it.

**An event on a block is the user's.** Only the block editor ties and unties one
(`DayAgentBlockActions`,
[ADR 0239](../../../docs/adr/0239-a-planned-block-can-hold-an-event.md)). The model is
shown `eventId` on a block and has no argument to set it. A redraft replaces the whole
block list, so `DayAgentPlanWriter._keepEvents` gives each held event back to the block
with the same id, or to an unlinked one with the same title that is neither a buffer nor
kept from the old plan, with the title, category and type that block had in the old plan
(not the event's current ones). The exact-repeat comparison of a closed day leaves events out. A `move_block`
change on such a block applies its times and reason and ignores title, category, type, task
and remainder. A redraft or a drop may still take the block off the day.

**Estimates are stated as they are.** The task corpus a chat turn sees as
`openTasks` carries `estimateMinutes`, and serialization normalises zero to
absent, because both creation paths store `Duration.zero` rather than null for
an unestimated task — passing `inMinutes` straight through would have told the
model that unsized work costs nothing, which is worse than saying nothing at
all. And absence alone is not enough: the rules say outright that a missing
estimate means **unsized, not free**, so it is given a deliberate slot with a
stated reason or left out, rather than totalling as zero against
`availableMinutes`.

**A malformed part does not cost the whole draft.** A rejected
`draft_day_plan` call throws away a finished plan and buys a second round trip
at best. The shapes models actually emitted are therefore recovered
rather than refused:

- `blocks` arriving JSON-encoded inside a string is decoded. When the string
  runs on past the array — the model closes it and keeps writing its other
  arguments, `"[{…}], \"dayDate\": …"` — the complete array it opens with is
  decoded and the trailing text ignored. Brackets inside string literals are
  skipped, so a `]` in a block title cannot end the array early, and an array
  that is itself malformed still fails. Losing the trailing arguments is safe:
  `dayDate` falls back to the date in `dayId`, which the wake fills in.
- A zero-length `buffer` block is dropped.
- An energy band that fails to parse is dropped while the schedule persists.
- A `reason` supplied where a closed-window baseline block had none is ignored
  for the exact-repeat comparison.
- A `remainingMinutes` on a block with no task is dropped — the field, not the
  plan. Nothing can hold the number, but a directive commitment is real work
  with no corpus task behind it, and failing the call cost the whole draft.

What stays fatal is anything that would nullify real work or persist a claim
that is not true: a zero-length `ai` or `manual` block, an `ai` block with no
reason, a block with no title, a block outside the day,
and a negative remainder. A titleless block stays refused because the
projection renders a missing title as a fixed fallback rather than anything the
user wrote.

**A partial placement is stated, not described.** When a task gets less time
than its estimate, its block carries `remainingMinutes` — the estimate minus
the minutes the plan gives it — and the `reason` explains the choice rather
than carrying the arithmetic. `PlannedBlock.remainingMinutes` is null for a
block that covers its whole task, and a negative value is rejected at the
write path rather than persisted as fact.

The field exists because the alternative did not work. The rules previously
asked the planner to say "that it is partial and how much remains" in prose,
and the estimated-capacity check had to recover those numbers from free text.
Three different renderings of one idea appeared in three consecutive
evaluation runs — "60 of the 180 estimated minutes", "only 60 min remain
before the 17:00 working-day end", "~120 minutes are deliberately left
unscheduled" — each needing its own pattern, and each new pattern risking a
false negative somewhere else. A declared number is checked by arithmetic
instead: it is credited when `allocated + remainingMinutes == estimate`, and a
declaration that does not add up is not rescued by prose that would have
qualified on its own.

**The day's remaining budget is stated, not derived.** `<planning_window>`
carries `availableMinutes` — time still ahead, bounded by the clock to
midnight *and* by capacity, whichever binds harder. Without it the model had to
combine `capacityMinutes` from the planning defaults with `earliestStart` from
the user message, and did not — measured as 780 minutes scheduled against 480
of capacity.

Same move as `advertisedPlanningStart`: compute what is already known rather
than asking the model to. It counts from the *advertised* start, so the budget
never describes minutes the model is told to leave, and it is suppressed when
the window is `closed`. Zero is a real answer: today with nothing ahead.

A chat turn over a day that already has a plan gets `capacityMinutes` and
`scheduledMinutes` *in addition to*
the temporal fields, not instead of them — a diff still needs the default start
and the clock-bounded remainder. A diff edits an
existing plan, so what matters is the *net* change — dropping a 180-minute block
to add another is net zero, and judging the addition against the unused
remainder alone would report a conflict that does not exist. Occupancy is
recomputed from the blocks rather than read from the denormalized
`scheduledMinutes`, which can drift; the projection and the agenda view
recompute for the same reason. A fresh draft replaces the plan wholesale, so
the whole-day budget is correct there.

The coordinator's separate `DayCapacityBudget.availableMinutes` is the total
plannable budget before `alreadyScheduledMinutes` is subtracted. It accepts zero
only once the target day has no time ahead (`remainingPlanningMinutes` is zero):
zero is then the honest ledger value and lets the planner agent issue a
directive that the day agent can receive before reporting omissions. Rejecting
zero while time remains prevents a digest from issuing a directive that permits
no work while the writer still requires a non-empty plan.

On a closed day, or one with nothing ahead, an empty plan is a coherent
result. Empty plans remain invalid while the day has time ahead, and the
planning rules and the `draft_day_plan` `blocks` schema
both say so: with nothing responsibly placeable (no work asked for, or all of it
blocked or over capacity) the model sends one `buffer` block whose `note` says
why. Before that was stated, models sent `blocks: []`, took the rejection, and
retried with invented work. On a closed day empty plans are valid only over an
empty baseline; a non-empty baseline must be preserved block-for-block.

The rules pair it with what to do when the work does not fit: decide visibly —
leave work out and name it, or place a task for less than its estimate and say
so — rather than running past the end of the day or quietly shrinking
estimates so everything appears to fit.

Omitted work is **never a block**. In particular, a zero-duration
`UNSCHEDULED` placeholder is not a representation of a trade: `end > start`
correctly rejects it, costs a model retry, and leaves no usable plan artifact.
The planning rules therefore say explicitly that every block has a later end
and omitted work belongs in an existing block reason. When there is no retained
block to carry that reason, the planner must raise `attentionNeeded`, use the
typed reason matching the conflict (`overCommitted`, or
`directiveUnsatisfiable` for a binding directive), and name the omitted work in
the status note.

**A block that names a task is filed under that task's category.** The block's
own `categoryId` and its `taskId` were each validated against the agent's
allow-set but never against *each other*, so a block could carry a task from one
area and bill its time to another — `plannedMinutesByCategory` and every rollup
built on it read that field.

Derived rather than rejected: the task's category is the only correct answer, so
asking the model to guess it would cost a round trip to learn something already
known. Safe by construction, because `resolveAllowedTaskIds` only returns tasks
whose category this agent may touch — the derived value is always inside the
allow-set the block was checked against. That resolver now returns
id → category from the same read that filters, so the two facts cannot drift
apart again. Blocks with no task (buffers, breaks, manual blocks) keep the
category the model chose, and an uncategorised task leaves it alone rather than
nulling it out of every rollup.

`categoryForPlannedBlock` states the rule once and **both doors apply it** — a
fresh `draft_day_plan` and an accepted `propose_plan_diff`. Enforcing it on one
door only is precisely how the original mismatch existed, so the diff route
derives at *acceptance* rather than at proposal: a ChangeSet is durable and
synced, so one written before this rule, or by a peer on an older build, is
filed correctly when the user accepts it instead of persisting the old
mismatch. A move re-derives even when it only shifts times, which is what makes
that self-healing.

**The agent cannot emit a `cal` block at all**, through either `draft_day_plan` or
`propose_plan_diff`, and the type is absent from both tool schemas. `cal` means
"imported calendar event", and no calendar reaches this agent — `calendarBlocks`
is a deferred parameter `RealDayAgent` drops, and no context section renders
events. Such a block could therefore only assert an import that never happened,
and `DayAgentPlanEditor` would then refuse to edit it, **leaving the user a block
they can neither change here nor find in a calendar.** All of this reverses
together if calendar events are ever rendered into the prompt.

**A block's `taskId` must resolve to a live task in a category this agent may
touch, on both routes.** `decidedTaskIds` is an argument the model writes itself,
so it is resolved against the journal rather than trusted — and a
`propose_plan_diff` snapshot is held to the same standard, because an accepted
diff copies its `taskId` onto the live plan while the approval summary shows only
title and times. An unchecked reference would be **approved unseen**.

# Batch-first durable voice capture

**No surface in the app starts a Daily OS voice session any more.** The
recorder that did — a controller of its own behind a round voice button, on
Capture, Refine and last on onboarding's first-task step — has been removed:
the planning chat records through the shared agent chat composer, and
onboarding's first task is recorded on the real task page with the recorder
every task uses ([onboarding](../onboarding.md#the-first-task-on-the-real-task-page)).

What that recorder wrote is still read. A recording it saved is a
`JournalAudio` carrying `DayAudioContext` provenance — the recording-session
id, a deterministic UUIDv5 activity id (`audioActivityEntryIdForSession`),
the selected `dayId`/`planDate` and the capture intent (`dayPlan` /
`dayRefine`) — and its transcription is a durable job in the
[processing outbox](processing-outbox.md). A recording whose job is still
pending is retried there under the outbox's own rules, and a job that was
never published is restored from the recording's own provenance
(`restoreTranscriptionIntent`). A job that already exists is not requeued by
that repair: one that has ended as `failed` stays failed.

There was never a streaming or realtime transcription path, and there is no
live transcript.

# The review fence

Each unsubmitted recording card embeds `EditorWidget` keyed by the recording's
journal id — **the same Quill editor, toolbar and save path used everywhere else
in the app**; there is no separate text dialog.

Because that save flows through generic journal persistence,
`DayAudioReviewFence` (started with the processing runtime) listens to journal
audio update notifications and terminalizes any non-terminal transcription job
whose recording now carries user-authored `entryText` via `satisfyWithReviewedText`.

**"User-authored" is derived, not flagged**: non-empty text that no machine
transcript on the entity produced.

The transcript writer applies the same invariant, so a late-arriving machine
transcript is recorded as a receipt but **never overwrites reviewed wording**. A
claim revoked mid-attempt — reviewed text or deletion — surfaces as
`DayProcessingClaimRevokedException`, which the processor treats as a benign
deferral.

# Denormalized day columns

`JournalAudio` writes denormalize `dayContext.dayId` and
`dayContext.recordingSessionId` into **indexed journal columns**. Activity and
outbox repair therefore perform bounded day/session lookups instead of
deserializing the full audio history. The schema migration backfills existing
rows and preserves one canonical owner for each stable recording session.

# Attribution

When Capture attaches the transcript to the persisted `JournalAudio`,
`TranscriptAttributionCoordinator` has **already** created an in-memory
attribution session before inference — whenever the coordinator is available,
independently of the concrete transcriber implementation.

The resulting `AudioTranscript` carries a stable sub-id and embedded attribution;
unreported provider cost stays null. Attribution is projected **only after the
journal update confirms it applied**, while the embedded carrier remains
authoritative.

Provider failures, empty transcripts, rejected transcript persistence and user
cancellation all terminalize **without a carrier**; process interruption leaves
no fabricated terminal record. See [AI attribution](../ai/attribution.md).

# Activity

The Day header exposes Agenda, Day, Activity and
[Map](ui-surfaces.md#the-map-tab). Activity is a **local
chronological projection** over day-scoped `JournalAudio`, outbox state, typed
and voice `CaptureEntity` check-ins, and the generated plan. It keeps the day's
already-tracked sessions visible in a `TimeSpentCard`, including before the first
plan exists.

It remains available offline and keeps the prior list visible during background
refresh. A saved recording can be played, retried, deleted (cancel job, then
soft-delete the journal entry), edited in place, or used: **Use** says its
words in the day's [planning chat](planning-chat.md).

Missing local audio is reported to both Activity and the agent context, and
setup-required rows link directly to AI settings.
