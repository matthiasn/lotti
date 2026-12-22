# ADR 0206: A Line per Task Once the Day Is Over

- Status: Proposed
- Date: 2026-12-22
- Concepts: [Task lines of a day](../../knowledge/features/daily_os_next/task-lines.md),
  [Time tunnel](../../knowledge/features/time_tunnel.md)

## Context

The day in the time tunnel names the tasks the user worked on and how long. It
does not say what they did on them. A task's own summary describes where the
task stands now, which for a day in spring is the wrong answer.

The day briefing cannot supply it: it sends titles and numbers only, never a
note or a transcript
([ADR 0193](./0193-the-day-briefing-sends-only-typed-facts.md)). The day
summary the planner writes is one text of 500 characters for the whole day,
and it feeds later planning prompts.

## Decision

1. **One synced record per day.** `DayTaskNotesEntity`, id
   `day_task_notes:<dayId>`, maps a task to one line. The newest write wins.
2. **Written once, when the day is over.** The coordinator's morning digest
   asks for the day before, on the one device that runs it. Opening an older
   day asks for what is missing there. A year is therefore never written at
   once, and a day passed on the way to another costs nothing.
3. **A task is asked about once per day.** An empty answer is stored too. A
   later edit of that day does not rewrite its line.
4. **Words go only where automatic inference is on.** Nobody asks for a line
   by hand, so each task answers to its category's switch, as other automatic
   calls do. A restricted planner keeps to its categories.
5. **Its own facts, not the briefing's.** The lines need what was written and
   said. Those facts have their own type, so the briefing's type stays the
   boundary that ADR 0193 made it.
6. **Nothing private under a task that is not.** A private note or checklist
   item is left out unless the task is private, because the line is shown
   wherever the task is.

## Consequences

- A line can miss what was added to a day after it was written.
- Two devices that open the same day while offline each make the call. One
  result stays.
- Without a planner that has a model there are no lines, and the day shows
  what it showed before.
