# ADR 0213: An Episode Is Told in One Paragraph

- Status: Proposed
- Date: 2026-12-23
- Concepts: [Project and event agents](../../knowledge/features/agents/project-and-event-agents.md),
  [Time tunnel](../../knowledge/features/time_tunnel.md)

## Context

An opened card in the time tunnel showed the short recap its agent keeps. On an
event that is two sentences about the best moment. On a finished project it is
the state of the work, which nobody wants to read again. What brings a day back
is when it was, who was along, how long it took, where, and what went wrong on
the way.

## Decision

1. **The report carries one more text, the `episode`.** The event agent writes
   it with every recap, the project agent once its project is completed or
   archived. It is part of the call that publishes the report, so it costs no
   extra run.
2. **It is told from the record alone.** What the record does not say stays out
   without a word. Nobody guesses a place from a photo, or a length from the
   times of photos.
3. **It speaks to the user as "you".** It is the agent's telling. The user's own
   words stay what they said themselves, on their check-ins.
4. **A finished project is described to its agent as a whole**: when it began and
   ended, the time tracked, and its events with the people who were there.
   Private entries stay out, unless the project is private. So does what an
   agent said about an event with a private person. A project with a private
   entry, event or guest is told without what its agent remembers of earlier
   runs, which may hold it.
5. **The tunnel shows the episode, else the short recap.** Other pages keep the
   recap.
6. **It is only about what happened.** An event that lies ahead or was called off
   has none.
7. **It is not lost by accident.** A report that leaves out the episode the last
   one had is followed by one more request that asks for it.

## Consequences

- Nothing is written again on its own. An event from before this gets its
  paragraph the next time its agent runs, by itself or on *Update now*.
- A report without an episode is accepted in the end. A model that skips it costs
  the user nothing but the paragraph.
- A finished project runs again when one of its events changes, so its story keeps
  up with it. A person who is made private later does not cause that by itself.
- *Where* is only as good as what was said or noted. No coordinate reaches a
  model.
- A paragraph written while a project runs is dropped, as it would tell half
  the story.
