# ADR 0224: A Conflict Is Decided on the Entry Itself

- Status: Accepted — implemented. `ConflictDecision` holds the decision,
  `ConflictPageController` loads and saves it, `MergedEntryCard` draws it.
- Date: 2026-12-25
- Amended by: [ADR 0226](0226-a-long-text-is-decided-by-passage.md), which
  decides a long text by passage
- Supersedes in part: ADR 0107 — only the screen it describes, with a table of
  fields and three ways to resolve. What is compared and joined stands.

## Context

The conflict page listed the fields that differ in a table and offered three
ways out: keep this device's version, keep the other one, or combine. The
result of a choice was never shown. To know what *Combine* would write, the
user had to assemble the entry in their head from the rows, and the two whole
versions could be kept without reading what the other one said.

Two differences were not there to choose at all. The labels fell under *Other
details*, and a resolution wrote the stored row's labels whichever side was
kept, so the labels of the other device were lost without a word. A text that
was bold in one version and plain in the other counted as the same.

## Decision

1. **The page shows the entry as it will be saved.** One entity is built from
   the two versions and the choices (`buildMergedEntity`). The card draws that
   entity and a save writes it, so what is seen is what is written.
2. **It starts from the newest version.** Newest by `updatedAt`, and by the
   canonical order of the clocks where the times are equal, so every device
   starts from the same one. *Start from* puts every part on either version.
3. **Every part that differs stands with the other version's value, one tap
   away.** The tap swaps the two. Details no part can show follow the version
   the page starts from and are named in one line.
4. **Seen before saved.** The save button takes the place of *Show next
   difference* only once every difference has been on screen in full.
5. **Labels and formatting are differences like any other.** The labels are
   one field, compared as a set, and a resolution writes the ones chosen. A
   text that differs only in its formatting is drawn as it is formatted.
6. **A deletion against an edit shows the entry.** The page says who edited
   and who deleted it, and when. The main button keeps the entry, the second
   one deletes it on every device.
7. **A refused save keeps the choices that still hold.** The page reads the
   stored row again, names what changed, and asks for the parts that moved or
   are new to be seen once more.

The write itself is unchanged: through `ConflictResolutionService`, over the
stored row the page showed and no other
([ADR 0119](0119-every-task-write-is-a-change-of-the-stored-row.md)).

## Consequences

- Keeping one version whole is *Start from* and a save. There is no way left
  to resolve a conflict without its differences having been on screen.
- An entry whose versions say the same still has a conflict row. It takes one
  tap to settle, since the merged clock has to be written.
- Any other write keeps the labels of the stored row, as before. Only a
  resolution passes `keepStoredLabels: false`.
- A field that is added to the entry needs a line in the field registry to be
  swapped by itself. Until then it counts as one of the other details, which
  are named and follow the chosen version.
- One pair is still decided at a time. An entry with several open versions
  shows them one after the other
  ([ADR 0092](0092-one-conflict-row-per-version.md)).

## Related

- [ADR 0083](0083-model-checked-journal-replication.md),
  [ADR 0107](0107-a-conflict-shows-every-task-field.md)
