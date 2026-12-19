# ADR 0200: An Event With a Person Counts as Contact

- Status: Proposed
- Date: 2026-12-19
- Amends: [ADR 0138](0138-a-persons-timeline-is-their-relationship-links.md), on what moves the cadence
- Concepts: [Relationships](../../knowledge/features/relationships.md)

## Context

Adding a person to an event writes a `RelationshipLink` from the person to
the event. The event then shows on the person's timeline, and the
relationship agent reads it under `PAST MEETINGS` (ADR 0138).

Only a check-in moved the cadence, though. A call logged last week reset
the reminder clock. An evening spent with the person at an event did not. The
People list, the person's header and the reminder banner went on saying the
person was overdue. An event is often the richest contact there is, richer
than a call or a message.

## Decision

1. **An event that happened is contact.** An event linked from the person
   has happened once it has begun and took place (`eventTookPlace`: not
   cancelled, missed or postponed). The cadence counts from the newest
   contact: the newest check-in or the newest such event, whichever has the
   later stored `dateFrom`. `relationshipLastMeeting` picks the event.
2. **Phase A derives it, and every surface agrees.** `deriveCadenceFacts`
   counts from that contact, so the register, the banner and the OS reminder
   follow. The People list, the person's header, the briefing card and the
   chat's person preview carry the same event (`RelationshipListItem.lastMeeting`)
   and date the last contact and the next due day from it. A row whose last
   contact is an event reads *In person*.
3. **The briefing names it.** `CADENCE` in the agent's FACTS gains
   `lastMeeting` and `daysSinceLastMeeting` beside `lastCheckIn`, so the
   model can see why a person with an old check-in is on track.
4. **Check-in facts stay check-in facts.** `lastCheckInAt` and
   `lastCheckInDay` still name the newest check-in, on the register too.
   Nothing new is stored. The cadence is recomputed from entries every
   device already holds.

## Consequences

- An event planned ahead does not count until it begins. Phase A's next tick
  after the start moves the cadence. An event later marked cancelled or
  missed stops counting.
- The due day is the event's calendar day plus the cadence, read off the
  stored components exactly as a check-in's (ADR 0114). Every device derives
  the same episode key. `specs/tla/RelationshipCadence.tla` models the contact
  entry as a check-in, and its `DayFromWallClock` argument holds for an event
  unchanged.
- The People list reads the events in two bulk queries (the people's links,
  then the events among their targets), so it stays free of an N+1. Like
  check-ins there, private events are left out while private entries are
  hidden. The agent's read is unfiltered.
