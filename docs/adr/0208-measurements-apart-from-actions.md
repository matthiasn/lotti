# ADR 0208: A Goal Is Judged on What the User Does, Measurements Apart

- Status: Proposed
- Date: 2026-12-23
- Concepts: [Success semantics](../../knowledge/architecture/success-semantics.md),
  [Goal agents](../../knowledge/features/goals.md), [Habits](../../knowledge/features/habits.md)
- Evidence: [the complex goal evaluation](../research/2026-12-22_complex_goal_coaching_evaluation.md)

## Context

A goal such as "get my blood pressure under control" holds things the user does
(walk, take the tablet) and things that are measured (blood pressure). One fold
over both told someone who had done everything that they were *At risk*, because
the average was three points high. One reading in a week made the whole goal *Not
enough data*. One tablet missed on Tuesday made it *Behind* until Sunday. The
page mixed all of it into "2 of 4 dimensions" and a percentage. A tablet had the
same streak, "Missed" and "Mark done" as a habit.

## Decision

1. **The role is derived, not stored.** Weight and blood pressure are
   measurements. Everything else is an action, steps included. Only an `allOf`
   gives its measurements up (`goalActionPart`). A goal that is only a
   measurement, and an `anyOf` or `atLeastCount` that holds one, stay whole: there
   the user chose the reading as a way to reach the goal.
2. **The status is about the actions.** Attainment, pace, coverage, trend, day
   strip and today's portion read the action part. The verdict on the target
   date still looks at everything: the goal was the outcome.
3. **A measurement has its own verdict**: on target, above or below, or too few
   readings (under half of the window's days so far). It affects nothing else. It
   is said wherever the status is ("On track · Blood pressure: above target"), so
   that a status never hides a high reading.
4. **A day with several readings counts as their mean**, and the average is the
   mean of the days, so that a day with ten readings does not outweigh the rest.
   Charts and habit auto-completion keep the day's latest reading.
5. **A week's quota is lost, not infeasible, before it is Behind.** With every
   remaining day kept, 80 % or more of a calendar quota is *At risk*.
6. **No combined percentage.** The completion rate shows only for a goal that is
   one habit. The coach gets no ratios and may not quote attainment.
7. **A habit can be a medicine** (`HabitDefinition.isMedicine`), set in the habit
   editor or by the guided setup, where the user sees it and can change it. It is
   *Taken* or *Skipped*, never missed. It has no streak and no days to recover.
   Reminders and automatic check-offs do not name it, since anyone can read a
   lock screen. A device that learns of the mark by sync replaces the reminder it
   already holds. The coach may not suggest changing or making up a dose.

## Consequences

- *On track* no longer means the outcome is improving. The hint beside it and the
  coach's `measurements` facts carry that, and no code may show the status without
  the hint.
- Existing goals change status without the user touching them, mostly for the
  better. Registers from before the update still hold readings in their
  attainment, so a trend arrow can be off for the first day or two.
- While a user's devices run different versions, each derives the status its own
  way and the last writer shows. This is the limit
  [ADR 0203](0203-a-goal-is-behind-only-on-what-it-missed.md) already has.
- An app version that does not know `isMedicine` drops it when it saves that
  habit, and the user has to set it again. Until then that habit is named in
  reminders.
- A habit that is a medicine but is not marked keeps its old behavior. Nothing
  guesses from the name.
