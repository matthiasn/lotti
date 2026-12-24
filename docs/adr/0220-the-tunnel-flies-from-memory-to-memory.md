# ADR 0220: The Tunnel Flies from Memory to Memory

- Status: Proposed
- Date: 2026-12-24
- Concepts: [Time tunnel](../../knowledge/features/time_tunnel.md)

## Context

The time tunnel moved by depth. A quiet month passed in a flick, and a full week
took several swipes with little to show for them. Two memories of one evening
came by together, so one of them stayed a point of light. A year had room for
only so many cards. Going back ten years took more patience than anyone has.

When it stood still, it showed a card in the middle of a lot of light, and little of
what came before and after. Around it stood a readout, a legend, a row of buttons, a
strip of bars, a row of years and a line for the day.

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
6. **At rest there is one large card, with some context around it**: what came just
   before and just after, and the hours of that week. On a small screen or with large
   text the context gives way first, then the photo. The words of the large card always
   stay.
7. **On the way there is the month and the title of the memory passing by**, and no
   other words. The large card comes only once there is room for one more up close.
8. **One dot stands for one memory**, on a rail of the calendar year in view, at its true
   date. The hours of each week can stand on it too. The years beside this one are next
   to the button that names it, and all others are in its list.
9. **The button in the middle says what is flown through**, and its list is where to
   change that. Narrowed, it has a cross that widens by one step. Whoever narrows stays
   at the memory nearest in time.
10. **A phone gives a light tick for each memory that comes up close in focus.** It is on
    until it is turned off, for the device. Calm flight, reduced motion and a screen
    reader have none.
11. **It stays behind a flag**, `enable_time_tunnel_flight`, until the user has tried it on
    their own journal. The year in space keeps its own way to travel, and its controls.

For the flight this replaces points 4 and 5 of
[ADR 0214](0214-the-tunnel-goes-back-to-the-first-entry.md), the strip and the ride of
one year, and point 1 of [ADR 0211](0211-a-narrowed-year-widens-in-steps.md), the
chip above the strip. Its steps stay: only this, all of that week, everything.

## Consequences

- The date does not run evenly under the thumb any more. The month, the ring on the
  rail and the walls say how far back it is.
- The scene has no names or months written on its light while it is flown. The hours of
  a week are read beside its memory, not from the width of a band.
- What a day held is one more tap away, behind the opened card.
- The camera still has a depth, so the threads, the walls and the rings are drawn as
  before. It is exactly at a memory's date where that is the one in focus.
- With *Calm* or reduced motion a flick is one memory, at once.
- Both ways to travel exist until the flag goes.
