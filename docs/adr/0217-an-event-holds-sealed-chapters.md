# ADR 0217: An Event Holds Sealed Chapters

- Status: Proposed
- Date: 2026-12-24
- Concepts: [Events](../../knowledge/features/events.md),
  [Task documents](../../knowledge/features/documents.md),
  [Time tunnel](../../knowledge/features/time_tunnel.md)

## Context

The agent's recap is the agent's view of an event, and it is rewritten whenever
something new comes in. Nothing on an event was the user's own account of it,
looked at and approved while they still knew what happened. Reading it again in
ten years, nobody could tell what they had said themselves.

## Decision

1. **A chapter is a document the event holds.** It is a `TaskDocumentEntry` linked
   from the event, with the versions, the merge and the history every document
   has. A type of its own would have needed all of that again.
2. **An event can have several.** What was recorded after a chapter was sealed
   goes into the next one. A later chapter never replaces an earlier one.
3. **The agent drafts it only when the user asks**, in the first person, from what
   they recorded at the event. Every sentence comes back with the entries it rests
   on. One that rests on nothing is marked, until the user keeps, changes or
   removes it. A sentence naming a source it was not given counts as resting on
   nothing.
4. **Private recordings stay out of the chapter of an event that is not private**,
   and the page says how many.
5. **Sealing is the user's word that it is right and complete.** The seal names one
   version and a date, and is set once. The agent never writes to a sealed chapter.
6. **A sealed chapter can still be edited.** Every change is a version of its own
   and the sealed one can always be read. Locking the text was considered and
   dropped: a name spelled wrong would stay wrong for good, and the history already
   keeps what was sealed.
7. **How strongly it was felt is asked when sealing, and only then.** It gives the
   event more room in the time tunnel, beside how new it was.
8. **An event has a tunnel of its own**: the event, what led up to it, what was
   recorded since, and every sealed chapter at the date it was sealed.

## Consequences

- A chapter syncs, merges and hides like any document. Of two seals given on two
  devices before they synced, the earlier one stays.
- A sentence keeps its sources only while it stands in the text word for word.
  Typed over, it is the user's own.
- The history has to say what changed, not only that something did, since it is the
  record of what was edited after the seal.
- An older build shows a chapter nowhere, and drops the seal and the sources when
  it writes the document. All devices of a user are updated together.
- A photo without an analysis or a note cannot be a source.
