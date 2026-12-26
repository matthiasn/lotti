### Changed
- **One save settles a sync conflict, however many devices changed the entry.**
  When three or more devices changed the same entry, you decided on two
  versions, saved, and were then asked about the next one. The page now shows
  what every device says at once. A value several devices agree on is offered
  only once, with all their names, and "Use all texts" keeps every text. If one
  device deleted the entry, you first choose whether to keep it.

### Fixed
- **Solving a sync conflict could discard a version you never saw.** If an edit
  you had saved on this device was waiting as a second conflict of the same
  entry, solving the first one marked it as solved too. Lotti now shows every
  version before it saves over it.
