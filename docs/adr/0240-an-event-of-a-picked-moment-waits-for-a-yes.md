# ADR 0240: An Event of a Picked Moment Waits for a Yes Before a Model Reads It

- Status: Proposed
- Date: 2026-12-30
- Concepts: [Events](../../knowledge/features/events.md#from-a-moment)

## Context

An iPhone knows where its user was, whom they met, what they photographed and how
they slept. Apple's Journaling Suggestions offer that as moments, in a picker of the
system. An app gets the one moment that is picked in it and nothing else.

Such a moment is a good start for an event. But Lotti gives an event the agent of its
category, and analyses its photos, without asking again, and the models may run at a
provider. Apple's licence allows the suggestions only for journaling, and passing
what comes from them to others only once the user has agreed.

## Decision

1. **Lotti reads only what is picked.** There is no list of suggestions in Lotti, no count
   of them and no trace of a picker that was closed.
2. **Nothing is stored before *Save event*.** What was picked is a draft on the device. The
   contacts among it who are people in Lotti are offered, and none is chosen for the user.
3. **The event waits for a yes.** It is stored with `modelConsent: asked`. While that is
   there it gets no agent, no photo or recording of it is processed on its own, and no
   other agent reads it: not that of a person, a project, the day or the front chat. The
   event page asks, with the yes as its main button and beside it what goes to the agent
   and that the other agents may read the event too. *Not now* stores `declined`, which holds it back in the same way and can
   be changed later.
4. **Giving the event an agent is the yes.** The mark is removed first, and the agent is
   made only if that was stored.
5. **An unknown mark holds back.** A value of a newer version is read as `declined`.
6. **What the user starts themselves still runs**: writing the report, or the analysis of
   one photo. That is a yes to this one thing.
7. **A question of Apple's becomes an entry** with the question above the answer. The user
   writes that text themselves, so it is an entry like any other.
8. **Videos stay out, and a workout is a line of text.** A video is large and its use in an
   event is small. Lotti imports workouts from Apple Health already.

## Consequences

- An older version of Lotti on another device does not know the mark. Its catch-up can
  still give the event an agent and run it there until it is updated. A device that
  knows the mark does not run that agent before the yes, and the yes keeps it.
- The index of the on-device search holds the event, as that search runs on the device.
  An answer of the journal chat does not quote it.
- The hours of the event count in the planner's totals by category, without its name.
- It works on an iPhone from iOS 17.2 and on an iPad from iPadOS 26. Elsewhere the row is
  not there.
- The App ID needs the *Journaling Suggestions* capability, or a build cannot be signed.
