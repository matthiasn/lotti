# ADR 0225: One Save Settles Every Version of a Conflict

- Status: Accepted — implemented. `ConflictVersions` holds the versions shown,
  `ConflictDecision` the choice between them, `ConflictResolutionService` the
  one write.
- Date: 2026-12-26
- Supersedes in part: [ADR 0092](0092-one-conflict-row-per-version.md) — only
  that the conflict page resolves one pair at a time, and
  [ADR 0224](0224-a-conflict-is-decided-on-the-entry-itself.md) where it says
  the same. The table with one row per version stands.

## Context

An entry can hold several open conflicts: one per version that is concurrent
with the stored row and with the others. The page decided one of them at a
time. With three devices the user settled the first pair, was asked about the
same entry again, and compared the third version with a merge of the first two.
A value two devices agreed on looked like one device's.

Looking at several versions in the model showed a second problem. A resolution
is written under the joined clock of the versions it was made from, plus this
device's next counter, and an applied write settles every open conflict its
clock includes. That clock can include an open version the user was never
shown. The shortest case is a save of this device that was refused because its
editor had fallen behind: its clock holds nothing but counters of this device,
so the next resolution written here included it. The version was marked
resolved without anyone having seen it, and since a refused save is never sent,
no other device had it.

## Decision

1. **The page shows the stored row and every open version of the entry.** They
   are read when the page opens. One save settles them all.
2. **A part offers each value once.** Versions that agree on a part share the
   value, and it names all their devices. Any two versions can differ in a
   part, whichever one the user starts from.
3. **The write joins all versions shown.** Its clock is the join of theirs. The
   lists every resolution joins (a task's status history, applied changes and
   checklists, a checklist's items) are joined over all of them, in the
   canonical order of their clocks, so the result does not depend on the device
   the user decides on or on the order the versions arrived.
4. **A save settles only what was shown.** It is refused when the stored row is
   not the one shown, as before
   ([ADR 0119](0119-every-task-write-is-a-change-of-the-stored-row.md)), and
   now also when its clock would include an open version that was not. Both are
   checked in the transaction of the write. The page then reads the entry
   again, keeps the choices that still hold and names the version that came in.
5. **A version that arrives while the user decides and is not included stays
   open.** The page does not change under the user's hands. It is the next
   conflict.
6. **With a deletion among the versions the page first asks whether to keep the
   entry.** *Keep* goes on to the parts of the versions that are left, or saves
   at once when they say the same. *Delete on all devices* settles all of them.

## Consequences

- A task edited on three devices is settled in one save on one device, and that
  save settles it on the others.
- `specs/tla/JournalReplication.tla` resolves any set of open versions
  together. `OnlyShownSettled` states point 4 and fails without it
  (`RefuseUnshown = FALSE`). `specs/tla/TaskFieldWrites.tla` picks every field
  from any version shown.
- `specs/tla/ChecklistReplication.tla` still resolves one version at a time.
  The lists it is about are joined the same way over two versions or three; the
  repository test resolves a checklist with three.
- A link that names a version still opens the entry. The name of the version no
  longer matters.
- An ordinary edit of an entry on this device still supersedes an earlier
  refused save of the same device, as ADR 0083 describes. Only a resolution
  promises that everything it settles was on screen.

## Related

- [ADR 0083](0083-model-checked-journal-replication.md),
  [ADR 0105](0105-a-checklist-shows-the-items-naming-it.md)
