# ADR 0217: An Event Has One Report, Which the User Closes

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

1. **The report is a document the event holds.** It is a `TaskDocumentEntry` linked
   from the event, with the versions, the merge and the history every document
   has. A type of its own would have needed all of that again.
2. **An event has one.** Its id comes from the event's, so two devices that write
   it before they synced write the same one. Several for one event were built first
   and dropped: what is recorded later belongs in the same report.
3. **The agent drafts it only when the user asks**, in the first person, from what
   they recorded at the event. Every sentence comes back with the entries it rests
   on. One that rests on nothing is marked, until the user keeps, changes or
   removes it. A sentence naming a source it was not given counts as resting on
   nothing.
4. **Private recordings stay out of a report that is not private**, and the page
   says how many, while private entries are shown in the app. A report is as private
   as its event was when it was first written.
5. **The user confirms and closes it.** A closing names one version, its title and a date. The
   report is closed while it shows a version that was confirmed. The agent never writes to a closed
   report by itself.
6. **A closed report can still be changed**, by the user, or by the agent when they
   ask it to add what was recorded since. Every change is a version of its own, the
   confirmed one can always be read, and the user confirms the new one to close the
   report again. Every closing is kept. Locking the text was considered and dropped:
   a name spelled wrong would stay wrong for good, and the history already keeps
   what was confirmed.
7. **How strongly it was felt is asked when closing, and only then.** It gives the
   event more room in the time tunnel, beside how new it was.
8. **An event has a tunnel of its own**: the event, what led up to it, what was
   recorded since, and its report at the date it was closed. The tunnel shows the
   text that was confirmed, not one still to be.

## Consequences

- A report syncs, merges and hides like any document. The closings of two devices
  are joined, one for each version. The report is closed when the version it then
  shows is one of them.
- A device can hold two for a moment, when the report was deleted on one device
  and written again. The newer one is shown.
- A deletion wins over what another device wrote before the two synced, as for any
  document. As both wrote the same report, one written offline elsewhere goes with
  the one that was deleted. The user writes it again.
- A sentence keeps its sources only while it stands in the text word for word.
  Typed over, it is the user's own.
- The history has to say what changed, not only that something did, since it is the
  record of what was edited after the report was closed.
- An older build shows a report nowhere, and drops the closings and the sources when
  it writes the document. All devices of a user are updated together.
- A photo without an analysis or a note cannot be a source.
