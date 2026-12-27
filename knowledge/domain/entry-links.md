---
type: Domain Model
title: Entry links
description: One row per relationship, eleven variants sharing one shape, and why the type column is what keeps old consumers working.
resource: ../../lib/classes/entry_link.dart
tags: [domain, links, relationships]
status: stable
generated: { by: claude-code/sonnet-5.6, at: 2026-12-25T13:46:12Z }
stale_after: 2027-07-12
sources:
  - id: adr-0219
    resource: ../../docs/adr/0219-an-event-belongs-to-a-project-directly.md
    title: ADR 0219 — an event belongs to a project directly
    last_modified: 2026-12-24
  - id: project-events
    resource: ../../lib/logic/repositories/project_event_lookup.dart
    title: projectsOfEvents — which project an event is part of
    last_modified: 2026-12-24
  - id: entry-link
    resource: ../../lib/classes/entry_link.dart
    title: EntryLink union, EntryLinkType and linkEditTimestamp
    last_modified: 2026-12-16
  - id: link-creation
    resource: ../../lib/logic/entry_link_creation.dart
    title: entryLinkId and linkCreationBase — a new link's derived id, or the row it succeeds
    last_modified: 2026-09-27
  - id: adr-0042
    resource: ../../docs/adr/0042-typed-task-relationship-links.md
    title: ADR 0042 — Typed task relationship links
    last_modified: 2026-12-16
  - id: adr-0140
    resource: ../../docs/adr/0140-a-goal-is-constituted-by-its-charter-entries.md
    title: ADR 0140 — the charter link, pointing from the entry into its goal
    last_modified: 2026-10-18
  - id: adr-0194
    resource: ../../docs/adr/0194-a-goal-link-ties-a-task-to-the-goal-it-serves.md
    title: ADR 0194 — the goal link, from a goal to the tasks that serve it
    last_modified: 2026-12-16
  - id: link-upsert
    resource: ../../lib/database/database_links_ratings.dart
    title: JournalDb.upsertEntryLink, linksBetween and the live-link reads
    last_modified: 2026-12-21
  - id: link-queries
    resource: ../../lib/database/database.drift
    title: Link queries that exclude removed links
    last_modified: 2026-12-16
  - id: journal-repository
    resource: ../../lib/logic/repositories/journal_repository.dart
    title: JournalRepository — updateLink, updateLinkType, removeLink and removeTypedLink
    last_modified: 2026-12-24
  - id: create-link
    resource: ../../lib/logic/persistence_entries.dart
    title: PersistenceEntries.createLink — a derived id, or the next version of a removed link
    last_modified: 2026-12-13
  - id: adr-0078
    resource: ../../docs/adr/0078-entry-link-versions-are-ordered.md
    title: ADR 0078 — entry-link versions are ordered; 2026-09-25 addendum on removals
    last_modified: 2026-09-27
  - id: adr-0096
    resource: ../../docs/adr/0096-an-entry-link-is-its-natural-key.md
    title: ADR 0096 — an entry link is its natural key
    last_modified: 2026-09-27
---

# Eleven variants, one shape

`EntryLink` is a union of `basic`, `rating`, `project`, `relationship`,
`charter`, `goal`, `blocks`, `followsUp`, `duplicates`, `fixes`,
`supersedes` —
mirrored by `EntryLinkType`.

**Every variant has the same shape**: id, `fromId`, `toId`, timestamps, vector
clock. The relationship lives entirely in the **type column**.

That is the load-bearing design decision: because the shape is identical, a
consumer that filters on `type = 'BasicLink'` stays **structurally blind** to
typed edges, and one that wants a typed edge asks for it by name, as
recorded-time attribution does for a meeting's `RelationshipLink`. The generic
linked-entries list does not filter by link type; on a task it leaves tasks and
pull requests out by the target's entity type.

![Eleven variants, one shape](diagrams/entry-links-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
erDiagram
  JOURNAL_ENTITY ||--o{ LINKED_ENTRIES : "from_id"
  JOURNAL_ENTITY ||--o{ LINKED_ENTRIES : "to_id"

  LINKED_ENTRIES {
    TEXT id PK "NOT NULL UNIQUE"
    TEXT from_id "indexed — the canonical source"
    TEXT to_id "indexed — the canonical target"
    TEXT type "indexed — the whole relationship"
    TEXT serialized "the EntryLink variant as JSON"
    BOOLEAN hidden "DEFAULT FALSE"
    DATETIME created_at
    DATETIME updated_at
  }
```

</details>

`UNIQUE(from_id, to_id, type)` is what lets one pair hold several different
relationships while keeping each one singular.

**A type does not always imply an endpoint type.** `relationship` binds a
`RelationshipEntry` to everything on its timeline: check-ins, linked tasks,
notes, voice notes, photos, videos and meetings (ADR 0138), so a
`RelationshipLink` row alone does not say which it is. Consumers that want one
kind must resolve the endpoint's journal `type` — see
`JournalDb.getLiveTasksByIds` and `getLiveEntitiesOfTypesByIds`, which filter on the indexed column so a person's whole history is never deserialized just to be discarded.

**A `BasicLink` can also mean membership.** An event belongs to a project through a `BasicLink` from the project to the event, the one a project page's plus button writes (ADR 0219); a `ProjectLink` is for tasks. `projectsOfEvents` reads it from either side, and of several live ones the latest `updatedAt`, then the greatest id, counts. `EventProjectRepository.setProjectOf` writes the new link first, unless one already exists, then removes the event's other project links.

**Direction can carry the meaning too.** A goal's check-ins are `BasicLink`s
*from* the goal; its charter entries are `CharterLink`s *to* it (ADR 0140).
Every check-in reader walks the goal's outgoing links, so a charter entry can
never be read as a check-in — and an older build, which folds the unknown
variant into a `BasicLink`, keeps the direction and so keeps that guarantee.
`JournalDb.charterLinksToGoal` reads them by `(to_id, type)`.

**A type can opt out of propagation.** Writing an entity notifies the
entries that link to it, read by `parentLinkedEntityIds`. That query leaves
`GoalLink` rows out (ADR 0194): a goal's row is what its agent watches for
check-ins, and a task that serves the goal is edited far more often than the
goal is checked in on. `JournalDb.goalLinkTargets` and `goalLinkSources` read
the tie in each direction, and also accept the `BasicLink` an older build
folded it into, recognised by its derived id (`entryLinkId` with type
`'GoalLink'`).

**Only these columns are queryable.** Everything else an `EntryLink` carries —
`vectorClock`, `collapsed`, `deletedAt` — lives inside `serialized`.

That matters for removed links, which stay in the table as tombstones (below).
Every tombstone is `hidden`, so a query that requires `hidden = false` already
excludes it. A query that also returns links the user hid has to test
`json_extract(serialized, '$.deletedAt') IS NULL`. The live-link queries do:
backlinks, parent ids, `linksForIds`, the "show hidden" linked-entries list,
basic links, `typedLinksForTaskIds` and `linksForEntryIdsBidirectional`
(`_linkIsLive` in Dart, the same predicate in `database.drift`).

Replication reads keep tombstones on purpose: `entryLinkById`, `linksBetween`,
`linkRowsFromIdsIncludingHidden` and
`linksForEntryIdsBidirectionalIncludingRemoved`. **A consumer that reads through
one of those must skip `deletedAt != null` itself.** `TaskDependencyResolver`,
`TaskBlockersController` and `TaskLinkGroupsController` also skip removed rows in
Dart, as a second guard over a query that has already excluded them.

# One row per relationship

"Is blocked by" and "has follow-up" are **rendering labels for the reverse
direction of the same row**, never separate rows. Picking an inverse phrase in the
UI swaps `fromId`/`toId` before persisting, so the canonical stored direction is
always the primary one — a `blocks` link's `fromId` is always the blocker.

The schema's `UNIQUE(from_id, to_id, type)` lets one pair hold several different
relationships, and **direction is part of the identity**, so the inverse of an
existing link stays offerable.

`PersistenceLogic.createLink` runs a best-effort local cycle guard for `blocks`
only. **Read-time traversal tolerates cycles regardless**, because two offline
devices can always race one into existence.

It brings a removed link back. A caller that must not do so passes a `precondition`, which
runs in the write's transaction, as the social import does.

# Links are synced first-class

Updating a link emits `UpdateNotifications` **and** writes a sync outbox message
with a fresh vector clock. Links are their own `SyncMessage` family
(`entryLink`), sequence-tracked like journal entities, and every
journal-entity message also embeds a snapshot of its entry's links, at most
`SyncTuning.maxEmbeddedEntryLinks` of them.

So the same link arrives many times, in any order. `JournalDb.upsertEntryLink`
keeps the newest version and refuses older ones: the later `updatedAt`, then
the larger clock, then the serialized version. An edit — `updateLink`, a
removal, a revival — extends the stored link's clock and is never stamped
earlier than it (`linkEditTimestamp`), so it outranks every copy of what it
replaced
([ADR 0078](../../docs/adr/0078-entry-link-versions-are-ordered.md); the
order is drawn in
[vector clocks and conflicts](../features/sync/vector-clocks-and-conflicts.md#entry-links-one-version-on-every-device)).

# A removal is a synced tombstone

Removing a link writes its next version with `deletedAt` set and `hidden` true,
and sends it like any edit. Every removal path does this.
`JournalRepository.removeTypedLink` removes one type between a pair. It backs
the Undo on the "link created" message, unlinking a row in a task's
relationships, swapping a new task's plain link for the chosen type, moving an
event to another project or out of one, and taking a task off a goal.
`removeLink` removes every type between a pair and backs the linked-entries
list's unlink. Both go through `updateLink`. The project unlink
(`ProjectRepository._prepareDeletedLink`) and
`RelationshipRepository.unlinkTask` write the same tombstone. No removal
path deletes a link row, so the removal reaches the peers. It outranks their copy
of the live link, including the one embedded in their journal-entity
messages, which carry tombstones too.

**Linking the same pair and type again revives the tombstone** rather than
minting a second id. `linkCreationBase` (`lib/logic/entry_link_creation.dart`),
used by `PersistenceLogic.createLink`, `ProjectRepository.linkTaskToProject`
and the rating link, makes the new link the next version of a removed or
hidden row: its id, its clock as `previous`, stamped by `linkEditTimestamp`.
Creating a link that is live and visible writes nothing.

# A link is its natural key

A link never stored here takes the id derived from its `(fromId, toId, type)`
(`entryLinkId`, a uuid v5), so two devices that create it offline write two
versions of one link. The derived id can belong to another row only when a
link created under it was retyped or turned around since, because
`updateLinkType` keeps the id. The new link then takes a random id.

Links from before ADR 0096, and from a device on an older build, carry random
ids. So `upsertEntryLink` orders the versions of a triple by the same key
whatever their ids, and the greater one takes the row. A removal succeeds the
row its writer held, the greatest version it had seen under any id, and
outranks every one of them wherever it arrives. Before, a live row refused
another id as a duplicate and a hidden one gave way to any version, so a
removal was refused where the other id was live, and that device's next
snapshot brought the link back
([ADR 0096](../../docs/adr/0096-an-entry-link-is-its-natural-key.md),
`specs/tla/EntryLinkIdentity.tla`).

Because the triple is the identity, `updateLinkType` refuses to move a link
onto a relationship another live link already is: the receive would replace
that link rather than keep both. When a version moved by a retype loses at
its new triple, its old row is deleted, and the version that lost is kept
in `entry_link_losses` under its id. A late copy of the id no newer than it,
such as its version from before the retype, is refused instead of inserted
again at the old triple; a newer version clears the entry and takes a row.
A holder displaced by a newer version is remembered the same way
([ADR 0128](../../docs/adr/0128-deletions-stick-across-purges-retypes-restores-and-backfill.md)).
Deep backfill's link inventory lists each such lost version under its own
clock, so this device does not ask a peer for the id every round only to
refuse the answer, and resends it to a peer that lacks it
([ADR 0133](../../docs/adr/0133-removals-and-repairs-reach-every-device.md)).

![A link is its natural key](diagrams/entry-links-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Live"]}
  [*] --> Live: createLink / linkTaskToProject (derived id)
  [*] --> Hidden: createLink(hidden true)
  Live --> Hidden: updateLink(hidden true)
  Hidden --> Live: updateLink(hidden false) / createLink (same id, next version)
  Live --> Removed: removeLink / removeTypedLink / project or relationship unlink
  Hidden --> Removed: removeLink / removeTypedLink
  Removed --> Live: createLink / linkTaskToProject (same id, next version)
  note right of Removed
    deletedAt set, hidden true; kept and synced,
    excluded from every live-link read
  end note
```

</details>

# Related

* [Typed relationships and blockedness](../features/tasks/relationships.md) - how the task layer presents and derives from these.
* [Dependency-aware planning](../features/daily_os_next/dependency-aware-planning.md) - how the planner consumes `blocks`.
