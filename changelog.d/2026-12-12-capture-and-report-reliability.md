### Fixed
- **Retrying a Daily OS capture could create a duplicate task.** A retry now
  reuses the task already created for that capture item.
- **Tomorrow could land on the wrong day when clocks changed.** Daily OS now
  uses the next calendar date and rejects impossible dates.
- **System health reports could overwrite each other.** Reports saved in the
  same second now stay separate, and a slow history refresh can no longer
  hide a newer report.
