# ADR 0183: Any Hour of the Day Can Be Planned

- Status: Proposed
- Date: 2026-12-08
- Concepts: [capture and planning](../../knowledge/features/daily_os_next/capture-and-planning.md), [planning chat](../../knowledge/features/daily_os_next/planning-chat.md), [evaluation](../../knowledge/features/daily_os_next/evaluation.md)

## Context

The day planner refused two kinds of block:

- **Anything outside 09:00–17:00.** `DayAgentConfig` defaulted
  `workingHoursStart`/`workingHoursEnd` to those values, nothing let a user
  change them, and `validateDraftWorkingHours` rejected any drafted block that
  began earlier or ended later. The prompt repeated the bound and advertised a
  `latestEnd`. It was added after a model overran a 17:00 day; the cure fixed
  everyone's day to office hours.
- **Anything earlier today.** The parser, the diff validator and the plan
  editor refused a planned block starting before the wake's planning snapshot.
  It was added after models placed work in the past on their own, from a stale
  instant. It also refused the user: planning the morning in the afternoon, or
  recording a gym session already done, was impossible.

The owner, testing on a phone, could not plan anything before 09:00, nor
anything retroactively for today.

## Decision

1. **Any hour of the plan day may hold a block**, from 00:00 to midnight. The
   working-hours fields, `validateDraftWorkingHours`, the `latestEnd` window
   field and the prompt's working-hours rules are deleted.
2. **Earlier hours of today may be planned.** The past-start refusals in
   `parsePlannedBlock`, `validateApplicablePlanDiffBatch` and the plan editor
   are deleted. The advertised start stays, as a default: work the planner
   places on its own goes at or after it, and an earlier time of today is
   placed when the user names one.
3. **Only a past target day is closed.** `draftPlanningWindowClosed` means the
   plan day is over. Its draft only repeats its baseline, as before, so a
   retry after midnight cannot invent yesterday. Today is never closed; with no
   five-minute slot left before midnight its window states
   `availableMinutes: 0`, and an empty draft is accepted then.
4. **The budget runs to midnight.** `remainingPlanningMinutes` (renamed from
   `remainingWorkingMinutes`) bounds capacity by the clock from the advertised
   start to midnight.
5. **The guard that stays:** the model still cannot create a `committed`
   block; only the user commits.

## Consequences

- A model that ignores the default can place unrequested work in the past, and
  nothing in production refuses it. The evaluation's `notBeforeNow` (replacing
  `withinWorkingHours`) scores that on same-day scenarios, and `lateStart`
  moves to 22:00 so it still squeezes the clock (115 minutes left).
- A model may also plan work at 03:00 on a future day; the prompt's default and
  the user's own day are the only bounds. If that shows up, a per-user setting
  is the answer, not a fixed window.
- The planning snapshot and its five-minute padding stay: they keep the
  advertised start honest while the model thinks.
