# ADR 0247: The Agenda shows a task's own one-liner, not the planner's remarks

- Status: Accepted
- Date: 2026-12-31
- Amends: [ADR 0241](0241-the-day-briefing-is-kept-with-the-day.md)

## Context

A task's agent keeps one sentence on where the task stands. It leads the task's page.
On the Agenda other sentences stood in its place: in the plan why the planner had put
the task at that hour, in the written briefing a comment the model made for that day.
They read like notes about the user, went stale, and did not match what the task's page
said one tap later.

## Decision

- **Under a task's name stands the task's own one-liner**, read live, in the plan and in
  the written briefing. It is shown in full. Without one there is no line.
- **The briefing's model writes no line on a task.** It writes the lead, a line on each
  goal and the hour of each goal. The task lines of older briefings are not read any
  more.
- **Why the planner placed a block stays stored with the block** and is not shown on the
  Agenda.
- **The time spent on a task is not repeated in the briefing.** It has a section of its
  own on the Agenda.

## Consequences

- A task whose agent has not run yet, or that has none, shows its name only.
- An older app version shows a briefing written by this one without lines on its tasks.
