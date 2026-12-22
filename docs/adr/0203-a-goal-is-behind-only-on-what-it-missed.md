# ADR 0203: A Goal Is Behind Only on What It Missed

- Status: Proposed
- Date: 2026-12-22
- Concepts: [Success semantics](../../knowledge/architecture/success-semantics.md#status)
- Amends: the status rules of
  [ADR 0054](./0054-deterministic-first-two-tier-wakes.md)
- Evidence: [the complex goal evaluation](../research/2026-12-22_complex_goal_coaching_evaluation.md)

## Context

A goal's status compared what was counted so far with the whole target.

1. **A week on plan read as behind.** For three walks a week, one walk by
   Wednesday is 33 %. That is under the 80 % threshold, so after one day of
   grace the goal was *Behind* although nothing had been missed. The user got
   a nudge for doing exactly what they had planned.
2. **A new goal was judged on days before it existed.** A rolling week
   reaches seven days back, so a goal made today started out behind.
3. **Today counted as missed from midnight.** A habit for every day was one
   short each morning until it was done.

## Decision

1. **Status reads a paced attainment.** `GoalEvaluation.pacedAttainment` is
   the attainment with everything counted as kept that the period can still
   make up. It decides *on track*, *at risk* and *behind*. The stored and
   shown `attainment` stays the plain share, so no number on screen changes.
2. **What counts as still possible:** a calendar habit quota that the days
   left can still reach; a weekly or monthly minimum of check-in time until
   the period's last day; and today, for a rolling habit that counts every
   day.
3. **A quota without a day to spare is at risk.** When every day left is
   needed the status is `atRisk`, never `onTrack`. A quota of every day is
   left out: it never had a day to spare.
4. **The first seven days have no verdict on misses.** They count from the
   day the goal was made, or its start day if that is later. A goal that is
   met, or on pace with a day to spare, says so. Anything else is
   `insufficientData`, a goal made too late in its week included.
5. **An earlier day that was on track is not a bad day** for the streak that
   leads to `offTrack`.

## Consequences

- One missed day in a "seven times per calendar week" quota still reads
  *Behind* for the rest of that week, because the quota cannot be reached any
  more. The planned separation of measurements and actions takes that up.
- `anyOf` and `atLeastCount` goals never read *at risk* for having no day to
  spare: another branch may still carry them.
- Registers written before this change keep their status. The next
  deterministic wake writes today's under the new rules.
