### Changed
- **Pull request checks show their progress.** While checks run, a task's
  pull request says how many have completed, such as "31 of 33 checks
  completed", instead of only that they are running.
- **Pull requests refresh when you come back to a task.** A pull request
  row is read from GitHub again whenever it comes into view, at most once a
  minute, however often you return.
- **Only a failing check wakes the task agent.** A check that passes no
  longer has the agent write a new report; a check that fails still does.
