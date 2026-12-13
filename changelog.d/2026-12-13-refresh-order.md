### Fixed
- **Sync health could show older counts after a refresh.** A slow background
  check could replace the numbers you just refreshed. The latest refresh now
  wins, and switching back to the page during a count triggers a fresh count
  as soon as the first one finishes.
