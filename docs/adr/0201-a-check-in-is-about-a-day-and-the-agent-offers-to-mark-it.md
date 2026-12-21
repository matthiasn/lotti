# ADR 0201: A Check-In Is About a Day, and the Agent Offers to Mark It

- Status: Proposed
- Date: 2026-12-21
- Concepts: [Goal agents](../../knowledge/features/goals.md#a-check-in-is-about-a-day)
- Amends: where the reflection sits on the read card in
  [ADR 0143](./0143-a-goal-agent-answers-what-the-user-said.md)
- Follows: the confirm-first proposal of
  [ADR 0194](./0194-a-goal-link-ties-a-task-to-the-goal-it-serves.md) and the
  goal block catalog of
  [ADR 0196](./0196-goal-blocks-are-one-catalog-seen-and-heard.md)

## Context

A check-in is a journal entry linked from the goal row. Every reader dated
it by the moment it was recorded. Someone who says on Tuesday "I walked on
Sunday" got a Tuesday check-in, and the habit for Sunday stayed open.

Four things were missing.

1. **No day beside the recording time.** The rail, the reflection sheet and
   the agent's facts all used `meta.dateFrom`. The prompt that compacts a
   check-in carried no date, so "yesterday" could not be resolved.
2. **The agent could not mark a habit.** It had no tool for it, and FACTS
   carried a habit's count for the window but not its state per day. It
   could not tell an open Sunday from a done one. A goal counted by a habit
   was also not woken by a check-in until the next briefing.
3. **An earlier day was far down the page.** The card at the top of a goal
   page records today only. The per-day control sits in the progress card
   below the read.
4. **The read was long.** The card showed the summary, the reflection and
   every next action as unclamped text. The agent had no way to say
   something as a drawn block.

## Decision

1. **A recording may carry the day it is about.** `AudioData.referencedDay`
   is an optional calendar day stored as UTC midnight. `meta.dateFrom` stays
   the moment it was made. An entry without the field is about the day it
   was recorded, so nothing stored is reinterpreted and no migration runs.
   The field syncs with the entry. Only recordings carry it: a written
   check-in has no day control in this change.
2. **A day is filed by the person, or by the agent when the words leave no
   doubt.** The rail row has a day control with the recording day and the
   three days before it (`goalCheckInDayChoices`). Choosing the recording
   day stores it too, which marks the entry as decided. A wake files the
   recording only if the words name exactly one earlier day inside those
   three days and nobody filed it before (`goalCheckInDayToFile`,
   `onlyIfUnset`). Words about several days, about an unclear day or about
   a day further back file nothing. A filing that failed is tried again by
   the next wake.
3. **Compaction resolves the days.** The prompt carries the recording day
   and its weekday. The summary gains `aboutDays`: the named days, so words
   about two days stay about two days even when one is further back than
   three. If any named day is after the recording day, none is kept. The agent reads them as
   `aboutLocalDays`. A day the person chose by hand is added to them
   whatever the words say.
4. **The agent proposes a check-off and the person accepts it.**
   `propose_goal_habit_done` takes a criterion and a day. FACTS carry
   `habitDays`: each habit criterion over the same four days as `open`,
   `done`, `skipped`, `missed`, `closed`, `proposed` or `declined`. Only an
   `open` day can be proposed, so a day that waits for the person, that they
   declined, or that the habit does not run on is not asked. The proposal is
   a pending change set on the goal, shown as a row in the agent's card with
   the habit and the weekday, in the same rows with ✓, ✕ and *Confirm all*
   that the task card uses for its agent's proposals. The
   wake writes no habit entry. The tool description tells the agent to ask
   when a day is unclear and to say so when the goal has no habit.
5. **Accepting uses the page's own write.** The dispatcher calls
   `GoalHabitCompletionService.markDoneIfOpen` for the proposed day. A day
   that got an outcome meanwhile keeps it. The habit is named by its own id
   in the stored item, so a revised goal does not orphan the proposal.
6. **A habit goal is woken by a check-in at once.** Phase A treats a
   check-in on a goal that counts a habit like one on a goal whose check-ins
   are the substance. The offer is no use a day later.
7. **An earlier day is one tap from the top.** `GoalTodayCard` shows
   *Earlier day* for a goal with a habit. The sheet lists the last three
   days per habit and marks one through the same service, with Undo for a
   day marked in that sheet.
8. **The read may open with blocks.** `update_goal_report` takes up to two
   `blocks`: a `callout` (one line of at most 120 characters, tone
   `celebrate`, `steady` or `nudge`) and a `progress` block that draws the
   week from the goal's own data. The app builds an A2UI v1.0 surface from
   them and stores it in the report's provenance. A block names the goal and
   never carries numbers, as in ADR 0196.
9. **The card shows less first.** Blocks, the summary and the first action
   are visible. The other actions, the reflection and the sections are
   behind *Show more*. This moves the reflection of ADR 0143 off the first
   screen. It is still written, still read aloud when opened and still held
   to the check-ins it answers (ADR 0152).

## A2UI assumptions

- The repository's pinned packages, `a2ui_core` 0.10 and `a2ui_flutter`
  0.6, speak A2UI v1.0. No dependency was added.
- The agent does not write A2UI. It names blocks in a tool argument and the
  app builds the `createSurface` message, so a model cannot produce a
  surface the catalog does not know.
- A surface the processor refuses is logged and draws nothing. The summary
  and the first action remain, so the words are the fallback.
- An unknown tone draws as `steady`. A report without blocks stores no
  surface.
- A block is drawn and heard: read-aloud says a callout's line and the
  progress count.

## Consequences

- A recording filed under another day moves on the rail and in the
  reflection sheet. Its row says when it was recorded.
- Check-in time is still counted on the recording day. A criterion that
  measures minutes is not moved by filing.
- Existing summaries have no `aboutDays` and are not compacted again. An
  older recording is filed under another day only by hand.
- A wake of a habit goal reads the habit's last four days and the proposal
  ledger. A habit goal now also wakes on each check-in, which costs one
  model call per check-in.
- Resolving a day happens inside the compaction call the check-in already
  made. No audio or text goes anywhere it did not go before.
- The proposal names a day that may be up to three days old when accepted
  later. The row shows the weekday and date so the day cannot be mistaken.
- The new tool and the blocks are covered by unit and widget tests with
  scripted model responses. They were not run against a live model.
