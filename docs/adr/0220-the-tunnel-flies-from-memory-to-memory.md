# ADR 0220: The Tunnel Flies from Memory to Memory

- Status: Proposed
- Date: 2026-12-24
- Concepts: [Time tunnel](../../knowledge/features/time_tunnel.md)

## Context

The time tunnel moved by depth. A quiet month passed in a flick, and a full week
took several swipes with little to show for them. Two memories of one evening
came by together, so one of them stayed a point of light. A year had room for
only so many cards. Going back ten years took more patience than anyone has.

## Decision

1. **One step of the thumb is one memory.** Every event and every finished
   project or trip is a step, however many there are of the same days. A full
   October takes longer than a quiet July. A long quiet time between two adds a
   little to the way, never more than a memory would.
2. **What was said on the day of an event belongs to that event** and is no step of
   its own. In a tunnel narrowed to somebody or something there is less of both, so
   there it is one.
3. **A flick goes as far as it was thrown, and rests on a memory.** The further it
   goes, the more freely it chooses the strongest one near its target.
4. **When it goes fast, only the strongest come up close.** The others stream past at
   the sides. At most three memories come more than half of the way up close in any
   second, at every speed and while it changes: one too many waits half of the way.
   This is a limit for people sensitive to flashing. It is not a matter of taste, and
   a test holds it.
5. **There is one way through all years, back to the first entry.** Older years are
   read while the traveller is still two hard flicks away. When one arrives, nothing moves.
6. **It stays behind a flag**, `enable_time_tunnel_flight`, until the user has tried it on
   their own journal. The year in space keeps its own way to travel.

This replaces point 5 of [ADR 0214](0214-the-tunnel-goes-back-to-the-first-entry.md)
for the flight: a ride of one year is not needed to go from memory to memory.

## Consequences

- The date does not run evenly under the thumb any more. The date in the
  readout and the walls say how far back it is.
- The camera still has a depth, so the threads, the walls and the rings are drawn as
  before. It is exactly at a memory's date where that is the one in focus.
- With *Calm* or reduced motion a flick is one memory, at once.
- Both ways to travel exist until the flag goes.
