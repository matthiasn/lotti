### Fixed
- **The planner no longer locks you out of a day.** When the planner had
  already looked at a day in the background, its chat could refuse every
  message for that day with "That didn't send", however often you tried again.
  Today and the days ahead now always have a chat you can plan in, and a day
  that was locked opens again.
- **A task from the planner chat is due on the day you are planning.** Planning
  Thursday on a Tuesday made tasks that were due on Tuesday, or not at all. They
  are now due on Thursday, unless you name another date.
- **The planner says why a message failed.** Instead of only "That didn't
  send", it tells you when your AI provider took too long or could not be
  reached, when the answer was not finished, when no model is set up and when
  the day's planner is not running. The coach, person and month chats name a
  timeout or a missing connection too.
