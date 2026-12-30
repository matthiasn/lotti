# ADR 0239: A Planned Block Can Hold an Event

- Status: Proposed
- Date: 2026-12-30
- Concepts: [Daily OS UI surfaces](../../knowledge/features/daily_os_next/ui-surfaces.md#editing),
  [Capture and planning](../../knowledge/features/daily_os_next/capture-and-planning.md),
  [Events](../../knowledge/features/events.md)

## Context

A planned block could be tied to a task and to nothing else. Time planned for an event was
a block with a title typed again, and the Agenda listed the same thing twice: under Plan
as the block and under Events as the event.

## Decision

1. **A block holds a task or an event, never both.** `PlannedBlock.eventId` stands beside
   `taskId`, and tying one clears the other. The block editor links an existing event or
   makes a new one, named, filed and timed after the block. Both are offered only with the
   Events feature on.
2. **The event owns its title and category**, as a task does. The block owns its time:
   moving it does not move the event, because the time planned for an event may start
   before it or end after it.
3. **Only the user ties and unties an event.** The planner sees the event on the block and
   may move the block or take it off the day. A redraft replaces the whole block list and
   cannot name an event, so the event is carried over to the block with the same id, or to
   the unlinked one with the same title.
4. **An event the plan holds time for is listed once**, under Plan, with its status. The
   Events section lists the others. While private entries are hidden, a private event
   keeps its row and its time, as "Private entry".

## Consequences

- A redraft that gives the event's block a new id and a new title loses the link. The
  event itself is untouched and is back under Events.
- An older app version that saves the day drops the links of that day, for the same
  reason: it does not know the field.
- The title stored with the block is a fallback for when the event cannot be read. A
  renamed event shows its new name; the stored one stays as it was.
