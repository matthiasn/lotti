# ADR 0251: A Daily Check-In Counts Once It Is Confirmed

- Status: Proposed
- Date: 2026-12-31
- Concepts: [Goal agents](../../knowledge/features/goals.md#the-daily-check-in-panel)
- Amends: [ADR 0201](./0201-a-check-in-is-about-a-day-and-the-agent-offers-to-mark-it.md)
  on how far back a day can be chosen, and on the day a recording's minutes
  count for

## Context

A goal such as "Audio journal every day" is about checking in. Its page
asked for that in four places: the Today card, the week card, the reflection
sheet and the microphone in the bar.

- No route recorded for yesterday. The day sheet for a past day saved a form,
  and the bar's microphone never named a day.
- The reflection sheet's microphone recorded without showing it.
- After Stop nothing said whether the day counts. A recording was a check-in
  from the moment it was saved, and the habit was ticked off separately.
- Three week strips looked alike and answered a tap differently.

## Decision

1. **One panel is the whole daily check-in** of a goal that is about checking
   in: a week to pick a day from, and under it the one thing that day asks
   for. The Today card, the week card, the reflect row and the bar's
   microphone are not shown for such a goal. Which goals these are is read
   from the goal, not stored: its check-ins are the substance
   ([ADR 0151](./0151-the-user-says-whether-a-goals-check-ins-are-its-substance.md)) and its
   one criterion is a habit or the time spent checking in. Every other goal
   keeps its page.
2. **A take has its day before it starts.** The recorder carries
   `checkInDay`. Tapping another day while it runs changes nothing and says
   when the recording can be moved.
3. **A recording made there waits.** It is saved, synced and transcribed with
   `AudioData.unconfirmed: true`, so nothing is lost. `goalCheckInFrom`, the
   one rule for what is a check-in, does not see it: no day, no minutes, no
   compaction and no wake.
4. **Confirming makes it count.** It clears the flag, marks the habit done
   for that day through `GoalHabitCompletionService.markDoneIfOpen` and wakes
   the coach. *Don't count* takes back exactly that: the habit day only if
   this confirmation marked it. Discarding deletes the recording after a
   question.
5. **The recording can be moved to any day of the week shown**, before and
   after it counts. A counted recording takes its habit day along, and the
   day it leaves keeps its mark while another check-in is filed there.
6. **The summary is the coach's own compaction** of that check-in, at most
   one paragraph. Until it is there, and where no coach or model is set up,
   the panel shows how the user's own words begin. It promises a summary only
   while one can come.
7. **A recording's minutes count for the day it is filed under**, no longer
   for the day it was made.

## Consequences

- Nothing new leaves the device. The summary uses the model the goal's coach
  already runs on, or none.
- `unconfirmed` is absent for every other recording, so nothing stored is
  reinterpreted and no migration runs.
- An app version from before this change shows a waiting recording as a normal
  check-in. If it rewrites the entry it drops the flag, and the recording
  counts without a confirmation. Its day stays right, and the habit is not
  marked.
- A recording nobody confirms waits for good. The panel opens on it, and the
  goal's row names its day, also when that day is before the week shown.
- If the habit cannot be written, the check-in stays confirmed and the day
  offers *Mark done*.
