### Changed
- **A sync conflict is decided on the entry itself.** The page used to list the
  fields that differ in a table, and what a choice would write was never shown.
  It now shows the entry as it will be saved, starting from the newest version,
  and beside every part that differs what the other device says: one tap swaps
  it in. *Start from* puts everything on one device's version. The save button
  comes once every difference has been on screen. After saving, the next
  conflict opens by itself.
- **A deletion against an edit shows the entry you would keep**, with who edited
  and who deleted it, and when.

### Fixed
- **Resolving a sync conflict no longer drops the other device's labels.**
  Labels were not among the differences, and the ones on this device were kept
  whichever version you chose. They are now a part you can take from either.
- **A text that differs only in its formatting is shown as a difference.** Bold
  words or a list on one device were lost without a word when the other version
  was kept.
