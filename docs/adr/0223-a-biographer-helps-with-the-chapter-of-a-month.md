# ADR 0223: A Biographer Helps with the Chapter of a Month

- Status: Proposed
- Date: 2026-12-25
- Concepts: [Time tunnel](../../knowledge/features/time_tunnel.md),
  [Task documents](../../knowledge/features/documents.md)

## Context

[ADR 0222](0222-a-month-has-a-page.md) gave every month a page with its events and
the user's notes. It left the hard part to the user: to say in a few good sentences
what the month was. A text made from the records alone does not do that either. It
lists what happened, and is long where nobody had anything to say.

## Decision

1. **An agent helps the user write a chapter on a month**, right after the events on
   its page. This replaces the last sentence of point 3 of
   [ADR 0222](0222-a-month-has-a-page.md). The notes stay as they are.
2. **It asks, the user talks.** One short question at a time, about something that
   stands out or that nothing was said about yet, and three before the first draft at
   most. The user can say *Write it now* at any time.
3. **The chapter is made of what the user said.** The more they said, the longer it
   may be, up to a limit that grows slowly. The records give names, dates and the order.
   What stands in them is in front of the model for its first question alone.
   After that it has titles and days, so that it cannot fill a chapter with them.
4. **What an agent wrote about an event is never shown to it**, since that can be what
   is on a photo. A report that the user confirmed is.
5. **A chapter counts once the user confirms it.** It is a document with versions
   ([ADR 0217](0217-an-event-has-one-closed-report.md)): every change is a new one,
   and the confirmed one is kept. Asked to, the biographer also changes a confirmed
   chapter. The new text is a draft until it is confirmed.
6. **It reads the chapters confirmed before**, at most three of the last twelve months,
   so that one can go on from another. Drafts are not read.
7. **It only runs when the user opens it or writes to it.** No schedule, no wake. It
   uses the model of the profile that is the default in Settings.
8. **What is private is never sent**, whatever the app shows at the moment, because a
   chapter has no category and no private switch of its own. What was kept quiet is
   not sent either.
9. **A chapter can be written by hand**, without the biographer.

## Consequences

- There is one biographer per month, with an id derived from it. Two devices
  continue the same conversation, and a month has one chapter.
- A chapter is not offered to other agents. It hangs on an id that is no entry, and
  has no category.
- A text over its limit is sent back once. If it is still too long, the user gets it
  and can say *Make it shorter*.
- What became private or was changed while the model answered makes the answer void.
  The user's words are kept, and they can try again.
- On the screen the text has no name of its own: it stands under *Your November*. It
  could become a chapter of the user's biography one day, which is what the code
  calls it. The text on an event is a report.
