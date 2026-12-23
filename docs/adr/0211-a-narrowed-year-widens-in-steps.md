# ADR 0211: A Narrowed Year Widens in Steps

- Status: Proposed
- Date: 2026-12-23
- Concepts: [Time tunnel](../../knowledge/features/time_tunnel.md)

## Context

A year narrowed to a person, a project or a category
([ADR 0210](0210-the-time-tunnel-is-a-place-in-the-app.md)) had one way out: all
or nothing. What else happened around a shared evening was one tap and a whole
year away. It opened at the newest memory, so *Our year* began in the past and
said nothing about today. And a card named a person or a project without
leading to them.

## Decision

1. **The chip above the year strip widens one rung per tap**: only this, then
   all of the week in focus beside it, then everything. The date never moves.
2. **What a card is about is tappable**: every person, project and category
   narrows the year to it, at the same date.
3. **The way there stays readable**, as a trail in which every step leads back.
   Going back to a step drops what came after it. The trail lives with the
   visit; the route holds its last step.
4. **A person's year opens at today** with how things are with them, in the words
   their agent keeps. It is no memory: it cannot be marked, and the
   ride does not count it among the year's events.
5. **It offers one step forward**: planning the next meeting. The tunnel owns only
   the button; the sheet comes from People through a port.
6. **The year strip keeps the whole year** and dims the weeks that hold nothing
   of the view.

## Consequences

- A project or a category still opens at the last week something came of it,
  since it has no word on today.
- Opening the same route again starts a trail of one step.
- With People off, a person's year has no way to plan.
