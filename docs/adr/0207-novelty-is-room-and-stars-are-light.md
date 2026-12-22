# ADR 0207: Novelty Is Room and Stars Are Light

- Status: Proposed
- Date: 2026-12-23
- Concepts: [Events](../../knowledge/features/events.md),
  [Time tunnel](../../knowledge/features/time_tunnel.md)

## Context

Looking back, a year feels long where something new happened and short where
the days were alike. The time tunnel shows that by giving some weeks more
depth. It took the depth from an event's stars, which say something else: how
much the user liked it. A dear weekly habit made its weeks long, and a hard
first time made none.

## Decision

1. **An event carries how new it was**, in one of three words: routine, a bit
   different, first time. `EventData.novelty` is null until the user says so.
2. **Only the user says it.** Nothing guesses it from the past and no agent
   sets it, as with the stars.
3. **In the tunnel, novelty is the room of a week and the stars are the light
   of the event.** An unrated event counts as slightly less than a bit
   different, so a year without ratings looks as even as before.
4. **Further events of a week count half as much each.** Otherwise a week
   full of routine would outgrow a first time.
5. **What comes up first uses both**, with the user's mark above all.

## Consequences

- Stars no longer change the shape of a year. Who rated events so far sees
  their weeks even out until they say what was new.
- One more optional tap on an event's page.
- A build older than this one drops the word when it edits the event. All
  devices of the current users update together.
