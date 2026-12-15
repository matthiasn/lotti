# ADR 0193: The Day Briefing Sends Only Typed Facts

- Status: Proposed
- Date: 2026-12-15
- Concepts: [Daily OS UI surfaces](../../knowledge/features/daily_os_next/ui-surfaces.md#the-written-day-briefing)

## Context

The Daily OS Agenda lists what is due, planned and recorded, and the goals
of the day; the briefing strip and the companion read it back from code. A
model-written briefing can judge it instead: whether the time went where the
day needed it, what moved, what is left. That needs the day's facts sent to
a cloud model, and a day's entries hold far more than facts: recordings,
their transcripts, meeting notes, task descriptions. None of that may leave
the device for a briefing.

## Decision

1. **The briefing is asked for.** An Update tap on the card at the head of
   the Agenda writes it; nothing is written unasked, and a day with nothing
   due, planned, recorded or aimed at sends nothing.
2. **It runs on the planner profile's thinking model**, whichever model and
   provider the user chose there, as configured, with no provider of its
   own: one forced tool call, and the card names model and provider before
   the tap (ADR 0061).
3. **The prompt is built only from `DayBriefingFacts`.** That type can hold
   titles, statuses, priorities, minutes, category names, checklist item
   titles and goal outcomes, and nothing else. The type is the boundary, as
   in ADR 0056: no entry text, transcript, recording or note can be put in
   it, and a session's own title, which can be an entry's first line, is
   never read.
4. **The briefing is kept for the session.** It stays until written again
   and through a failed write; it is not stored or synced.

## Consequences

- A test feeds a task's text and a session title that are transcript words
  through the facts and the outgoing call, and asserts neither reaches the
  model.
- A briefing is lost on restart and not seen on other devices; storing it as
  the day agent's report is the upgrade when that matters.
- Task titles, checklist item titles and goal titles do reach the model
  chosen in the profile.

## Related

- [ADR 0056](0056-need-to-know-visual-brief-boundary.md)
- [ADR 0061](0061-relationship-briefings-disclose-provider-without-confirmation.md)
