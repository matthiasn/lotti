---
type: Feature Module
title: Agent persistence and sync
description: The agent.sqlite entity and link model, bulk-read chunking, and exactly what leaves the device.
resource: ../../../lib/database/agents/agent_database.dart
tags: [agents, persistence, sync, privacy, drift]
status: stable
generated: { by: claude-code/sonnet-5.6, at: 2026-12-25T13:47:47Z }
stale_after: 2027-03-13
sources:
  - id: error-logging
    resource: ../../../lib/features/agents/util/agent_error_logging.dart
    title: AgentErrorLogging — the shared content-free diagnostic path
    last_modified: 2026-12-05
  - id: carrierless-attribution
    resource: ../../../lib/features/agents/workflow/carrierless_attribution.dart
    title: prepareAgentReportAttribution and finalizeCarrierlessAgentAttribution
    last_modified: 2026-10-04
  - id: db
    resource: ../../../lib/database/agents/agent_database.dart
    title: AgentDatabase
    last_modified: 2026-12-05
  - id: repo-core
    resource: ../../../lib/database/agents/agent_repo_core.dart
    title: AgentRepoCore
    last_modified: 2026-12-05
  - id: repo-evolution
    resource: ../../../lib/database/agents/agent_repo_evolution.dart
    title: AgentRepoEvolution — the due and pending scheduled-wake reads
    last_modified: 2026-12-05
  - id: goal-chat-reply-spec
    resource: ../../../specs/tla/GoalChatReply.tla
    title: TLA+ model of who answers a goal chat message
    last_modified: 2026-09-24
  - id: link-slot
    resource: ../../../lib/classes/agents/agent_link_slot.dart
    title: AgentLinkSlot — a template's soul or improver slot
    last_modified: 2026-12-05
  - id: adr-0099
    resource: ../../../docs/adr/0099-agent-link-slots-rank-every-assignment.md
    title: ADR 0099 — agent link slots rank every assignment
    last_modified: 2026-09-27
  - id: repo-links
    resource: ../../../lib/database/agents/agent_repo_links.dart
    title: AgentRepoLinks
    last_modified: 2026-12-05
  - id: coalescer
    resource: ../../../lib/database/agents/agent_by_id_coalescer.dart
    title: AgentByIdCoalescer
    last_modified: 2026-12-05
  - id: ledger
    resource: ../../../lib/database/agents/agent_proposal_ledger.dart
    title: AgentProposalLedger
    last_modified: 2026-12-05
  - id: constants
    resource: ../../../lib/classes/agents/agent_constants.dart
    title: AgentLinkTypes
    last_modified: 2026-12-23
  - id: entity-model
    resource: ../../../lib/classes/agents/agent_domain_entity.dart
    title: AgentDomainEntity
    last_modified: 2026-12-24
  - id: db-conversions
    resource: ../../../lib/database/agents/agent_db_conversions.dart
    title: AgentDbConversions
    last_modified: 2026-12-23
  - id: sync-service
    resource: ../../../lib/features/agents/sync/agent_sync_service.dart
    title: AgentSyncService
    last_modified: 2026-12-05
  - id: sync-processor
    resource: ../../../lib/features/sync/matrix/sync_event_processor.dart
    title: SyncEventProcessor
    last_modified: 2026-12-05
  - id: queue-adapter
    resource: ../../../lib/features/sync/queue/queue_apply_adapter.dart
    title: QueueApplyAdapter
  - id: retention
    resource: ../../../lib/features/agents/service/agent_retention_policy.dart
    title: AgentRetentionPolicy
    last_modified: 2026-12-05
  - id: observation-prune-plan
    resource: ../../../lib/database/agents/observation_prune_plan.dart
    title: planObservationPrune
    last_modified: 2026-12-05
  - id: observation-retention
    resource: ../../../lib/database/agents/agent_repo_observation_retention.dart
    title: AgentRepoObservationRetention
    last_modified: 2026-12-05
  - id: adr-0007
    resource: ../../../docs/adr/0007-token-usage-wake-run-log-storage.md
    title: ADR 0007 — Token usage and wake run log storage
    last_modified: 2026-02-28
  - id: adr-0053
    resource: ../../../docs/adr/0053-goal-driven-agents-per-goal-producers.md
    title: ADR 0053 — Goal-driven agents, per-goal producers
    last_modified: 2026-10-04
  - id: adr-0068
    resource: ../../../docs/adr/0068-model-checked-agent-convergence.md
    title: ADR 0068 — Model-checked convergence of synced agent entities
    last_modified: 2026-09-24
  - id: replication-spec
    resource: ../../../specs/tla/AgentReplication.tla
    title: TLA+ model of agent entity replication
    last_modified: 2026-12-01
  - id: state-writes-spec
    resource: ../../../specs/tla/AgentStateWrites.tla
    title: TLA+ model of the writers of one agent-state row
    last_modified: 2026-09-24
  - id: agent-sync-service
    resource: ../../../lib/features/agents/sync/agent_sync_service.dart
    title: AgentSyncService — stamping, resolution and transactional state updates
    last_modified: 2026-12-05
  - id: message-dag
    resource: ../../../lib/features/agents/sync/agent_message_dag.dart
    title: AgentMessageDag — head order and tip walks over the local message DAG
    last_modified: 2026-12-05
  - id: adr-0076
    resource: ../../../docs/adr/0076-model-checked-agent-head.md
    title: ADR 0076 — The agent head is a register over the message DAG
    last_modified: 2026-09-24
  - id: message-log-spec
    resource: ../../../specs/tla/AgentMessageLog.tla
    title: TLA+ model of the message DAG and head pointer
    last_modified: 2026-09-24
  - id: adr-0081
    resource: ../../../docs/adr/0081-model-checked-evolution-sessions-and-agent-links.md
    title: ADR 0081 — Model-checked evolution sessions and agent links
    last_modified: 2026-09-25
  - id: links-spec
    resource: ../../../specs/tla/AgentLinks.tla
    title: TLA+ model of agent link versions, removals and backfill
    last_modified: 2026-09-27
  - id: entity-receive
    resource: ../../../lib/features/agents/sync/agent_entity_receive.dart
    title: resolveReceivedAgentEntity — the receive of one agent entity, tombstone included
    last_modified: 2026-10-11
  - id: lww-timestamp
    resource: ../../../lib/features/agents/sync/agent_lww_timestamp.dart
    title: effectiveUpdatedAt — a removal ranks at its deletedAt
    last_modified: 2026-12-23
---

# One database, two shapes

Agent persistence lives in `agent.sqlite` (schema version 25). Syncable domain
objects are modelled as **`AgentDomainEntity` variants** and **`AgentLink`
variants**; wake-run history lives in a dedicated `wake_run_log` table outside
that model, and `deleted_agents` records the agents this device deleted, so
sync refuses late writes about them (see
[a deleted agent](#hard-delete-no-tombstone--and-no-inbound-guard) below).

## Entities

- `AgentQueryChatEventEntity` — [scoped chat history, saved evidence and query
  memory](query-chat.md). What was said in a task's chats is captured into
  the automatic wake log; evidence and conclusions are not.
- `AgentIdentityEntity`, `AgentStateEntity`
- `AgentMessageEntity`, `AgentMessagePayloadEntity`
- `AgentReportEntity`, `AgentReportHeadEntity`
- `AgentTemplateEntity`, `AgentTemplateVersionEntity`, `AgentTemplateHeadEntity`
- `EvolutionSessionEntity`, `EvolutionSessionRecapEntity`, `EvolutionNoteEntity`
- `SoulDocumentEntity`, `SoulDocumentVersionEntity`, `SoulDocumentHeadEntity`
- `ChangeSetEntity`, `ChangeDecisionEntity`
- `ProjectRecommendationEntity`, `ProjectRecommendationRunEntity`
- `AttentionRequestEntity`, `AttentionClaimDispositionEntity`,
  `AttentionAwardEntity`
- `StandingAgreementEntity`
- `WakeTokenUsageEntity`
- `ScheduledWakeEntity` — a persisted scheduled wake, one per agent and
  workspace, carrying `workspaceKey`, `triggerTokens` and a
  `pending | consumed` status. It began with the Daily OS planner's day
  pre-warms (ADR 0022), which survive a restart with full day context instead
  of sharing one clobberable `AgentState.scheduledWakeAt`; goal, relationship,
  project and front-agent wakes and wake recovery use it too.
- `PlannerKnowledgeEntity` — an agent's durable knowledge ("memorize what I
  tell you", ADR 0022): the day planner's, and goal agents' facts (ADR 0141).
  **Compaction-exempt**; the active Head set is a pure recency-wins
  projection over the entries, with no separate Head entity. Carries
  optional immutable author-time `tags`, set once at origin. The store and
  its providers live in `lib/features/agents/knowledge/`, the "What I've
  learned" panel in `lib/features/agents/ui/knowledge/`, keyed by agent id.
- Daily OS capture-pipeline and planning variants: `CaptureEntity`,
  `ParsedItemEntity`, `DayPlanEntity`, `DaySummaryEntity`, `EveningPlanEntity`,
  `DayTaskNotesEntity` (ADR 0206), `DayBriefingEntity` (ADR 0241),
  `DayDirectiveEntity`, `DayStatusEventEntity`, `WeekRollupEntity`.
- Goal-agent variants (ADRs 0053–0058): `GoalSpecVersionEntity`,
  `GoalSpecHeadEntity`, `GoalProgressEntity`, `GoalNudgeEntity`. The spec
  version carries the immutable criteria tree; the head points at the active
  version; the progress row is the deterministic per-period register; the nudge
  is the banner ad with its CRDT exposure counters and rating history. All four
  sync as agent-domain entities; the spec version is validated by
  `GoalSpecValidator`, and a nudge's histories by the shared nudge checks, at
  every decode path.
- Relationship-agent variants (ADR 0059): `RelationshipNudgeEntity`, the
  sibling of the goal nudge, and `RelationshipHealthEntity`, the one-per-agent
  cadence-health register.
- `AgentUnknownEntity` — the forward-compat fallback for variants an older
  client cannot decode. That older client stores the fallback with only its
  envelope fields but keeps the original `runtimeType`, so a newer build can
  later read such a stub as a variant it does know. `AgentDomainEntity.fromJson`
  catches this before anything else: a payload that holds nothing beyond those
  envelope keys decodes as `AgentUnknownEntity` again. The compatibility
  repairs and validators run only after that check, so none of them can add a
  field to a stub or reject it for a field it never had. The receive path then
  replaces the stub with the full version that arrives.

## Links

The link kinds live in `agent_constants.dart`:

- **Ownership** — `agent_state`, `agent_task`, `agent_project`, `agent_day`,
  `agent_event`, `agent_goal`, `agent_relationship`, `template_assignment`, `improver_target`, `soul_assignment`.
- **The message log** — `message_prev` (the causal chain the fold walks) and
  `message_payload`.
- **Daily OS capture and plan** — `tool_effect`, `capture_to_parsed_item`,
  `parsed_item_to_task`, `capture_to_plan`.
- **Attention negotiation** — `attention_request_evidence`,
  `attention_award_request`, `attention_award_plan`.
- **Goal following** — `goal_follows`, from the follower's agent to the
  followed goal's agent.
- **`basic`** as the generic fallback.

**`agent_day` is legacy.** It linked the old per-day day-agent identity to its
day, back-linking `slots.activeDayId`. ADR 0022's single long-lived planner pins
no `activeDayId` slot and writes no new `agent_day` links — the type and its
projection remain only to read pre-migration data.

**A removed link is a tombstone, and sync orders it like any version.**
Removing a link writes `link.softDeleted(now)`, which sets `deletedAt` and
syncs. The read paths (`getLinksFrom`, `getLinkById`, …) hide tombstones.
Sync does not: the receive, the backfill responder and the backfill verifier
read `getLinkByIdIncludingDeleted`, and `AgentSyncService.upsertLink` succeeds
the stored version, tombstone included. A late copy of a removed link
therefore stays removed, and a link written again after a removal wins on
every device (ADR 0081, `specs/tla/AgentLinks.tla`; the order itself is in
[vector clocks and conflicts](../sync/vector-clocks-and-conflicts.md)).

**A removed entity is a tombstone too, and sync orders it the same way.**
Removing an agent entity writes it with `deletedAt` set. The read paths
(`getEntity`, `getEntitiesByIds`, the typed queries) hide tombstones, so the
UI, the workflows and the writers never see a removed row. Sync reads
`getEntityIncludingDeleted` instead: the receive
(`resolveReceivedAgentEntity`), the backfill responder and verifier,
own-counter settlement, and the local write resolution in
`AgentSyncService._upsertEntityRaw`. Every received entity is read, resolved
and written in one transaction, whatever its type; there is no bundle-wide
prefetch. A removal is stamped as the successor of the version it removes,
and it ranks at its `deletedAt` (`effectiveUpdatedAt`). A late copy of the
live version therefore never brings a removed entity back, and a device that
missed the removal gets the tombstone from backfill (ADR 0081, addendum;
`specs/tla/AgentReplication.tla`, the removal kind).

![Links](diagrams/persistence-and-sync-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Live"]}
  [*] --> Live: create
  Live --> Live: edit
  Live --> Removed: remove (deletedAt set)
  Removed --> Live: built afresh under the same id
  note right of Removed
    getEntity and the typed reads hide it.
    Sync reads it with getEntityIncludingDeleted.
  end note
```

</details>

A row built afresh over a removed one — no clock, because its writer read no
row — is a re-creation: it keeps its fields and succeeds the removal on every
device. The day plan drafted again for a deleted day and the recommendation
decision recorded again after an undo re-create under a reused id. The
seeding of default templates and souls does not: it skips an id whose
tombstone is stored, and stamps what it seeds at the epoch so a concurrent
removal wins over it (ADR 0100). An edit and a removal made
concurrently resolve by last-writer-wins on their instants; an append-only
variant's edit keeps its `createdAt`, so the removal wins. The rules are in
[vector clocks and conflicts](../sync/vector-clocks-and-conflicts.md#agent-entities-a-removal-is-a-version-too).

**Soul assignments and improver targets hold one slot.** A template shows one
soul (`soul_assignment`, keyed by the template in `from_id`) and one improver
(`improver_target`, keyed by the template in `to_id`); `AgentLinkSlot` names
the two. Each assignment is written under a fresh link id, so two devices that
reassign one template concurrently leave two live links in the slot. Every
replica keeps both exactly as they arrived, and the slot shows the live link
ranked first by `createdAt`, then id (`AgentLinkSelection.orderedPrimaryFirst`,
the tiebreak every other primary-link read uses). `AgentRepoLinks.upsertLink`
re-ranks the slot after each write: the winner has `deleted_at IS NULL`, and a
live loser keeps its serialized version but gets the SQL `deleted_at` column
set, which hides it from every read without deleting or rewriting it. The
partial unique indexes still admit one visible row per slot, and the natural-key
unique index exempts the slot types, since two concurrent assignments of one
soul share `(from_id, to_id, type)` (schema v22). The seeded soul assignment
(`seededSoulAssignmentLinkId`) is the exception: it yields to every other
assignment of its template. A live seed arriving beside one is not stored, and
writing any other assignment tombstones a live seed, stamped at
`agentSeedInstant` (ADR 0100).

A writer makes a reassignment outrank what it replaced: `AgentSyncService.upsertLink`
stamps a new slot link's `createdAt` just past the newest link of the slot this
device holds, tombstones and hidden links included, when its own clock is not
already later. `SoulTemplateOps` tombstones every live assignment it finds with
`getSlotLinks` — hidden ones too — before assigning, and when unassigning, so a
hidden assignment does not surface once the visible one is removed; deleting a
soul also removes the hidden assignments that point at it
(`getLinksToIncludingHidden`). Because
nothing about the ranking is written as a version, replicas that hold the same
versions show the same assignment in any arrival order (ADR 0099,
`specs/tla/AgentLinks.tla` with `Slot`).

![Links](diagrams/persistence-and-sync-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Win"]}
  In["upsertLink(soul_assignment or improver_target)"] --> Store["store the version under its id, as it arrived"]
  Store --> Rank["rank the slot's live links: createdAt, then id"]
  Rank --> Win["winner: deleted_at NULL (visible)"]
  Rank --> Lose["other live links: deleted_at set, serialized unchanged (hidden)"]
  Rank --> Tomb["tombstones: deleted_at from the version"]
```

</details>

Rows the old handoff tombstoned in place before ADR 0099 stay tombstoned; the
next assignment of that template converges the slot.

## What is deliberately absent

The agents feature does **not** mirror full task or project state into
`agent.sqlite`. The journal database is read on demand during wakes; what
persists here is the agent's own interpretation and review state. Query chats
also save historical source representations for quotes; their live privacy and
explicit deletion rules are defined in [query conversations](query-chat.md).

![What is deliberately absent](diagrams/persistence-and-sync-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  subgraph Journal["Journal DB"]
    Task["Tasks and linked entries"]
    Project["Projects and task links"]
    Meta["Checklist, labels, time entries"]
  end

  subgraph AgentDB["agent.sqlite"]
    Agent["Agent identity + state"]
    Msg["Messages + payloads"]
    Report["Reports + report heads"]
    Change["Change sets + decisions"]
    Attention["Attention claims + agreements"]
    Template["Templates + versions + heads"]
    Evo["Evolution sessions + notes"]
    Reco["Project recommendations"]
    Usage["Wake token usage"]
    Wake["wake_run_log"]
  end

  Task --> Agent
  Project --> Agent
  Meta --> Agent
  Agent --> Msg
  Agent --> Report
  Agent --> Change
  Agent --> Attention
  Agent --> Wake
  Template --> Agent
  Template --> Evo
  Change --> Reco
  Wake --> Usage
```

</details>

# Bulk reads respect SQLite's variable cap

`getEntitiesByIds`, `getLatestReportsByAgentIds` and `getLinksToMultiple`
deduplicate inputs and split large `IN (...)` lists into **900-id chunks**. This
keeps linked-task and report context collection on the indexed batch path even
when sync or wake preparation considers thousands of ids.

Single-id reads are folded into those batches automatically.
`AgentRepoCore.getEntity` does not issue `WHERE id = ?` per call; it hands the
id to `AgentByIdCoalescer`, which collects every load made in the same
event-loop turn and satisfies them with one `getEntitiesByIds` round trip. The
fan-out this addresses is structural rather than local — independent callers
(Riverpod provider families resolving one row each) firing in the same turn,
with no single loop to batch. The 2026-06/07 logs recorded 92,787 such reads,
peaking at 606 in one second at a median inter-arrival gap of 0.0 ms.

The same coalescer, generic over its value, backs
`AgentRepoQueries.getLatestTaskReportForTaskId`: each task-list row's
one-liner and preview provider asks for its own task's report, and the turn's
requests share one `getLatestTaskReportsForTaskIds` call — three batched queries
(links, report heads, reports) for the screen rather than a set per row.

Batches are keyed by `Zone` identity, and the flush is scheduled from the
requesting zone so it runs there. This is load-bearing: drift resolves a
statement's executor from `Zone.current`, so a batch that merged calls from
inside a transaction with calls from outside would run on the wrong executor
and break read-your-writes — `upsertEntity` reads entities back by id inside
its own transaction.

# The proposal ledger is one compound read

`AgentProposalLedger.getProposalLedger` needs three task-scoped row sets:
pending change sets, recent change-set history, and recent item decisions.
They are fetched as **one** `UNION ALL` carrying a per-row `bucket` marker,
not as three queries, and the caller splits the result back apart by bucket.

The three arms are deliberately not merged into a single predicate:

- Each keeps **its own `LIMIT`** — the decision arm's cap is smaller than the
  change-set arms'. One shared limit across the union would silently change
  what the ledger sees.
- The dedicated **pending arm** is what stops a long-lived open change set
  from being buried: the recent arm is newest-first and capped, so once enough
  resolved history accumulates an old-but-still-open set would fall off the
  end of it.

The compound carries an explicit
`ORDER BY bucket, created_at DESC, id DESC`. Each arm's inner `ORDER BY`
decides only which rows survive that arm's `LIMIT`; the order of the *compound*
result is otherwise unspecified. The consumers are first-wins (the ledger takes
the first decision at a position that names the item, ADR 0177, and
`unifiedSuggestionList` collapses duplicate proposals), so an unordered compound
could let an older
retry/audit decision override the newest one.

# Latest reads exclude candidates with a newer row

`latestEntitiesByAgentIds` scans the active agent/type index for requested ids,
with an optional subtype. A correlated `NOT EXISTS` check uses the matching
ordered index to reject each candidate that has a greater `(created_at, id)`
pair in its partition. This avoids carrying historical payloads through a
window function. Candidate index work still grows with history; there is no
constant-work or cross-call caching guarantee. Chunking, per-chunk agent-id
ordering and transaction zones remain unchanged.

Its `outerPredicate` filters the selected result **without constraining the
newer-row check**. `getAgentStatesWithPendingWakes` uses it to exclude the latest
states whose wakes are cleared. Adding that predicate inside `NOT EXISTS`
could promote an older matching state and resurrect a cleared wake. SQLite may
evaluate independent candidate predicates in any physical order; the newer-row
check always sees newer records regardless of their wake fields.

The reproducible experiment and limitations are in
[the agent query benchmark](../../../docs/perf/2026-09-05-agent-query-followup.md).

# The agent identity list is cached

`getAllAgentIdentities` returns a **cached, decoded** list rather than re-reading
and re-decoding every identity. The read is not bursty — 1,449 of its 1,587
occurrences in the 2026-06/07 logs are isolated — so coalescing does nothing for
it; not repeating the work is what helps.

The cache lives on `AgentRepoCore`, and three rules keep it honest:

- **Every path that changes which identities exist must invalidate it.** That is
  `_upsertEntity` (covering local writes, incoming sync writes, and soft
  deletes, which are upserts with `deletedAt` set) **and**
  `AgentRepository.hardDeleteAgent`, which deletes rows directly and never
  reaches the upsert path.
- **A load that raced an invalidation is discarded, not cached.** Each load
  captures a generation counter before querying and compares it after; without
  that, a write landing mid-flight is undone by the older result and the
  pre-write list is served until the next write.
- **Reads inside a transaction never populate the cache.** A transaction can
  write an identity, read the list back, then roll back; caching that read
  would publish a row the database no longer has. `AgentRepoCore` marks its
  transactions with a zone value so the load can tell.

Latest-per-agent checks use active-row indexes that include the
`(created_at DESC, id DESC)` order for both type-only and type-plus-subtype
lookups. The newer-row range check requires no historical payload sort.

Due and pending scheduled-wake reads pin
`idx_agent_entities_pending_scheduled_wake_at`. The partial expression index
provides both the due-time range scan and the pending-list order; pinning it in
the hand-written methods avoids platform-specific SQLite planner choices that
otherwise fall back to the broader active-type index and a temporary sort.

**The index narrows the due read; the instant decides it.** `scheduledAt` is
stored as written: in UTC with a `Z` for a record built from a UTC instant (a
goal chat recovery, an escalation, a relationship reminder) and as local wall
time for the rest. The two forms do not order as strings, so
`getDueScheduledWakeRecords` bounds the range scan at `now` in UTC plus the
widest zone offset (fourteen hours) and keeps the rows whose `scheduledAt` is
not after `now` as a `DateTime`. Comparing the string of a local `now` alone
made a UTC record due hours early east of Greenwich — a goal chat's recovery
fired as soon as it synced in, and a second device answered the message — and
hours late west of it. `specs/tla/GoalChatReply.tla`'s conformance trace found
it.

# Sync

`AgentSyncService` wraps local agent writes. It stamps vector clocks and
**buffers outbox messages until the outermost transaction commits**. Nested
transactions share the same zone-local buffer, so a rolled-back inner savepoint
does not leak sync messages for writes that never committed.

**Incoming sync writes do not pass back through `AgentSyncService`.** They write
to `AgentRepository` directly, which is what avoids echo loops. Startup wiring
attaches the sync event processor when one is registered.

A local write to a mutable register — a variant last-writer-wins orders by
`updatedAt` — is resolved against the persisted row, tombstone included, in
the same transaction and stamped with a clock covering that row, so every
device takes it as the row's successor and keeps the same fields the writer
keeps (ADR 0068). A write built on a stale snapshot or on
`vectorClock: null` is resolved as if it were concurrent with the row, except
a row built afresh over a tombstone, which is a re-creation and keeps its
fields; agent-state G-counters never go down, and `updatedAt` never moves
backwards. Other append-only writes skip the read, but a removal of any
variant makes it, so it succeeds whatever version this device holds.

Several writers share an agent's state row — wake outcomes, report
freshness, the throttle, sync. Outcome writes therefore go through
`AgentSyncService.updateAgentState`, which re-reads the row in the
transaction and applies a field-scoped change, instead of copying the state
a wake read when it started: a copy would put back a report-stale watermark
or a merged counter that changed while the wake ran
(`specs/tla/AgentStateWrites.tla`). Across devices an outcome field is
last-writer-wins with the row, so a face must not be read from one: the
relationship agent records its outcomes as two watermarks, `lastWakeAt` and
`lastWakeFailedAt`, joined by latest instant on every receive, stamped when
the wake ends (`specs/tla/AgentWakeOutcome.tla`, ADR 0115). The task agent's
unmet-request flag, in its slots, is the same shape (ADR 0159): `unmetRequestAt` — with the
`unmetRequestReason` that travels with the newer stamp, the row winner's on a
tie — against the user's `unmetRequestClearedAt`, both joined by latest
instant, so a clear on one device clears it on every device and a flag raised
after the clear stands again.

The head pointer, `recentHeadMessageId`, has one local writer —
`_appendMessage`, plus `appendJoin` for a join — and every other state write
keeps the persisted head. It is not taken from the last writer on receive
either (ADR 0076): the sync processor reads, resolves and writes an incoming
state row in one transaction, as it does every entity, and
merges the head by the local message DAG — the head that descends from the
other wins, two heads with no known order go by id. An append first advances
a head that already has a child here to a tip past it
(`AgentMessageDag.tipFrom`), so a pointer that trails the messages synced in
ahead of their state row does not fork the log once their `messagePrev`
edges are present — the walk follows edges, so a child whose edge is still
in flight is not seen. Both are model-checked in
`specs/tla/AgentMessageLog.tla`; the rules are in
[vector clocks and conflicts](../sync/vector-clocks-and-conflicts.md#the-agent-head-follows-the-message-dag).

Concurrent agent state converges without user involvement — see
[vector clocks and conflicts](../sync/vector-clocks-and-conflicts.md) for the
receive-path decision and the G-counter merge that keeps concurrent wake
counters from being lost.

Legacy `WeekRollupEntity` JSON can omit `weekStart`. The shared
`AgentDomainEntity.fromJson` read boundary repairs it only when the entity id is
an exact `week_rollup:YYYY-MM-DD` or `week_rollup_v2:YYYY-MM-DD` key whose date
is a real Monday, and derives a **UTC-typed** value from those components —
resolving them in the reader's zone would make the repaired field
reader-relative, which is the divergence the canonical rules exist to end. Both
generations are accepted even though only the legacy one can reach the repair
in practice, because an unrecognized generation would be rejected as poison
rather than repaired. This covers both persisted rows and inline or file-backed
sync payloads without mutating the decoded input map. An absent field paired with any other id throws a bounded
`FormatException`; `SyncEventProcessor.prepare` treats that payload as
unrecoverable, and `QueueApplyAdapter` skips it as `undecodable` instead of
spending the retry budget on deterministic poison data; the queue tries it
again at its next start, under the resurrection cap.

The public `AgentDomainEntity.fromJson` factory remains expression-bodied and
delegates those repairs and validations to a private decoder helper. Freezed
uses that factory shape to discover JSON support for every union variant; moving
the logic back into a block-bodied factory makes build generation drop the
union's generated JSON methods.

| Scope | Contents |
|-------|----------|
| **Synced** | Agent identities and state; reports, observations, change sets, decisions, recommendations and token-usage entities; template versions and evolution sessions |
| **Local only** | `wake_run_log` rows and other runtime bookkeeping not modelled as a sync entity |
| **Sent to a provider** | Only the prompt payload assembled for that specific wake |

Because wake workflows resolve an inference profile at run time, the same
template can be routed through different providers without changing the agent
persistence model.

# Retention: what the store may forget

Bounding *reads* stopped per-action cost from growing with install age; it did
nothing about the rows. The coordinator is long-lived and writes on every wake,
forever, so the store grew without limit — felt as database size, sync payload,
backup size and whole-table maintenance long before any indexed query got slow.

`AgentRetentionPolicy` supplies the age windows and sweep limits. Eligibility
is declared by the type-specific repository operations that the retention
service invokes; it is not inferred from row authorship or an exhaustive union
classifier.

| Row | Kept | Why |
|-----|------|-----|
| Captures, plans, summaries, directives, knowledge, reports, souls | Forever | The user's own material |
| `weekRollup` | Forever | ~52 rows/year, and the digest's only month-scale trend source |
| `wakeTokenUsage` | Forever | Aggregated over **all time** by the template page; pruning would silently rewrite a number the user can read |
| `wake_run_log` | Forever | `getLifetimeWakeCount` aggregates the whole table for a figure the evolution UI displays, and the rows carry the user's `user_rating` |
| Change sets, decisions, attention claims | Forever | Audit trail behind proposals the user accepted or rejected |
| `saga_log` | n/a | No writer exists yet; it earns a policy when it earns a writer |
| Observations | **180 days, in ancestor-closed sets only** | See below |
| `dayStatusEvent` | **90 days, floored at the digest watermark** | See below |

Only observations and day-status events currently have delete paths. Every
other entity variant remains outside the sweep, so adding a new union variant
does not make it prunable by default.

## Age alone is not the bound for status events

The digest reads status events from its `dailyWakeCompleted` watermark minus a
12-hour sync-lag slack, and a stale digest window deliberately collapses into a
single catch-up run. So a digest that fails, or stays pending, for longer than
the retention window would find its backlog **already deleted** — silently, and
precisely in the came-back-after-a-break case the collapse exists to serve.

The sweep therefore takes the *earlier* of the age cutoff and that watermark. A
stalled digest holds retention back rather than losing what it has yet to read,
and a store where no digest has ever completed prunes nothing at all. Each day's
**newest** event is kept regardless: `dayAgentPersonaStateProvider` reads it to decide
how that day is presented, so clearing a day entirely would silently change what
the user sees on scrolling back.



## Why observations need more than a `DELETE`

They are the fastest-growing derived type and the obvious target — and they sit
inside the agent's causal message DAG, which is where a naive sweep does damage:

| Entanglement | What a plain delete breaks | How the sweep answers it |
|---|---|---|
| `message_prev` edges | Deleting a *mid-chain* observation cuts the chain in two. `project()` calls every unreferenced event a head, so the deleted row's parent becomes a second head and the next wake mistakes a retention cut for a real multi-device fork | Only **ancestor-closed** sets are pruned: if a message goes, so does every one of its parents, so no survivor can lose a child |
| Chains that cross threads | `recentHeadMessageId` is per **agent**, and `AgentSyncService._appendMessage` chains each wake's first message off the previous wake's tip — the sync service exists partly to stop a stale head forking the DAG "at the wake boundary". Planning per thread would read a cross-thread parent as absent | The sweep plans over an agent's **whole** message log, never a thread slice |
| A parent that has not synced yet | A `messagePrev` link can arrive before the entity it points at, and an in-flight parent looks identical to one an earlier sweep took. Treating absence as "already gone" prunes the child and forks when the parent lands | A missing parent named by a **link row** blocks the prune; one named only by `prevMessageId`, with no link, was collected by an earlier sweep and is ignored. The sweep deletes the edges into whatever it removes, so the surviving link set is what distinguishes the two — `prevMessageId` alone cannot, and treating it as an edge stalls the sweep after one pass |
| `viewComplete` | A survivor still pointing at a pruned parent leaves a permanent dangling parent, and `planJoin` is gated on `danglingParentIds.isEmpty` — fork healing would switch off for good, unbounding the very context retention exists to bound | Every `message_prev` edge **into** the pruned set is deleted with it, leaving the oldest survivor a parentless root |
| `AgentStateEntity.recentHeadMessageId` | A head pointing at a deleted message is trusted on the next append, creating a permanent dangling parent | `recentHeadMessageId` and `latestSummaryMessageId` are protected, and nothing downstream of them is prunable either |
| `agentMessagePayload` | Payloads written by `AgentInputCaptureService` are **user content**, content-addressed under `sharedContentAgentId` and referenced by `messagePayload` **links** — not by any message's `contentEntryId`. An ownership check based on `contentEntryId` reads them as orphans and deletes them | Payload rows are never deleted. Only the pruned message's own edge to one goes |
| Replayed links | A peer can re-sync a `message_prev` edge for an observation this device pruned, so the link table repopulates from outside | A re-sent edge without its node is a transient dangling parent — exactly the partially-synced view `planJoin` already defers on — and it clears once that peer runs its own sweep |

`planObservationPrune` is a pure function of the log's shape, so those
invariants are testable without a database; `AgentRepoObservationRetention`
only supplies the rows and executes the plan.

**Pruning changes what an old wake prompt reconstructs to.**
`WakePromptReconstructor` rebuilds a retained prompt through
`AgentLogCompactor.assembleContextAsOf`, which reads observation rows via
`getMessagesByKind`. So once observations past the horizon are collected, a
prompt record older than that window re-renders *without* them — it no longer
reproduces the bytes that were actually sent. That is an audit-fidelity loss
rather than a behaviour change (nothing acts on the reconstruction), but it is
silent, and a reconstruction that quietly differs from history is worse than
one that says it cannot be complete. Tracked as `lotti3-1e0`.

**A critical observation is never residue.** `ObservationPriority.critical`
marks a user grievance or excellence note that must be reviewed at the next
one-on-one, so it is excluded from pruning however old it is — and, like a
retained summary, it blocks everything causally after it. The priority lives in
the observation's *payload* rather than its message row, so the sweep reads it
through a single `LEFT JOIN` on `contentEntryId`; per-candidate payload reads
would undo the bounding the sweep is built around.

**A goal or relationship agent's note goes only once a digest holds it.** Both
kinds condense their older observations by month into stored digests (ADR 0156,
[goal agents](../goals.md#recall); ADR 0176,
[relationships](../relationships.md)). `observationDigestToolNamesByKind` in
`lib/classes/agents/agent_constants.dart` — there so the store can read it —
maps each such kind to the tool name its digests are stored under. For an
agent whose identity row is one of those kinds, the sweep reads the note ids
its digest actions list — one join on their payloads, `json_each` over
`noteIds` — and only those notes are candidates. A month no wake has digested
yet, or whose digest failed, keeps its notes however old. Every other kind of
agent prunes by age alone. An agent whose identity row has not arrived — sync
delivers rows in any order — has no known kind, so nothing of its is pruned
until it does.

**Age alone never decides.** Causal and wall-clock order diverge across devices,
so the cutoff only marks *candidates* — a message is prunable when it is an old
observation **and every parent of it is prunable**, which stops dead at the first
summary or still-young message. An agent whose log exceeds `maxAgentMessages` is
skipped rather than partially pruned: ancestor-closure is a property of the chain
from its root, and a truncated read would hide the parents that block a delete.

**What this deliberately does not collect.** Ancestor-closure is *sufficient* to
avoid manufacturing a head, not *necessary*, and the sweep is built on the
sufficient condition. So a retained summary blocks everything causally after it:
in a linear chain the summary has exactly one child, and deleting that child
would strand the summary as a second head. Observations written after the first
durable summary are therefore collected by **compaction**, which folds them into
a summary and rewrites the chain, rather than by this sweep. Retention is the
backstop for what compaction has not reached, not the primary mechanism.

Payload rows are never deleted here either. `contentEntryId` carries journal
entry ids and change-set references as well as agent-owned payload ids, so
deleting by it is the shape of an earlier incident that destroyed user content.
Reclaiming agent-owned payloads needs a positive ownership signal that field
does not carry on its own.

The sweep is budgeted by **rows removed**, not by agents visited. The service
is constructed fresh for each start-up pass, so a cursor carried in a field
would always begin at the front and every start would re-examine the same
leading agents — the starvation the cursor was meant to fix. Paging until the
delete budget is spent means an agent that yields nothing costs one bounded
read and the pass moves past it immediately, with `maxAgentsPerSweep` as the
ceiling for a store where nothing is prunable at all.

Two partial-sync states block a prune outright, because in both the sweep
cannot see enough to be sure:

- **No live head.** If the state row names no message at all (neither
  `recentHeadMessageId` nor `latestSummaryMessageId`, or there is no row), or
  names one that has not arrived, the agent is skipped: the chain including its
  tip would be eligible on paper, and a later state update would then install a
  head pointing at a row that no longer exists, which `_appendMessage` chains
  off.
- **A parent known only to the entity.** A message carries `prevMessageId` as
  well as its separately-synced `messagePrev` link, and the two are *different
  evidence* — conflating them deadlocks the sweep.

  | What is seen | What it means | Effect |
  |---|---|---|
  | Link row present, parent row absent | The edge synced ahead of its node | **Blocks** — the parent is in flight |
  | `prevMessageId` set, resolves to a present row | A real parent whose link has not arrived | Binding, exactly like an edge |
  | `prevMessageId` set, no link, target absent | The link was deleted with the parent — which is what this sweep does | Ignored — already collected |

  Getting that last row wrong is not academic: treating it as in-flight makes
  the oldest survivor block on the row the sweep just deleted, so retention
  collects **one message per agent and then stalls forever**. The
  `repeated sweeps` tests pin it, seeding chains the way production appends —
  both the link *and* `prevMessageId`, which earlier fixtures did not.

## Hard delete, no synced tombstone

A tombstone per pruned row would grow the sync payload in the exact dimension
retention exists to shrink, and there is nothing to converge on: every device
applies the same rule to the same synced rows and reaches the same conclusion
independently.

**What a device pruned stays pruned there.** No rule here is a pure per-row
age test — status events keep each day's newest, and an observation's fate
depends on whether its ancestors may go — so an arriving row cannot be judged
by its age. It is judged by its id instead: each sweep records the ids it
deletes in `pruned_agent_entities` (`recordPrunedAgentEntities`, schema v25),
locally, in the transaction that deletes them. A received copy of a recorded id
is refused (`refusesPrunedAgentEntity`), and deep backfill does not ask for one.
Without it a peer that had not swept yet re-materialized the rows every deep
backfill round ([ADR 0133](../../../docs/adr/0133-removals-and-repairs-reach-every-device.md)). A fresh device has recorded
nothing, so it still receives every row it never pruned.

A row sitting exactly on the boundary may survive a few hours longer on one
device than another. For observational data that is invisible, and it converges
as time passes.

**The outbox's JSON sidecars are reclaimed with their rows.** Every synced
entity and link is also written to `/agent_entities/<id>.json` or
`/agent_links/<id>.json` so the pipeline can serve it later. Both paths that
remove rows for good now remove those files too: `hardDeleteAgent` returns the
ids it deleted, and the retention sweep returns the ids it pruned.
`AgentSidecarReclaimer` deletes exactly those, never sweeping the directory.

**What a peer asking for a reclaimed payload gets is a terminal "deleted"
response.** `BackfillResponseHandler._processAgentBackfillEntry` sends one when
the payload cannot be loaded, so the requester stops asking instead of retrying
against silence — no change to the sync contract. That is the right answer
because both callers only reclaim rows that are intentionally gone: a destroyed
agent's lifecycle is broadcast to every device (with the caveat below), and
retention prunes by a rule every device applies to the same rows.

The propagation is asynchronous, though, and worth stating plainly:
`hardDeleteAgent` is local-only, so a peer can still hold the old payload — or
ask for it — until the lifecycle update reaches it. The deleted response is what
makes that window terminate cleanly; it is not something reclamation prevents.

**A peer that missed the destroy is still told.** `hardDeleteAgent` keeps the
agent's destroyed identity in `deleted_agents.identity` (schema v25). A request
for an agent entity this device has no row of is answered with that identity
rather than `deleted`, and deep backfill sends it to an advertiser that still
lists the agent's identity under an older clock
(`DeepBackfillStore.resendDestroyedAgents`). The identity is not a row: writes
about the agent are still refused. Agents deleted before v25 kept no identity,
so a peer that missed their destroy stays unrepaired ([ADR 0133](../../../docs/adr/0133-removals-and-repairs-reach-every-device.md)).

**A deleted agent is refused by agent, not by id.** A deletion is one
device's decision, and the
rows it removed are the only record of the agent there: a late write about
it — its creation, its link, a message from a run still going on a peer —
would be inserted as new, and the agent would come back.
`hardDeleteAgent` therefore records the agent in `deleted_agents` (schema
v23) in the transaction that deletes its rows, and the agent entity and link
receive paths refuse any write about a recorded agent
(`refusesWriteAboutDeletedAgent`), inside the transaction that would write (the
one way back is a person's agent, whose id is derived from the person: marking
them again, after the deletion or by the user's request, calls
`forgetDeletedAgent` and recreates it),
and drop the JSON the refused message brought
([ADR 0108](../../../docs/adr/0108-a-deleted-agent-stays-deleted.md);
`specs/tla/TaskAgentAssignment.tla`, DeletedStaysDeleted). A deep backfill
inventory names the agents of each agent record (`DeepBackfillRecord.agentIds`:
an entity's agent, both ends of a link), and the requester does not ask for a
record of an agent it holds a deletion of
([ADR 0128](../../../docs/adr/0128-deletions-stick-across-purges-retypes-restores-and-backfill.md)).

Reclamation is best-effort. A file that is already absent is the normal case —
the entity may never have synced — and neither a missing documents directory
nor an unreadable file may fail a delete or a sweep that has already committed
its database work.

## Bounded, and safe to interrupt

The sweep rides the once-per-start agent init — last, and **not awaited**, so
housekeeping never sits between the user and a ready app. Status events are
capped at `batchSize × maxBatchesPerSweep` rows, one transaction per batch;
observations stop once `batchSize` rows are gone, one transaction per agent. The
policy is idempotent: a pass killed mid-flight or stopped by its budget leaves
rows for the next start, and nothing is removed twice.

**Day-agent identities are deliberately left to accumulate** (~one per day of
use). Each is tiny and permanently cold, and merging or archiving them would
cost the property that makes them worth having — a day's history stays
addressable by its own id forever.

The aged-corpus benchmark gates the status events, and states the slope rather
than claiming
a flat one: between six and twelve simulated months the retained status events
grow by **exactly one per additional day** — the day's preserved final event —
against six per day unpruned. It does not gate the observation sweep: its corpus
seeds no agent state, so no head exists and no observation is pruned.

# Diagnostics are content-free

This is a hard rule, not a style preference. `DomainLogger` messages **may**
record tool names, item indexes, counts, byte sizes, status names, sanitized ids
(`DomainLogger.sanitizeId`) and exception runtime types.

They **must not** record task titles, notes, timer summaries, prompt text, model
output or raw tool arguments.

An exception passed to `DomainLogger.error` is written in full to the full error
log only; the PII-safe `error-safe-*.log` records the message and the runtime
type, never the error's text. An exception whose text echoes its input is
therefore sanitized before it is logged: `parseAgentToolArguments`
(`agents/workflow/agent_tool_arg_parsing.dart`) throws a `FormatException`
without the raw arguments, and `GenUiEventHandler` logs a `jsonDecode` failure
as a copy without its source, passing the original type as `errorType`. A model
sending malformed tool arguments is routine, not an app fault, so the
strategies record it as a warn-level `log` line with the error's type and answer
the model with a rejection.

The durable agent message log remains the memory and audit surface; it is never
copied into runtime log files.

The runtime and workflow classes, `DayAgentWorkflow` and `GoalAgentWorkflow`
(in `features/goals`) included, share one implementation of their progress and
error logging: `AgentErrorLogging` (`agents/util/agent_error_logging.dart`).
Each supplies its required `DomainLogger` and the `LogDomain` its failures
belong to, so a fix to the logging shape lands in every class at once.

# AI consumption provenance

Every agent report carrier receives AI-consumption provenance. Task agents
publish through `WakeOutputWriter`; project, event, goal and relationship
workflows use the same report-carrier pattern.

![AI consumption provenance](diagrams/persistence-and-sync-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant Wake as Agent workflow
  participant Capture as AiInteractionCapture
  participant Attr as AiAttributionService
  participant Writer as WakeOutputWriter
  participant AgentDb as agent.sqlite
  Wake->>Capture: begin deterministic wake attribution before provider call
  loop each model turn
    Wake->>Capture: complete interaction with usage and exact cost
    Capture->>Attr: append child interaction to wake attribution
  end
  Wake->>Writer: final report
  Writer->>Attr: prepareCompletion(agentReport id)
  Writer->>AgentDb: report + provenance[aiAttributionV1]
  Writer->>Attr: finalize terminal projection
```

</details>

Attribution is stored under `provenance[aiAttributionV1]`, linking the
creator/trigger, the calls in the wake, actual provider-reported cost, and the
report output. `ReportInferenceProvenance` separately snapshots model routing and
runtime settings **without credentials or endpoint URLs**.

The wake run key deterministically groups initial calls, tool continuations and
forced-report retries into one attribution. Historical reports are **not**
assigned guessed creator or cost data.

Agent turn recording persists consumption independently from the report: the
report carrier is authoritative and the local attribution projection is updated
after the report write. Log-compaction inference is a separate carrier-less AI
operation, captured before each backend call and terminalized as **partial**
because its checkpoint format has no attribution record.

A wake that fails before it reaches inference, or takes a branch that makes no
call, would otherwise leave its envelope open and look perpetually in flight.
`finalizeCarrierlessAgentAttribution`
(`agents/workflow/carrierless_attribution.dart`) closes it explicitly, and is a
no-op unless **both** `AiInteractionCapture` and `AiAttributionService` are
registered — attribution without capture would be an envelope over nothing. The
close is contained on failure: bookkeeping never converts a successful wake into
a failed one.

**The pair is required to open an envelope as well as to close one.** The
project, event, goal and relationship workflows open theirs through
`prepareAgentReportAttribution` in the same file, which returns `null` — writing
the report with no `aiAttributionV1` provenance — when there is no report or when
`canRecordAgentConsumption` is false. Gating on `AiAttributionService` alone
would attribute a wake whose interaction rows nobody recorded, so the wake would
appear in the consumption surfaces at zero cost rather than not at all.

The task path has not been migrated: `WakeOutputWriter` still opens its envelope
on `AiAttributionService` alone, and `task_agent_execute.dart` still gates its
consumption fields on `AiInteractionCapture` alone. Both halves of that path
would have to move together, so it is left as it is rather than made
half-consistent. `lib/get_it.dart` registers the two services adjacently, so no
shipping configuration reaches the divergent state.
