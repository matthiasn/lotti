# ADR 0222: A Month Has a Page That Starts with Its Events

- Status: Proposed
- Date: 2026-12-25
- Concepts: [Time tunnel](../../knowledge/features/time_tunnel.md)

## Context

The time tunnel is a way to travel, not a place to read what a month was. The
banner of a month that is over led to a date in a scene, and from there the user
had to pull past everything else. Nothing took what they had to say about the
month as a whole.

## Decision

1. **Every month has a page, back to the first entry.** It needs no model and
   nothing has to be written for it first: it is made of what the tunnel has read.
2. **It starts with its events**, the strongest one that has a photo as the large
   picture. Then come the user's own notes, a trip or project that ended, their best
   words, what else they said, and where the time went. Every memory leads to its
   original.
3. **The user adds notes to any month, typed or spoken, whenever they look back.**
   A note stays as it was typed or said. No model turns it into a text about the
   month.
4. **A note is an ordinary journal entry** with the date it was made. It hangs on an
   id derived from the month, so that all devices find it without storing a month.
   A spoken one is transcribed, whatever the switches of categories and agents say:
   its words are what the page shows, and speaking it is asking for them.
5. **All months of a year are covers**, the newest first. On a wide window they
   stand beside the page.
6. **Flight and Months are two ways to see the same years**, with a switch
   between them at the top. A month can also be flown through by itself.
7. **The banner of a month opens its page.** This replaces point 4 of
   [ADR 0212](0212-a-month-that-is-over-says-so-once.md).
8. **What is kept quiet is not on the page**, and not counted. There is no switch
   to show it there: whoever wants it has it in the tunnel.

## Consequences

- The pages show the years as they were read when the tab was opened, like the
  tunnel. Only the notes follow a change at once.
- A memory is in the month it began in. A trip over two months is in the one in
  which it ended.
- A month nobody kept anything in has a page too, for the notes.
- Deleting a note is done on its own entry, one tap away.
- Notes have no category, so nothing that works by category, such as an agent or a
  time chart, sees them. Search does.
