# ADR 0210: The Time Tunnel Is a Place in the App

- Status: Proposed
- Date: 2026-12-23
- Concepts: [Time tunnel](../../knowledge/features/time_tunnel.md),
  [Navigation](../../knowledge/architecture/navigation.md)

## Context

The time tunnel opened from a row in Settings, over everything else. Looking at an
event closed it, and coming back meant finding the way through the year again.
Nothing led from a person or a project to the year they were part of, and the
light of the scene always followed steps, which not everybody counts.

## Decision

1. **The tunnel is a tab**, after Daily OS, switched on with the other sections.
2. **Its route says what it shows.** Any page leads into it with a route: the year
   of a person, a project or a category, or the year at one event.
3. **What is opened from the scene opens over it, in the same tab.** Back returns
   to the same spot. A day and a chat need their own tab; the scene waits while
   the user is there.
4. **Unlike other tabs it is not kept.** A visit that was left starts again at
   the current week, with what has changed since.
5. **A narrowed year is a year of its own**, not the whole one with parts hidden:
   what remains gets the room, and check-ins show their words.
6. **The user picks the goal that lights the year**, among those that are
   measured. Steps are the start. The choice stays on the device, as *Calm* does.

## Consequences

- With the flag on, the navigation has one more entry on every device.
- The goal's light compares a week with the user's own year. It does not say
  whether the target was met.
- An original over the scene is a second copy of that page; its own tab stays
  where it was.
- The Year in space keeps its row in Settings and shows the whole year.
