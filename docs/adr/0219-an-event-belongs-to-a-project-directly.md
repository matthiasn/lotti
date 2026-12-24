# ADR 0219: An Event Belongs to a Project Directly

- Status: Proposed
- Date: 2026-12-24
- Concepts: [Events](../../knowledge/features/events.md),
  [Time tunnel](../../knowledge/features/time_tunnel.md),
  [Project and event agents](../../knowledge/features/agents/project-and-event-agents.md)

## Context

The plus button on a project page has always linked the new event with the project,
and the page lists it. Nothing else read that link. The time tunnel and the closing
paragraph of a finished project looked for events through the project's tasks only.
A trip has events and often no tasks, so it had no paragraph, and an event made
before the trip was added could not be put into it at all.

## Decision

1. **The link is the `BasicLink` from the project to the event**, the one the plus
   button writes. Links that exist count at once, and older versions of the app
   understand them. A `ProjectLink` was considered and dropped: it demands a task,
   and its indexes cover tasks only.
2. **An event has one project.** Two devices can each write a link before they
   synced. Of several live ones the latest `updatedAt` counts, then the greatest id,
   as for tasks ([ADR 0106](0106-the-task-link-graph-across-devices.md)), so every device
   shows the same project. Changing the project removes all others.
3. **The nearest statement wins**: the direct link, then the project of a task the
   event is linked with, then the trip whose category it shares while the trip is
   open. The first is what the user said about this event, the last is a guess.
4. **Any category is allowed.** A task has to share its project's category, as its
   agent takes its setup from there. An event only says what it was part of.
5. **Privacy stays with whoever reads.** The reader returns the project whether or
   not it is private. Those that name it leave it out while private entries are
   hidden, and the event falls back to the next rule of point 3.

## Consequences

- A project or trip can be added after it is over. Its line in the tunnel then
  begins with the first event linked with it, not on the day it was added.
- A project with an event and no tracked time is drawn in the tunnel. It was not
  before, when it had no trip category.
- An event that hangs on a project through a task moves to the one it is linked with
  directly, in the tunnel and in both closing paragraphs.
- The closing paragraph does not know the trip rule. An event that is on a trip by
  its category alone is in the tunnel but not in the paragraph.
