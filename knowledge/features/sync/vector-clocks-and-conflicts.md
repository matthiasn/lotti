---
type: Feature Module
title: Vector clocks and conflict resolution
description: How causal order is represented, why coveredVectorClocks is separate from the clock itself, and what the user sees when two devices diverge.
resource: ../../../lib/classes/vector_clock.dart
tags: [sync, vector-clock, conflicts, causality]
status: stable
generated: { by: claude-code/opus-5.5, at: 2026-12-05T09:00:00Z }
stale_after: 2027-01-04
sources:
  - id: tla-relationship-lifecycle
    resource: ../../../specs/tla/RelationshipAgentLifecycle.tla
    title: TLA+ model of an agent identity's lifecycle, merged field by field
    last_modified: 2026-09-30
  - id: entity-receive
    resource: ../../../lib/features/agents/sync/agent_entity_receive.dart
    title: resolveReceivedAgentEntity — the receive of one agent entity, tombstone included
    last_modified: 2026-09-25
  - id: lean-vector-clock
    resource: ../../../specs/lean/LottiMerge/VectorClock.lean
    title: Lean proofs of the clock join and the canonical order
    last_modified: 2026-11-30
  - id: lean-receive
    resource: ../../../specs/lean/LottiMerge/Receive.lean
    title: Lean proof that receiving (dominance, then merge) converges when successors are stamped after what they edit
    last_modified: 2026-11-30
  - id: vector-clock
    resource: ../../../lib/classes/vector_clock.dart
    title: VectorClock compare, compareCanonically, merge and canonicalKey
    last_modified: 2026-09-27
  - id: vc-service
    resource: ../../../lib/services/vector_clock_service.dart
    title: VectorClockService — counter numbering starts at firstVectorClockCounter
    last_modified: 2026-09-25
  - id: conflict-resolution
    resource: ../../../lib/features/sync/state/conflict_resolution_service.dart
    title: ConflictResolutionService
    last_modified: 2026-12-26
  - id: entry-diff
    resource: ../../../lib/features/sync/ui/widgets/conflicts/entry_field_diff.dart
    title: computeEntryDiff
    last_modified: 2026-12-26
  - id: conflict-passages
    resource: ../../../lib/features/sync/state/conflict_passages.dart
    title: TextPassages
    last_modified: 2026-12-26
  - id: agent-resolver
    resource: ../../../lib/features/agents/sync/agent_concurrent_resolver.dart
    title: AgentConcurrentResolver — resolveAgentEntityVersions, resolveLocalAgentWrite, resolveConcurrent, mergeAgentStateCounters and mergeConcurrentChangeSets
    last_modified: 2026-12-04
  - id: agent-sync-service
    resource: ../../../lib/features/agents/sync/agent_sync_service.dart
    title: AgentSyncService — the local write path
    last_modified: 2026-09-24
  - id: replication-spec
    resource: ../../../specs/tla/AgentReplication.tla
    title: TLA+ model of agent entity replication
    last_modified: 2026-09-25
  - id: adr-0068
    resource: ../../../docs/adr/0068-model-checked-agent-convergence.md
    title: ADR 0068 — model-checked convergence of synced agent entities
    last_modified: 2026-09-24
  - id: agent-handlers
    resource: ../../../lib/features/sync/matrix/sync_event_processor_agent_handlers.dart
    title: Inbound agent entities, and change sets applied in one transaction
    last_modified: 2026-09-24
  - id: change-set-spec
    resource: ../../../specs/tla/ChangeSetLifecycle.tla
    title: ChangeSetLifecycle — change sets across writers and devices, model-checked
    last_modified: 2026-09-24
  - id: adr-0067
    resource: ../../../docs/adr/0067-model-checked-change-set-lifecycle.md
    title: ADR 0067 — Model-checked change-set lifecycle
    last_modified: 2026-09-24
  - id: adr-0075
    resource: ../../../docs/adr/0075-idempotent-change-set-tools.md
    title: ADR 0075 — Idempotent change-set tools
    last_modified: 2026-09-24
  - id: journal-receive
    resource: ../../../lib/database/database_entity_ops.dart
    title: updateJournalEntity / detectConflict — the journal receive, one conflict row per version
    last_modified: 2026-09-27
  - id: message-dag
    resource: ../../../lib/features/agents/sync/agent_message_dag.dart
    title: AgentMessageDag — the head order read before a merge, and the tip an append chains off
    last_modified: 2026-09-24
  - id: message-log-spec
    resource: ../../../specs/tla/AgentMessageLog.tla
    title: AgentMessageLog — the agent's message DAG and head pointer, model-checked
    last_modified: 2026-09-24
  - id: adr-0076
    resource: ../../../docs/adr/0076-model-checked-agent-head.md
    title: ADR 0076 — The agent head is a register over the message DAG
    last_modified: 2026-09-24
  - id: link-receive
    resource: ../../../lib/database/database_links_ratings.dart
    title: JournalDb.upsertEntryLink — the entry-link receive order, across ids of one natural key
    last_modified: 2026-09-27
  - id: link-creation
    resource: ../../../lib/logic/entry_link_creation.dart
    title: entryLinkId and linkCreationBase — a new link's derived id, or the row it succeeds
    last_modified: 2026-09-27
  - id: adr-0096
    resource: ../../../docs/adr/0096-an-entry-link-is-its-natural-key.md
    title: ADR 0096 — an entry link is its natural key
    last_modified: 2026-09-27
  - id: link-identity-spec
    resource: ../../../specs/tla/EntryLinkIdentity.tla
    title: TLA+ model of one entry link under several ids
    last_modified: 2026-09-27
  - id: link-edit
    resource: ../../../lib/logic/repositories/journal_repository.dart
    title: JournalRepository — updateLink, and removeLink / removeTypedLink as synced tombstones
    last_modified: 2026-10-04
  - id: link-tombstone
    resource: ../../../lib/logic/repositories/project_repository.dart
    title: ProjectRepository — the project-link tombstone and its revival
    last_modified: 2026-09-25
  - id: link-revive
    resource: ../../../lib/logic/persistence_entries.dart
    title: PersistenceEntries.createLink — a derived id, or linking again revives a removed link
    last_modified: 2026-09-27
  - id: adr-0078
    resource: ../../../docs/adr/0078-entry-link-versions-are-ordered.md
    title: ADR 0078 — entry-link versions are ordered, and an edit succeeds its predecessor; 2026-09-25 addendum on removals
    last_modified: 2026-09-25
  - id: adr-0080
    resource: ../../../docs/adr/0080-a-present-counter-ranks-above-an-absent-host.md
    title: ADR 0080 — a present counter ranks above an absent host, and new hosts start at 1
    last_modified: 2026-09-25
  - id: adr-0081
    resource: ../../../docs/adr/0081-model-checked-evolution-sessions-and-agent-links.md
    title: ADR 0081 — Model-checked evolution sessions and agent links
    last_modified: 2026-09-25
  - id: links-spec
    resource: ../../../specs/tla/AgentLinks.tla
    title: TLA+ model of agent link versions, removals and backfill
    last_modified: 2026-09-25
  - id: session-spec
    resource: ../../../specs/tla/EvolutionSession.tla
    title: TLA+ model of an evolution session and the version it adopts
    last_modified: 2026-09-25
  - id: journal-replication-spec
    resource: ../../../specs/tla/JournalReplication.tla
    title: TLA+ model of journal entry replication and conflicts
    last_modified: 2026-09-27
  - id: adr-0083
    resource: ../../../docs/adr/0083-model-checked-journal-replication.md
    title: ADR 0083 — model-checked journal replication
    last_modified: 2026-09-25
  - id: adr-0092
    resource: ../../../docs/adr/0092-one-conflict-row-per-version.md
    title: ADR 0092 — one conflict row per concurrent version
    last_modified: 2026-09-27
  - id: labels-repo
    resource: ../../../lib/features/labels/repository/labels_repository.dart
    title: LabelsRepository — label writes built on the stored entry
    last_modified: 2026-10-04
  - id: conflict-route
    resource: ../../../lib/features/sync/ui/pages/conflicts/conflict_detail_route.dart
    title: ConflictDetailRoute — the page of one conflict, and the way on through the list
    last_modified: 2026-12-25
  - id: conflict-decision
    resource: ../../../lib/features/sync/state/conflict_decision.dart
    title: ConflictDecision — start, picks and what has been seen; the entity shown is the one written
    last_modified: 2026-12-25
  - id: conflict-page-controller
    resource: ../../../lib/features/sync/state/conflict_page_controller.dart
    title: ConflictPageController — loads one open version at a time, saves, reads again when refused
    last_modified: 2026-12-25
  - id: merged-entry-card
    resource: ../../../lib/features/sync/ui/widgets/conflicts/merged_entry_card.dart
    title: MergedEntryCard — the entry as it will be saved, with the other values
    last_modified: 2026-12-25
  - id: conflict-group
    resource: ../../../lib/features/sync/ui/view_models/conflict_group.dart
    title: groupConflicts / summarizeConflict / conflictHost — one row per entry, what each device says
    last_modified: 2026-12-25
  - id: conflict-observer
    resource: ../../../lib/features/sync/state/conflict_notification_observer.dart
    title: ConflictNotificationObserver — one alert per new conflict row
    last_modified: 2026-09-27
---

# What a vector clock is here

A `VectorClock` is a `Map<String, int>` from host id to that host's monotonic
counter. For a locally written payload it answers:

> When this payload version was written, what counters were already present in
> the version it was derived from, plus this host's next counter?

`VectorClockService.getNextVectorClock(previous: ...)` keeps the previous
entries and advances only the current host's counter. A brand-new local payload
with no previous clock contains just the current host's counter.

**A present entry says the host wrote; an absent one says it did not.** A new
host's first counter is `firstVectorClockCounter`, 1. Hosts that builds before
[ADR 0080](../../../docs/adr/0080-a-present-counter-ranks-above-an-absent-host.md)
created started at 0, and their clocks, `{…, host: 0}` included, are on every
device and keep arriving from devices that have not updated. So counter 0 is a
real write and must never read as "absent" (below).

**An update reserves with the entity's current clock as `previous`.** That is
what makes the new version dominate the one it replaces on every device.
Without it the update's clock holds only this host's counter, is merely
concurrent with its predecessor, and a late copy of the predecessor can win or
raise a conflict. Every update path passes it: `MetadataService.updateMetadata`
for journal entries, `JournalRepository.updateLink` and the project-link
tombstone for entry links, the notification repository, the consumption sync,
`AgentSyncService` for agent entities and links, and the maintenance and
historical re-stamps. The two link writers were missing it until
[ADR 0078](../../../docs/adr/0078-entry-link-versions-are-ordered.md).
Creates pass none. Entity definitions reserve too, on top of the stored
clock, but settle concurrent versions last-writer-wins under the join of both
clocks rather than as conflicts — see [definition clocks](definition-clocks.md).

**An update is stamped after what it updates.** `updateMetadata` writes
`updatedAt` as now, or one microsecond after the instant the previous
`updatedAt` names when this device's clock is behind the device that wrote
it. Instants, not clock faces: a stored stamp is the writer's wall-clock
components beside its `utcOffset` (ADR 0114), and the stamp and the merges
both read it through `editInstant` (`lib/utils/stored_instant.dart`). A row
without an offset (an older build's, or a purge's tombstone) is read as UTC
there, so every device ranks it the same; the new stamp records its own
offset, which differs from now's when the clamp crosses a daylight-saving
change. Compared as clock faces, an edit after a peer in a
zone ahead was stamped hours late, which `RelationshipCadence.tla`'s
conformance test caught, and an edit from a zone behind ranked below what it
edited. The journal mixes
two orders on receive — dominance on the clocks, then a merge key that starts
with `updatedAt` for a concurrent pair — and they agree only when a successor
never ranks below its predecessor in the key. A successor stamped earlier
than what it edits lost to its predecessor's merged row on one device and
replaced it on another (`specs/lean/LottiMerge/Receive.lean`,
`receive_eq_merge` and `unstampedSuccessor_diverges`). Agent entities clamp
the same way (`withUpdatedAtNotBefore`).

That is a different question from `originatingHostId`:

| Field | Answers |
|-------|---------|
| `originatingHostId` | Which host produced *this* payload version |
| `vectorClock` | What causal snapshot the version was created from — may mention other hosts |
| `coveredVectorClocks` | Which counters this payload *semantically replaces* |

# Compare rules

`VectorClock.compare(a, b)` yields four outcomes:

| Outcome | Meaning |
|---------|---------|
| `equal` | Both clocks contain the same counters |
| `a_gt_b` | `a` dominates: every host counter in `a` is ≥ `b`, at least one strictly greater |
| `b_gt_a` | The same relation reversed |
| `concurrent` | Neither dominates |

Implementation facts that decide edge cases:

- A missing host entry ranks below every counter, 0 included. Only identical
  clocks are `equal`.
- A negative counter is invalid and throws `VclockException`.
- `VectorClock.merge(a, b)` takes the per-host maximum over the union of hosts.
- `VectorClock.compareCanonically(a, b)` is a total order for the tiebreaks:
  the first host, in sorted order, whose counters differ decides, an absent
  host again below 0. It returns 0 only for identical clocks and ranks a
  dominating clock higher.
- `specs/lean/LottiMerge/VectorClock.lean` proves, for every clock, that
  `merge` is commutative, associative and idempotent and is the least upper
  bound of the order `compare` decides, and that `compareCanonically`
  extends it. A merge of concurrent rows must not break a tie on the joined
  clock it writes: the next merge then compares a key neither version had
  (`ConcurrentMerge.lean`, `clockKeyTieBreak_diverges`).

| A | B | `compare(A, B)` | Why |
|---|---|---|---|
| `{A: 5}` | `{A: 5}` | `equal` | Same counter everywhere |
| `{A: 7}` | `{A: 5}` | `a_gt_b` | `A` moved forward |
| `{A: 5}` | `{A: 7}` | `b_gt_a` | Reverse |
| `{A: 1, B: 1}` | `{A: 1}` | `a_gt_b` | `B` is absent from the second clock |
| `{A: 1, B: 0}` | `{A: 1}` | `a_gt_b` | The same: `B`'s first write, from a host an older build created |
| `{A: 1, B: 0}` | `{A: 1, C: 0}` | `concurrent` | Two new hosts each extended `{A: 1}` |
| `{A: 3, B: 1}` | `{A: 1, B: 3}` | `concurrent` | Ahead on one host, behind on another |

Until ADR 0080 a missing host compared as 0. A new host's first edit of an
existing entry or agent row, `{…, host: 0}`, then compared *equal* to the
version it extended. On the device that made it the journal write was refused
as older-or-equal and its counter burned, so the edit never stuck; every peer
kept its own row; and a concurrent version lacking only the `host: 0` entry
was taken as newer, so no conflict was raised. `AgentReplication.tla` finds
`NoLostSuccessor` violated in two steps with the old reading and a first
counter of 0, and `Converged` with the old canonical tiebreak.

```text
merge({A:5, B:1}, {A:3, B:4, C:2}) == {A:5, B:4, C:2}
```

# Three distinct uses

## 1. Freshness and conflict detection

`SyncEventProcessor` and `MatrixMessageSender` compare clocks to decide whether
what is on disk, in memory, or already stored locally is older, newer, equal or
concurrent. A `concurrent` result stores the incoming payload as a `Conflict`
row instead of merging it.

## 2. Gap detection

`SyncSequenceLogService.recordReceivedEntry()` walks **every** host in the
incoming clock except the receiver's own — not only the originator. It converts
those observations into gaps only for the originator and for hosts the receiver
has already seen online.

So a payload written by Alice can reveal that Bob's counter `7` is missing, if
the clock carries Bob at `8` and the receiver already has Bob in host activity.
If Bob has never been seen online by that receiver, the counter is recorded but
gap detection is skipped for Bob.

## 3. Supersession

`coveredVectorClocks` carries what a newer payload replaces, and the receiver
processes it before normal gap detection.

# Why a later clock is not enough

```text
missing counter:    {A:11}
new payload clock:  {A:20}
```

`{A:20}` proves the sender knows about later work. It does **not** prove that
counter `11` was semantically superseded by the payload being received. That
proof must be explicit:

```text
vectorClock        = {A:20}
coveredVectorClocks = [{A:10}, {A:12}, {A:15}, {A:20}]
```

The receiver pre-marks `10`, `12` and `15`, then handles `20` as the current
payload. Non-covered counters in between stay missing and can still trigger
backfill.

**Vector clocks describe causal knowledge. `coveredVectorClocks` describes
semantic replacement.** Conflating the two is the single most likely way to
break offline convergence.

## Worked example: rapid updates on one host

Host `A` updates the same entry three times before the outbox drains — `{A:5}`,
`{A:6}`, `{A:7}`. Each is its own outbox row; when the processor sends, it
collapses them into one message (ADR 0086):

```text
vectorClock         = {A:7}
coveredVectorClocks = [{A:5}, {A:6}, {A:7}]
```

On receive, the covered clock equal to the current payload clock is filtered out
before pre-marking. Counters `5` and `6` are marked covered, `7` is recorded as
the payload being applied, and the receiver does not strand `5` and `6` as
permanent missing rows.

## Worked example: multi-host clock, single originator

A stored version already carries `{Alice:9, Bob:8}` — Bob edited earlier and
synced, then Alice edited locally. Alice's next local write produces:

```text
originatingHostId = Alice
vectorClock       = {Alice:10, Bob:8}
```

Bob's `8` is inherited causal history, not a counter Alice invented. This is
exactly why gap detection walks all hosts rather than only the originator.

# Conflicts

When detection yields `concurrent`, the payload lands as a `Conflict` row and
the user resolves it in *Settings → Advanced → Conflicts*.

## The journal write decision

`JournalDb.updateJournalEntity` decides every journal write, local and
received, in one transaction: it reads the stored row **with its deletion**
(`entityByIdIncludingDeleted`) and compares clocks with `detectConflict`
([ADR 0083](../../../docs/adr/0083-model-checked-journal-replication.md),
`specs/tla/JournalReplication.tla`).

| Stored vs incoming | Outcome |
|--------------------|---------|
| incoming newer | applied; each of the entry's open conflicts is marked resolved **only if the written version includes it** (its clock covers the conflict's). A task this device wrote (`fromThisDevice`, set by `PersistenceUpdates.updateDbEntity`) keeps the stored row's pull request tracking; a received version is stored as it came |
| equal or older | refused — a late copy of the version a deletion replaced included |
| concurrent | refused and stored as a `Conflict` row of the entry, **unless an open conflict already holds that version or a newer one**; it replaces the open conflicts it follows and stands beside the others. A failure storing it fails the write, so the receive retries rather than record the version as held |
| concurrent, both deleted | merged, no conflict: the later deletion's fields by `updatedAt` (ties by `concurrentContentKey`, never by clock) under the join of both clocks, the same row on every device |
| concurrent, both pull request entries | merged, no conflict: the newer observation, deleted if either side is, under the join of both clocks, the same row on every device (`mergeConcurrentPullRequestVersions`; the snapshot is fetched, not authored, so there is nothing for the user to choose — [GitHub pull requests](../github.md)) |
| concurrent, both task documents | merged, no conflict: the newer current version, the title from the later edit, every closing of either, deleted if either side is, under the join of both clocks, the same row on every device (`mergeConcurrentTaskDocumentVersions`; the text lives in immutable version rows, so only the pointer, title and closings can differ — [Task documents](../documents.md)) |
| incoming without a clock | refused over a clocked row; applied over a row without one |
| stored without a clock | incoming applied |

A deletion is therefore a version like any other: a late copy cannot bring a
deleted entry back, and an edit made concurrently with a deletion is a
delete-versus-edit conflict on both devices. Only a creation
(`overwrite: false`) under a reused id replaces a deleted row outright, as it
always has — under a clock that does not cover the deletion, so peers ask the
user. Deterministic ids avoid it: the checklist repository and the
relationship dispatcher move past a deleted or purged row to the next
generation of the id ([ADR 0128](../../../docs/adr/0128-deletions-stick-across-purges-retypes-restores-and-backfill.md)). Label writes (`LabelsRepository.updateLabels`, `assignLabels`,
`suppressLabelOnTask`) build
on the stored entry under a new clock, conditional on it still being stored,
and build again on a version that synced in meanwhile; nothing forces a write
over the stored row any more.

The conflict table holds **one row per concurrent version**, keyed by the
entry's id and `version_key`, the version's clock as `VectorClock.canonicalKey`
([ADR 0092](../../../docs/adr/0092-one-conflict-row-per-version.md)). A second
concurrent version — a third device's, or this device's own save built on an
entry the editor read before a peer's version landed — stands beside the first
instead of replacing it. That matters most for the local save: it is refused
and never sent, so its conflict row is the only copy there is. Until schema
v50 the table was keyed by the entry alone, and a later concurrent version
silently replaced such a save.

Each row has this lifecycle; an entry holds any number of them at once.

![The journal write decision](diagrams/vector-clocks-and-conflicts-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Detected"]}
    [*] --> Detected: incoming clock concurrent with local
    Detected: Detected (status = unresolved)
    Detected --> Superseded: a concurrent version that follows it is received
    Superseded --> [*]: row replaced by that version's row
    Detected --> Resolved: a version that includes it is written
    Detected --> Alerted: ConflictNotificationObserver inbox row → OS banner
    Alerted --> Open: opened from the list
    Detected --> Open: opened from the list
    Open --> Unseen: all versions live, a difference not yet on screen
    Open --> Ready: every difference is on screen, or none is left
    Open --> KeepOrDelete: one version deletes the entry
    Unseen --> Ready: every difference has been on screen
    Ready --> Ready: swap a part, keep every text or edit one, or start from another version
    Ready --> Resolved: save the entry shown
    KeepOrDelete --> Unseen: keep it, and the versions left differ
    KeepOrDelete --> Resolved: keep it with nothing left to choose, or delete it everywhere
    Ready --> Reread: refused, the stored row moved on or an unshown version would be settled
    KeepOrDelete --> Reread: refused for the same reasons
    Reread --> Open: valid choices stay, what changed or came in is named
    Resolved --> [*]
```

</details>

## Field-level diff

`ConflictPageController` loads every version of the entry: the stored row and
the payload of each open `Conflict` row, oldest first (`ConflictVersions`). A
version is named by its position in that list.

`computeEntryDiff` compares two versions. It walks a registry of comparable
fields (title, body, category, start/end dates, starred, private, flag, labels,
a task's status, priority, estimate and due date, audio duration) and returns
`EntryDiff{shape, fields, identicalFieldCount}`. A task's status is compared
with the reason a blocked or on-hold status carries, and the labels as a set.
What the resolution joins from all versions anyway — a task's status history
and applied agent changes — is left out of the comparison, for tasks only
([ADR 0107](../../../docs/adr/0107-a-conflict-shows-every-task-field.md)).

`ConflictDecision.values` is the difference over all versions: each field any
two of them differ in, with the versions that say the same grouped, so that a
value two devices share is offered once under both names
([ADR 0225](../../../docs/adr/0225-one-save-settles-every-version-of-a-conflict.md)).

Three details make it trustworthy:

- **Text fields carry a word-level LCS diff** (`compareWords`, over the
  shared `diffTokens` in [`text_diff.dart`](../../../lib/utils/text_diff.dart)).
  It takes the product of both lengths, so two texts of more than a million
  pairs of words are shown without marks (`isDiffable`).
- **Formatting counts.** `textFormattingDiffers` compares the two texts as the page
  draws them — the Quill document, or else the Markdown — in runs of one
  formatting. Equal words with a bold one are a difference of the body
  (`isFormattingOnly`); beside other words it is said as well
  (`formattingDiffers`).
- **A JSON completeness guard** emits a single `EntryField.other` entry whenever
  the two versions differ in a field the registry does not model. A change can
  therefore never be silently hidden, whatever the entity type — which
  matters because the registry will always lag new fields.

What single types hold — a habit's outcome, an event's stars, a person's contact
channels — is one table in
[`entry_details.dart`](../../../lib/features/sync/ui/widgets/conflicts/entry_details.dart),
by the JSON paths of each type
([ADR 0227](../../../docs/adr/0227-a-conflict-shows-the-values-of-every-type.md)).
The comparison, the card and `buildMergedEntity` all read it, so a value that is
shown can be taken over, and the guard leaves out exactly what the table covers.
`_Detail.shown` is compared; `_Detail.along` says who set the value and when, comes
with it, and is no difference by itself. `entry_details_test.dart` changes every
field of every type and fails for one that has no place in the table.

A goal's title and definition are shown but cannot be picked (`isKeptByCoach`):
the journal row is a copy that `GoalMirrorService` writes anew from the coach's
store at every start, and that store settles concurrent versions by itself.

## Resolution

The page shows the entry as it will be saved, not its versions
([ADR 0224](../../../docs/adr/0224-a-conflict-is-decided-on-the-entry-itself.md)).
`ConflictDecision` holds the version the user starts from, the one picked for
each part, and which differences have been seen. Its `merged` is the one entity
that `MergedEntryCard` draws and that a save writes.

- **Start**: the version with the latest `updatedAt`, ties by
  `VectorClock.compareCanonically`, so every device starts from the same one.
  *Start from* puts every part on any one.
- **Swap**: every field of `mergeableFields` that differs has the other values
  beside it, or below it on a pane narrower than 768 px, each with its devices. An
  audio's duration and `EntryField.other` follow the version started from. Two
  values that read alike are told apart by *Other details differ*, and pictures
  are drawn (`ConflictPicture`), with a placeholder until the file has synced.
- **Joined lists**: `withGrownListsOf` keeps every status of a project or person,
  every approval of a checklist item, every address book link and every label
  taken off a task, whichever version is kept. Transcripts are a part to pick,
  since a deleted one would come back. Different members of a
  checklist are said in one line, not offered as a choice.
  `specs/tla/TaskFieldWrites.tla` checks that no resolution settles a field
  whose difference the screen did not show (`NoSilentFieldLoss`).
- **Passages**: a longer text is swapped by paragraph and list item, see
  [below](#a-long-text-by-passage).
- **Own text**: `usesAllTexts` joins the texts, the picked one first, with an
  empty line between; the same words formatted differently count once.
  `editedText` is what the user wrote. Either goes into
  `buildMergedEntity(text:)` ahead of the pick for the body, and counts for no
  device. The texts are joined as Quill documents and converted once
  (`joinEntryTexts`), so plain text, Markdown and Quill say the same; a text
  stored without a Quill document is read from its Markdown. The place stays
  that of the picked version. A text edited to equal a version becomes the pick
  of that version (`sameEntryText`).
- **Drafts**: `conflictDraftsProvider` keeps the decision about each entry in
  memory, so going back to the list loses nothing. A draft is rebased when the
  versions moved meanwhile, and dropped once none of those it is about is open
  (`sharesOpenWith`). Closing the app drops them all.
- **Seen**: `SeenRegion` reports a part once its first and its last line have
  been inside the scroll view. The save button replaces *Show next difference*
  when none is left. The page waits for the device names before it draws the
  entry: shorter placeholder names would let parts count as seen that the real
  layout pushes below the edge. Each passage that differs is seen by itself.

`ConflictQuestion` tells the other cases apart:

- **A deletion among the versions**: the entry is shown as it would be kept,
  with who edited and who deleted it. The second button deletes it on all
  devices. The main one keeps it: `keepEntry` goes on to the parts of the live
  versions, and saves at once when they say the same. The page reads the stored
  row with its deletion (`journalEntityByIdIncludingDeleted`), so a deletion
  made on this device opens too.
- **All say the same, or all are deletions**: one button writes the joined
  clock.
- **Two types**: any version as a whole.
- **A resolved conflict** opens to read only, on the stored row.

Every save goes through `ConflictResolutionService`. `resolveToVersion` /
`buildMergedEntity` build the winner and stamp the join of the clocks of all
versions shown, so the written entity follows every one of them;
`PersistenceLogic.updateJournalEntity` applies it, and the write decision marks
their rows resolved, because the written clock covers them. That method
otherwise keeps the stored row's labels, whatever copy its caller holds; a
resolution passes `keepStoredLabels: false`, because the user chose them.

The versions are those the page read when it opened. The write runs under a
precondition, checked in its transaction, that nothing else would be settled
by it:

- **The stored row is the one shown**, read with its deletion. A version this
  device stored while the user decided — the task agent setting a field — would
  otherwise be replaced by the joined clock without the page ever showing it
  ([ADR 0119](../../../docs/adr/0119-every-task-write-is-a-change-of-the-stored-row.md),
  `specs/tla/TaskFieldWrites.tla`, `ResolveOnStored`).
- **No open version that was not shown is covered** by the clock the write will
  carry, the join plus this device's next counter
  (`ConflictVersions.settlesUnshown`). A refused save of this device holds only
  counters of this device and so is always covered
  ([ADR 0225](../../../docs/adr/0225-one-save-settles-every-version-of-a-conflict.md),
  `specs/tla/JournalReplication.tla`, `RefuseUnshown`).

Refused, the service answers false. `ConflictDecision.rebasedOn` then takes the
versions as they are now, keeps the picks that still apply and always the text
the user wrote, and wants every part that moved or has a new value to be seen
again; a note names what changed and whose version came in. A pick from a
version that is gone follows the later version that replaced it, else the
stored row.

A version that arrives while the user decides does not change the page. If the
write does not cover it, it stays open and is the next conflict.

After a save the page moves on: to the entry's next open version, else to the
next entry of the list (`nextConflictAfter`), else back to the list. It
replaces its place in the history (`beamToReplacementNamed`), so *Back* always
leads to the list, and `lastSettledConflictProvider` carries the name of what
was saved to the page that follows.

Whatever is kept, some fields are the union of all versions. A task keeps every
applied change any of them records (`appliedChangeEffects`, ADR 0098), pull
request tracking when any turned it on (`tracksPullRequests`), and every
checklist any lists, and a checklist every item any lists (`joinMembers`,
ADR 0105): keeping one version's list would drop what another device added.
They are joined in the canonical order of the clocks, so the result does not
depend on the device the user decides on. A resolved checklist is written through
`ChecklistRepository.resolveConflict`, which lists a kept checklist on its
task again or deletes the items of one whose deletion was kept
([checklists](../tasks/checklists.md#which-checklist-shows-an-item)).

The list and a notification open an entry by its id alone (`conflictDetailPath`).
A `version` parameter in an older link is ignored.

### A long text by passage

`TextPassages.of` ([`conflict_passages.dart`](../../../lib/features/sync/state/conflict_passages.dart),
[ADR 0226](../../../docs/adr/0226-a-long-text-is-decided-by-passage.md)) cuts the
Quill document of every version into passages: paragraphs, list items, and runs
of code lines, each with its formatting. It compares each version with the one
started from and lays them into slots, in reading order. A slot holds what every
version has at one place, or that it has nothing there.

![A long text by passage](diagrams/vector-clocks-and-conflicts-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  T[Texts of all versions] --> P["splitPassages: passages, empty lines counted on them"]
  P --> Q{"2 passages on each side, a third of the shorter text shared?"}
  Q -- no --> W[Swap of the whole text]
  Q -- yes --> A["diffTokens over the passages, each version against the start"]
  A --> B["Between shared ones: pair those with half their words in common"]
  B --> S["Slots: shared, changed, or only in some versions"]
  S -- "a version per slot" --> X["textOf: the text of one version, or one built from the picks"]
```

</details>

- `ConflictDecision.passages` is `null` where the whole text is the choice, and
  once the text is edited or all are used. `pickPassage` names a version for a
  slot; the other slots follow the version of the body. Another start, another
  version of the body or an edit drops the picks.
- Every passage of every version is in exactly one slot, so it is shared, shown
  or offered. All slots from one version give the text that version stored, not
  a rebuilt one.
- A passage that moved is in two slots, each without it on one side.
  `isElsewhere` keeps the page from saying that a device lacks it.
- `stretchesOf` cuts the merged text into the pieces the card draws. Each is a
  viewer of its own, so a numbered list hands its count on
  (`TextViewerWidget.numbers`). A viewer whose text did not change keeps its
  editor: a tap in a text of 5,000 words draws only what it changed.
- After a refused save `slotsIn` finds the picked places in the text read again,
  by their first wording or else by another one they still have.
- While it is open whether a deleted entry is kept, the card shows the text
  whole. The passages come with the question of the parts.

## The list

The list has one row per entry, whatever the number of its open versions, and
its count counts entries. `groupConflicts` joins the open conflict rows of an
entry with the row this device stores
(`journalEntityMapForIdsIncludingDeleted`, so its own deletion is a version
too); a resolved conflict stays a row of its own. `ConflictsPage` reads the
stored rows again when an entry it lists changes, since an edit made here
moves this device's version without touching a conflict row.

`summarizeConflict` reduces the versions to what a row shows, this device's
first, then the newest:

- **Name**: the title or the first line of the text (`historyTitleOf`) of the
  first version that is not deleted; with neither, its type and date.
- **Values**: up to two short fields that differ, and the names of the others
  below. Where only text differs, the first passage that does.
- **Device**: `conflictHost` is the one host whose counter in the version's
  clock is ahead of every other version's. That holds on either side of a
  refusal: a save of this device that was refused has this device's counter
  ahead, although it is the conflict row and the stored row is the peer's.
  None or several hosts ahead, or a host without a
  [node profile](../../../lib/classes/sync/sync_node_profile.dart), reads
  "Another device"; this device goes by its kind and needs no profile.

While private entries are hidden, an entry with any private version — the
stored one included — shows only "Private entry" and its devices. Until the
flag is read, it counts as hidden.

`conflictFieldValue` words a value for the list and the page alike. A category
goes by its name, live from `categoriesStreamProvider`, and a label by its own,
from `labelsStreamProvider`. Both leave out what is deleted and, while private
entries are hidden, what is private, so either reads "Unavailable category" or
"Unavailable label".

## Proactive surfacing

Conflicts do not have to be discovered by browsing settings.
`ConflictNotificationObserver`, started from `get_it`, watches the
unresolved-conflict stream and writes a single `syncConflict` inbox row when
*new* conflict rows appear during a session — the OS banner is the notification
scheduler's projection of that row, a tap opens this list, and the row stays
in the bell after the banner is gone. Conflicts already present at startup
are primed silently, and a burst — a device returning from a long offline
stretch — is coalesced into one row; the next burst retracts the previous
one. A second concurrent version of an entry already in conflict is a new
conflict row, so it alerts on its own, although the list shows the entry once.
The inbox row is [device-local](../notifications.md#two-rows-never-leave-the-device):
a conflict is this device's disagreement with a peer, so the row must never
reach that peer.

# Entry links: one version on every device

A link has no conflict UI: every device keeps one version, and it must be the
same one. Versions arrive as `entryLink` messages, as backfill answers and
inside every journal-entity message, which embeds a snapshot of the entry's
links. `JournalDb.upsertEntryLink` orders them by one key in its
transaction, for sync and local writers alike, and refuses a version older
than the stored one:

![Entry links: one version on every device](diagrams/vector-clocks-and-conflicts-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Clock"]}
    In[incoming version of a stored link] --> Same{serialized the same?}
    Same -->|yes| Skip[no write]
    Same -->|no| Ts{same updatedAt?}
    Ts -->|no| Later[the later updatedAt wins]
    Ts -->|yes| Clock{clocks differ host by host?}
    Clock -->|yes| Larger[the larger counter at the first differing host wins; absent ranks below 0]
    Clock -->|no| Content[the larger serialized version wins]
```

</details>

A single lexicographic key is transitive for any mix of versions, clockless
legacy copies included. A dominance check with a timestamp fallback, the order
agent entities use (below), can form a cycle on such a mix. The key agrees
with causality because of the writers, as `AgentReplication.tla` requires of
agent writes (`IntentCarriesClock`, `ClampTimestamp`). An edit reserves with
the stored link's clock as `previous`, so its clock is its predecessor's plus
this host's next counter. `linkEditTimestamp` never stamps it earlier than the
version it replaces, even when a peer's wall clock ran ahead. The clock step
is `VectorClock.compareCanonically`, in which an absent host ranks below
counter 0, so an edit from a host that started at 0 still ranks above its
predecessor ([ADR 0078](../../../docs/adr/0078-entry-link-versions-are-ordered.md);
since ADR 0080 `compare` reads it the same way). A refused version is still
recorded as received in the sequence log. The stored clock covers its
counter.

Links written before ADR 0078 have clocks without their predecessor's entries.
Pairs of those are concurrent and ordered by `updatedAt` until the link's next
edit. A removal is an edit too: `removeLink`, `removeTypedLink`, the project
unlink and the relationship unlink write the link's next version with
`deletedAt` set and send it. A peer's late snapshot of the live link ranks
below it. Linking the same pair and type again revives that version under
the same id rather than minting a second row, so a re-link is ordered against
the removal like any other edit
([entry links](../../domain/entry-links.md#a-removal-is-a-synced-tombstone),
ADR 0078 addendum).

A link is its `(fromId, toId, type)`, not its id. A new link takes the id
derived from that triple (`entryLinkId`), so two devices that create it
offline write two versions of one link. Links from before ADR 0096, and from
a device on an older build, carry random ids, so the receive orders the
versions of a triple by the same key whatever their ids, and the greater one
takes the row. Before, a live row refused another id as a duplicate and a
hidden row gave way to any. A removal was then refused where the other id was
live, and that device's next snapshot replaced the tombstone with its live
row, so the link came back. `specs/tla/EntryLinkIdentity.tla` checks the fix
and reproduces the resurrection with either switch off
([ADR 0096](../../../docs/adr/0096-an-entry-link-is-its-natural-key.md)).

# Agent state converges without user involvement

Inbound agent entities are resolved by one pure function,
`resolveAgentEntityVersions` in `agent_concurrent_resolver.dart`, which
`SyncEventProcessor` applies before it overwrites a local `AgentRepository`
row:

| Comparison | Behaviour |
|------------|-----------|
| a clock missing on either side | Apply the incoming version — for agent state with the heads merged (below) |
| `a_gt_b` / `equal` (local wins) | Skip the upsert, restore the local JSON cache when the message came via `jsonPath`, but still record the sequence-log receipt so backfill stops asking |
| `b_gt_a` (incoming wins) | Apply — with agent state's G-counters and report watermarks, and an identity's lifecycle and user decisions, joined in from the local row, and the local head kept when it is known to descend from the incoming one (below) |
| `concurrent` | The type's override, then last-writer-wins on `updatedAt`, then the canonical clock tiebreak; agent-state G-counters and nudge accumulators merge, identities merge their decisions field by field (below), the agent head follows the message DAG (below), and change sets merge item by item |

The concurrent case picks the strictly-newer `updatedAt`, falling back to a
replica-independent canonical clock comparison on ties
(`VectorClock.compareCanonically`). Type overrides run
first: a retraction is terminal, a scheduled wake with a later target beats
an earlier one, a day summary keeps its earliest testimony, a goal spec head
prefers the higher ordinal, and a nudge's dismissal, supersession and higher
activation outrank the timestamp (two dismissals, or two supersessions, go by
the timestamp: a row that won by being dismissed carries the merge's higher
activation count beside older fields), and an evolution session keeps the more
final status — completed, then abandoned, then active — so a 1-on-1 whose
proposal was adopted is never recorded as abandoned by a peer's concurrent
sweep (ADR 0081). The cumulative counters on
`AgentStateEntity` — `wakeCounter`, `slots.totalSessionsCompleted`,
`slots.weeklyReviewCount` — are merged as a CRDT join via
`mergeAgentStateCounters`, and so are the report freshness watermarks and
the wake outcome watermarks, `lastWakeAt` and `lastWakeFailedAt` (ADR 0115:
the pair says whether the last wake failed, the same on every device). The
join also runs when the incoming version *dominates*: a concurrent merge joins
counters into a row without moving its clock, so a version that succeeds only
the merge's winner need not carry the loser's increments. Unlike journal
entries, agent-derived state never raises a user-facing `Conflict`.

## Agent links: a tombstone is a version

Agent links (`AgentLink`) are ordered like any register, by
`resolveAgentLinkVersions`: dominance, then `updatedAt`, then the canonical
clock. Three things make that order hold on every replica (ADR 0081,
`specs/tla/AgentLinks.tla`):

- **The receive reads the stored version with its tombstone**
  (`AgentRepository.getLinkByIdIncludingDeleted`), and reads and writes it in
  one transaction. `getLinkById` filters `deleted_at IS NULL`, so a removal
  used to read as no row, and any late copy of the link it removed replaced
  it.
- **Backfill serves a tombstone like any version.** The responder and the
  verifier read the same way. Answering `deleted` for a removed link settled
  a lost removal with nothing applied.
- **A local write succeeds the stored version.** Writers build links afresh
  (`vectorClock: null`) under reused ids, such as the Daily OS links'
  deterministic ids. `AgentSyncService.upsertLink` reads the stored version,
  tombstone included, in the write's transaction, stamps a clock that covers
  both, and never stamps an `updatedAt` older than the stored one.

![Agent links: a tombstone is a version](diagrams/vector-clocks-and-conflicts-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["D"]}
  W["upsertLink(link)"] --> R["read the stored version, tombstone included"]
  R --> P{stored version?}
  P -- no --> S["stamp with link's clock + own counter"]
  P -- yes --> T["updatedAt = max(link, stored)"]
  T --> V["stamp with join(link clock, stored clock) + own counter"]
  S --> O[persist and send]
  V --> O
  O --> X[peer: read stored version, tombstone included, in one transaction]
  X --> D{resolveAgentLinkVersions}
  D -- "stored dominates or equal, or wins the concurrent pair" --> K[keep the stored version]
  D -- otherwise --> A[write the incoming version]
```

</details>

Soul assignments and improver targets add one rule on top: a template's soul
or improver is a slot that can hold several live links under different ids,
and every replica shows the one ranked first by `createdAt`, then id, hiding
the others without rewriting them. A writer stamps a new assignment past every
link of the slot it holds (ADR 0099; the details are in
[agent persistence and sync](../agents/persistence-and-sync.md)).

## Agent entities: a removal is a version too

Removing an agent entity writes it with `deletedAt` set, and sync treats that
tombstone as one more version of the id, as it does for links (ADR 0081,
addendum; `specs/tla/AgentReplication.tla`, the removal kind):

- **Everything sync orders reads the tombstone.**
  `AgentRepository.getEntityIncludingDeleted` is what the receive
  (`resolveReceivedAgentEntity`), the backfill responder, the backfill
  verifier, own-counter settlement, the sequence log's canonical clock and the
  local write resolution read. `getEntity` hides it, so a removal read as no
  row and a late copy of the live version replaced it; a lost removal was
  answered `deleted` and never arrived.
- **Every entity is received in one transaction.** The stored row is read,
  resolved and written together, whatever the type; a local write that
  committed between a read and a write was otherwise overwritten.
- **A removal succeeds the version it replaces.** A removal of any variant,
  append-only ones included, is stamped over the stored version, like a write
  to a mutable register.
- **A removal ranks at its instant.** `effectiveUpdatedAt` is the later of
  the variant's timestamp and `deletedAt`. A removal and an edit made
  concurrently go by last-writer-wins on those instants, so the later of the
  two stands everywhere. An append-only variant's edit keeps its `createdAt`,
  so there a concurrent removal always wins. No type that is removed has a
  status override.
- **A row built afresh over a tombstone is a re-creation.** Its writer read no
  row, so it has no clock; it keeps its fields, and its stamp covers the
  tombstone, so it succeeds the removal on every device. A day plan drafted
  again for a deleted day and a recommendation decision recorded again after
  an undo are re-created this way. Seeding is not: a default template, soul
  or soul assignment is seeded only where no row, tombstone included, is
  stored, and stamped at the epoch, so a removal concurrent with a seed wins
  over it (ADR 0100).

![Agent entities: a removal is a version too](diagrams/vector-clocks-and-conflicts-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["D"]}
  M[received agent entity] --> T[open the receive transaction]
  T --> R["read the stored version, tombstone included"]
  R --> P{stored version?}
  P -- no --> A[write the incoming version]
  P -- yes --> D{resolveAgentEntityVersions}
  D -- "stored dominates or equal, or wins the concurrent pair" --> K["keep the stored version, a removal included"]
  D -- otherwise --> W["write the resolved row: incoming, or a merge"]
  A --> C[commit]
  K --> C
  W --> C
```

</details>

## A local write succeeds the row it replaces

Convergence is not only about the receive path: a pure pairwise rule still
diverges when a device keeps something its peers reject. So local writes of
mutable registers (the variants last-writer-wins orders by `updatedAt`) go
through the same decision (ADR 0068). `AgentSyncService._upsertEntityRaw`
reads the persisted row in the write's transaction and stamps the write with a
clock that covers both — every peer takes it as that row's successor — and
`resolveLocalAgentWrite` fixes its fields:

![A local write succeeds the row it replaces](diagrams/vector-clocks-and-conflicts-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["M"]}
  W[local write of a mutable register, or a removal] --> R["read the persisted row, tombstone included, in the transaction"]
  R --> P{persisted row?}
  P -- no --> S[stamp with the write's own clock]
  P -- yes --> Q{"live row built afresh over a tombstone?"}
  Q -- "yes: a re-creation" --> F[keep the write's fields]
  Q -- no --> C{write's clock covers the row's?}
  C -- yes --> F
  C -- "no: stale snapshot or vectorClock null" --> M[resolve against the row as if concurrent]
  F --> J[join agent-state G-counters and watermarks, and identity decisions, with the row]
  M --> J
  J --> T[raise updatedAt to at least the row's]
  T --> V["stamp with join(write clock, row clock) + own counter"]
  V --> O[persist and send]
  S --> O
```

</details>

A write built on a stale snapshot therefore loses locally exactly where it
loses on every peer — an edit older than a retraction cannot revive it — and
a successor never sorts before its predecessor, whatever the writing device's
clock says. Other append-only writes are written as given; a removal of an
append-only variant is stamped over the persisted row too.

The flip side: a writer that *means* to replace the row must build on it. A
write with `vectorClock: null` over an existing id is resolved as concurrent,
and one that moves the row against the resolver's order — an earlier
deadline under the scheduled-wake override, a new report at the instant the
standing head was stamped, a new version while a peer's clock runs ahead —
is handed the row back, here and on every peer. So report heads, soul and
template heads and goal-progress registers carry the clock
of the row they read in the same transaction (ADR 0068 addendum;
`AgentReplication.tla`'s `Intend` write and `LocalWriteTakesEffect`).

The scheduling fields (`nextWakeAt`, `sleepUntil`, `scheduledWakeAt`) are
device-local: the receive path overlays this device's values onto every
incoming state row. Maintenance writes that change only those fields go
straight to the repository without a clock or a sync message and leave
`updatedAt` alone — the throttle's `nextWakeAt`, and the project and
scheduled-wake cleanups of `scheduledWakeAt` — because a local timestamp
peers never see would let this device keep a row that every other device
rejects. Workflow outcome writes that also set `scheduledWakeAt` (the day
and project agents) go through `AgentSyncService` like any other state write.

## An identity's lifecycle is decided field by field

An agent identity carries a name and config that any edit rewrites, and a
lifecycle that only a decision should move. Merged as a whole row, a rename
that carried a stale `active` and a later `updatedAt` beat a concurrent
destroy and revived the agent on every device. So an identity's decisions are
joined separately (`joinIdentityDecisions`, ADR 0111), on the concurrent
merge and on every dominating receive:

- the lifecycle, and its `destroyedAt`, of the side with the later
  `lifecycleUpdatedAt`; on a tie, the greater decision (lifecycle, then
  destruction time), whichever side won. A tie broken by the clock, or by
  which side won, went one way on the concurrent merge and the other on the
  dominance path, because the merged row keeps the winner's clock (#5239);
- the user's stop (`userStoppedAt` with the `userStopLifecycle` it set) with
  the later stamp, and the later `userResumedAt`;
- every other field from the row that won by `updatedAt`.

A writer that changes the lifecycle, or records the user's stop or resume,
stamps `lifecycleUpdatedAt`. The local write path covers the rest
(`stampAgentIdentityWrite`): a new row takes its `updatedAt`; a write built on
the stored row keeps that row's stamp unless it changed the lifecycle or a
user decision; a stale write keeps the stamp it read, or its `createdAt` if
it has none, so its lifecycle never beats a newer decision. A row from before
the stamp reads `updatedAt`. A decision built on a stamp its device's clock
has not reached — a peer's clock ran ahead — lands a microsecond past it
(`decisionStampAfter`), in `stampAgentIdentityWrite` and in
`AgentService`'s lifecycle writes alike, so a causal successor never loses a
field to the decision it replaced. Each stamp only grows along a causal
chain, so the join converges in any order
(`specs/tla/RelationshipAgentLifecycle.tla`, `FieldMerge`).

## Change sets merge item by item

A change set is one synced row that every device showing it edits — the user
confirms an item on the phone while a wake on the desktop retracts another.
Picking one whole version dropped the other device's decisions (a change set's
last-writer-wins timestamp is its `createdAt`, so the canonical clock order
decided), and an item confirmed and applied on one device read `pending`
everywhere again. The receive decision therefore merges two concurrent
versions item by item — the change-set case of `resolveAgentEntityVersions`'
concurrent branch (`mergeConcurrentChangeSets`).

Items are matched by the proposal they are, not by their index:
`ChangeItemIdentity.identityKey` is the position the item was written at, its
tool, its summary and, for a proposal appended to an existing set, a digest of
its content taken when it was appended (`ChangeItem.proposalId`) — not its
current arguments, which a placeholder resolution rewrites. Every item of either version is kept, ordered by that position and
then by tool and summary. Two wakes that ran apart and appended different
items at one position therefore both survive, in one order on every device:
one of them, and every item after it, moves, and records the position it was
written at (`ChangeItem.origin`) and that position's effect key, so its effect
stays the one it had (ADR 0177). A matched pair merges:

| Per item | Kept |
|----------|------|
| different `revision` | the version that changed the item last |
| a side without a `revision` (an older build wrote it, and drops the field) | judged by status, as below — not as revision 0; on a status tie, the side with a revision, which changed the item |
| same revision, different status | the more final status: `confirmed` over `rejected` over `retracted` over `pending` — a confirm took effect, a concurrent rejection or retraction did not |
| same revision and status | a fixed order on the item's content — never the clock order |

Every writer bumps an item's `revision` when it changes the item's status or
arguments (`ChangeItemRevision.withStatus` / `withArgs`). The set status is
`expired` when either version expired — expiry is sticky — and otherwise
derived from the merged items, so it depends on which versions were seen, not
on their order (#5236). A `resolved` version's pending items, left by a build
from before retirement retracted them, merge as retracted one revision later
— as retirement writes them today — so a retired set is not reopened while a later decision or reopen
still wins. `resolvedAt` is the latest time the set was resolved, and only
moves forward: the merge keeps the later of the two on every row, open or
closed, and a write never clears it (`ChangeItem.deriveResolvedAt` stamps a
fresh resolution after the stored one). Readers use it only while the set is
resolved — the proposal ledger and the row's `updated_at`. Cleared on an open
row, a resolved version that met an open one before a resolver lost its time,
and the set's resolution time depended on arrival order. The merged row carries the join of both clocks, so the two devices compute
the same row and a later write on either dominates it; a version that
succeeds only one side is concurrent with the merged row and merges again.

Unlike the nudge residual below, the joined clock is safe here. No step of the
item merge reads the canonical clock order: each item is the maximum of a
total order on (revision, status rank, content), so the merged row depends
only on the versions' contents, not on the order a replica received them in.
Two cases fall outside that order: a tombstone, which falls back to the
whole-row winner, and items an older build wrote without a revision, which are
compared by status alone. Versions that disagree on which proposal an index
holds fell back to the whole-row winner too, until ADR 0177. That winner was
chosen by a clock that may already be a join, so one device's decisions and
appended proposals were lost, and a confirmed item read pending again.

Because a merge can move an item, a decision addressed by index resolves the
proposal the user saw first (`currentIndexOf`): `confirmItem`, `rejectItem`
and `reopenItem` act on it where it now sits, or refuse when it is gone, and
`transitionChangeSetItem` claims only while the item at the index is still
the proposal the caller read, while a revert, retraction or Undo of a
decision already made follows the proposal to where it moved. A decision
records the position its item was written at, and the proposal ledger matches
it by that position, its tool and its summary (`isDecidedBy`), so a rejection
stays with the proposal it rejected. A new
proposal a wake appends to a set that exists confirms under a key of its
position and that digest (`ChangeItemAppend.appendedAt`), so two different
proposals appended at one position no longer share an effect key.

Change sets are append-only for last-writer-wins (`createdAt`), so a local
change-set write is not resolved by `resolveLocalAgentWrite`; every writer
already re-reads the set and changes its own item in one transaction
(ADR 0067).

The receive is one transaction, as it is for every agent entity: the local
row is read, compared and written together. Otherwise a local claim
committing between the read and the write is overwritten by a peer version
that only covered the row as it was before the claim.

`specs/tla/ChangeSetLifecycle.tla` model-checks both. An item decided on two
devices before they sync is still dispatched on both (the rows converge), but
since [ADR 0075](../../../docs/adr/0075-idempotent-change-set-tools.md) the
second dispatch of the tools it covers changes nothing: a created entity's id
is derived from the item, and a task field is set only while it holds the
value the proposal was made against. The tools without that protection are
listed in the ADR. When both devices create the entity before either has received the
other's, the journal receive (see *Conflicts* above) finds the two versions of that one id
concurrent — their creation timestamps differ — and keeps the second as a
`Conflict` row: one entity, resolved by the user, not two. See
[ADR 0067](../../../docs/adr/0067-model-checked-change-set-lifecycle.md) for
the lifecycle and ADR 0075 for what stays open.

## The agent head follows the message DAG

An agent-state row carries the agent's head pointer, `recentHeadMessageId`:
the message the next append chains off. Taken from the last writer like the
other fields, it went back whenever an older head won on `updatedAt` — a
version from a device whose clock runs ahead, say — and the next append then
forked the log off the old head (ADR 0071's residual). The head is therefore
merged apart from the other fields, as a register over the message DAG
(ADR 0076, `mergeAgentHeads`):

| Heads | Kept |
|-------|------|
| one unset | the other |
| one known here to descend from the other | the descendant, whichever version wins the other fields |
| no order known here — a true fork, or messages and edges still in flight | the greater id: the same on every device, never the clock or arrival order |

A version with no clock on either side — an older build's — still applies,
with the heads merged the same way. On dominance the incoming head stands
unless the local one is known to descend from it, or the incoming one is
unset: a concurrent merge keeps the winner's
clock, so a replica can hold a head its successor's writer never saw.

The resolver stays pure. `SyncEventProcessor` reads the order of the two heads
in the local DAG first (`AgentMessageDag.ancestryOf`, a forward walk over the
`messagePrev` edges of present rows) and passes it in as `isAncestor`; the
local write path needs none, since every local head writer reads the row in
its own transaction. An agent-state row is also read, resolved and written in
one transaction, as every received entity is: a local append committing in
between was otherwise overwritten and the head moved back past it.

What the merge cannot know — an order whose rows have not arrived yet — the
append path settles: `_appendMessage` advances the head to a tip past it
before chaining (`AgentMessageDag.tipFrom`), so a pointer left on a row that
has since received a child does not fork the log — provided the child's
`messagePrev` edge has arrived, since the walk follows edges.
`specs/tla/AgentMessageLog.tla` model-checks both (`HeadNeverRegresses`,
`AppendsOffTips`, `SettledHead`).

## Residuals

The model `specs/tla/AgentReplication.tla` checks this with three replicas,
arbitrary arrival orders, stale and unclocked writes, removals and
re-creations, lost deliveries recovered by backfill, and a lagging clock.
These cases stay open, recorded in `specs/tla/README.md` and ADRs 0068 and
0081:

- A successor that ranks *below* its predecessor under a type override — the
  day agent's digest retry re-arming its consumed window at the same instant,
  a relationship retry moved to an earlier instant — can still let arrival
  order decide against a third concurrent version.
- Soul or improver assignments that the pre-ADR 0099 handoff tombstoned in
  place, without a clock, stay tombstoned on that device. The next assignment
  of the template converges the slot.
- A hard delete (`hardDeleteAgent`, retention pruning) leaves no tombstone and
  is not synced, so a late copy can restore such a row.

## Nudges and identities on realistic histories

`test/features/agents/sync/agent_entity_convergence_test.dart` writes and
syncs agent entities along histories that can happen (host-global counters,
wall clocks minutes apart, writes built on the held row through
`resolveLocalAgentWrite`), delivers every version in random orders, and
requires one row everywhere and no lost increment, proposal or decision
(#5239). It found, in nudges and identities:

- **A successor must outrank what it replaces.** `withUpdatedAtNotBefore`
  stamps a local write just past the row it replaces, not at it; at it, the
  write tied its predecessor, and a tie broken by content could keep the
  predecessor. `NudgeInteractions` never moves `lastShownAt` back.
- **The quiet state is derived from its events.** A snooze clears a day
  dismissal and a dismissal clears a snooze, so taking the later of each
  field brought back what a later event cleared. Each `NudgeSnooze` and
  `NudgeDayDismissal` carries a Lamport `order` (`nextNudgeQuietOrder`): the
  events of the highest order are in force, among them the later deadline,
  and `snoozedUntil`, `dismissedForDayAt` and `lastSnoozeDuration` follow
  from them. Events from before the order do not compete (a history of them
  keeps the fields' later values), and the merge keeps an event's ordered
  copy over one an older client rewrote.
- **Activation-scoped fields follow the merged activation.** When a
  dismissal of an older activation outranks a rerun, the merged row's
  quiet state and `staleAt` are the newer activation's, not the winner's.
- **A nudge tie on `updatedAt` goes by content.** The winner's fields, with
  every field the merge joins cleared (`_withoutJoinedNudgeFields`), decide
  it; the joined clock no longer does.

## Journal entries, notifications, AI configs and definitions on realistic histories

The same kind of property drives every other merge with a receive path,
through the real stores ([`RealisticHistory`](../../../test/helpers/realistic_history.dart)
generates the histories):

| Property | Receive path | Writers |
|----------|--------------|---------|
| [`journal_db_convergence_test.dart`](../../../test/database/journal_db_convergence_test.dart) | `JournalDb.updateJournalEntity`: task documents, version rows, pull requests, two deletions | `MetadataService.updateMetadata` stamps, mirroring `TaskDocumentRepository`, `PullRequestRepository.persistObservation` and `JournalRepository.deleteJournalEntity` |
| same file | `JournalDb.upsertEntityDefinition` | `PersistenceDefinitionOps` stamping (strictly after the stored stamp, on its clock) |
| [`notification_merge_convergence_test.dart`](../../../test/classes/notification_merge_convergence_test.dart) | `NotificationMerge.mergeFull` and `mergeState` | `NotificationRepository` restate and lifecycle marks |
| [`ai_config_convergence_test.dart`](../../../test/features/ai/database/ai_config_convergence_test.dart) | `AiConfigDb.applyConfigVersion` and `applyConfigDeletion` | `AiConfigDb.saveConfig` and `deleteConfig` on the held clock |

Only pairs a path merges on its own are generated: a live edit concurrent with
a deletion of a plain entry is a conflict for the user. Which host last sent
a notification patch (`originatingHostId`) is arrival-dependent by design and
not compared. It found:

- **A pull request unlink lost a tie to the refresh it was built on.** Both
  carry one observation, and the content key compares timestamps as text,
  in which `12:08:00.000Z` sorts after `12:08:00.000001Z`. The tie now goes to
  the later edit first (`laterConcurrentEdit`), as task documents and two
  deletions already did.
- **Task document version rows did not converge** when a copy was deleted
  concurrently with others ([#5255](https://github.com/matthiasn/lotti/issues/5255)):
  a live copy beat a deleted one, which a joined clock cannot decide for
  three copies. A deletion now wins, and `writeVersion` no longer deletes its
  own copy, so the only deletion is the document's.
