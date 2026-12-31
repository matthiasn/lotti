---
type: Feature Module
title: Agent memory and log compaction
description: The append-only input event log, LLM-distilled summary checkpoints, the byte-stable prompt prefix invariant, state-as-projection, and fork healing.
resource: ../../../lib/features/agents/projection
tags: [agents, memory, compaction, event-log, prefix-cache]
status: stable
generated: { by: claude-code/sonnet-5.6, at: 2026-12-25T13:47:59Z }
stale_after: 2027-03-13
sources:
  - id: projection
    resource: ../../../lib/features/agents/projection
    title: Event log, input capture, checkpoint selection, the pure fold
    last_modified: 2026-12-12
  - id: sync
    resource: ../../../lib/features/agents/sync
    title: Append path, head recovery, fork healer, log compactor
    last_modified: 2026-12-23
  - id: spec-message-log
    resource: ../../../specs/tla/AgentMessageLog.tla
    title: TLA+ model of the message DAG, appends, joins and sync
    last_modified: 2026-09-24
  - id: spec-compaction
    resource: ../../../specs/tla/LogCompaction.tla
    title: TLA+ model of summary checkpoints under late delivery
    last_modified: 2026-09-24
  - id: adr-0071
    resource: ../../../docs/adr/0071-model-checked-agent-message-log.md
    title: ADR 0071 — Model-checked agent message log and compaction
    last_modified: 2026-09-24
  - id: adr-0076
    resource: ../../../docs/adr/0076-model-checked-agent-head.md
    title: ADR 0076 — The agent head is a register over the message DAG
    last_modified: 2026-09-24
  - id: message-dag
    resource: ../../../lib/features/agents/sync/agent_message_dag.dart
    title: AgentMessageDag — head order and tip walks over the local message DAG
    last_modified: 2026-12-05
  - id: summarizer
    resource: ../../../lib/features/agents/service/agent_log_llm_summarizer.dart
    title: Summary checkpoint writer
    last_modified: 2026-12-14
  - id: agents-src
    resource: ../../../lib/features/agents
    title: Agents feature source
    last_modified: 2026-12-24
  - id: adr-0017
    resource: ../../../docs/adr/0017-deterministic-log-compaction.md
    title: ADR 0017 — Deterministic log compaction
    last_modified: 2026-07-29
  - id: adr-0020
    resource: ../../../docs/adr/0020-agent-input-capture.md
    title: ADR 0020 — Agent input capture
    last_modified: 2026-06-05
  - id: adr-0016
    resource: ../../../docs/adr/0016-agent-state-as-log-projection.md
    title: ADR 0016 — Agent state as log projection
    last_modified: 2026-10-04
  - id: adr-0018
    resource: ../../../docs/adr/0018-convergent-multi-device-execution.md
    title: ADR 0018 — Convergent multi-device execution
    last_modified: 2026-10-04
---

# There is no memory blob

Agent memory is split across durable agent-side records, live journal context,
and a small amount of wake-time derived context. Nothing is a hidden opaque
state object.

| Layer | Contents |
|-------|----------|
| **Durable** (`agent.sqlite`) | Identity and lifecycle, runtime state and slots, the immutable message log (user messages, thoughts, tool actions, tool results), structured observations, durable keyed knowledge (`PlannerKnowledgeEntity`, compaction-exempt — `lib/features/agents/knowledge/`), reports and heads, change sets and decisions, attention requests and awards, template versions, evolution sessions and recaps, wake token usage and run history |
| **Live journal** | Rebuilt fresh each wake: current task or project data, linked tasks and entries, checklist state, labels, time entries, project-to-task relationships |
| **Retrieval** | Task- and event-agent reports are embedded after the wake
commits when both optional embedding dependencies are available and the model is
installed, so later semantic retrieval can use the report text. Keyword recall
over the **whole** log — the day agent's `search_memory`, goal agents'
`search_goal_memory`, relationship agents' `search_relationship_memory` (ADR
0175: offered when a person has more than FACTS list, and the one case where
that agent gets a second turn), and task and project agents' `search_memory`
(`lib/features/agents/memory/agent_memory_recall.dart`, ADR 0173: offered only
once a checkpoint has folded part of the log, three calls a wake, every outcome
an answer) — runs through one helper
(`lib/features/agents/memory/memory_search.dart`) over
`AgentLogCompactor.searchLog`, each agent supplying its corpus as inline events.
A recall takes keywords, a `from`/`to` period of local days, or both: the period
is matched against when an entry entered the log, the date a hit shows, and the
newest-first scan stops at the period's start |

# The read model is an append-only event log

Agent inputs are **captured** into the log so the wake context is a projection of
the log rather than a live read of the mutable journal (ADR 0020), and that log
is compacted by **summary checkpoints over a log prefix** (ADR 0017).

## Scope

The substrate covers task agents (captured journal entries + observations +
proposal verdicts), project agents (captured project-linked entries +
observations), and day agents (observations, plus the capture transcripts
submitted before the capture path was retired; no new captures are created, and
new day recordings reach the prompt outside the log).
A project agent renders its entries exactly as a task agent does — image
analyses included — and when its wake does not read the compacted log, its
prompt lists the most recent of them inline (`## Project Entries`,
`projectEntriesLimit`), as a task agent's legacy context carries its log
entries. For a project agent a snapshot is captured only when it is complete:
when the image
analyses cannot be read, the wake captures nothing (the missing analyses
would otherwise be retracted from the log) and reads the inline list. A task
agent has no such gate: it renders without the analyses and captures that. A
finished project's wake whose memory could hold something private
(`_mayRememberPrivate`) does not read or summarize the log: it also drops the
prior report, observations and proposal ledger, and offers no recall
([projects](project-and-event-agents.md)).

Goal agents use its **read side only**: recall builds an `AgentLogCompactor`
over the goal's check-ins and chat as inline events, beside its observations,
and searches it — nothing is captured or folded, and no wake reads the log
whole. Their bounded wake context is the check-in compaction layers in
[goal agents](../goals.md#check-ins-the-users-own-voice), and their own older
observations reach a wake as one digest per finished month
([recall](../goals.md#recall), ADR 0156) rather than through this log. The digesting
is shared: `ObservationDigestService`
(`lib/features/agents/memory/observation_digest_service.dart`) takes the
kind's stored names, prompt and evidence, and relationship agents digest
their own notes through it too (ADR 0176,
[relationships](../relationships.md)).

The **improver** agent is deliberately out. Its wake context is a per-ritual
*windowed* snapshot — feedback since the last scan watermark, instance reports,
version history — so there is no unbounded per-agent input stream to fold, and
capturing it would duplicate other agents' synced data.

The task, project and day workflows share one pipeline, `AgentWakeMemory`
(capture → fold → assemble →
read-flip gates), so failure isolation and diagnostics are identical across
them.

`compactAndAssemble` projects the active checkpoint and resolves the visible
tail once. If no fold is needed, it renders that same prepared snapshot. After a
fold commits, it re-projects to include the new checkpoint and concurrent synced
input. Nothing is cached across wakes. A failed fold still falls back to a fresh
assembly; capture/read failures preserve the existing inline-context fallback.
Diagnostics include preparation milliseconds, whether a fold occurred, context
character count, and trigger/retain token budgets, without memory content.

## Capture

![Capture](diagrams/memory-and-compaction-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Folding"]}
  [*] --> Idle
  Idle --> Capturing: wake reads user content
  Capturing --> Capturing: per source — dedupe payload by contentDigest, append messagePayload link, retract vanished sources
  Capturing --> Folding: event log appended
  Folding --> Compacting: visible tail beyond trigger watermark?
  Compacting --> Idle: append summary checkpoint with cutoff = last folded event
  Folding --> Idle: tail within trigger
```

</details>

Each wake snapshots the user-content sources it read — one per linked journal
entry and one per line of the task's chats, **rendered text only**. An audio entry contributes its transcript, an
image its AI analyses, never the raw artifact.

- `renderTaskSources` turns linked entries into `RenderedSource`s, keeping each
  entry id as provenance. For image entries it additionally emits one
  `image_analysis` source per linked `AiResponseEntry` — resolved up front by
  `fetchAiResponsesForImages` in one bulk query — with `model` / `refersTo`
  fields the compacted line renderer surfaces as `model:` / `for:` tags. Analysis
  text is immutable, so each analysis is captured exactly once and never re-mints
  the image's own line.
- The lines of a task's chats follow as sources of their own, `chat_user` and
  `chat_agent` ([Scoped query conversations](query-chat.md#part-of-the-task)).
- `reconcileCapture` diffs against the agent's active **input frontier** and
  appends only the delta.
- Each new or changed source becomes a content-addressed
  `AgentMessagePayloadEntity` (id = `ContentDigest.of(content)`, so identical
  content dedupes across wakes *and* agents) plus a `messagePayload` link
  carrying provenance and canonical ordering.
- A vanished source is **soft-retracted** by a `system` message tagged
  `metadata.retractsContentEntryId`. The snapshot stays auditable; the active
  frontier excludes it; a later capture can re-add it.

Because many links may point at one shared payload — two sources rendering
identical bytes, or one source edited back to earlier content — `agent_links`'
natural-key uniqueness on `(from_id, to_id, type)` **deliberately exempts**
`message_payload` via a partial unique index (schema v11).

`projectInputFrontier` folds links plus retractions to the latest non-retracted
content per source, by `(createdAt, id)` — the **write-side** view. A wake
stamps what it writes with `inputFrontierStamp`: its clock, or just after the
latest capture or retraction it read. Without that, a device whose clock was
behind the capturing one stamped its retraction first, and the fold kept the
source on every device. `specs/lean/LottiMerge/InputFrontier.lean` proves the
fold independent of arrival order and that a stamped operation outranks
everything its wake read. The **read side** uses
`projectInputEvents`: the same links and retractions plus the agent's
`observation` messages, as an ordered **event stream**, never folded into
per-source state.

## Ordering and rendering

Every capture link is one event at position `(captureTime, sourceCreatedAt,
key)` — a strict total order over **synced** metadata, so all devices agree.
`sourceCreatedAt` orders a same-instant batch chronologically instead of by
random ids.

The rendered `## Task Log` tail is `visibleTailEvents`: events after the active
checkpoint's cutoff, one line each, **rendered once and frozen forever** (the
one exception: re-resolving a proposal item moves and rewrites its verdict
line). Every
line carries provenance as `id: <sourceId>`.

| Event | Rendering |
|-------|-----------|
| Edit | Appends a new `(id: e1, text, edited)` line at the end — the original line never changes. A ticking running-timer duration is excluded from capture until final, for the same reason |
| Observation | Interleaves as `(id: obs-1, observation)` — one memory substrate, same ordering, same folds |
| Proposal verdict | Interleaves as `(id: cs-1:0, decision)` at resolution time, so the narrative reads *user said X → agent proposed Y → user rejected it*. Inline events via `decisionEventsFromLedger`, derived from the synced ChangeSet/ChangeDecision entities — no payload row |
| Retraction | Appends `(id: e1, retraction) no longer appears in the current task context` — documents the current absence without stripping earlier captured reality or invalidating summaries |

Open proposals are carried once by `## Open Proposal Guard` (current state:
fingerprints for `retract_suggestions`, same-wake dedup). Inline fallback prompts
still render the legacy `## Proposal Ledger` for resolved history, because they
have no trusted event-log replacement.

## Deferred inline events

Day capture transcripts are projected as **deferred** inline events
(`InputEvent.inlineDeferred`): position and id are eager — enough to order the
log and run the completeness check, which keys on id, not content — while the
transcript resolves on demand for only the post-cutoff tail the wake renders.

This exists because the single long-lived planner holds the captures of every
day it planned before the capture path was retired; loading every transcript
each wake would be O(all captures
ever captured). The workflow loads only the active workspace through
`getCaptureEventMetaForDay`: the capture day is stored in the indexed `subtype`
column and persisted into legacy captures as a stable `dayId`, so timezone
changes cannot make runtime day resolution disagree with the index. Local
writes normalize that stable day before vector-clock stamping, so the database
row and outbound sync envelope carry the same value. The query projects id plus
the two ordering timestamps without the transcript. The compactor then pulls
full text only for the handful of uncovered-tail captures. Folded captures live
in the summary prose and are never reloaded.

# Compaction folds a prefix, not a snapshot

`summary` checkpoint events cover everything up to a **cutoff position**
(persisted as `coverageCutoff`), not a state snapshot.

- **`selectActiveSummary`** picks the valid checkpoint with the greatest cutoff.
  A checkpoint dies only when it is **incomplete against the current log**: sync
  can deliver an event positioned *before* an existing cutoff — a concurrent
  capture, observation, verdict or retraction from another device — which would
  otherwise be in neither the prose nor the post-cutoff tail. The checkpoint is
  discarded, the tail re-expands, and the same wake's fold re-covers everything
  including the late arrival.

  Completeness is checked **per version** (ADR 0071): every event at or before
  the cutoff must belong to a covered source, and for a payload-backed source
  the covered digest must be that of its *latest* version at or before the
  cutoff. A late-arriving *older* version sorts before the folded one and does
  not invalidate; a late *newer* one — an edit made on another device after
  the folded version and before the fold, delivered after it — does, since it
  is in neither the prose nor the tail. A device holding the checkpoint but
  not yet the version it folded cannot tell its own version older from newer,
  so it drops the checkpoint until that version arrives. Inline events
  (verdicts, retractions, day captures) have one version each and are covered
  by id. Edits and retractions after the cutoff just append tail events that
  supersede or qualify the stale prose, keeping the prompt prefix byte-stable.
- **`planCompaction`** decides, against a token budget, which oldest event prefix
  to fold so the most-recent suffix fits. The compactor then stops the fold
  before the first tail event whose content has not resolved (a payload not
  synced yet): the checkpoint could not cover it, so it would be dead on
  arrival and the next wake would summarize the same tail again. When that
  event is the oldest, nothing is folded.
- **`AgentLogLlmSummarizer`** distils the folded events into rolling summary
  prose with a one-shot generation call, using the **wake's resolved
  model/provider** — the agent summarizes its own memory with the brain it thinks
  with. Oversized fold sets are distilled in chronological chunks, rolling the
  summary through each call. On measured routes each call checks the full
  running summary, system instructions and new entries against the
  [request budget](../ai/conversations-and-tools.md#context-budgets).
  A refusal aborts the fold before any partial checkpoint is published.
  The call may spend 8,000 completion tokens — a
  model that reasons first is charged for the reasoning — and three results
  are refused rather than stored, since the summary is all that is left of
  what it folds (ADR 0172): a completion the provider cut at the cap, a
  summary under half the words of the one it was given, and an empty one. A
  refusal throws (caught as "no
  compaction this wake") rather than persisting an empty checkpoint that would
  erase folded memory.

## The summary is sections

A checkpoint's text is not one running summary but **sections** (ADR 0174,
`lib/features/agents/projection/summary_sections.dart`): frozen ones, oldest
first, and one open section.

![The summary is sections](diagrams/memory-and-compaction-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Frozen"]}
    [*] --> Open: first fold writes it from the folded entries
    Open --> Open: a later fold rewrites it with the next entries
    Open --> Frozen: past 600 words — stamped with the days its entries entered the log
    Frozen --> Frozen: carried to the next checkpoint by code, never rewritten
    Frozen --> [*]: checkpoint invalidated by a late arrival — rebuilt from the log
```

</details>

- **Oversized entries** pass through `summaryBatches` in both section
  folding and direct summarization. Ordered parts keep the original ID
  and time. Only the first carries the logged duration. These parts exist
  only during the fold. A failed part aborts it before coverage advances.
- **`foldIntoSections`** hands the model only the open section and the folded
  entries, a batch of at most `summaryFoldBatchTokens` (12,000) at a time,
  and freezes the open section once it passes `summarySectionFreezeWords`
  (600). A frozen section is never sent to a model again, so the failures a
  rewrite of everything had — a cut, a collapse, a text that grows with the
  log — cannot reach it. A fold costs the same however old the log is. A
  section is dated by when its entries entered the log (`EventPosition.at`),
  not by when they were written: the date `search_memory` filters a period
  by, so the days a section names are days a recall can ask for.
- **`renderSummarySections`** is the text a prompt shows, stored as the
  checkpoint's `summaryText`: the newest frozen sections that fit
  `summaryShownSectionTokens` (3,000) — the newest always — then the open
  one, each under the days it covers. When older sections do not fit, one
  line ahead of them says how many there are, what days they cover, and that
  `search_memory` reaches everything in them.
- **With nothing frozen the summary is its open text alone**, byte for byte
  the single running summary it was; a log changes shape only once it has
  outgrown one section.
- **The payload stores the structure** (`summarySections`, `summaryOpen`,
  `summaryOpenFrom`) beside `summaryText`. A build from before sections reads
  `summaryText` as it always has; a checkpoint from before sections is one
  open section of its whole text, frozen by the fold that takes it past the
  limit.
- **Coverage is untouched.** One checkpoint still covers a log prefix up to
  its cutoff, and `selectActiveSummary` neither knows nor cares what shape
  the text has.

## Cadence and prefix caching

`AgentLogCompactor.compactAndAssemble` uses two watermarks:

| Watermark | Default | Role |
|-----------|---------|------|
| `compactionTailBudgetTokens` (trigger) | 50 000 | No summarization while the uncovered tail fits it |
| `compactionTailRetainTokens` (retain) | 20 000 | Once triggered, the fold goes deep, keeping only this much recent verbatim content |

On measured routes, `AgentWakeMemory` limits the trigger to half of the
available input to leave room for the summary, tools and current facts.
When this lowers the trigger, it scales the retain target by the same
ratio. The compactor estimates dense IDs and mixed scripts in serialized
entries using the same heuristic as the conversation. Other routes keep
the existing word estimate and configured watermarks. The day agent
resolves wake kind after assembling memory, so its fold uses the default
reserve and its conversation uses the actual output limit.

At the defaults, roughly 30,000 new tokens can accumulate between folds.
A stable prefix can let a provider reuse earlier computation. Reuse depends
on the provider and cache residency. Folding also limits cold prefill and
the amount of raw history the model must consider.

**Compaction is never destructive.** Every entry stays in the journal and in the
content-addressed captured payloads; only the *prompt* sees the summary.
Retention is separate: it deletes non-critical observation messages after 180
days (goal and relationship notes only once digested), and recall no longer
finds them.

# The prompt invariant

> Between folds, two consecutive wake prompts are byte-identical up to the end of
> the `## Task Log` block, except for appended lines.

This is machine-checked by the append-only property tests in
`input_events_test.dart` and the end-to-end prefix tests in the compactor and
workflow tests.

Ordering is by **whether a block is appended to or rewritten**, not by how
often it changes:

1. Tools, system prompt and the category knowledge brief
2. The summary (changes once per fold)
3. The append-only event tail, observations included
4. *Only below that*, the volatile tail: the compact markdown task **state**
   (`buildTaskStateMarkdown` — title, status, time, labels, checklist with item
   ids), the label lists and correction examples, timer, ledger, trigger tokens

The task state must sit below the log because its time fields tick on every
working wake. **One flipped byte upstream voids the provider prefix cache for
every byte after it.** The label lists and correction examples change far less
often than the log, but they are *rewritten* — assigning or suppressing a label
removes it from `## Available Labels`, a new correction shifts the newest-first
examples — so in the head they voided the whole log after every label decision.
Observations are the opposite case: they append to the log, so moving them to
the volatile tail would re-send every retained one uncached on each wake that
captured anything new.

## The report is a projection, not memory

A task agent's prior report prose is never injected into the prompt — re-reading
its own stale conclusions creates a feedback loop (project and event agents do
get theirs). The task agent's `update_report` is conditional: it publishes only
when the report would materially change. The first report is
forced via a retry. A wake with a successful mutation other than housekeeping
(labels, language, project, pull-request link, documents) also forces a report
retry when the executor omits one, preventing an older projection from
remaining visible after the change. So does any fact the report states that
is no longer true — the user moving the task to DONE, a "due today" the calendar
has passed, a changed estimate — which the executor detects from the task's
status history and the fact snapshot in the report's provenance, because
without the prose the model has no baseline to compare against
([wrong facts override restraint](task-agents.md#wrong-facts-override-restraint)).
A wake with no such mutation, no wrong fact and nothing report-worthy
keeps the existing report and ends with a plain-text note.

## Prompt persistence stores only what is not derivable

A compacted wake no longer persists its full rendered prompt. The embedded log
block is a pure function of the synced event log, so the payload stores just the
non-derivable halves — the live-state head and volatile tail — plus a
reconstruction marker: the active checkpoint's summary id and the position of the
last rendered tail event.

The conversation view rebuilds the full prompt on demand via
`WakePromptReconstructor` → `AgentLogCompactor.assembleContextAsOf`: the pinned
checkpoint (even if since invalidated — the wake really did render its prose)
plus the visible events up to the boundary, with inline events re-derived from
their synced entities.

Retractions are append-only, not suppressing: one past the boundary never reaches
back into the reconstruction, and one inside it renders as its own marker line
beside the content it concerns. The past render stays faithful rather than
retroactively redacted. A late-synced event inside the boundary makes the
reconstruction reflect the **converged** log — semantically auditable rather than
forensically byte-exact.

The day agent splices its log back inside the `<day_log>` tagged section of its
plaintext payload; records persisted before the tagged-plaintext conversion
splice the legacy JSON `"dayLog"` line and stay decodable. Inline fallback wakes
keep full blobs, because their prompts are live journal renders with nothing to
re-derive.

# State as projection

`AgentStateEntity` is a **reconciled cache, not the authority**. The append-only
log — messages plus links — is (ADR 0016).

- **Watermarks** — where a task, project, event, day or improver wake advances a
  timestamp watermark it also emits a `system` message (relationship wakes
  advance `lastWakeAt` on the cached row only) tagged with an `AgentMilestone`
  via
  `AgentSyncService.appendMilestone(...)`. The watermark derives as the
  `max(createdAt)` of messages carrying that milestone.
- **Active slots** — `activeTask/Project/Event/Day/TemplateId` derive from the
  agent's
  association links.

| Watermark | Milestone | Emitted by |
|-----------|-----------|------------|
| `lastWakeAt` | `wakeCompleted` | task / day / project / event wakes that run to completion (skipped wakes emit none) |
| `slots.lastDailyWakeAt` | `dailyWakeCompleted` | project wake from an automatic update slot; the planner's digest wake |
| `slots.lastFeedbackScanAt` | `feedbackScanCompleted` | improver workflow (skip and ritual-started paths) |
| `slots.lastOneOnOneAt` | `oneOnOneCompleted` | `ImproverAgentService.scheduleNextRitual` |
| `slots.lastWeeklyReviewAt` | `weeklyReviewCompleted` | *no emit site yet — the weekly-review feature is unimplemented* |

**Reads are flipped.** Each task, project, event, day and improver wake starts
by reading
`AgentSyncService.reconciledAgentState(agentId)`, which folds the log's
watermarks and slots over the cached row and self-heals any value the cache lost
to last-writer-wins under a partition — so two devices cannot miss or
double-count a ritual.

The reconcile is migration-safe: watermarks take `max(derived, cache)` and slots
take `derived ?? cache`, so a value the cache holds but the log lacks yet (an
agent predating the markers) is never nulled. It persists only when something
diverged, so the common path has no churn.

UI and service reads stay on the raw cache (`AgentRepository.getAgentState`) —
eventual and self-healing. Dual-written counters are convergent G-counters;
`awaitingContent` and the device-local scheduling fields are still cache-only,
with no backing log event yet.

# Fork healing

When two devices wake the same agent off a shared head, each appends its own
`messagePrev` child of that head — a **fork**, so the DAG has two or more heads.
**This is legal, not corruption.** The projection is multi-head tolerant: it
returns every tip in `headIds` and context assembly reads across all of them, so
every device converges without coordination.

The cost of an *unhealed* fork is only that the on-device prefix never re-warms —
each branch is a distinct prefix — and context fans out across a widening head
set.

**Appends chain off a synced pointer.** `AgentSyncService._appendMessage` chains
each local message off `recentHeadMessageId` and moves it, in one transaction.
The pointer is a field of the agent-state row, so it can lag behind the
messages that synced in, or be cleared by a version written on a device that
had not seen any head yet. It no longer moves back: sync merges it by the
message DAG rather than by last writer, in the same transaction that reads
the row (ADR 0076). A pointer that trails the log — its successor synced in
ahead of the state row, or a merge made before the rows that order two heads
arrived — is advanced to a tip past it before the append chains
(`AgentMessageDag.tipFrom`), so a fork now needs two devices appending before
either has seen the other's message — or a child that synced in ahead of its
own edge, which the walk, following edges, does not see. An unset pointer over a non-empty log goes through `_recoverHead`:
only a log with no DAG evidence at all — no `messagePrev` edge, no message
minted with a `prevMessageId`, no join — gets the one-time legacy spine by
`createdAt`; any other log keeps its edges and the append chains off the last
head of the projection that no present row names as its `prevMessageId` (a
child whose edge is still in flight makes its parent look like a head).
Re-chaining a synced log would reuse `msgprev-<id>`
ids with new parents, and with clocks apart close a cycle.

![Fork healing](diagrams/memory-and-compaction-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Forked"]}
  [*] --> SingleHead
  SingleHead --> Forked: two devices append off the same head before either has seen the other's message (or its edge)
  Forked --> Forked: local view still settling (a dangling parent, a message ahead of its own edge, a join missing edges to heads) — defer
  Forked --> Joining: a wake starts and observes ≥2 heads over a complete view
  Joining --> SingleHead: appendJoin (messagePrev → all heads), recentHeadMessageId becomes joinId, prefix re-warms
  Joining --> SingleHead: peer emitted the same joinId concurrently → set-union merges to one node
```

</details>

`ForkHealer.maybeHealFork` folds the agent's full log at wake start, and
`planJoin` emits a **join-by-continuation** node when there are two or more heads
over a *complete* view. A row can sync before its own edge, and then projects
as a root while its parent reads as a head, so the view is incomplete while
(`_hasUnsyncedEdge`, ADR 0071):

- an edge points at a row that has not arrived (a dangling parent);
- a message's `prevMessageId` names a present row but its edge has not arrived
  (one naming an absent row does not count: the observation sweep deletes the
  edges into what it prunes);
- any join — head or not — misses edges its content-addressed id says lead to
  present heads (searched only while at most twelve other heads exist; above
  that, healing goes ahead over all heads).

A join row does not name its parents, so a join missing the edge to a parent
that is not a head here goes unnoticed, and the healer may join over that
join's parents again — a redundant node, never a cycle.
`AgentSyncService.appendJoin` writes a canonical `system` message linking to
**every** head and advances `recentHeadMessageId` only while it still sits on
a joined parent (or is unset): a heal that timed out while the executor
appended must not move the head back.

- **Content-addressed and deterministic.** The join id is
  `computeJoinId(headIds) = ContentDigest.of({'_tag':'join-v1','parents':sortedHeads})`,
  each edge id `msgprev-${joinId}-${parentId}`. Two devices healing the same fork
  mint the same structural row and edge set, so the log set-unions their
  concurrent emissions into **one** node — no join storm. The join carries no
  payload and no wall-clock, host or clock in its content-addressed identity.
- **Eager at wake start, no cross-wake state.** A fork seen at wake start was
  created by a *prior* cycle, so healing it is faithful to ADR 0018's "≥2 heads
  survive past one wake cycle". Forks never self-resolve, so there is nothing to
  wait out beyond a partially-synced view, which the complete-view gates
  cover. The decision is a pure function of the current
  projection; no marker is persisted.
- **Wiring.** The wake workflows share no base class but all dispatch
  through `WakeOrchestrator`, which fires one optional `onWakeStart` hook just
  before the executor — one seam covering every agent kind. Healing is
  best-effort and non-fatal: a corrupt synced log or a slow load is caught or
  timed out, and the wake proceeds regardless. **Healing is an optimization,
  never a correctness mechanism.**
- **Flag-gated off.** The hook is always wired but consults the default-off
  `enable_fork_healing` config flag **per invocation**, so a Settings toggle
  applies on the next wake without a restart. Off means the hook returns
  immediately and wakes are byte-identical to before.
