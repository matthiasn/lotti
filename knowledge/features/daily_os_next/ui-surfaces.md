---
type: Feature Module
title: Daily OS UI surfaces
description: The Day page — its masthead and week strip — the planning chat beside it, timeline editing, the briefing strip, and the onboarding walkthrough substrate.
resource: ../../../lib/features/daily_os_next/ui
tags: [daily-os, ui, voice, timeline, onboarding]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-31T09:31:00Z }
stale_after: 2027-03-06
sources:
  - id: ui
    resource: ../../../lib/features/daily_os_next/ui
    title: Daily OS widgets and pages
    last_modified: 2026-11-10
  - id: typography
    resource: ../../../lib/features/design_system/theme/typography_helpers.dart
    title: Calm typography helpers
    last_modified: 2026-07-17
  - id: onboarding-state
    resource: ../../../lib/features/daily_os_next/state
    title: Onboarding session and trigger services
    last_modified: 2026-07-28
  - id: due-tasks
    resource: ../../../lib/features/daily_os_next/state/day_due_tasks_provider.dart
    title: The tasks due on a day, done or not, for the Agenda
    last_modified: 2026-12-13
  - id: day-goal-steps
    resource: ../../../lib/features/daily_os_next/state/day_goal_steps_provider.dart
    title: The due tasks that are a goal's step, not counted twice by Go through today
    last_modified: 2026-12-30
  - id: day-focus
    resource: ../../../lib/features/daily_os_next/state/day_focus_provider.dart
    title: The day's focus, the must-do of its evening-plan register
    last_modified: 2026-12-13
  - id: day-briefing-panel
    resource: ../../../lib/features/daily_os_next/ui/widgets/day_briefing_panel.dart
    title: The written day briefing, unfolded in the Agenda's first card
    last_modified: 2026-12-30
  - id: day-briefing-task
    resource: ../../../lib/features/daily_os_next/ui/widgets/day_briefing_task.dart
    title: One task in the briefing, a row that opens it
    last_modified: 2026-12-30
  - id: day-agenda-summary
    resource: ../../../lib/features/daily_os_next/ui/widgets/day_agenda_summary.dart
    title: What the Agenda opens on — the plan's count, the time spent and the switch
    last_modified: 2026-12-30
  - id: day-briefing-goals
    resource: ../../../lib/features/daily_os_next/ui/widgets/day_briefing_goals.dart
    title: What today's goals put at the head of the spoken briefing
    last_modified: 2026-12-30
  - id: day-briefing-facts
    resource: ../../../lib/features/daily_os_next/logic/day_briefing_facts.dart
    title: What the day briefing's model may know — the privacy boundary
    last_modified: 2026-12-30
  - id: day-goals
    resource: ../../../lib/features/daily_os_next/state/day_goals_provider.dart
    title: The active goals as they stand on one day
    last_modified: 2026-12-13
  - id: day-events
    resource: ../../../lib/features/daily_os_next/state/day_events_provider.dart
    title: The events of a day, and today the ones still to be completed
    last_modified: 2026-12-24
  - id: day-tally
    resource: ../../../lib/features/daily_os_next/state/day_tally_provider.dart
    title: The day's readout tally
    last_modified: 2026-12-13
  - id: plan-view-state
    resource: ../../../lib/features/daily_os_next/state/plan_view_provider.dart
    title: Selected plan-view projection, held across day changes
    last_modified: 2026-08-02
  - id: onboarding-events
    resource: ../../../lib/classes/onboarding_event.dart
    title: Shared onboarding event vocabulary
    last_modified: 2026-08-01
  - id: actual-lane
    resource: ../../../lib/features/daily_os_next/state/actual_time_blocks_provider.dart
    title: The Actual lane's blocks, the workout nudge and the Events flag behind them
    last_modified: 2026-09-03
  - id: recorded-time
    resource: ../../../lib/features/daily_os_next/logic/recorded_time.dart
    title: What counts as recorded time, shared by the lane and the planner lookback
    last_modified: 2026-09-03
  - id: day-log
    resource: ../../../lib/features/daily_os_next/logic/day_log.dart
    title: What was recorded on a day, in order, for the Map tab
    last_modified: 2026-12-28
  - id: day-log-view
    resource: ../../../lib/features/daily_os_next/ui/widgets/day_log_view.dart
    title: The Map tab's list, and what of it is in view
    last_modified: 2026-12-28
  - id: day-map
    resource: ../../../lib/features/daily_os_next/ui/widgets/day_map.dart
    title: The day's map, its camera and its markers
    last_modified: 2026-12-26
  - id: day-flight
    resource: ../../../lib/features/daily_os_next/ui/widgets/day_flight.dart
    title: The hours of the day, the steps between entries, and what can be done with one
    last_modified: 2026-12-28
  - id: day-map-shown
    resource: ../../../lib/features/daily_os_next/state/day_map_shown_provider.dart
    title: Whether the map of a day is shown on this device
    last_modified: 2026-12-26
  - id: day-map-precise
    resource: ../../../lib/features/daily_os_next/state/day_map_precise_provider.dart
    title: Whether the Map tab leaves rough places out on this device
    last_modified: 2026-12-28
  - id: overlap-layout
    resource: ../../../lib/features/daily_os_next/ui/widgets/day_timeline_overlap.dart
    title: How blocks that share a stretch of the day divide the lane
    last_modified: 2026-09-16
---

# The planning chat

A day is planned by talking to its planner (see
[planning chat](planning-chat.md) for the turn and the wake). The Day page
hosts the conversation:

- **Beside the day on a wide window.** When the page is at least
  `kProseMeasureWidth + kAgentChatSheetWidth` wide, an open chat docks as a
  right column `kAgentChatSheetWidth` wide, behind a one-pixel divider, so the
  plan it changes stays in view. The column's close button closes it.
- **Over the day on a narrow one.** Below that width the page pushes
  `DayPlannerChatPage` instead and clears the open flag, so a window widened
  later does not bring the chat back unasked; going back closes it.
- The open flag, `dayPlannerChatOpenProvider`, lives in memory and survives
  day changes: stepping to tomorrow with the chat docked shows tomorrow's chat.

The pane is the shared `AgentChatView` with its voice-first composer, so the
chat's recorder is the planning recorder. A day the planner drafts, and changes
it proposes to a live one, wait on [a card](planning-chat.md#the-plan-card)
until the user saves.

On a wide window it is open beside the day until the user closes it. It
opens from the Day footer's **Plan**, from the route
`/calendar/plan/:date`, and from **Use** on a recording kept on the Activity
tab, which sends that recording's words.

# The Day surface

## Day navigation and view memory

`DailyOsNextRoot` renders one `DayPage` per selected day and hands it a
`DayNavigation`
([day_page_header.dart](../../../lib/features/daily_os_next/ui/pages/day_page_header.dart)):
today's date and the select / pick / back-to-today callbacks. The header turns
that into two controls, and the date is the page's title rather than a
navigation control.

- **The masthead.** An overline saying how the day relates to today —
  *Today · Sunday*, *Tomorrow · Monday*, *Yesterday · Saturday*; any other day
  its weekday alone, or *Wednesday · 2027* in another year — over the month and
  day in `heading2`. The relation is counted with `daysBetween`, on dates
  alone, so a DST change between the two days cannot shift it. Both lines use
  tabular figures, so stepping days does not reflow them. A tap opens
  `showDailyOsDayPicker`; a long press returns to today.
- **The week strip** (`DayWeekStrip`,
  [day_week_strip.dart](../../../lib/features/daily_os_next/ui/widgets/day_week_strip.dart))
  is the primary day control: the selected day's week, starting on the
  device region's first day (`firstDayOfWeekIndexProvider`, as the sidebar
  calendar does; the locale's `firstDayOfWeekIndex` until it resolves), each
  cell the narrow weekday over the day
  number. The selected day is a `surface.selected` pill with
  `interactive.enabled` text; today, when not selected, carries a teal dot in
  a slot every cell reserves, so no cell is taller than another. A tap selects
  a day; a fling pages a week, keeping the weekday — a fling, not any drag, so
  a slow pan that ends on a cell still reads as a tap. On a desktop-width
  window a chevron at each end pages a week too, since flinging is awkward
  with a mouse. Cells share a phone's width and stop growing at
  `TapTargets.minimum + step3` on a wide pane. Each cell is one semantics
  node, *Select Tuesday, May 26*, flagged selected, with the tap restated on
  it because excluding the cell's two texts drops the ink's own. Days with a
  plan show nothing extra: the strip is navigation, not a heat-map.

Without a `DayNavigation` (a `DayPage` pushed on its own) the header leads with
a back chevron instead, keeps the masthead as plain text, and has no strip.

The header's row packing is `_MeasuredDayHeader`, a custom render object over
five children — back, masthead, toggle, actions, week strip:

- **Rows share a centre line, on the page's rails.** Start items hold the left
  rail, end items are right-aligned. The masthead and the toggle lead in by
  step3 and the actions inset by step3, so both sit on the step5 rail the
  content below uses. With a back chevron, it and the actions make a nav row
  above the masthead.
- **The masthead never gives up width** to sit beside the actions — that is
  what once ellipsized the date on a phone. The toggle joins the masthead's
  row only when the actions, if still unplaced, fit there too; the actions
  then take that row's end when they fit beside it.
- **The week strip always takes a row of its own** under the masthead it
  navigates. A toggle that did not fit the masthead's row follows the strip,
  with any actions still to place after it. Every item joins a row **only if
  the room left covers its measured width** — the segmented control
  shrink-wraps to a minimum and would otherwise paint over its neighbours.

Two nudges can sit in the slot under the header, and a third row is pinned
under it, above what scrolls: "Draft not saved", while a drafted day waits and
the chat is closed. All render nothing when there is nothing to say. `KnowledgeNudge` — proposed learnings awaiting
confirmation — is a caption line with the `aiCard.accent` sparkle and no
surface of its own, so the page has one agent surface, not two. The setup
nudge (no inference route, or no name to address the user by) is a plain row
in `alert.warning` ink with the action that fixes it. The header's
`DayAgentStatusChip` renders nothing while the agent is idle and spells out
its label only while it asks something of the user (working, attention); a
closed day is the glyph alone, its words in the tooltip.

![Day navigation and view memory](diagrams/ui-surfaces-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["ExplicitPick"]}
  [*] --> NoExplicitPick: app start
  NoExplicitPick --> DefaultDay: render, with or without a plan
  DefaultDay --> ExplicitPick: user taps the toggle
  ExplicitPick --> ExplicitPick: date changes (week strip / masthead / picker / sidebar)
  ExplicitPick --> [*]: app restart clears the in-memory provider
```

</details>

- **The projection survives the day change.** The root re-keys `DayPage` on
  every date change, so the selected `PlanView` lives in
  `dailyOsNextPlanViewProvider` rather than in the page's `State`. `null` there
  means "not chosen yet" and the page falls back to its default — the **Day**
  timeline, with or without a plan: the calendar-shaped projection is where
  the surface opens, and Agenda and Activity are a tap away. (Empty mode used
  to land on Activity so a failed recording was in view at once; that recovery
  path is now one tap away, while tracked time and events are visible at
  once.) The provider is in-memory, so a fresh app start lands on that default
  again, while every date-change path (the week strip, the masthead's long
  press, the picker, the sidebar month calendar) keeps whichever view the user
  picked.

## The day briefing

With `enable_companion` and `enable_ai_summary_tts` on and a voice to speak
with, the [companion](../companion.md) leads the header's actions as a bust,
`ControlSizes.avatar` square (`DayBriefingCompanion`,
`ui/widgets/day_briefing_companion.dart`). Off, she takes no room, so the
header lays out exactly as before.

- **Daily OS writes the words, she speaks them.** A tap computes
  `DayBriefing.of` (`logic/day_briefing.dart`) from the page's `DraftPlan`
  as of `clock.now()`, and `composeDayBriefing` turns it into localized
  sentences: how many blocks are planned, the next block and its start, the
  longest block, and the time still free. Without a plan she only invites a
  check-in. There is no model call.
- **Today the goals come first.** `DayBriefingVoice.watch` reads
  `watchDayBriefingGoals` and passes its words to `composeDayBriefing`, so
  on today she begins with what the goals ask for, with or without a plan.
- **What counts.** Buffers and dropped blocks are not planned work. Spoken
  free time is `capacityMinutes − scheduledMinutes`, the plan's *stored*
  total — not the block-derived minutes the briefing strip's captions show
  (`categoryTotalsFor`), so the two can differ when the stored total has
  drifted from the blocks. "Nothing else is planned" is said only on today.
- **Her tap is shared.** `DayBriefingVoice.watch` owns when she can speak and
  what a tap does (stop her, or brief the day), so the briefing strip's play
  button offers the same tap. Only the companion registers the
  playback-failure toast; the button shows only while she does, so a failure
  is reported once.
- **One utterance per day.** The `sourceId` is `day-briefing:<yyyy-MM-dd>`,
  so stepping to another day never animates her for the last day's words. A
  tap while the voice is preparing or playing her utterance stops it. The
  voice ignores `speak` while any utterance is busy, so a tap while another
  one is (another day's briefing, a task summary) stops that one first and
  then briefs.
- **Her voice is the planner's.** The Daily OS planner's resolved setup
  (`agentResolvedSetupProvider(dailyOsPlannerAgentId)`, the profile the
  planner's setup sheet chooses) gives her its read-aloud model in the app's
  language, through `TtsCloudRoute.fromProfile`; a profile that names none
  leaves the on-device voice. A cloud voice needs no on-device engine, so she
  is shown where either voice exists. The words leave the device only on the
  tap, as every read-aloud does ([which voice speaks](../tts.md#which-voice-speaks)).

## What the Agenda opens on

`DayAgendaSummary` (`ui/widgets/day_agenda_summary.dart`) heads the Agenda in
place of the briefing strip, one slim card that scrolls with the list on every
window size. It needs no model.

- **One line, over one bar.** "5 of 8 done · 6h 10m spent" counts the plan's
  items and sums the day's recorded sessions; a `DayProgressBar` draws the
  done share. Without a plan it says the time only, without either nothing.
- **All / What's left.** The switch writes `dayAgendaLeftOnlyProvider`
  (`state/day_agenda_filter_provider.dart`), in memory only, so it survives a
  change of day and starts on All. Under *What's left* no group shows what is
  done: not the plan's done rows or their fold, done due tasks, completed or
  called-off events, or achieved goals. A plan item counts as done when its
  blocks are, or when its task or event is over by now
  (`watchLiveAgendaItems`): one finished on its own page leaves its block as
  it was. The sums turn from "N of M done" to
  "N of M left" and a group with nothing left is gone. Time spent is not
  something left, so it is the same in both.
- **Go through today** (`GoalTodaySessionButton`,
  [the session](../goals.md#go-through-today)) is offered while a goal still
  needs the user and it was not gone through today; its last line counts the
  due tasks that are not done and not a goal's step
  (`dayOpenDueCountProvider`).
- **Briefing** (`DayBriefingButton`) is always there, on any day, and unfolds
  the written briefing in the card, under a divider.

## The written day briefing

![The written day briefing](diagrams/ui-surfaces-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Written"]}
    [*] --> Unwritten: nothing stored for the day
    [*] --> Written: stored, here or on another device
    Unwritten --> Writing: first opening
    Unwritten --> Empty: nothing due, planned or aimed at
    Empty --> Writing: Update, once there is something
    Writing --> Written: the model answered
    Writing --> Failed: no model, or the call failed
    Written --> Outdated: an hour has passed
    Written --> Writing: Update
    Outdated --> Writing: Update
    Failed --> Writing: Update
```

</details>

`DayBriefingPanel` (`ui/widgets/day_briefing_panel.dart`) is one briefing over
tasks and goals, on the page and not in a sheet
([ADR 0241](../../../docs/adr/0241-the-day-briefing-is-kept-with-the-day.md)).
Whether it is open is held per day in `dayBriefingControllerProvider`
(`state/day_briefing_controller.dart`), in memory.

- **Asked, never unasked.** The first opening of a day writes the briefing;
  after that only *Update* does, at any hour. It has no model of its own: it
  runs as the planner's profile does, which *Agent details* at its foot names
  and changes (ADR 0216). A day with nothing to brief sends nothing. The write
  waits for the recorded sessions and the day's goals, and up to ten seconds
  for what each goal asks for today; past that, the goals are told without it.
- **Sentences from the model, facts from the app.** The model answers a lead,
  one line per goal and an hour per goal, each held to a sentence
  by the tool's descriptions (`agents/service/day_briefing_writer.dart`). What
  stands beside a line is read live (`dayBriefingTaskProvider`).
- **One row each, and a task's tap opens the task.** Tasks and goals are
  `DayBriefingRow`s (`ui/widgets/day_briefing_row.dart`) on the Agenda's own
  grid. A task (`DayBriefingTaskItem`, `ui/widgets/day_briefing_task.dart`)
  shows its time (or priority, unplanned) and name, under it the task's own one-liner
  (`taskOneLinerProvider`), as at the head of its page, and then *Due today* or
  overdue. Each has a line to itself and none is cut, so a large text size loses
  nothing; the one under way carries the Agenda's *Now* mark. Its status, budget
  and checklist are on its page and are not shown a second time here. Back from
  there returns to the day
  ([where a task or event returns to](../../architecture/navigation.md#back-returns-to-where-a-task-or-event-was-opened)).
  A goal's tap unfolds what records it and *Open goal*. Finished tasks and
  goals wait behind one *N items done* row each. Do not add to a row: everything
  shown at once was a wall of text nobody read.
- **The list is today's, not the briefing's.** `dayBriefingEntries`
  (`logic/day_briefing_entries.dart`) takes the plan's tasks and those due, so
  a task added since shows without a line. *What's left* leaves out what is
  done.
- **A goal waits for its hour.** `goalShownFrom` (`logic/day_goal_hours.dart`)
  is the earliest "show from" of the goal's habits open today, which outweighs
  the hour the model gave. Where one of them has none, the model's hour counts,
  and without that the goal shows at any hour. A goal held back is named in *Later today: …* and
  stays in the Goals section.
- **An hour later it is outdated.** The page says when it was written and puts
  *Update* first. The goals' lines go, since they spoke of an hour now past; the
  tasks' lines stay. The hour is counted only to the end of the briefing's day:
  one written in its last hour stays the last word on it. A minute timer moves this on while the panel
  is open.
- **The facts are the boundary.** `DayBriefingController.write` gathers
  `DayBriefingFacts` (`logic/day_briefing_facts.dart`), which holds titles,
  statuses, priorities, dates, minutes, category names, checklist item titles,
  the one-line summary by the task's own agent, and how each goal stands. No
  entry text, transcript, recording or meeting note can be put in it. A
  session's own title is never read: an untitled entry's is its first line
  ([ADR 0193](../../../docs/adr/0193-the-day-briefing-sends-only-typed-facts.md)).
- **One forced tool call.** `writeDayBriefing`
  (`agents/service/day_briefing_writer.dart`) sends the facts as JSON with
  `generateToolCalls`, the `write_day_briefing` tool pinned, in the app's
  language. Tasks and goals are numbered; an answer about a number that was
  not sent is dropped.
- **Kept with the day.** The answer is stored as `DayBriefingEntity`
  (`day_briefing:<dayId>`, owned by the coordinator) and syncs; the last
  writer wins. A failed write keeps the words shown and says why, in the
  provider's own words. A briefing written while private entries were shown is
  marked `mayNamePrivate`, and its words are hidden while private entries are.
  While words are awaited only their place is held: the tasks and goals are
  live and stay on screen. A stored briefing that cannot be read says so, and
  *Update* reads it again.
  Private tasks and events are left out of the facts while private entries
  are hidden, by the plan's stored name too. Hiding private entries also stops
  the briefing's voice.
- **Read aloud** through the planner's voice, each line after its title, as
  `day-briefing-report:<yyyy-MM-dd>`.

## Tracked time

"Today so far" is one shared widget, `TimeSpentCard`: a `DaySectionHeader`
summed on every tab (`4h 35m · 3 done`) over one `DsRowsCard` of sessions on
the shared row grid. Each session is named and coloured as its task is now
(`watchLiveTaskMetadata` — the same name and hue its agenda row and timeline
block wear), with its start time, its category dot (the check, in the time's
ink, once done), its length and, when it belongs to a task, a chevron that
opens it. The session under way carries the agenda's "Now" and teal edge. It
is bounded to 3 rows on desktop / 2 on mobile; earlier sessions fold into the
card's first row, "N earlier sessions", which unfolds them in place and keeps
the most recent sessions visible.

The Activity tab sets it between its "Needs you" and "Handled" groups; it is
the one place the day's time is listed session by session. The Agenda sums
the same sessions per task instead ("Time spent today", below).

The Day timeline's **Actual** lane is the same recorded time, one block per
entry, projected by `dailyOsActualTimeBlocksProvider`. Imported workouts count as
recorded time too. A workout block is titled by its activity — `Walking`,
`Functional Strength Training`, through `humanWorkoutType` — unless the user
annotated the entry, in which case the first line of the annotation wins as it
does for any recording; it stays in the uncategorised grey because a workout
carries no category. (Before this, a workout fell through every title fallback
and the lane printed its entry id.) Nothing on this surface used to *import*
workouts — a walk reached the lane only after some dashboard with a workout
chart had been opened — so each recompute of the lane now nudges
`HealthSignalRefreshService.refreshWorkouts()`, fire and forget: the importer
throttles it to one delta per ten minutes, a failure is logged and swallowed,
and the journal write a delta produces comes back through the same notification
stream that triggers the recompute. See [health import](../health_import.md).

**Events are recorded time too.** An event the user gave a span on the events
page — `meta.dateFrom`..`dateTo`; the date line there is the single source of
its when — reaches the lane through the same `sortedCalendarEntries` query,
whose SQL admits `JournalEvent` rows beside recordings and workouts. (Before
this, the query named only `JournalEntry` and `WorkoutEntry`, so an event
edited to run 18:00–24:00 was simply absent from the Day view.)
`resolveTimeEntries` in
[recorded_time.dart](../../../lib/features/daily_os_next/logic/recorded_time.dart)
owns the rules once, for this lane *and* the planner's week-context lookback:

- an event counts only while the **Events feature flag** is on — with it off,
  events are hidden everywhere, so the lane awaits
  `configFlagProvider(enableEventsFlag)` and re-runs when it flips, and the
  week-context service reads `getConfigFlag` before it resolves — **unless it
  is a meeting planned with a person**: `loadRecordedTimeInputs` also reads
  the `RelationshipLink`s pointing at the range's events (only when there are
  events), and an event linked from a live `RelationshipEntry` counts with the
  flag off;
- and only when it **took place** (`eventTookPlace`): a cancelled or missed
  event never happened and a postponed one has left its slot without naming
  a new one; every other status — tentative, planned, ongoing, completed,
  rescheduled — stands at its stored slot and is not second-guessed against
  the date;
- and only when it lasted **a day at most**: a longer one is a trip, which says when
  that was and not where the hours went;
- an event resolves with **no linked-from entity**: its own title and category
  are the block's, never those of a task it was created under, and it carries
  no `taskId`.

It projects as a `TimeBlockType.cal` block whose id carries the `actual:`
prefix, so it is read-only and never arrangeable like every tracked block, and
a tap on it beams to `/events/<id>` — the event's one way in — where a tracked
manual block would open its task and a tracked check-in its own page. Its state follows the status
(`eventBlockState`): `completed` earns the lane's check mark and a place in
the time-spent card's "N done", `ongoing` the in-progress treatment, and an
event still ahead — tentative, planned, rescheduled — is `committed`, filled
but unchecked; a recording, finished by definition, is always `completed`. A
multi-day event stays outside the containment query, as a recording crossing
midnight does.

**Check-ins are recorded time too.** A logged call, meeting or message with
a person is a `CheckIn` row whose span is when it happened and how long it
ran — the composer writes `dateTo = dateFrom + duration`. The same
`sortedCalendarEntries` SQL admits `CheckIn` beside notes, workouts and
events. (Before this it did not, so a tracked 1 h 15 call never reached the
Day view whatever its length.) No rule of its own is needed in
`resolveTimeEntries`: a check-in saved with *No duration* is zero-length and
drops out like any instant note, and the `RelationshipLink` (person →
check-in) makes the person its linked-from entity, so the block takes the
person's category. The link is derived, not read: `checkInOwnerLinks` builds
it from `CheckInData.relationshipId`, the field the People feature reads a
person's check-ins by. The stored `RelationshipLink` is not a `BasicLink`,
so `basicLinksForEntryIds` never returns it, and `createCheckIn` keeps a
check-in whose link write failed. Both consumers append the derived links
to the basic ones, with no extra query. `_actualBlockTitle` names the person rather than the
first line of the narrative. A check-in block has no task and is not an
event, so the projection carries `CheckInData.relationshipId` on the block
(`TimeBlock.relationshipId`), and a tap beams to
`/people/<relationshipId>/check-ins/<id>` — the check-in's page on the People
tab, the same destination the journal list opens. While the People flag
(`enable_relationships`) is off the block stays inert, since `NavService`
would drop a `/people` route onto another tab. The planner's week-context
lookback counts its minutes under the person's category.

## Overlapping blocks

Recorded time overlaps: a call logged during a tracked session, two tasks
tracked at once, a check-in inside a meeting. Each lane used to stack every
block full-width in start order, so the later block painted over the earlier
one and took its taps. `layoutTimelineBlocks` in
[day_timeline_overlap.dart](../../../lib/features/daily_os_next/ui/widgets/day_timeline_overlap.dart)
resolves a lane's blocks into slots — pure Dart like the folding model, so
the rules are unit- and property-tested — and `_TimelinePane` positions each
`BlockPosition` from its slot inside a `LayoutBuilder`, because the lane's
width is what turns columns and indents into pixels. Both lanes use it: a
plan edited by hand can overlap too.

- **Raised.** A block that starts a *peer window* or more after a block
  still running is raised one level above it: indented by `step5` from the
  left edge of the block it rises above — the leftmost column still running
  when the level opened, named by `TimelineBlockSlot.parentId`, never more
  than half that block's width — flush with the lane's right gutter, and
  built later in the `Stack` so it paints and hit-tests on top. Measuring
  from the parent rather than the lane edge is what keeps a right-hand peer's
  stripe when something rises above it alone. The block beneath keeps its
  stripe, its title row above the interruption, and its gutter beside it, all
  still tappable. Nested interruptions rise one level each; a block that
  starts after a raised block has ended drops back to the level below.
- **Peers.** Blocks that start within the same window cannot stack without
  one hiding the other's title, so they share the level side by side: columns
  ordered longest first, a `step2` gap between them, a column reused once its
  block has ended. Peers are judged against the level's first block, so a
  chain of near-starts cannot creep a level open indefinitely, and two blocks
  starting the same minute are peers whatever the window.
- **The window follows the zoom and the text size.** It is the readable
  block height (`minimumReadableBlockHeight`: one `bodySmall` line at the
  user's text scale, plus the card padding) in minutes at the current
  `pxPerMinute` — 28 minutes at default zoom, 51 zoomed all the way out, 9
  zoomed in, 48 at 2× text — so a cascade that no longer has room for a
  title becomes columns when the user pinches out or enlarges text.
- **The seam.** Fills are opaque, so a raised block draws a hairline in
  `background.level01` around itself (`DayBlock.raised`) to keep its edge
  against the fill it sits on; the redacted slab keeps the seam so lockdown
  still shows the day's layering. Floor blocks and peers draw none.
- **The stripe.** The category key down a block's left edge is a `step1`
  `ColoredBox` with no shape of its own, cut to the corner arc by the card's
  `ClipRRect` — the construction the agenda card and the live card use. It
  used to be a wider bar with its own rounded cap drawn over the card, which
  stuck out past the card's curved corners at both ends; a raised block's
  stripe sits inside its seam.

The layout changes where blocks sit, not what the lane counts: the
time-spent card's total still sums every recording, so an hour of two
overlapping sessions is two hours there.

## The docked day-view column (desktop shell)

The day timeline has one embed outside the `/calendar` tab:
`DayViewSidePanel`
([day_view_side_panel.dart](../../../lib/features/daily_os_next/ui/widgets/day_view_side_panel.dart))
is docked as the last child of the desktop shell's `Row` in
`AppScreen._buildDesktopLayout`, so today's planned-vs-recorded comparison sits
beside the tasks list while the Tasks tab is active. Facts that matter when
touching it:

- **It renders `DayTimeline` for one local day, its own selection** — fed by
  `currentDraftPlanProvider(day)` (falling back to `DraftPlan.emptyForDay`
  so tracked time shows even with no plan) and
  `dailyOsActualTimeBlocksProvider(day)`. It opens on today. Day navigation
  is `DailyOsDateStrip`
  ([daily_os_date_strip.dart](../../../lib/features/daily_os_next/ui/widgets/daily_os_date_strip.dart))
  — prev/next chevrons, a date label that opens the shared picker
  (`showDailyOsDayPicker`; long press returns to today) — in its `compact`
  form. The Day surface itself navigates with the masthead and week strip; the
  chevron strip is this column's, where a week of cells would not fit beside
  the timeline's buttons. The label reserves the width of the widest string its
  pattern can produce, measured with the real style and text scale, so the
  chevrons never move as days change. In compact form: a tighter label inset, weekday + month + day
  falling back to month + day, and no standalone Today button. The strip
  sits in the timeline toolbar's `toolbarLeading` slot, so stepping through
  days and the lane-format toggle share one row; the hide button takes
  `toolbarTrailing`. The selection is panel-local state, deliberately *not*
  `dailyOsNextSelectedDateProvider`: paging the column must not move the
  Daily OS tab. A midnight-rollover `Timer` advances the panel only while it
  is still on today (a day the user navigated to stays put), because unlike
  `DailyOsNextRoot` it lives as long as the app window. It passes no edit
  callbacks: the column is glanceable, editing stays on the Day surface.
- **Visibility and width persist in `PaneWidthController`** under
  `PANE_WIDTH_DAY_VIEW` / `PANE_WIDTH_DAY_VIEW_HIDDEN`, default **hidden**
  (the column is opt-in; a missing or unparseable flag reads as hidden, only
  a stored `false` shows it) at 380 px (clamped 300–800). Hidden state is a
  slim rail whose calendar button restores the panel — the toggle stays in
  the same corner in both states. The `ResizableDivider` sits on the panel's
  *leading* edge, so the shell inverts drag deltas before handing them to
  `updateDayViewPanelWidth`.
- **Gating:** the column (and its rail) exists only while the **Tasks tab is
  active** — beside the list where time is planned and tracked, and never
  redundantly next to the Daily OS surface itself — *and* the Daily OS
  feature flag is on (`NavService.isDailyOsPageEnabled`) *and*
  `dayViewColumnAllowance` (in `beamer_app.dart`) grants it room: a
  `kDayViewPanelMinWindowWidth` (1200 px) window gate, plus a clamp while
  a task detail is open — the tasks list + detail split prefers a
  `kDesktopBreakpoint`-wide region, so the column is clamped narrower to
  protect it, but never below its 300 px minimum. The column never yields
  above the window gate: it is opt-in, so the user's choice to show it
  outranks the split heuristic, and the rail (with the toggle that brings
  the panel up) must stay reachable on every window that can host it.
- **Lane behaviour follows the pane, not the window.** `DayTimeline` grew a
  `comparisonBreakpoint` parameter (default `kDesktopBreakpoint`); the panel
  passes `kDayViewSidePanelComparisonBreakpoint` (560) so a wide column shows
  the planned and actual lanes side by side while a narrow one falls back to
  the swipeable `PageView` — the same gesture as the Day surface, and it
  feeds the same one-shot `timelineGesturesLearned` preference.
- **A paged timeline with nothing planned opens on the recorded lane.** The
  planned lane is empty by construction then, and since the Day view is the
  default projection a phone would otherwise land on a blank page with the
  tracked time and events one swipe away. The *Plan | Actual* switch shows
  *Actual* selected then, and the swipe counts as learned only by travelling
  away from the lane the pager opened on — opening on the recorded lane is
  not a demonstration of the gesture. The choice is re-made when "nothing
  planned" flips under a live widget: the docked column hands the timeline
  `DraftPlan.emptyForDay` while `currentDraftPlanProvider` is still loading,
  so the pager opens on the recorded lane, and when the real plan resolves
  into the same `State` the pager jumps to the planned lane (and back, should
  a plan be emptied) — programmatically, so it is not counted as the swipe
  either.

## The Day timeline's chrome

The Day tab's timeline sits in the page's reading column, on the same `step5`
rail as the other tabs, and its lanes sit side by side down to
`kDayViewSidePanelComparisonBreakpoint`, as in the docked panel. Its toolbar
is its own row
([day_timeline_widgets.dart](../../../lib/features/daily_os_next/ui/widgets/day_timeline_widgets.dart)),
and its controls are dense design-system buttons with words: the lane format
("One lane" side by side, "Both lanes" when paged) and "Arrange", which is the
filled "Done" while arranging. Below a 340 pt toolbar they show their glyphs
alone, with the words as tooltip and semantics; "Done" keeps its word.

- **Side by side, the toolbar is the lanes' header**: "Plan" and "Actual" in
  subtitle1 over their own lanes, pinned while the day scrolls, with Arrange
  over the plan it changes and the lane format over Actual. A lane narrower
  than 200 pt at the text scale (a phone shown both lanes, or large text)
  takes the glyphs, and every header button shrinks to its lane rather than
  overflow it — "Done" keeping its word. A host that takes
  the toolbar's leading slot (the docked panel's date strip) gets the old
  in-lane names back.
- **Paged, on a phone, the lanes are named** "Plan" and "Actual" at the same
  tier, on the rows' text edge — the lane in view in high emphasis over a teal
  `step1` underline, as a selected tab is. The names follow the pager and a
  tap pages to the lane named (`MotionDurations.medium1`,
  `MotionCurves.standard`); where the row is a few points short they scale
  down rather than overflow. The next lane peeks in by `step3` only
  (`_horizontalPeekFraction` 0.96), clipped, so the lane in view keeps its
  width.
- **Hour marks read in the device's clock** (`formatTimelineHourLabel`: `1 PM`
  or `13`, the day's end `12 AM` or `24`), and the rail is as wide as puts
  the labels' edge on the rows' time column (`DayRowScaffold.timeColumnWidth`
  plus the row inset), so the page's times stand on one vertical. Folded
  ranges are `8 AM–6 PM` on an opaque raised pill.
- **Blocks.** Ranges write a shared period once (`1:00–2:30 PM`,
  `formatClockRange`). A planned block still to come reads at full strength
  and one already past recedes a step; drafted and committed blocks share the
  same dashed outline, since nothing signs a plan off. A block the planner
  drafted that nobody saved (`TimeBlock.unsaved`) is that outline alone, with
  no fill, stripe or pencil. A planned block's
  category stripe is full strength and its dashed outline is stronger on a
  light canvas (`timelinePlannedOutlineAlpha`). A block too short for its
  time on its own line leads with the time; a recording still running leads
  with "Now". The edit pencil is a quiet glyph whose target is the block's
  top-end corner, a tap target tall and stopping short of the agent's spark,
  which shows its reason on a tap. The target exists only where the block
  draws the pencil (`_showsTitleRow`, the same test its content tiers by), so
  a sliver or a peeking block keeps its own tap. Energy bands are a neutral wash.
- **The content scrolls `step10` past the last hour**, the room the agenda
  leaves too, so the last fold pill clears the footer's fade.
- **History.** Phase 5 moved the toggles into the briefing strip through a
  `DayTimelineController`; the strip then changed shape from tab to tab and
  the buttons read as the briefing's, so phase 8 deleted the controller.
- **Paint.** The now-line and its dot are `interactive.enabled`, and the time
  rides a teal `badgesPills` pill in `text.onInteractiveAlert`: position, not
  an alarm. Hour lines are `decorative.level01` hairlines; hour labels stay
  `text.lowEmphasis`, legible beside the blocks.

## The row grid

Every list on the page — the agenda, its folded run of finished items, "Today
so far" and the activity entries — sits on one grid, `DayRowScaffold`
([day_row_scaffold.dart](../../../lib/features/daily_os_next/ui/widgets/day_row_scaffold.dart)),
so times, marks and words start on the same vertical lines on every tab. A
row of work marks its category with the one `DayCategoryDot` — a `step2`
circle in the category's colour, named by its tooltip.

- **First line**: the time column — as wide as the widest time the device's
  clock writes and the "Now" that sits under a running row's time
  (`timeColumnWidth`), right-aligned, in `dayFigures` — a `step2` gutter, a
  mark slot one caption glyph wide, `step3`, the row's semibold name, and the
  trailing `DayRowTrailing`: the row's time figure and a chevron slot every
  row keeps, filled when the row opens something.
- **Below** (`below`): the row's meta, reason, status and actions, starting
  under the name and running under the trailing column, so only the first
  line gives up width to the figure. "Now" (`timeOverline`) sits level with
  it under the time.
- **One line for every name.** Every row keeps the time column, so the names
  of all groups start on one line. A row without a time of day puts something
  else there or leaves it empty: a due task its priority glyph (`timeMark`),
  a goal the share of its target.
- **One bar.** `DayRowTrailing(progress:)` draws a `DayProgressBar`, `step10`
  wide and `step2` tall, in the figure's place (goals) or under the figure
  (a task's budget), always ending on the figures' edge. The row says the same
  in words.
- **One meaning per column**: the mark is the state — the category dot (with
  the category's name as its tooltip), a status glyph, or the done check in
  the time's neutral ink, never green — and the trailing figure is always a
  time. The row under way (`active`) has a `step1` teal edge.
- Rows are at least `TapTargets.minimum` tall, inset by `cardPadding`
  (`step4` on a phone, `DayRowScaffold.inset`).
- **A phone stacks the row** (`DayRowScaffold.isStacked`; a narrow list on a wide
  window does above a text scale of 1.3). The mark, the time, "Now" and the trailing
  share a first line, and the name and `below` get the full width under it: the time
  column cost them about a quarter, and half at double text size. A row without a time
  has its figure in the time's place, and one with only a mark and a chevron stays on
  one line. Above 1.3 on a phone (`isCramped`) the summary card's Briefing button and
  a section's summary go under what they stand beside. The name of a
  row is never cut, at any size; only a recording's words in Activity and the index
  beside the map are previews.

Groups are named by `DaySectionHeader`
([day_section_header.dart](../../../lib/features/daily_os_next/ui/widgets/day_section_header.dart)),
one tier above the rows' names: a subtitle1 label and a baseline-aligned,
worded caption summary ("3 of 8 left", "2 waiting", "4 handled"). The
label starts on the card's left edge — the line the page's title and tabs
stand on, never between it and the rows' right-aligned times; the summary
ends short of the rows' inset and chevron slot (`DayRowTrailing.slotWidth`),
on the figures' edge, `step2` above its card.

The briefing, every tab's content and the footer share one reading column,
capped at `kDetailContentMaxWidth` and aligned to the start. Vertically: `step4`
from the header to the briefing, the review nudge hanging under it on the rows'
text edge, then `sectionGap` to the first section. The Agenda has its own
summary, which always scrolls with its rows (passed in as its `header`). On a
phone, Activity scrolls the briefing away with its rows too; the Day tab and a
desktop pin it, the Day tab in a dense form —
sentence, line and its planned/free captions, without the legend.

## The Agenda list

The groups come in one order on every day: Plan, Events, "Due and not
planned", Goals, "Time spent today". A task or an event the plan has is under
Plan only, done or not.

On macOS the list does not pull past its ends (`_NoOverscrollPhysics`): dragged
away from the header standing still above it, it looked like a pull to refresh.

Plan is a header ("N of M left") over one `DsRowsCard` of `DayAgendaRow`s
([day_agenda_row.dart](../../../lib/features/daily_os_next/ui/widgets/day_agenda_row.dart)),
keyed by item id.

- **The time column orders the list.** Each row leads with its item's first
  block start (dropped blocks hold no time); items are sorted by it, ties keep
  plan order, and items with no block sort last behind a dash.
- **The day's focus marks its rows, with no card of its own.**
  `dayFocusProvider`
  ([day_focus_provider.dart](../../../lib/features/daily_os_next/state/day_focus_provider.dart))
  reads it as the must-do (first item) of the day's `evening_plan:<dayId>`
  register — the type the retired evening planning wrote, already synced and
  merged — with its task as it stands now; it reloads on the planner's id
  (local writes announce it, synced ones carry it) and on task changes.
  Whether it may be seen is `dayFocusVisible`, decided synchronously by each
  consumer from the scope it watches now (the lockdown, and the `private`
  config flag, hidden until loaded) — never carried in the provider's
  value, which a reload keeps on screen after the scope changed. It is out
  of sight while its task is private and private entries are hidden, or
  while a lockdown does not allow its category. In sight, the plan row and
  the due row of its task (`watchDayFocusTaskId`) lead the line of what stands out with
  "Focus" in semibold `interactive.enabled` ink (`dayFocusLabel`), and the
  readout names it; nothing else repeats it. The page's ⋮ menu picks it
  ("Pick the day's focus", the block task picker, today and the days
  ahead; the save is bound before the picker opens) and clears it ("Clear
  the focus", while one is in sight). `setDayFocus` puts the task at the
  head of the register, keeping any further evening-plan items after it.
  Since the must-do is always the first item, clearing moves those further
  items to the register's `candidates`, so none is promoted to the focus and
  none is lost. The planner chat cannot set it yet.
- **Finished items at the head of the day fold.** Two or more leading done
  items (`AgendaView.foldDoneFrom`) become one `DayDoneFoldRow`
  ([day_done_fold_row.dart](../../../lib/features/daily_os_next/ui/widgets/day_done_fold_row.dart))
  — the first one's time, the check, "N items done", a fold arrow — that
  unfolds them in place.
- **The task's own words.** A linked row's name is the task's live title, and under
  it stands the task's own one-liner (`taskOneLinerProvider`), never cut, only while
  private entries show for a private task. Neither the plan's wording for the item nor
  why the planner placed it is shown
  ([ADR 0247](../../../docs/adr/0247-the-agenda-shows-a-tasks-own-one-liner.md)). What
  stands out follows on a line of its own: the minutes of the item's linked blocks,
  *Focus*, an event's status, *Overdue*. Nothing shares the name's line: at double
  text size a duration beside it left room for one letter.
- **States.** In progress: "Now" and the teal edge. Done: low-emphasis words
  struck through, the check as its mark, no one-liner.
- **No plan is one row** under the same header: "No plan yet for today." and
  a chevron that opens the day's planning chat.
- **What the day had due and the plan does not have.** `DayDueTasksSection`
  ([day_due_tasks_section.dart](../../../lib/features/daily_os_next/ui/widgets/day_due_tasks_section.dart))
  reads `dayDueTasksProvider(day)`
  ([day_due_tasks_provider.dart](../../../lib/features/daily_os_next/state/day_due_tasks_provider.dart)):
  every task due on that local day, from every category and of every status
  but rejected (`JournalDb.getTasksDueOnAnyStatus`). `groupDueTasks`
  ([day_due_tasks.dart](../../../lib/features/daily_os_next/logic/day_due_tasks.dart))
  splits them into not done and done, each highest priority first, ties by
  title; `DayOpenDoneGroup` (in `day_done_fold_row.dart`) shows them under
  one header, "Due and not planned" ("Due" without a plan), summed "N of M
  done", the open rows first and the done
  ones folded behind a `DayDoneFoldRow` until it is tapped (the fold is the
  group's state, kept through reloads). A row is the task's priority glyph in
  the time column, its category dot, its live title and a chevron that opens
  it; "Overdue" stands under the title in error ink on a day gone by while it
  is still not done. The plan's tasks (`plannedTaskIds`) are left out, and out
  of the tally. A future day shows what falls due on it. The
  provider reloads on any task change or private flip and keeps the shown
  rows meanwhile; with nothing due, the section is absent.
- **The day's events follow the plan.** `DayEventsSection`
  ([day_events_section.dart](../../../lib/features/daily_os_next/ui/widgets/day_events_section.dart))
  reads `dayEventsProvider(day)`
  ([day_events_provider.dart](../../../lib/features/daily_os_next/state/day_events_provider.dart)):
  every event that touches that local day (`JournalDb.getEventsBetween`), whatever its
  status, by start. Today they are followed by the events of the two days before that
  took place and are not completed
  ([events](../events.md#the-hero-is-the-interaction-surface)), so one left as it is
  is gone from the page after two days. A row has the start, the status as icon and word, the
  title and a chevron to the event's page; one that started on another day names the
  weekday. None are folded, as their status is what the group is there to say. The
  "N of M done" leaves out those that were called off. An event a block of the plan
  holds is left out: its row under Plan has the status icon in place of the category dot,
  the status in its meta line, and opens the event. With the Events feature off, or
  without events, the section is absent. It reloads on any event change, private flip
  or new day and keeps the shown rows meanwhile, but for private ones, which go at once.
- **Then the goals.** `DayGoalsSection`
  ([day_goals_section.dart](../../../lib/features/daily_os_next/ui/widgets/day_goals_section.dart))
  reads `dayGoalsProvider(day)`
  ([day_goals_provider.dart](../../../lib/features/daily_os_next/state/day_goals_provider.dart)):
  every active Goals-feature goal (lockdown hides those outside the locked
  categories), titled by its spec. A day up to today takes the goal's
  measured state from `goalAgentProgressViewForSpanProvider`, its span
  stretched to reach the day (at least seven), and the verdict recorded for
  it (`latestRatingsByDay`, keyed by UTC day); a day ahead has neither.
  `dayGoalAchieved`
  ([day_goals.dart](../../../lib/features/daily_os_next/logic/day_goals.dart))
  counts a "met" verdict, or without one a full or partial day — partial
  means the routine was kept while a window target is still building, so the
  day's part is done. The same `DayOpenDoneGroup` shows them under "Goals":
  open first, achieved folded, each by title; today the open ones that still
  need the user (`neededIds`) lead. A row is the Goals tab's focus
  glyph, the title, where it stands under it, and a chevron to the goal's
  page. A habit completion invalidates the progress views, which do not watch
  it themselves. Today the section waits until it was first read who needs the
  user, so no row shows and then moves; afterwards its rows and an opened fold
  stay while a goal is read again.
- **How far a goal is, where one number says it.** Today `dayGoalProgress`
  gives a goal with a single part its count and target: a habit's count over
  its week (or month), a summed or counted metric over its window, and of a
  daily average today's own value. The row shows the share, rounded down, the
  bar, and "1 of 3 this week"; under *What's left* "2 left this week". A daily
  habit counts its week but owes only today. A goal with several parts, a
  limit to stay below or a judged reading has none, and keeps its verdict or
  "done · target not met yet". The user's verdict on the day outranks the count
  in words.
- **Then the time spent, per task.** `DayTaskTotalsCard`
  ([day_task_totals_card.dart](../../../lib/features/daily_os_next/ui/widgets/day_task_totals_card.dart))
  sums the day's recorded sessions per task (`recordedTaskTotalsFor`), most
  first, under "Time spent today" and "N so far" ("Time spent" on another
  day). The day's minutes are the row's figure. Under the title, quieter, all
  the time ever spent on the task and, where it has an estimate, what is left
  of that budget (`taskProgressControllerProvider`), which a grey bar draws;
  past the estimate both turn to warning ink. A task without an estimate has
  no budget and no bar. Time recorded against no task (an event, a workout) is
  the last row, so the rows add up to the sum; the Activity tab lists every
  session. A task first shows once its whole time is read, so no
  row grows on screen.

## The Activity list

The Activity tab shares the Agenda's shape, in three groups a `sectionGap`
apart: **Needs you** (unsubmitted recordings and agent jobs, the ones ready to
use first, "N waiting"), the day's tracked time (`TimeSpentCard`), and
**Handled** ("N handled"). Each row leads with its words as its semibold name
— the transcript, a plan's label, or "Voice note" for a recording still being
transcribed — then the status caption: error ink for what needs the user,
high emphasis for a recording ready to use, medium emphasis otherwise; a wait
on the network keeps its warning ink to the glyph. The glyph says where the
row stands (error, offline, transcribing, else its kind). Below: on a phone,
three lines of transcript at most; the recording, the editable transcript,
Retry, Open setup and *Use* (secondary, so the footer's next step stays the
page's one filled action); *Delete* quiet at the row's end.

## The Map tab

`DayLogView` lists all that was recorded on the day, in the order it happened, with a map
that goes where the entries on the screen were made. Activity is about what the planner was
told; this is about what the day was.

- **What is in it** (`loadDayLog`): audio recordings, tracked time, photos and written
  notes that began on that day, under Morning, Afternoon (from 12:00) and Evening (from
  18:00). Tracked time comes before what was recorded while it ran, and its category's
  colour runs along all of that (`trackedDuring`). Private entries follow the private
  switch, and in a lockdown only its categories are there (`dayLogProvider`).
- **What was listened to is one row per sitting** (`sittingsOf`), which ends with more than
  30 minutes of silence or where the category changes, as a lockdown hides by category. The
  row unfolds its songs and episodes, and each leads to its page (`DayListens`). It has no
  place and does not say that one is missing.
- **Filters**: a chip per kind that the day has, with its count or its hours. None chosen
  shows all. The map has what the list has.
- **A place is never guessed.** It is the position saved with the entry itself. One without
  keeps its row, which says so, and is not on the map. A day or a filter without any
  position has no map.
- **A rough place is off the map on a day that has a precise one** (`withoutRoughPlaces`), or
  the map would fly to a town that was only looked up from the IP address. `accuracy` is a
  radius in metres: up to 100 is precise, more is rough. All of the day decides, whatever
  kinds are chosen. Without a precise place the rough ones stay. Null, zero or less is
  unknown, as of every imported photo: such a place stays too, but does not make others go.
  The entry keeps its row, its hour and what was saved with it (`DayLogEntry.savedPlace`), and
  says that its location is rough. `dayMapPreciseProvider` is the switch in the Daily OS
  settings, on unless turned off, kept on the device.
- **In view is half in view** (`_look`): at least half of the row, or half of the screen
  for a taller one, and on a phone not what is under the pinned map. It is measured from
  where the rows are after each frame that scrolled, inside the scroll view, whose end
  stretches the rows on some platforms.
- **There is one map** (`DayMap`), and all is on it. While the list is at its top it shows
  the whole day, over the [trail](../../architecture/shared-widgets.md#the-trail) through
  all places, with an arrowhead on what can be seen of each leg. *Whole day* and Escape
  bring that back and let go of a pick and of a map that was moved. The list stays where it is.
- **At each place stands what was recorded there** (`DayMapPlace`): a photo, a smaller one
  (`DayMapForm.thumb`) or only a time (`stay`), and how long the stay was, from the first
  entry to the end of the last, tracked time included. In the overview beside the list a
  photo has the task that was tracked there, or else its own words; a line in the colour of
  the category runs along the foot of any place with tracked time. `DayMapLayout` finds the
  side of each dot once per view (`DayMapArrangement`), for the least of the way covered
  and the most photos, so that nothing jumps while the map flies.
- **Beside the list the map goes from entry to entry** (`hasCard`), each as a card at its
  dot (`DayFlightEntry`) with the photo or the player and all the words. It leans to where
  it covers the least of the way, and never over the place before or after. An entry
  without a place has its card at the foot, with the times it lies between, and the map
  shows the leg between those two. The list is an index then: a click on a row shows the
  entry on the map, and a button that comes up under the pointer or the focus opens it.
- **On a phone there is no room for a card.** The list right below has all of the entry,
  and the map lights the places in view and says which entry of its place it is at. AM and
  PM are only on the first and the last place there, as the hours are right under it.
- **An entry can be picked** (`DayMapFocus.selected`): by its dot, on the hours, by a step
  to the one before or after, and beside the map by its row. All end in `_pick`, which marks
  the row and brings it into view, on a phone to the top. Rows are built as they scroll in and those between are of any height, so
  `_scrollTo` goes by screens until the row is there and then on until it stays put.
  Scrolling by hand lets go of the pick. So does the entry leaving the list.
- **A dot is as large as a finger, and may be several entries.** `DayMap` takes the nearest
  one within half a tap target. Where dots lie on each other a menu names the entries.
  A drag is never a pick: the tap recognizer loses to the one that moves the map.
- **The map can be moved** as [shared maps are](../../architecture/shared-widgets.md#scrolling-is-the-pages).
  From then on it is held (`isHeld`): what comes into view is lit, but the map stays, also
  while the day is read again. A pick, a scroll of the list, *Whole day* or another day
  let go of it.
- **The day flight** is the entry it is at (`DayMapFocus.current`): the one that was picked,
  else the first in view, else the last in view at the end of the list. `DayFlightControls`
  and the arrow keys step through all entries shown, also those without a place.
  `DayHourStrip` has them on the hours of the day: 8 to 20, and more where there was more. A
  dot is hollow without a place, a grey line is a stay as on the map, and a line under them
  is tracked time in the colour of its category. The strip names the entry under a pointer,
  also one that is on the map (`DayMap.pointed`). The hours stay without a map.
- **The entry it is at** opens in the logbook, `/journal/<id>`, tracked time too.
  *Remove location* asks first, says how many others of that day and place keep theirs, and
  then writes the entry without one (`JournalRepository.removeGeolocation`). Map, hours and
  list hold no copy: they are built from `dayLogProvider`, which reads the day again on
  every change of an entry.
- **Its camera** (`DayMapCamera`) is a spring that is limited in speed and in how fast that
  builds up, for the way and the zoom alike, so it sets off as softly as it arrives. It
  can be sent elsewhere at any moment without a jerk. It zooms out for a way that is long
  for the view. With animations off it is there at once.
- **On a phone** the map is a third of the height and stays pinned under the header once
  the briefing has gone up. From `kDayMapBesideMinWidth` it stands beside the list.
- **It can be hidden** with the button in its corner, from anywhere in the list, and
  brought back with *Show map* beside the filters. `dayMapShownProvider` keeps that on the
  device, for this tab and the tunnel's sheet of a day alike. A hidden map is not mounted,
  so it asks for no tiles, and until the choice has been read there is no map either.
- **Only this tab asks OpenStreetMap** for the tiles of where the day was
  ([what the server learns](../../architecture/shared-widgets.md#the-map-asks-openstreetmap)).
  The chosen tab is kept while the app runs, so with Map chosen every day that is opened
  asks for its own.

The [time tunnel](../time_tunnel.md) shows the same map in the sheet of a day, where it flies
nowhere and has the rough places too.

## Task-linked versus standalone

**Task-linked is the marked case on the Agenda; standalone is the unmarked
default.** A task-linked agenda row ends in a low-emphasis chevron, and the row
opens the task. Standalone items carry **no** marker — there is no
`StandaloneTag` in the codebase, and the absence of a chevron is what
identifies them; their title is click-to-edit. On the Day timeline neither kind
carries a badge: a linked block's title is read-only, a standalone one's is
click-to-edit.

Both projections resolve task identity through the lightweight
`liveTaskMetadataProvider`, which subscribes to task and category database
notifications, re-fetches the task plus its current category directly from
`JournalDb`, and **overlays the live title, category name and colour on the stored
day-plan snapshot**. A task rename, category reassignment, or category name/colour
edit therefore reaches the visible Agenda and timeline on the next frame. A block
that holds an event is resolved by the same provider, which adds the event's status.
While private entries are hidden, a private event is shown and spoken as *Private entry*
(`LiveTaskMetadata.hidden`), without the title and reason stored with its block; until an event is looked up it has no
name there. The planner's change card follows the same rule, the written briefing leaves such
an event out, and the block editor does not offer to unlink it, since an unlinked block shows
its stored title. A
missing task renders the localized missing-entry title while category metadata
falls back to the persisted snapshot.

## Editing

Standalone titles are click-to-edit through `EditableTitle` (pencil on hover,
Enter/blur saves, Esc cancels). Every editable planned block also carries an
explicit edit icon opening `DayBlockEditModal`, a responsive Wolt multi-page
editor built from design-system form sections, inputs, buttons and the shared
glass footer.

- **Standalone blocks** can change title, category and time atomically. The
  picker offers the strict `filterDayPlanCategories` universe, and
  the persistence boundary **revalidates that opt-in before writing**.
- **Linked blocks** hold a task or an event, never both (`TimeBlock.linkedId`,
  [ADR 0239](../../../docs/adr/0239-a-planned-block-can-hold-an-event.md)). Their
  title and category fields are read-only — the task or event is their source of
  truth — and the modal submits no identity fields for them. It offers *Open task*
  and *Unlink task*, or the same for the event; start and end stay editable, and
  moving the block does not move the event.
- **Block actions** (`DayBlockEditActions`) close the editor, then run on the
  Day page (`day_page_block_actions_part.dart`) through the day agent, backed by
  `DayAgentBlockActions`: *Remove from plan* (any non-calendar block; deletes it
  like an accepted "drop" change, with an Undo toast that restores the same
  block, held in `RealDayAgent` for the session), *Link to a task* (standalone
  non-buffer blocks; the open-task picker `showDayBlockTaskPicker`, behind
  `dayBlockTaskPickerProvider`; the task then supplies the title, and the
  category when it may be planned with), *Unlink task* or *Unlink event* (the
  block keeps the title), and *Create a task* (a new open task named after the
  block, in its category, estimated at its length, then linked; its toast offers
  *Open task*). With the Events feature on, a standalone block also offers *Link
  to an event* (`showDayBlockEventPicker`, behind `dayBlockEventPickerProvider`:
  the events within 90 days of the block, the nearest first) and *Create an
  event* (a `planned` event with the block's title, category, start and end,
  and its agent where the category assigns one). An entry that was made but
  could not be linked is said in a warning toast that opens it. Calendar blocks get none of these; buffers only *Remove*.
- The time subpage reuses the public `EntryDateTimeEditor` and modal sizing
  contract from time-recording entries.

The timeline toolbar's **Arrange** action expands folded regions and enables
direct manipulation on planned non-calendar blocks: drag the body to move, or the
top/bottom handles to resize. Preview motion is optimistic and snaps to
fifteen-minute increments within the plan day.

On desktop the footer carries **Plan** (only while the chat is
closed), which opens the [planning chat](#the-planning-chat), right-aligned in
an `OverflowBar`. When Daily OS has no inference route the footer is instead a
single primary `DesignSystemButton`, *Set up Daily OS*.

**On a phone there is no footer.** The same action sits on the shell's bottom
launcher row, beside the menu and the front-agent icons:
`dailyOsDockAction`
([daily_os_dock_action.dart](../../../lib/features/daily_os_next/ui/daily_os_dock_action.dart))
returns a worded `MobileNavDockAction` — *Plan*, which only flips
`dayPlannerChatOpenProvider`, or *Set up Daily OS* without an inference route.
The shell asks for it only while the calendar route shows the Day
(`calendarRouteShowsDay`), not on `/calendar/time`. The phone chat is pushed on
the **root** navigator, so it covers the shell's navigation as well as the day.

On a phone the Day summary is not pinned either: `DayTimeline.header` carries
it inside the timeline's own scroll, above the toolbar, so it scrolls away and
the timeline gets the screen. The header's measured extent (`_leadKey`) is
added when centring on now and kept fixed while pinching to zoom. On a wide
pane the summary stays pinned above the timeline.
When the timeline itself receives less height than its toolbar requires, the
toolbar yields and the scrollable timeline takes the available space.

![Editing](diagrams/ui-surfaces-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant UI as Day block / edit modal
  participant Page as DayPage
  participant Agent as DayAgentInterface
  participant Service as DayAgentPlanService
  participant Store as DayPlanEntity

  UI->>Page: title/category/range draft or snapped drag
  Page->>Agent: editBlock(plan, blockId, all fields)
  Agent->>Service: validate ownership, category, day bounds
  Service->>Store: persist one sorted plan update
  Store-->>Page: update notification
  Page-->>UI: refresh projection + Undo toast
  alt persistence rejects the edit
    Service-->>Page: error
    Page-->>UI: rollback preview + error toast
  end
```

</details>

Both the modal and the drag path persist through the **same atomic `editBlock`
contract**. A failed or cancelled gesture rolls back; a successful edit refreshes
the plan and shows a countdown Undo toast.

## The briefing strip

`DayBriefingStrip`
([day_briefing_strip.dart](../../../lib/features/daily_os_next/ui/widgets/day_briefing_strip.dart))
sits under the header on every tab but the Agenda and is the page's one agent
(`aiCard`) surface — the card fill with a trace of violet, inside the violet
outline — inset as the rows below it are.

- **One sentence, shared with her voice.** `composeDayHeadline` — the block
  count and what is next, named by its task's live title as its agenda row
  is — is how the spoken `composeDayBriefing` begins, so the strip and the
  companion never disagree. Both take the day's `DayTally`
  ([day_tally_provider.dart](../../../lib/features/daily_os_next/state/day_tally_provider.dart)),
  built from the same three providers the agenda shows: the sentence leads
  with the focus (or that it is done), says "your focus" when the next
  block is linked to the same task (by id, never by title) rather than
  naming it twice, and ends with the due tasks done
  and the goals met, each left out when the day has none. A tap after another block has become next reads
  that block's live title then (`readLiveTaskTitle`), rather than the one
  watched at the last build. The strip sets a timer for the next block's start
  and rewrites itself then. Without a plan the sentence is her invitation to
  check in.
- **One line for the day's load.** `DayCapacityBar`
  ([day_capacity_bar.dart](../../../lib/features/daily_os_next/ui/widgets/day_capacity_bar.dart))
  is a `step2`-tall line: one segment per category in its colour, each its
  share of the capacity, then a `step1` gap and the bare `decorative.level01`
  track that is free. Segments adding up to more than the capacity fill the
  bar scaled to their own total. Each segment's tooltip names its category
  and minutes, and the bar is one semantics node listing all of them.
- **One colour source.** The totals are computed on the blocks re-coloured by
  their task's live category, the hue the agenda dot and the timeline block
  wear, so a recategorised task is one colour everywhere.
- **Captions, honest about over.** The minutes planned and either what is free
  or, in `alert.error` ink, *N over*. Without a plan the bar is the recorded
  time by category (`recordedTotalsFor`) with *N tracked* and *N done*.
- **A legend names every colour**: each category's dot, name and minutes —
  the minutes a step stronger and never shortened, the entries wrapping
  rather than cutting a name. On a phone the largest two and "+N more" with
  their time; the bar folds that tail into one `decorative.level02` segment.
- **Her tap is a play button** at the sentence's end, shown while the
  companion can speak.
- **It never crowds out the day.** Pinned, the strip and the nudges under it
  take at most a third of the room between header and footer, scrolling
  within it on a short screen at large text.

## Colour discipline

One table governs the page's colour: teal (`interactive.enabled`) only for the
selected day and tab, the now-line, the in-progress edge, the mic and the one
primary button; violet (`aiCard`) only for the briefing strip, the agent's
reasons and the knowledge sparkle; a category's hue only on its dot, its bar
segment and its block fills, never on text; the done check in the time's
neutral ink, so green never reads as a category; `alert.error`/`alert.warning`
for over-capacity, overdue, a stalled step, a network wait's glyph and the
setup nudge;
everything else is `text.*` emphasis and `decorative.*` hairlines. The strip's
fill is all but neutral in both themes; its violet is the outline.
`day_page_palette_test.dart` renders every
tab in both themes and fails on any colour painted outside that table —
including category hues on text — so a stray link blue cannot creep back.

## Typography

Daily OS follows the calm system through the design-system helpers:
`calmEyebrowStyle` (11/600/0.04em) for every overline, `calmPageTitleStyle`
(23/600) for page titles, `calmDisplayStyle` (26/600) for display
headlines, and `calmGreetingStyle` (12/500) for quiet helper lines.

**No Daily OS surface uses the legacy 12/700/+8-tracking overline token
directly**, and no overline, badge or eyebrow is set in capitals: every one is
stored in sentence case in the catalogs and shown as written, with no
`toUpperCase` in between.
[daily_os_sentence_case_test.dart](../../../test/l10n/daily_os_sentence_case_test.dart)
fails on any `dailyOs*` catalog value carrying a fully capitalised word.

# No sign-off

**Nothing signs a day off** ([ADR 0184](../../../docs/adr/0184-a-day-plan-needs-no-sign-off.md)).
There is no *Looks good* and no *Wrap up*: the user's say over a day is the
chat. Without a plan the chat drafts one, whatever the day. A plan for a
day still ahead is redrafted; once its day has begun the plan is live
(`planLive`) and the chat proposes changes to it. Either waits on one card until
the user saves it ([ADR 0231](../../../docs/adr/0231-a-drafted-day-waits-for-save.md)). `checkDraft` checks liveness again when a draft is written: a wake
that crosses midnight has its redraft refused, with the instruction to use
`propose_plan_diff` — nothing forces the proposal (see
[planning chat](planning-chat.md)). A plan stored as
`committed` before the change keeps its status and is live even for a future
day. The rule binds the chat only: the user's own block edits and Arrange
apply directly, as before. How the day went is told in the
same chat and kept with `write_day_summary`; there is no Shutdown page.

# The onboarding walkthrough

A first-time user lands on a real but unexplained empty `DayPage`. The
walkthrough was built to teach the check-in ritual in place, with a spotlight
over the empty Day's call to action and coach strips inside the planning
modal. **Both of those surfaces were removed with the ritual** (ADR 0181); what
remains is the substrate that decides whether and when to run a walkthrough,
waiting to be pointed at the planning chat.

**Status: dark launch, nothing on screen.** The walkthrough config flag seeds
**off**, and candidate eligibility also requires the separate
`enable_daily_os_page` flag. Both are watched streams, so changing
either toggle re-evaluates the eligibility provider without a restart. An armed
session shows nothing and records no *Shown* event, because the widget that
recorded it is gone.

| Piece | Role |
|-------|------|
| `isDailyOsOnboardingEligible` | Pure candidate-eligibility predicate over already-resolved inputs — fully unit-testable across every branch |
| `shouldAutoShowDailyOsOnboardingProvider` | Read-only async check resolving the predicate's inputs |
| `dailyOsOnboardingProviderReadyProvider` + `hasResolvableDailyOsPlannerThinkingRoute` | The readiness seam: waits for agent initialization so the default template/version are seeded, then resolves **the exact thinking route a drafting wake would use** — read-only, never creating the planner. Its own library because both this gate and the independent Welcome backfill consume it |
| `DailyOsOnboardingCadence` | `recordShown()` / `markCompleted()`, persisted under a private `SettingsDb` key prefix (four shows within fourteen days) |
| `AgentRepository.countEntitiesByType` | The "has a plan ever existed" query. Deliberately **includes soft-deleted tombstones** and counts across planner identities, so a returning user who deleted their only plan is not mistaken for a new user |
| Daily OS event vocabulary | Six `dailyOs*` events reuse the shared metrics DB but are excluded from `OnboardingFunnelState`, so they never shift the general FTUE metrics |
| `DailyOsOnboardingSession` / `…SessionController` | Stable id, target date, tips-visible state, and exactly-once guards for stage and skip events |

The whole substrate is built so that **for a normal user every piece collapses to
nothing** — the walkthrough adds no widget, no query and no metric when no session
is active.
