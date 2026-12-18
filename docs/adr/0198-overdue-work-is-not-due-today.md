# ADR 0198: Overdue Work Is Not Due Today

- Status: Proposed
- Date: 2026-12-18
- Amends: [ADR 0192](0192-due-work-goes-in-the-day-plan-unasked.md), decisions 1 and 2
- Concepts: [Daily OS planning chat](../../knowledge/features/daily_os_next/planning-chat.md)

## Context

ADR 0192 put overdue work in every plan unasked, next to the work due on
the day. "Plan my day" (`fitsAvailable`) also filled the time left with
the rest of the open work. With a long backlog this made plans nobody
could use. One Friday got 20 blocks, 15h 45m planned and 7h 45m over the
day. Overdue tasks ran until 23:45, and more waited as proposed changes
under the chat.

A due date names the day the work is due. Work that fell due earlier has
missed that day. Moving it onto the next day is a choice the user makes.

## Decision

1. **Only the plan day's due work is due.** `dueTasks` holds the open tasks
   due on the plan day's local date. A task that fell due earlier is overdue.
   It is left out of `dueTasks`, the opener's list and the due-work rule.
2. **A planned day holds only its due work.** `fitsAvailable` holds every
   unblocked task of `dueTasks` and nothing else. A `dayPlanned` draft that
   places any other task is refused.
3. **Other work goes in only when named.** Overdue, undated and in-progress
   tasks stay in `openTasks` for lookup. A block for one needs the user's
   words, as in any `named` draft.

ADR 0192's other decisions stand. Every draft carries the due work, a live
plan gets it by proposal, and the planner speaks first.

## Consequences

- A long backlog can no longer fill a day by itself. Overdue work shows in
  the Agenda as overdue. The planner may mention it in its question.
- A day with room left keeps that room. The user names the work to fill it.
- In the live day-chat eval, the unnamed evening case no longer expects
  the overdue invoice. It now counts the invoice as unrequested work.

## Related

- [ADR 0192](0192-due-work-goes-in-the-day-plan-unasked.md)
- [ADR 0181](0181-each-days-plan-is-a-chat-with-its-planner.md)
