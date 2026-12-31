# ADR 0246: A summary is changed by saying so, and agreeing

- Status: Accepted
- Date: 2026-12-31
- Amends: [ADR 0243](0243-only-what-was-ticked-leaves-an-event.md)

## Context

What is shared of an event was picked by ticks alone
([ADR 0243](0243-only-what-was-ticked-leaves-an-event.md)). For an evening with
eighty photos that is a long list. People know what they want in one sentence: leave
out the ones at the station, zoom into the clock, start with the hill.

A sentence needs a model to be understood, and a model gets things wrong. What is
wrong here leaves the device and cannot be taken back.

Photos were shown whole or cut to the page. There was no way to show a detail, or to
leave out what stands at the edge.

## Decision

- **What the user says or types becomes a proposal.** The pages show it as it would
  be, next to one row for each change. Nothing is done before *Apply*, and while a
  proposal is open there is no button to share. *Undo* takes back what was applied,
  until the user ticks something by hand.
- **The model gets names, times and handles.** For each photo and text: when, and
  whether it is in. No photo, no words of an entry, no caption, no place, no title. Of a
  private entry it does not even learn that there is one.
- **What starts unticked is not ticked by a sentence.** Words that were said or
  imported, what came after the event, and people come as rows of their own. They are
  off, say why, and show the words.
- **Lotti does not look for things in a photo.** The user draws the frame. If it is not
  clear which photo is meant, the row asks.
- **A command is not an entry.** Its recording and its words are dropped once they are
  read. Only a recording that could not be read is kept, in the journal and not in the
  event, as everywhere in Lotti.
- **It runs on the model of the event's profile**, and the field says beforehand
  which services get the words or the recording. Without such a model there is no
  field, and all of it still works by hand.
- **A frame is a crop or a detail.** A crop is final for the file: nothing outside of it
  is drawn, and the photo's description, which may tell of it, is unticked. A
  detail is shown beside the whole photo in a PDF, and flown into in a story.
- **Nothing of this touches the photo or the journal.** It belongs to the choice, which
  is gone when the app ends.

## Consequences

- One pure function, `applied`, makes the changes, for the preview and for *Apply*
  alike. What is seen is what is done.
- Another kind of change needs an `EventShareEdit`, a word for it in the tool, and a row.
- "This one", said while looking at a photo, is not understood. It asks.
- Each detail makes a story some 3.5 seconds and 6 MB longer.
- A photo that is flown into is read up to 4096 pixels wide, and two of them are
  kept at a time on a phone.

## Related

- [ADR 0245](0245-a-story-of-an-event-is-a-video-made-in-dart.md)
- [`knowledge/features/events.md`](../../knowledge/features/events.md)
