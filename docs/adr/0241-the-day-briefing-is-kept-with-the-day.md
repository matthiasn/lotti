# ADR 0241: The Day Briefing Is Kept With the Day

- Status: Proposed
- Date: 2026-12-30
- Concepts: [Daily OS UI surfaces](../../knowledge/features/daily_os_next/ui-surfaces.md#the-written-day-briefing)
- Supersedes: points 1 and 4 of [ADR 0193](0193-the-day-briefing-sends-only-typed-facts.md),
  where the briefing stood and how long it was kept

## Context

The written briefing was a folded card at the foot of the Agenda. It lived in memory, so
a restart lost it and the other device never had it. It spoke of tasks in lists of its
own, apart from the tasks, and of goals not at all, although a goal such as sleep is only
worth raising in the evening.

## Decision

1. **One briefing covers tasks and goals, and unfolds on the page.** *Briefing* in the
   Agenda's first card opens it under the day's numbers. The first opening of a day
   without a briefing writes one; after that only *Update* does, at any hour. Nothing is
   written unasked.
2. **The model writes sentences, the app shows facts.** The stored answer is a lead, one
   line per task and per goal, and the hour from which a goal is worth raising. Status,
   time, plan and checklist are read live beside each line, so they cannot go stale with
   it. Tasks and goals are numbered in the prompt; an answer about a number that was not
   sent is dropped.
3. **A goal waits for its hour.** A habit's own "show from" outweighs the model's hour.
   A goal held back is named in one line, and stays in the Goals section as ever.
4. **It is stored as one `DayBriefingEntity` per day** and syncs as the planner's other
   records do, last writer wins.
5. **What is outdated says so.** An hour after it was written the page names the time and
   puts *Update* first. The goals' lines go, since they spoke of an hour that has passed.
6. **The boundary of ADR 0193 holds, with one addition:** each task's one-line summary by
   its own agent is sent, next to its due date, planned time and minutes. Entry text,
   transcripts and notes still cannot be put in `DayBriefingFacts`.

## Consequences

- A briefing written while private entries were shown may name them. It says so in
  `mayNamePrivate`, and its words are hidden while private entries are.
- An app version that does not know the record keeps it as an unknown entity and shows
  no briefing.
- Two devices that write at the same time keep one of the two briefings.
