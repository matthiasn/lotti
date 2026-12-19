### Changed
- **A task's AI suggestions arrive together, and sooner.** The task agent
  sometimes proposed a time entry's text first and the checklist items a few
  seconds later, because it sent them in separate steps, each a full request
  of its own. It is now told to send every change of a wake at once. On a
  task with an open pull request it also no longer spends a step reading that
  pull request from GitHub a second time: the read made when the agent starts
  now waits for a just-merged pull request's summary, and one already stored
  as merged is not asked of GitHub again.
