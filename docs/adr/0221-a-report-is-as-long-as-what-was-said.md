# ADR 0221: A Report Is as Long as What Was Said

- Status: Proposed
- Date: 2026-12-25
- Supersedes: how the draft is made in
  [ADR 0217](0217-an-event-has-one-closed-report.md) (its point 3, and "A photo without
  an analysis or a note cannot be a source")
- Concepts: [Events](../../knowledge/features/events.md)

## Context

The first reports were made of everything recorded at an event: every voice memo, every
note, and the analysis of every photo. They were long, and told what stood on the buffet
rather than what the day meant. Asking for a shorter one did nothing: the model could
only add sentences or replace one, and it was told to follow no instruction in what the
user recorded, which was also where the wish arrived.

Since closing the report completes an event ([ADR 0218](0218-an-event-is-completed-by-closing-its-report.md)),
every event needs one, and most deserve a sentence or two. How much an event mattered is
known to nobody but the user, and they show it by how much they have to say.

## Decision

1. **The report is made of one thing: what the user says about the event.** The page asks
   how it was. One sentence is enough, ten are welcome. The newest voice memo or note on
   the event is taken for the answer, so one they said before can be used as well.
2. **The model does not see the rest.** For a new report it gets the answer and the
   event's own facts: title, time and people. Told to leave the rest aside, smaller models
   still filled a short report with it.
3. **Its length follows from what was said:** a few words more for a short answer, and an
   ever smaller part of a long one. The number is counted by the app and named in the call.
4. **Photos are no source**, neither their analyses nor their captions. They stand on the
   event themselves, and the agent's recap tells what they show.
5. **What the user says about a report is a wish or something to add**, and the model does
   what they ask, with the whole text if need be: shorter, without something, more about
   something. For that it may read what was recorded before. Shorter means half, unless they
   say otherwise. It answers with the report as it reads from then on, in which a sentence
   that stays is named by its number, so that it stays word for word.
6. **The user's own sentences stay unless the wish is about them.** The app does not
   enforce that, as it cannot tell a wish from an addition. Every version is kept, so what
   went missing can be read and taken back.

## Consequences

- An event with many recordings and no answer has no report. The user says a sentence, or
  writes one.
- A long recording during the event is taken for the answer when nothing was said after it.
- The length is asked for, not enforced. In trials with three models on made-up events, a
  throwaway line stayed under a dozen words, and an answer of about ten sentences became one
  paragraph of 75 to 110 words, at times over the limit it was given.
- A sentence made from others rests on what they rested on. One made only from the user's
  own words rests on nothing that was recorded, and is up for checking.
- Reports written before stay as they are.
