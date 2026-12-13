### Fixed
- **Sync keeps track of each attachment version when several arrive together.**
  When two updates used the same file path, sync could lose track of the
  earlier version and pause while it looked it up again. Each entry can now
  find its own attachment even when a newer version has already arrived.
