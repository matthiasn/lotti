# ADR 0195: A Promise Is a Habit With a Cue

- Status: Proposed
- Date: 2026-12-17
- Concepts: [Goal agents](../../knowledge/features/goals.md#the-promise),
  [Habits](../../knowledge/features/habits.md)

## Context

A goal says what the user wants and, since ADR 0194, holds the task that
moves it next. Nothing held the answer to the moment the goal usually
fails: "when I want to skip a session, I stretch for five minutes". Such an
if-then plan is checked off like a habit, but it has no schedule. It is
neither due nor missed on a day the situation did not come up.

Two constraints shaped where it lives:

- `HabitSchedule` is a sealed union without a fallback case. A new schedule
  kind would fail to decode on every build that predates it, and habit
  definitions sync between devices.
- The Habits surfaces count what is due and done today. A plan without a
  schedule in those counts would be open every day and never complete them.

## Decision

1. **A promise is a `HabitDefinition` with two optional fields**: `cue`
   (the situation, in the user's words) and `goalAgentId` (the goal it
   serves). The habit's `name` is what the user does then. A habit with a
   cue is a promise (`isGoalPromise`); `goalAgentId` alone marks nothing.
2. **A promise is on no Habits surface.** `HabitsController` and
   `HabitHeatmapController` leave out a definition with a cue, so it is in
   no list, count, streak or chart. It lives on its goal's page.
3. **Keeping it is an ordinary `success` completion for the day**, written
   through `GoalHabitCompletionService`, as a goal's routine is. *Undo*
   clears it. At most one a day; a day without one is not a miss.
4. **One promise per goal.** `goalPromiseOf` takes the active, undeleted
   definition changed last, and the greater id when two were changed at the
   same instant, so two devices that each wrote one converge on a single
   promise. Saving rewrites the existing definition; removing sets
   `deletedAt` on every live copy of that goal, or the other device's copy
   would take the removed one's place.
5. **The goal's agent reads it in the `work` facts** (ADR 0194): the cue,
   the answer and on how many days of this calendar week it was kept. No
   prompt or tool changes.
6. **A promise is as private as its goal, and its identity is read past
   the private-entry gate.** A write that could not see a hidden promise
   would make a second one. The card decides what is shown: while private
   entries are hidden, a private promise and the invitation to add one are
   both absent.

## Consequences

- A build that predates the fields ignores them on read and drops them when
  it saves the definition. There the promise shows as a daily habit, and an
  edit made there turns it into one for every device. Accepted: the fields
  are additive and nothing fails to decode.
- A promise is not a criterion. Keeping it never moves the goal's verdict;
  it is evidence the agent may name.
- The promise's words go to the goal agent's model, as task titles do.
- Whether the situation came up and the promise lost is not recorded. A day
  it was not kept and a day it was not needed read the same.

## Alternatives considered

- **A new `HabitSchedule` kind** ("when it comes up"). The honest model,
  but older builds cannot decode an unknown schedule.
- **A charter entry.** Keeps the words, but nothing can be checked off and
  the agent cannot count it.
- **Its own entity.** A second completion path, sync type and editor for
  what a habit already is.

## Related

- ADR 0194: the goal's `work` facts, which carry the promise.
- ADR 0006: the user as final validator; the guided setup writes a promise
  only after the user accepts the proposal.
