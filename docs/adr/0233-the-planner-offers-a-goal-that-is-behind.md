# ADR 0233: The Planner Offers a Place for a Goal That Is Behind

- Status: Proposed
- Date: 2026-12-28
- Concepts: [Daily OS planning chat](../../knowledge/features/daily_os_next/planning-chat.md), [goal agents](../../knowledge/features/goals.md)

## Context

The planner chat counted the goals that were met and never helped with one
that was not. A goal fell behind on its own page while the day that could have
moved it was planned next to it.

## Decision

1. **The app makes the offer, not the model.** Which goal, its count and where
   the day has room are computed (`goalOfferFor`). The planner is told which
   goals are behind so it can act on a yes, and told never to raise one.
2. **One offer a day, one goal.** The goal with the least time left that the
   plan does not hold yet. Missed work and a card still to save go first.
3. **The answer is a field of the day's plan** (`DayPlanData.askedGoalId`), for
   yes and "Not today" alike. It syncs with the plan, so no other device asks
   again, and a block taken off the card is not offered back.
4. **Behind is what the Goals page says** (`goalHomeSettledEntriesProvider`).
   The offer gives the count and no verdict.
5. **A planned block is not a habit done.** It carries no link to the goal and
   saving it records nothing.

## Consequences

- A day without a plan makes no offer until its plan is saved.
- A second goal that is behind waits for the next day.
- A build before this one drops the field when it writes the plan, and the
  offer can come up once more.

## Related

- [ADR 0231](0231-a-drafted-day-waits-for-save.md)
- [ADR 0232](0232-the-planner-chat-knows-the-day.md)
