---
type: Domain Model
title: JournalEntity
description: The twenty-four-variant union every recorded journal entry is, what sits outside it, and the shared Metadata envelope that carries identity, time, ownership and sync state.
resource: ../../lib/classes/journal_entities.dart
tags: [domain, journal-entity, metadata, freezed]
status: stable
generated: { by: claude-code/fable-5.2, at: 2026-12-27T17:00:00Z }
stale_after: 2027-07-12
sources:
  - id: entities
    resource: ../../lib/classes/journal_entities.dart
    title: JournalEntity union and Metadata
    last_modified: 2026-12-27
  - id: db
    resource: ../../lib/database/database.dart
    title: JournalDb — the storage side
    last_modified: 2026-07-22
---

# One union, twenty-five variants

Every entry the user *records* is a `JournalEntity` — a Freezed union whose
variants are:

`journalEntry`, `journalImage`, `journalVideo`, `journalAudio`, `task`, `event`, `checklistItem`,
`checklist`, `quantitative`, `measurement`, `aiResponse`, `workout`,
`habitCompletion`, `survey`, `dayPlan`, `rating`, `project`, `relationship`,
`checkIn`, `goal`, `pullRequest`, `taskDocument`, `taskDocumentVersion`,
[`socialPost`](../features/social_import.md),
[`listen`](../features/social_import.md#what-was-listened-to).

That breadth is why the [journal feature](../features/journal/) is the app's
substrate rather than a note-taking screen: create, browse, search, link, focus
and delete are implemented **once** over the union, and each variant contributes
its own detail widget.

![One union, twenty-five variants](diagrams/journal-entity-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
classDiagram
  %% draw: {"focal":["JournalEntity"]}
  class JournalEntity {
    <<Freezed union — 24 variants>>
    Metadata meta
  }
  class Metadata {
    String id
    DateTime createdAt
    DateTime updatedAt
    DateTime dateFrom
    DateTime dateTo
    String? categoryId
    List~String~? labelIds
    int? utcOffset
    String? timezone
    VectorClock? vectorClock
    DateTime? deletedAt
    EntryFlag? flag
    bool? starred
    bool? private
    DateTime? purgedAt
    MemoryMark? memoryMark
  }
  JournalEntity *-- Metadata : every variant carries one

  JournalEntity <|-- JournalEntry
  JournalEntity <|-- JournalImage
  JournalEntity <|-- JournalVideo
  JournalEntity <|-- JournalAudio
  JournalEntity <|-- Task
  JournalEntity <|-- JournalEvent
  JournalEntity <|-- Checklist
  JournalEntity <|-- ChecklistItem
  JournalEntity <|-- QuantitativeEntry
  JournalEntity <|-- MeasurementEntry
  JournalEntity <|-- AiResponseEntry
  JournalEntity <|-- WorkoutEntry
  JournalEntity <|-- HabitCompletionEntry
  JournalEntity <|-- SurveyEntry
  JournalEntity <|-- DayPlanEntry
  JournalEntity <|-- RatingEntry
  JournalEntity <|-- ProjectEntry
  JournalEntity <|-- RelationshipEntry
  JournalEntity <|-- CheckInEntry
  JournalEntity <|-- GoalEntry
  JournalEntity <|-- PullRequestEntry
  JournalEntity <|-- TaskDocumentEntry
  JournalEntity <|-- TaskDocumentVersionEntry
  JournalEntity <|-- SocialPostEntry
  JournalEntity <|-- ListenEntry

  Task o-- TaskData : payload
  JournalEvent o-- EventData : payload
  JournalAudio o-- AudioData : payload
  MeasurementEntry o-- MeasurementData : payload
  DayPlanEntry o-- DayPlanData : payload

  note for Metadata "The envelope is uniform.\nOnly the payload differs per variant."
```

</details>

The diagram names the *shape*, not every payload class — `TaskData`, `EventData`,
`AudioData`, `MeasurementData` and `DayPlanData` stand in for the full set listed
under [where variant data lives](#where-variant-data-lives).

**It is not every piece of user data**, and the boundary matters for anything that
walks the whole dataset. What the user *configures* — categories, labels, habits,
dashboards, measurable types — is
[`EntityDefinition`](entity-definitions.md), a separate union that syncs as its own
message family. Settings and agent state live outside both. So backup, migration
and sync coverage that follows only `JournalEntity` is incomplete by construction;
see the [sync message model](../features/sync/message-model.md) for the full set of
families.

# The `Metadata` envelope

Every variant carries the same `Metadata`, which is where the cross-cutting
concerns live:

| Field | Role |
|-------|------|
| `id` | Stable identity across devices |
| `createdAt`, `updatedAt` | Record lifecycle |
| `dateFrom`, `dateTo` | **The entry's own time span** — what timelines, day plans and recorded-time queries read |
| `categoryId` | Ownership, and the scope for AI consent and agent allow-lists |
| `labelIds` | Label assignments — **not** stored in per-variant data |
| `utcOffset`, `timezone` | Preserved so a time reads correctly where it was recorded. `timezone` is an IANA location name (`Europe/Berlin`), not the ambiguous, DST-dependent abbreviation `DateTime.timeZoneName` returns — see [`getLocalTimezone`](../../lib/utils/timezone.dart) |
| `vectorClock` | Causal ordering for [sync](../features/sync/vector-clocks-and-conflicts.md) |
| `deletedAt` | **Soft delete** — the row is the tombstone, which is what lets deletion replicate |
| `flag` | `EntryFlag` — **three-valued, and not a nullable bool**. `import` is the only member the app ever sets, and the only one every reader treats as *flagged*. Clearing the flag writes `none`, so `flag != null` is **not** "is flagged" |
| `starred`, `private` | User-facing markers |
| `purgedAt` | Set only on a purge's tombstone (below). Left out of the JSON while null |
| `memoryMark` | `mattered` or `quiet`: whether the entry comes first in the [time tunnel](../features/time_tunnel.md), or stays a point of light there. `quiet` is stored as `shrink`, its name in the first release. Left out of the JSON while unset; a value this build does not know reads as unset |

A few consequences worth stating:

- **`dateFrom`/`dateTo` are user-editable and independent of `createdAt`.** A
  time entry, an audio recording and a task all use the same pair, so recorded-time
  and timeline queries work uniformly. See
  [the date-time editor](../features/journal/detail-and-saving.md).
- **`flag` is cleared by writing, not by erasing.**
  [`EntryController.toggleFlagged`](../../lib/features/journal/state/entry_controller.dart)
  flips between `EntryFlag.import` and `EntryFlag.none`; it never writes null.
  Null therefore means *never flagged*, `none` means *un-flagged*, and both must
  read as off — so ask
  [`Metadata.isFlagged`](../../lib/classes/journal_entities.dart), never
  `flag != null`. Writer and every reader go through that one getter, because
  the predicate spelled out at six call sites is one that a seventh can get
  wrong, and did.
- **Deletion is a stamp, not a row removal.** That is what makes "deleted"
  distinguishable from "never existed" on a peer, and it is the same pattern the
  [AI config lifecycle](../features/ai/seeding-and-lifecycle.md) adopted later.
- **A purge keeps the tombstone and drops the rest.** `JournalDb.purgeDeleted`
  — reachable from *Settings → Advanced → Maintenance*, and irreversible by its
  own confirmation copy — deletes the files of every row flagged `deleted` and
  compacts the row to a tombstone: a `JournalEntry` with no text, whatever the entry was, holding only the id, the dates, the vector clock, `deletedAt` and `purgedAt` (`JournalEntityTombstone.toPurgedTombstone`). An image, video or audio recording keeps its variant and the fields that name its file, so a build before #4534 that stores the tombstone still finds the file to delete ([ADR 0131](../../docs/adr/0131-current-builds-repair-what-old-builds-left.md)). The clock is the
  deletion's, so it is still the deletion: backfill serves it, a late copy is
  refused, and a concurrent edit is a conflict
  ([ADR 0095](../../docs/adr/0095-a-purge-keeps-the-deletion.md)). A tombstone
  received over a copy that still has its fields deletes that copy and keeps
  its fields; a deletion received over a tombstone is compacted. Rows purged by a build before ADR 0095 are gone, so an id can still have no row and a past deletion; a device whose sequence log shows it held the entry refuses a late copy no newer than that, unless its journal was ever restored from a backup (`PurgedEntryGuard`, ADR 0131).

# Where variant data lives

Variant-specific payloads are separate classes — `TaskData`, `ChecklistData`,
`ChecklistItemData`, `EventData`, `AudioData`, `ImageData`, `VideoData`, `AiResponseData`,
`MeasurementData`, `DayPlanData` and so on — so the envelope stays uniform while
each kind carries what it needs.

**Boundaries that are deliberate**, and easy to get wrong:

- **Labels live on `meta.labelIds`, not in `TaskData`.**
- **Project membership is resolved through the projects feature**, not embedded
  as a task field.
- **Checklist content is modelled as its own entities** (`Checklist`,
  `ChecklistItem`) linked to the task, rather than flattened into the task row —
  which is what allows drag, drop, reorder and cross-checklist movement.
- **A check-in's narrative is `entryText`, not a payload field.** `CheckInData`
  carries only the structured part; the same holds for a relationship's notes.
- **A pull request's snapshot is fetched, not authored.** Two concurrent
  versions of a `PullRequestEntry` are merged by the journal write, keeping the
  newer observation, rather than raised as a conflict for the user — see
  [GitHub pull requests](../features/github.md).
- **A task document's text is in immutable version rows.** A
  `TaskDocumentEntry` holds only its title and which version it shows; each
  `TaskDocumentVersionEntry` is written once. Two concurrent versions of the
  document row are merged by the journal write, not raised as a conflict —
  see [Task documents](../features/documents.md).

Several variants also **denormalize a lookup key into the `subtype` column**
via `toDbEntity`, so "all children of X" is an indexed filter rather than a
link traversal: `habitCompletion` writes `habitId`, `checkIn` writes
`relationshipId`, a goal's spec snapshot writes the goal it belongs to, and
`pullRequest` writes `owner/repo#number`, and a task document version writes
its document. That column is the only place the
pattern lives — see [relationships](../features/relationships.md).

# Related

* [Entry links](entry-links.md) - how entities connect to each other.
* [Relationships](../features/relationships.md) - the `relationship` and `checkIn` variants and their read paths.
* [Entity definitions](entity-definitions.md) - categories, labels, habits, dashboards, measurables.
* [Persistence](../architecture/persistence.md) - how these are stored and how writes reach the UI.
