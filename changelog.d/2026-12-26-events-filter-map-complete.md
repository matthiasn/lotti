### Added
- **Filter events by status, and find those without a final report.** The filter
  on the Events page now has a status, with *Still to complete* first for
  everything that is neither completed nor called off, and a *No final report*
  switch. Both work together with categories and search, show as chips, and are
  cleared one by one or all at once.

### Changed
- **An event can be completed without a report.** Picking *Completed* used to
  lead to the report instead. It now completes the event, and a short message
  offers to write the report if there is no final one.

### Fixed
- **The map on an event no longer stays empty when nothing was recorded between
  its start and end.** It then shows every place of the entries linked to the
  event, also when the event starts and ends at the same time.
