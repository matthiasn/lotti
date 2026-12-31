# ADR 0248: The Briefing Says Only What the Lists Cannot

- Status: Accepted
- Date: 2026-12-31
- Concepts: [Daily OS UI surfaces](../../knowledge/features/daily_os_next/ui-surfaces.md#the-written-day-briefing)
- Supersedes: points 2 and 3 of [ADR 0241](0241-the-day-briefing-is-kept-with-the-day.md)
  and what [ADR 0247](0247-the-agenda-shows-a-tasks-own-one-liner.md) says of the
  written briefing's tasks and goals

## Context

Unfolded, the written briefing listed every open task with its time and one-liner and
every goal with its bar, right above the lists that show the same tasks and goals. It
pushed the current task off a phone's screen and said nothing new. The switch between
everything and what is left stood in the briefing's card, although it filters the lists.

## Decision

1. **The briefing is two or three sentences.** The model is told that the user sees the
   tasks and goals right below, and to judge the day: what matters, what is at risk,
   where there is room. It writes no line on a task or a goal, and the page adds none.
2. **A goal's "show from" goes to the model.** With no row to hold back, the facts name
   the hour before which a goal is not to be mentioned.
3. **What filters or counts the lists stands at their head,** not in the briefing's card.
   *Go through today* stands under the goals, which are what it asks about.
4. **What is under way comes first.** The plan's finished items fold after the open ones,
   as in the other lists.

## Consequences

- `DayBriefingData` holds the words and `mayNamePrivate`. The goal lines of older records
  are ignored; an older app version shows a new record without them.
- Whether the sentences keep to this depends on the model. Nothing in the app checks that
  a briefing does not repeat the lists.
