### Fixed
- **New task agents could stay idle until you restarted the app.** If sync
  failed just after the assignment was saved, the agent could be missing from
  the task and miss its first update. The app now shows the saved assignment
  and starts the agent when inference is enabled.
