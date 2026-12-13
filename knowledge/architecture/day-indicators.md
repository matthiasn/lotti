---
type: Architecture
title: Day indicators — the shared day-mark model and cells
description: One model (DayMark, DayMarkState, DayVerdict) and one component set (one square per window size with its outcome glyph or weekday inside, the strip, the track geometry) that both goals and habits draw their per-day squares with, so a day looks the same wherever it is judged.
resource: ../../lib/widgets/day_indicators
tags: [day-indicators, habits, goals, design-system, accessibility]
status: draft
generated: { by: claude-code/fable-5, at: 2026-08-30T12:00:00Z }
stale_after: 2027-02-28
sources:
  - id: src
    resource: ../../lib/widgets/day_indicators
    title: Day indicators package source
    last_modified: 2026-08-30
  - id: goal-adapter
    resource: ../../lib/features/goals/ui/goal_day_marks.dart
    title: goalDayMarks — the goal side's adapter
    last_modified: 2026-08-29
  - id: habit-card
    resource: ../../lib/features/habits/ui/widgets/habit_completion_card.dart
    title: HabitCompletionCard — the habit side's consumer
    last_modified: 2026-08-29
  - id: goal-card
    resource: ../../lib/features/goals/ui/goal_progress_card.dart
    title: GoalProgressCard — the tappable habit-day cells and the metric bars
    last_modified: 2026-08-29
---

`lib/widgets/day_indicators/` exists because a goal's habit dimension and a
habit's own history strip are **two views of the same day**, and for a while
they drew it two ways — different fills, different corner radii, one with a
today ring and one without. The package draws the square the habits design
handover specifies — an `--interactive` square at radius 3 in a 3px-gap row,
rendered at `radii.xs` and `spacing.step2` — larger than the handover's 11px
so a two-letter weekday sits inside it (`IconSizes.m` on a phone, one
`spacing.step1` more on a desktop window; `daySquareSize`), and both features
consume it. It imports neither `features/goals` nor `features/habits`; each
feature adapts its own state into the shared model.

# The model

![The model](diagrams/day-indicators-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
classDiagram
  %% draw: {"focal":["DayMark"]}
  class DayMark {
    DateTime? day
    DayMarkState state
    DayVerdict? verdict
    DayVerdictProvenance? verdictProvenance
    bool successful
  }
  class DayMarkState {
    <<enumeration>>
    none
    partial
    full
    skipped
    missed
  }
  class DayVerdict {
    <<enumeration>>
    met
    improving
    mixed
    missed
  }
  class DayVerdictProvenance {
    <<enumeration>>
    ratedByUser
    suggestedAndAccepted
  }
  DayMark --> DayMarkState
  DayMark --> DayVerdict
  DayMark --> DayVerdictProvenance
```

</details>

- **`DayMarkState` is what the app measured.** `full` means the requirement
  held as of that day; `partial` means the routine was kept while a window
  target was still building (a wash of the kept fill); `skipped` and
  `missed` are recorded habit outcomes. They use the neutral level-02 outcome
  fill inside a level-03 hairline: a skipped day carries an orange warning
  dash and a missed day a red error cross, leaving only an untouched level-03
  day to carry its weekday.
- **`DayVerdict` is the user's ruling**, and a recorded verdict outranks the
  measurement wherever both are shown. The enum is persisted by `name` in
  goal assessment records (see [goals](../features/goals.md)), so the names
  are frozen even though the type moved here.
- **`day` is nullable** only for undated figures — a loading placeholder or a
  streak chain, whose squares stand for a count of days. A tappable strip
  asserts that every mark is dated, because a tap must resolve to a day.
- **`isToday` marks the open day, not a ring.** An empty, unjudged today
  (`DayMark.pending`) draws as the dashed unresolved outline — the same
  encoding a loading placeholder uses — so an alive streak never ends on the
  grey of a missed day; a kept or judged today is an ordinary square. The
  tooltip names the date; the square itself says its weekday
  (`dayMarkSquareContent`) until it has an outcome to show instead.

# The component set

| Piece | File | Role |
| --- | --- | --- |
| Fills, labels, the verdict scheme | `day_mark_styles.dart` | The ONE mapping from state/verdict to token colors. `dayVerdictGlyph` is drawn inside a judged square and in the reflections history alike; `dayVerdictSurfaceInk` serves the history and the reflect button. |
| `DayTrack`, `dayTrackMetrics`, `fitOrScrollDayTrack`, `LinkedDayTrackScroller` | `day_track.dart` | Column geometry shared by every day row on a page — one square plus `step2` — and the fit-or-pan policy. |
| `daySquareSize`, `dayMarkSquareContent`, `DayMarkCell`, `PlaceholderDayCell` | `day_mark_cell.dart` | One square per window size, saying one thing inside itself: the outcome's glyph, or the two-letter weekday while there is none. Read-only by default; with `onTap` it becomes a labelled button whose hit slot clears the touch floor while the square keeps its size. |
| `DayMarkStrip` | `day_mark_strip.dart` | A row of squares on the shared track with one semantic summary, and — with `streak` — the handover's flame and count after the last square. |

![The component set](diagrams/day-indicators-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["M"]}
  GV["GoalProgressView.compactWindow<br/>+ latestRatingsByDay"] --> GA["goalDayMarks()"]
  HR["List&lt;HabitResult&gt;<br/>(dashboard range)"] --> HA["habitCompletionDayMarkState()"]
  HS["HabitsState.*ByDay<br/>(habits page, last 7 or 14 of days)"] --> HM["habitHistoryMarks()"]
  GA --> M["List&lt;DayMark&gt;"]
  HA --> M
  HM --> M
  SC["currentStreak"] --> S
  M --> S["DayMarkStrip"]
  S --> C["DayMarkCell ×N"]
  C --> ST["day_mark_styles"]
  P["_ProgressDayCell<br/>(goal detail, tappable outcome menu)"] --> ST
```

</details>

# Invariants

- **Three fills for a measured day.** A kept day is `interactive.enabled` —
  the handover's `--interactive` square — a partial day its `muted` wash, and
  an untouched day `background.level03`; recorded skip and miss outcomes use
  `background.level02`, framed by a `background.level03` hairline so the
  rounded container remains visible on dark cards. No alert hue on a habit
  square's FILL: a struggling habit is never a wall of red or orange; only the
  outcome glyph wears it.
- **A square says one thing inside itself, with no external caption.** A
  judged day draws its verdict's glyph; a kept day (partial included) the tick,
  a skip an orange dash (`alert.warning.defaultColor`), and a recorded miss
  a red cross (`alert.error.defaultColor`). Those saturated ramp steps clear
  the 3:1 graphical floor on the quieter `level02` fill in both themes. The
  fill stays neutral while the glyph tells
  both recorded non-success outcomes from an empty day; an empty dated day
  carries its weekday — the first two characters of the
  locale's abbreviation (`dayMarkWeekdayLabel`: `Tu Th Sa Su`, `Di Do Sa
  So`), quiet on the fill. No
  ring, no dot, no caption row above the track. The full date, the outcome's
  name and the ages-out fact live in the `DsTooltip` and the semantics of
  every dated square.
- **Verdict hues are the goal-assessment layer's.** The whole-goal strip and
  the goal detail's habit rows paint a recorded verdict in its own hue — met
  in the same interactive green a kept day wears, so a card is a baseline
  plus judgements rather than two greens; the habit dashboard strip and the
  habits page rows show measured outcomes only.
- **Read-only strips publish one semantics node** (the successful-day count,
  or the streak length, plus any verdicts); tappable strips publish one
  button per day, each naming its date and outcome.
- **A verdict outranks a state** for the fill and the success tally.
- **One pitch per page.** Anything that draws days on a goal detail page —
  the whole-goal strip, the habit squares, the metric bars, the page chrome —
  sizes its columns with `dayTrackMetrics` so a date lines up down the page.

# Gotchas

- `_ProgressDayCell` in `goal_progress_card.dart` is not a `DayMarkCell`: it
  hosts the outcome menu and the saving spinner. It draws the same
  `daySquareSize` square with the shared styles, the shared state enum and
  `dayMarkSquareContent`, so its squares still match; only its interaction
  shell is its own. The ages-out fact it used to draw as an outline is a
  tooltip line now.
- A tappable track is `TapTargets.minimum` tall with the square centred in
  it, so the cards drop the `step1` they put above a read-only track — the
  slot brings its own air.
- The habits page rows and the dashboard card pass `HabitActionRow.history`
  (a `List<DayMark>`) plus `currentStreak`; the row renders one tappable
  `DayMarkStrip(streak:)`, and a tap on a square opens the completion sheet
  for THAT day (`HabitCompletionSheet.show(dateString:)`), never for today.
  Every history span ends today — the page state's by construction, the
  dashboard's by its range — so no square ever stands for a day that has
  not happened.
  The pages slice `habitHistoryDays(context)` days off the state — seven on
  a phone, fourteen on a desktop window. There is no separate streak chain.
- The habit dashboard strip used to drop its oldest days to fit; it now pans
  like every other track. There is no `LinkedScrollGroup` on a dashboard, so
  each card pans alone.
- The strip's semantics strings are still the `goalProgress*` l10n keys. They
  read generically ("3 successful days in the trailing seven-day window") and
  renaming them would touch every catalogue for no user-visible change.

# Verdicts reach the habit side

A verdict is always a goal's: `GoalAssessmentRecord.dimensionRatings` files
the user's per-dimension ruling under the goal's criterion id. Habits reach
those rulings through `lib/features/goals/state/goal_habit_watchers.dart`,
behind the habits-owned `habitReflectionsProvider` slot that the composition
root fills with `goalHabitReflections`:

- `goalsWatchingHabitProvider(habitId)` — the active goals whose current spec
  names the habit, each with the criterion id the habit is filed under. It
  feeds the completion sheet's reflect actions; the habit strips themselves
  do not paint verdicts.
- `latestDimensionRatingsByDay` in `goal_assessment_state.dart` is the
  per-dimension sibling of `latestRatingsByDay`, and what the goal detail
  page feeds its own habit cells.

![Verdicts reach the habit side](diagrams/day-indicators-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  A["GoalAssessmentRecord.dimensionRatings[criterionId]"] --> D["latestDimensionRatingsByDay"]
  D --> P["_ProgressDayCell(verdict:)<br/>goal detail habit card"]
  W["goalsWatchingHabitProvider(habitId)"] --> G["goalHabitReflections<br/>(habitReflectionsProvider)"]
  G --> S["HabitCompletionSheet<br/>Reflect on this day in ‹goal›"]
  S --> R["showGoalDayAssessmentSheet(day: the sheet's day)"]
```

</details>

The habit sheet is the reflect doorway on the habit side because it already
knows the day: reflecting on a backfilled day judges that day, not today. The
reflection sheet itself stays the goal's — it needs the goal's spec, progress
view and history — so the habit only contributes the day.

# There is no key

The squares carry their own meaning — success, skip, miss or empty, at a glance
— and every dated square answers hover or long-press with its day and its
outcome or verdict. A static key was tried twice — an eleven-entry wrap under
a dashboard, then a present-states-only line under the goal's habit squares —
and a design-review panel rated both as more legend than data. Do not
reintroduce one; if a mark needs explaining, give the mark a better cue or a
better tooltip.

# Cell sizing is a decision, not a gap

Cells never size proportionally to a value or a count, and they never
shrink or grow: every day track sizes its columns from `dayTrackMetrics` —
one square, `step2` of air, widened only when scaled text needs the metric
bars' weekday axis — and a span that does not fit its width pans. A proportional cell (wider for a longer window, taller
for a bigger number) was considered in the 2026-08-15 audit and rejected: a
date has to line up down the page across strips, habit squares and metric
bars, which one grid guarantees and per-cell sizing cannot. Longer spans are
handled the same way — the habits chart offers 14/30/90 days, the goal detail
page keys every track to its shared range, and a dashboard strip follows the
dashboard's range — never by a differently-shaped cell.
