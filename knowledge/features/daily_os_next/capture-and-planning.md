---
type: Feature Module
title: Capture and planning
description: The day agent's tool surface and wake modes, the draft and refine write paths, batch-first durable voice capture, and the review fence that stops machine text overwriting the user's own words.
resource: ../../../lib/features/daily_os_next/agents/service
tags: [daily-os, capture, planning, transcription, tools]
status: stable
generated: { by: claude-code/fable-5.1, at: 2026-10-27T01:00:00Z }
stale_after: 2027-02-01
sources:
  - id: services
    resource: ../../../lib/features/daily_os_next/agents/service
    title: Capture and plan services
    last_modified: 2026-10-24
  - id: prompt-builder
    resource: ../../../lib/features/daily_os_next/agents/workflow/day_agent_prompt_builder.dart
    title: Day-agent prompt builder
    last_modified: 2026-10-06
  - id: workflow
    resource: ../../../lib/features/daily_os_next/agents/workflow
    title: Day-agent workflow and terminal-tool strategy
    last_modified: 2026-10-19
  - id: processing-runtime
    resource: ../../../lib/features/daily_os_next/services/day_processing_runtime.dart
    title: Durable processing runtime
    last_modified: 2026-07-27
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
`draft_day_plan` or `propose_plan_diff` directly, then `reply_to_user`. The
capture → parse → draft → refine wakes below are the older path. **Nothing in
the app enqueues them any more** (ADR 0181): jobs already queued on a device
still drain, and the [planner evaluation](evaluation.md) still drives them.

`DayAgentStrategy` handles private observations itself and delegates the rest
through the workflow handler:

| Group | Tools |
|-------|-------|
| Scheduling | `set_next_wake` |
| Recall | `search_memory` |
| Knowledge | `propose_knowledge` |
| Capture / Reconcile | `submit_capture`, `parse_capture_to_items`, `match_to_corpus`, `link_capture_phrase_to_task`, `break_capture_link`, `surface_pending_decisions`, `apply_triage`, `create_task_from_phrase` |
| Planning | draft and refine tools, plus `summarize_recent_patterns` |
| Week context | `write_day_summary` |
| Coordination | `issue_day_directive` (coordinator only), `raise_day_status` |
| Chat | `reply_to_user` (chat wakes only) |

`DayAgentCaptureService` owns the direct Capture/Reconcile mutations.
**`apply_triage` and `create_task_from_phrase` both enforce the planner
identity's category allow-list** — the planner cannot close, re-date, or create
tasks outside its configured categories.

`submit_capture` persists a `CaptureEntity` and enqueues a durable
`parseCapture` outbox job. Its executor later starts the agent wake with a
`capture_submitted:<captureId>` trigger token. **The caller supplies the selected
planning day independently of the recording timestamp**, so reusing a retained
check-in from a past or future Day Activity view cannot enqueue work into the
wrong workspace.

`DayAgentPlanService` writes the drafted plan as a `DayPlanEntity` under
`day_agent_plan:<dayId>`, plus `capture_to_plan` links, and persists refine
diffs as change sets and decisions.

# Why one plan is multiple wakes

The user-facing Capture/Reconcile/Draft journey intentionally has **two model
wakes**: one turns the transcript into reviewable capture items, and a second
turns the user's selections into a plan. The coordinator is a third, separate
agent: its digest consumes status events and recent-day context in the
background, so it can revise the day's directive without making the day agent
own cross-day policy.

Each user-facing wake now has a narrow tool surface:

| Wake | Tools exposed |
|---|---|
| Planning chat | `draft_day_plan`, `propose_plan_diff`, `create_task_from_phrase`, `match_to_corpus`, `search_memory`, private observations, `propose_knowledge`, `raise_day_status`, and `reply_to_user`, which no other wake gets; see [planning chat](planning-chat.md) |
| Capture submitted | `parse_capture_to_items` only |
| Drafting | `create_task_from_phrase`, `raise_day_status`, `draft_day_plan` |
| Refine | `create_task_from_phrase`, `propose_plan_diff`, durable knowledge/recall, `write_day_summary`, and `raise_day_status` |
| Coordinator digest | Durable knowledge/recall, summaries, directives, status, and optional pre-warm scheduling — never capture or plan mutation |

The parser and drafter tools are **terminal artifacts only in their owning wake
mode**. Once either one is accepted there, `DayAgentStrategy` completes that
conversation immediately rather than asking the provider for a prose wrap-up.
It also stops processing the current tool-call batch, so nothing can mutate
state after the terminal artifact. Any later calls already batched by the
provider are persisted as rejected/skipped without execution, so evaluation
still sees the ordering violation. Rejected calls before the terminal artifact
continue so the model can repair them. This matters twice: an unrestricted
drafting wake can re-parse, triage, search and summarize before it plans, and
continuing after the final write adds another provider call after the requested
artifact already exists. Refine never exposes the full-draft writer, so it
cannot overwrite its baseline instead of producing a reviewable diff.

The prose is narrowed with the schema, not merely the tool definitions. Capture
wakes see only capture rules and their worked example; drafting wakes see only
planning/drafting rules and their overcommit example; refine and digest each see
their own contract. This prevents a draft model from following an advertised
capture instruction for a tool that is intentionally absent.

Inference also has a mode-specific **total** bound: 20 seconds for capture,
30 seconds for refine, 60 seconds for a general wake, and 30 seconds for a draft
unless the user chose longer. The draft bound is the one setting
(*Settings → Daily OS → Planning time limit*: 30 s, 1, 2 or 5 minutes,
device-local, `DailyOsPreferences.draftTimeout`), because a local model on
modest hardware may need minutes to serialise a day; every choice stays well
inside the orchestrator's ten-minute run cap. Streamed
reasoning does not extend the deadline: reasoning that never reaches the
terminal artifact is still user-visible waiting. Crossing the bound cancels the
provider stream inside the conversation. This is distinct from the
orchestrator's outer hard timeout: cancellation at the inference edge prevents
a late tool batch from mutating after the outbox has started a retry.

Durable scheduling has a matching no-lost-signal invariant. When an outbox
change arrives while `DayProcessingRuntime` is already draining, the runtime
must distinguish its own claim/status writes from genuinely new work. It
cancels the outbox subscription during the mutation phase, re-subscribes before
the due-work query, and lets that query schedule anything that arrived while
unsubscribed. A later change sets `_followUpNudgeRequested`, ensuring one immediate
follow-up after `_nudgeFuture` clears. This avoids both a lost capture and the
redundant drain chain that would result from treating every processor status
write as a new enqueue.

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Draining: nudge sets _nudgeFuture
    Draining --> Draining: owned outbox writes while unsubscribed
    Draining --> Inspecting: drain returns, listener re-subscribed
    Draining --> Idle: drain throws — retry after failureRetryDelay (30 s)
    Inspecting --> FollowUpRequested: external change sets _followUpNudgeRequested
    Inspecting --> Idle: query schedules due work or finds none
    FollowUpRequested --> Draining: active future clears, immediate nudge
    Idle --> Draining: due-work timer or external change
    Idle --> [*]: dispose
```

# What the write path enforces

The distinction matters for reading eval results and for trusting the model:

| Enforcement | Constraints |
|-------------|-------------|
| **Hard — throws `DayAgentCaptureException`**, rejecting the whole `draft_day_plan` call and handing the message back to the model, which retries | Day boundaries, configured working-hours bounds, `end > start`, same-day past-start, allowed categories, committed-plan overwrite, model-authored `committed` blocks, `cal` blocks, unresolvable `taskId` |
| **Prompt contract only** | Block overlap, capacity, decided tasks actually being placed, blocker ordering |

So **the persisted plan is always *legal***, and inspecting it alone measures the
guards rather than the model. See [evaluation](evaluation.md).

The working-hours guard and persisted capacity use the `DayAgentConfig`
attached to the executing workflow; neither value is a model-writable tool
field. A model can shorten or omit work and surface `overCommitted`; it cannot
make an impossible day appear to fit by leaving a clock gap and extending its
last block past the configured end. Malformed free-text working hours remain
unenforced rather than being replaced with invented defaults.

**A capture may parse to nothing.** `parse_capture_to_items` accepts an empty
`items` array, meaning "this capture holds nothing to act on" — the only honest
answer to a transcript like *"Nothing much on today."* It used to be rejected,
which left a model that had correctly found nothing with no compliant move:
invent an item, or skip the call and trip `MissingCaptureParseException` and a
forced retry. It was the second most frequent rejection across the eval runs,
and six of seven were that same capture.

An empty parse is not a no-op. `persistParsedItems` replaces a capture's items
wholesale, so it clears an earlier parse rather than leaving a stale queue in
the reconcile panel — which is what makes "nothing here" a correction the model
can actually make. It also writes `CaptureEntity.parseCompletedAt`, the durable
completion signal shared by the workflow, the outbox executor, and Activity's
retry path. Without that marker a successful empty result is indistinguishable
from an unparsed capture after restart and reopening Activity spends another
inference run. Legacy captures with parsed-item links still count as complete.
The marker is monotonic at both the local sync-envelope and repository write
boundaries, so a whole-row rewrite cannot erase locally observed completion;
the sync-envelope merge reads and writes inside one repository transaction.
Every successful parse also writes a deterministic basic self-link
(`capture_parse_completion:<captureId>`). That oldest link variant is readable
by peers predating the marker and syncs independently of the capture row, so a
fresh device still learns completion when it receives a causally newer
marker-less legacy rewrite before the original completion update. The link is
not a `capture_to_parsed_item` edge, so it never appears in the reconcile item
list. A recovered outbox job treats a deleted capture as terminal instead of
retrying removed user intent. Parse finalization also revalidates access against
the transaction-local capture before it replaces any artifacts.

Only an explicitly empty model `items` array means "nothing to act on." A
non-empty response whose entries are all invalid or outside the planner's
category scope is rejected, preserving the previous parse and giving the model
a chance to correct its output. Before replacing parsed items, the service
re-reads the capture inside the write transaction so concurrent edits survive
and a concurrent tombstone is never revived.

## Three guards worth stating precisely

**Planning into the past is refused, whatever the block's type.** For today's
plan, `draft_day_plan` rejects any block it would be *planning* — state `drafted`
or `committed` — whose start precedes the wake's planning snapshot. The
workflow captures that instant before building the prompt and carries the same
value through tool dispatch; direct service callers without a wake snapshot use
the live clock. The capture happens after memory, database, dependency, and
other context awaits, immediately before prompt rendering; using the wake-entry
clock could advertise a slot that expired while context was loading.

The shared snapshot is load-bearing, and the earlier execution-time clock was
measurably wrong. The threshold moved between rendering the prompt and enforcing
it because the model thought in between — 13s to 152s in the eval. A plan whose
first block started at the instant the prompt advertised was therefore rejected:
every sampled `lateStart` cell across both models started the day at 15:00 when
the prompt read `15:00:00.005877`, and all 6/6 lost by under six milliseconds.
Complying would have meant predicting inference latency.

The prompt therefore carries a top-level `<planning_window>` section —
`advertisedPlanningStart`, the first five-minute boundary at least three minutes
out — rather than the raw instant. It is **top-level on purpose**: the
constraint belongs to the day, not to a wake mode. `draft_day_plan` is always
exposed and a scheduled `planning_day` wake builds neither a drafting nor a
refine context, so nesting it under either left exactly those wakes deriving the
threshold themselves. Persistence validates against the same pre-inference
snapshot that produced this advertised start. Recomputing the padded boundary
after the model responds can otherwise turn a final advertised 16:55–17:00 slot
into a closed window at 16:55, even though the slot itself is still legal.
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
and a block outside the plan day is rejected just as firmly — advertising 00:05
tomorrow would steer the model into the same rejection from the other end. So
the window **closes**: `<planning_window>` carries `closed` instead, and the
rules say to add no new blocks. A past target day is closed as well, which keeps
a durable retry after midnight from treating yesterday as a pristine future
day. A drafting wake still has to finish with a durable plan artifact: with an
empty baseline it first raises any required omission status, then persists
`draft_day_plan` with `blocks: []`; with a non-empty baseline it repeats every
existing block unchanged. When trusted drafting decisions or binding directive
commitments are not represented by the only legal artifact — including newly
selected work missing from a non-empty baseline — the strategy requires a
successful `attentionNeeded` status earlier in the same wake; model-authored
`decidedTaskIds` cannot waive that gate. Task-backed decisions are matched by
task ID; standalone capture items and directive commitments use their stable
IDs/titles on semantic token boundaries in active block prose, with directive
task evidence also recognized. A short title such as `Plan` therefore does not
count as represented merely because a retained reason says `Planning`.
The writer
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
deletion is reported as stale instead of being resurrected. The three states
are deliberately distinct, because collapsing any two misleads:

| `<planning_window>` | Meaning |
|---|---|
| `{"earliestStart": …, "latestEnd": …, "availableMinutes": …}` | today, still plannable — start here, stop by there, and this is how much is left |
| `{"closed": true}` | a past target day, or today with no usable slot left (no five-minute window before midnight, or no working minutes left) — add no block; a fresh draft may persist an empty terminal artifact |
| `+ {"capacityMinutes": …, "scheduledMinutes": …}` | added on a refine wake — judge your *net* change against these, alongside whichever row above applies |
| `{"latestEnd": …, "availableMinutes": …}` | neither `earliestStart` nor `closed` — the day has not begun, so no part of it is past |

Open drafts also require unique block IDs. Historical plans that already
contain duplicate IDs remain preservable in a closed-window no-op by comparing
the full block multiset, but no new draft can create another ambiguous plan.

`availableMinutes` is absent from the `closed` row deliberately, and absent
everywhere when the working hours cannot be parsed. `latestEnd` is the working
day's end on the plan day, and is absent on the same terms: the writer rejects
a block that ends after it, so a window that named only where work may *begin*
left the model to re-derive the other edge — and a late-day wake spent a whole
draft overrunning it.

Reading `closed` as `{}` would let a wake at 23:58 plan freely from this
morning, and the guard would reject every block of it.

`advertisedPlanningStart` computes the day boundary with calendar arithmetic
(`DateTime(y, m, d + 1)`), not by adding 24 hours: on a DST transition day the
latter lands on 01:00 or 23:00 and would either advertise into tomorrow or
close the window an hour early. The write-path checks in `parsePlannedBlock`
and `parseEnergyBand` still add a fixed `Duration(days: 1)` to the day start,
so on a DST day the guard's boundary and the advertised one differ by an hour.

**The agent cannot create a `committed` block.** `committed` asserts that *the
user approved this block*, and exactly two things may say that: the user
committing the day through the UI, and `acceptPlanDiff` on an already-agreed
plan. So the only `committed` block the model may emit is a faithful repeat of
one the plan already had — same id, same start, same state — which is what a
re-draft over an agreed plan does. Anything else is rejected.

The guard is unconditional rather than part of the past-start rule, which is why
it was missed: guarding `committed` against *backdating* made the hole look
covered, while a forward-dated committed block persisted and projected to the UI
as agreed work. Observed in 4 of 9 archived eval runs, always a single 09:00
block titled "Already scheduled" — the model depicting the directive's
`alreadyScheduledMinutes` as existing commitments. That is a fair thing to want
to express; `drafted` expresses it without claiming a verdict the user never
gave. `committed` stays in the tool schema, unlike `cal`, because its
carry-forward use is real — removing it would force a re-draft to call approved
work `drafted` and silently un-commit it.
**And so are the estimates it is compared against.** `drafting.decidedTasks`
projected only `{id, title, categoryId, status, blockedBy}`, while the rules ask
the model to total `estimateMinutes` and weigh them against `availableMinutes`.
The task corpus was the only carrier of estimates and it renders inside
`<capture>` alone, so on a capture-less wake that instruction was unfollowable —
the same shape as ADR 0043's rule arriving without its data, in a rule written
one commit earlier. `DecidedTaskRef` carries `estimateMinutes` from
`task.data.estimate`, the read `hydrateDecidedTasks` already performs, and it is
omitted rather than zeroed when a task has no estimate.

Both decided-task hydration and task-corpus serialization normalise zero to
absent, because both creation paths store `Duration.zero` rather than null for
an unestimated task — passing `inMinutes` straight through would have told the
model that unsized work costs nothing, which is worse than saying nothing at
all. And absence alone is not enough: the rules say outright that a missing
estimate means **unsized, not free**, so it is given a deliberate slot with a
stated reason or left out, rather than totalling as zero against
`availableMinutes`.

**A malformed part does not cost the whole draft.** `draft_day_plan` is
terminal, so a rejected call throws away a finished plan and buys a second
round trip at best. The shapes models actually emitted are therefore recovered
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
reason, a block with no title, a block outside the day or the working hours,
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
carries `availableMinutes` — working time still available, bounded by the
clock *and* by capacity, whichever binds harder. Without it the model had to
combine three separate facts: `capacityMinutes` and `workingHours` from the
system prompt's planning defaults, and `earliestStart` from the user message.
It did not, and the failures were exactly what that predicts — a plan running
to 17:45 against a 17:00 day, and 780 minutes scheduled against 480 of
capacity.

Same move as `advertisedPlanningStart`: compute what is already known rather
than asking the model to. It counts from the *advertised* start, so the budget
never describes minutes the model is not allowed to use, and it is suppressed
when the window is `closed` — that already carries the instruction, and a
second number saying the same thing invites the model to reconcile two
signals. **It is therefore never zero:** a day with no working minutes left
reports `closed` instead (see below), so `availableMinutes` always names time
the model can actually use. Malformed working hours leave it unstated rather
than guessed, since they are free-text config nothing else parses.

A **refine** wake gets `capacityMinutes` and `scheduledMinutes` *in addition to*
the temporal fields, not instead of them — `proposePlanDiff` enforces a
past-start guard of its own against the live clock (not the pre-inference
snapshot `draft_day_plan` shares), so a diff still needs the floor and the
clock-bounded remainder. A diff edits an
existing plan, so what matters is the *net* change — dropping a 180-minute block
to add another is net zero, and judging the addition against the unused
remainder alone would report a conflict that does not exist. Occupancy is
recomputed from the blocks rather than read from the denormalized
`scheduledMinutes`, which can drift; the projection and the agenda view
recompute for the same reason. A drafting baseline is replaced wholesale, so the
whole-day budget is correct there.

A day with **no working minutes left** reports `closed` rather than a start
paired with a budget of zero. Those are the same scheduling instruction, and
the pair would invite the model to reconcile redundant signals. The
coordinator's separate `DayCapacityBudget.availableMinutes` is the total
plannable budget before `alreadyScheduledMinutes` is subtracted. It accepts zero
only once the target day's own window closes: zero is then the honest ledger
value and lets the planner agent issue a directive that the day agent can
receive before reporting omissions. Rejecting zero for an open or future target
prevents a digest from issuing a directive that permits no work while the
writer still requires a non-empty open-window plan.

Closed does not skip the drafting wake. That wake may still need to create an
approved task and must still raise a typed status for selected work that no
longer fits. Its coherent terminal result is therefore an empty persisted plan,
not an absent plan and not a forced retry. Empty plans remain invalid while the
window is open, and the drafting rules and the `draft_day_plan` `blocks` schema
both say so: with nothing responsibly placeable (no work asked for, or all of it
blocked or over capacity) the model sends one `buffer` block whose `note` says
why. Before that was stated, models sent `blocks: []`, took the rejection, and
retried with invented work. After the window closes empty plans are valid only
over an empty baseline; a non-empty baseline must be preserved block-for-block.

The rules pair it with what to do when the work does not fit: decide visibly —
leave work out and name it, or place a task for less than its estimate and say
so — rather than running past the end of the day or quietly shrinking
estimates so everything appears to fit.

Omitted work is **never a block**. In particular, a zero-duration
`UNSCHEDULED` placeholder is not a representation of a trade: `end > start`
correctly rejects it, costs a model retry, and leaves no usable plan artifact.
The drafting rules therefore say explicitly that every block has a later end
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
together if calendar events are ever rendered into the drafting context.

**A block's `taskId` must resolve to a live task in a category this agent may
touch, on both routes.** `decidedTaskIds` is an argument the model writes itself,
so it is resolved against the journal rather than trusted — and a
`propose_plan_diff` snapshot is held to the same standard, because an accepted
diff copies its `taskId` onto the live plan while the approval summary shows only
title and times. An unchecked reference would be **approved unseen**.

# Batch-first durable voice capture

**Every voice session fixes its context before the microphone opens**: a fresh
recording-session id, a deterministic UUIDv5 activity id, the selected
`dayId`/`planDate` (never the wall clock at stop), the capture intent
(`dayPlan` / `dayRefine`), and the host id when available.

The platform recorder writes a plain `.m4a`. Stop follows a **strict local-first
commit order**:

1. Persist the `JournalAudio` with its `DayAudioContext` provenance.
2. Enqueue and claim the durable transcription job.
3. Run foreground batch transcription through that job's state machine.

`CapturePhase` is `idle`, `listening`, `transcribing`, `captured` and `error`;
a recording that was saved but could not be transcribed is the `error` phase
carrying `CaptureError.recordingSavedPendingTranscription`, and it is terminal
for the capture session — the processing outbox owns the retry.

```mermaid
stateDiagram-v2
  [*] --> Idle
  Idle --> Listening: toggle
  Idle --> Error: permission denied / recorder start fails (before listening)
  Listening --> Transcribing: stop
  Listening --> Error: noAudioRecorded (stop with nothing recorded)
  Transcribing --> Error: journal persist rejected (audioPersistFailed)
  Transcribing --> Error: recordingSavedPendingTranscription — enqueue/claim fails, transcription fails after commit, or the transcript attach is rejected
  Transcribing --> Captured: transcript attached, job succeeded
  Captured --> Idle: reset
  Error --> Listening: toggle
```

A transcription or network failure **keeps the saved recording** and hands
retries to the background runtime, displayed as a saved-pending warning — never
as a successful empty capture or a lost recording.

**Controller lifecycle epochs fence each start boundary**, so a reset, route
disposal, or superseding start cannot resurrect an obsolete microphone session.

Just before the microphone opens, the read-aloud voice is stopped, so a Day
briefing still speaking is never recorded
([text-to-speech](../tts.md#a-microphone-stops-the-voice)); a reset during that
stop is fenced by the same epoch check.

There is **no streaming/realtime transcription path and no live transcript**. The
orb caption carries listening/transcribing status and the waveform freezes dimmed
in its slot — deliberately no inference-bars animation on the recorder surface.

Within the app this recorder (`CaptureController`) now backs only onboarding's
first-task step; the planning chat records through the shared agent chat
composer.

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

The Day header exposes Agenda, Day and Activity. Activity is a **local
chronological projection** over day-scoped `JournalAudio`, outbox state, typed
and voice `CaptureEntity` check-ins, and the generated plan. It keeps the day's
already-tracked sessions visible in a `TimeSpentCard`, including before the first
plan exists.

It remains available offline and keeps the prior list visible during background
refresh. A saved recording can be played, retried, deleted (cancel job, then
soft-delete the journal entry), edited in place, or used: **Use** says its
words in the day's [planning chat](planning-chat.md).

**A submitted capture remains a visible durable continuation handle**: reopening
it re-enqueues parsing after a process restart. Missing local audio is reported to
both Activity and the agent context, and setup-required rows link directly to AI
settings.
