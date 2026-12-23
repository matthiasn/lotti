---
type: Feature Module
title: Habits
description: Two record streams reconciled into "what should the user see now" — three read models, one settled completion per habit/day (the person's entry first, then last write wins), and a data model more ambitious than its editing surface.
resource: ../../lib/features/habits
tags: [habits, derivation, streaks, heatmap]
status: stable
generated: { by: codex/gpt-6, at: 2026-12-13T20:41:19Z }
stale_after: 2027-04-03
sources:
  - id: src
    resource: ../../lib/features/habits
    title: Habits feature source
    last_modified: 2026-12-13
  - id: definitions
    resource: ../../lib/classes/entity_definitions.dart
    title: HabitDefinition
    last_modified: 2026-08-30
---

Habits sit on top of **two different records**: `HabitDefinition`, describing the
recurring thing, and `HabitCompletionEntry` — a `JournalEntity` variant wrapping
`HabitCompletionData` — recording what happened on a concrete day.

**Most of the feature exists to reconcile those two streams into "what should the
user see right now?"** That is why the code is far more about derivation than
CRUD.

# Three read models, on purpose

![Three read models, on purpose](diagrams/habits-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Ctrl"]}
  Defs["HabitDefinition stream"] --> Ctrl["HabitsController"]
  Range["Completion range fetch"] --> Ctrl
  Updates["UpdateNotifications"] --> Ctrl
  Nav["NavService index stream"] --> Ctrl

  Ctrl --> Page["HabitsTabPage"]
  Page --> Sections["Section headers + HabitActionRow rows"]
  Page --> HeatCard["HabitHeatmapCard"]
  Page --> ChartCard["HabitsChartCard"]

  HeatCard --> HeatCtl["HabitHeatmapController"]
  HeatCtl --> HeatFetch["Deep-history range fetch"]
  HeatCtl --> FilterListen["listens HabitsController.selectedCategoryIds"]

  SettingsPage["HabitEditorPage"] --> SettingsCtl["HabitSettingsController(habitId)"]
  SettingsCtl --> Repo["HabitsRepository"]
  SettingsCtl --> Persist["PersistenceLogic.upsertEntityDefinition"]
  Persist --> Notifications["NotificationService.scheduleHabitNotification"]
```

</details>

| Controller | Owns |
|------------|------|
| `HabitsController` | The whole tab-level query model — buckets, summary, chart, streaks |
| `HabitHeatmapController` | The combined consistency heatmap over a multi-year range |
| `HabitCompletionController` | One **dashboard** habit card's history strip for a date range |

That split keeps tab state coherent without turning every card refresh into a
full-page recomputation, and **keeps the heatmap's deep fetch off the tab's
completion hot path**.

# One settled completion per habit/day

Completion is **append-style journal data, not a mutable field on the
definition** — a user can record the same habit/day more than once.

![One settled completion per habit/day](diagrams/habits-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Resolve"]}
  Raw["Completion rows<br/>same habit + same day"] --> Resolve["latestHabitCompletionsByDay"]
  Resolve --> Latest["One effective row<br/>per habit/day"]
  Latest --> TabState["HabitsController maps"]
  Latest --> CardStrip["HabitCompletionController strip"]
```

</details>

The durable contract settles each `(habitId, dateFrom.ymd)` to one row: **a
person's own entry outranks an automatic one, and within each the newest
metadata write wins** (`compareHabitCompletionPrecedence`; the id breaks the
last tie, so the order is total and every replica settles alike). The source
rank is what keeps "manual beats auto" true across devices: the engine only
fills a day it sees empty, but a skip recorded on another device may still be
in flight, and pure recency let the later automatic success replace it
everywhere once it synced. The model and its counterexample are
`specs/tla/HabitDaySettlement.tla`; the definitions are in
[success semantics](../architecture/success-semantics.md).

`getHabitCompletionRecordsInRange` picks each day's winner with the same
comparator (`compareHabitCompletionPrecedenceKeys` over the fields it
projects), so the heatmap and the collapse cannot disagree. Write recency is
the instant `updatedAt` names (`editInstant`), not its wall clock: an edit
stamped 10:00 in Berlin is earlier than one stamped 09:30 in UTC. A window
in SQL used to rank whole-second columns and group by the column's day, and
settled two edits within one second, or two recorded days that fall on one
local day after a zone change, differently from every other reader.

The goal-details quick picker uses that contract to clear a day without
deleting history: it appends a newer `HabitCompletionEntry` whose nullable
`completionType` is empty. The goal signal reader treats that latest empty
outcome as no goal-day entry. The habits tab retains its older legacy-null
semantics described below; clearing from the goal surface does not redefine
statistics or streak policy.

**That resolver is deliberately pure**, covered by both example tests and Glados
properties. It protects the tab maps, streak inputs, card strips, repository reads
and direct `JournalDb` reads from **database row-order differences** when multiple
writes share the same effective day.

# Completions are read as a narrow projection

Both the tab controller and the heatmap read completions through
`JournalDb.getHabitCompletionRecordsInRange`, which returns
`HabitCompletionRecord` with `habitId`, `dateFrom`, `writtenAt`, `completionType`,
`source` and `autoCompleteReason`. The recorded wall clock (`dateFrom`) places
the outcome on its calendar day. The winning edit instant (`writtenAt`) lets
[Goals](goals.md) compare that outcome with the agent's report.

Reading whole entities averaged **636 ms** in the 2026-06/07 slow-query logs
while the SQL itself measures ~29 ms on a comparable 10,000-row / 1,460-result
set. The gap is ~20 columns per row — including the fat `serialized` JSON blob —
crossing the isolate port, which the interceptor measures because it wraps the
executor on the calling side. Decoding those blobs into `JournalEntity` then
costs the *calling* isolate more work again, outside that measurement.

An unrecognised `completionType` decodes to `null` rather than throwing, so one
completion type synced from a newer peer cannot take out the whole heatmap.

**`null` is not a synonym for success.** It is the value legacy entries already
carry, and consumers treat it as *recorded, but not successful*: it counts in
`allByDay` and the heatmap denominator, while staying out of streaks,
`successfulByDay`, `successfulToday` and the heatmap's success numerator. So an
unknown type closes the habit for that day without contributing to either its
success rate or its streak.

# What the tab controller derives

From active definitions plus completions in range: `completedToday`,
`successfulToday`, `openHabits`, `openNow`, `pendingLater`, `completed`,
`successfulByDay`, `skippedByDay`, `failedByDay`, `allByDay`,
`shortStreakCount` (trailing 3 days), `longStreakCount` (trailing 7 days), plus
chart labels and `minY`.

**Streaks require success on every day in the window.**
`countHabitsWithStreak` counts habits whose explicit success-day set covers
*every* day — a skip, failure, legacy `null`, or missing day disqualifies it.
The deep-history current streak follows the same rule, except an open current
day leaves yesterday's run visible until today resolves. A
[medicine](#a-medicine) counts in none of them. Manual and
auto-completions are both ordinary `success` records and maintain the streak.

**The controller filters to `habit.active == true` immediately.** Archived habits
still exist in settings and storage, but the main tab derives only from active
definitions.

**A habit with a `cue` is a goal's promise and is left out too**
([goals](goals.md#the-promise), ADR 0195). It has no schedule to be due or
missed against, so `HabitsController` and `HabitHeatmapController` drop it
before deriving anything: no list, count, streak, chart or heatmap row.

## Completion refresh lifecycle

Completion notifications debounce the database query itself by 200 ms. Initial
load, tab activation, explicit midnight refresh, and range changes refresh
immediately. One read runs at a time; requests arriving during that read share
one trailing read with the latest range, even if the earlier attempt fails.
Without a queued request, a failed read propagates its error and releases the
drain for a later refresh. All callers wait for that drain, and a
superseded result never replaces the displayed completion data. Definitions and
filters can still recompute using the last successful data while a read runs.
The update subscription starts before the first query so notifications during
initial loading are retained. Disposal cancels the debounce timer and advances
the generation; a late read cannot publish into a replacement computation.

![Completion refresh lifecycle](diagrams/habits-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Reading"]}
  [*] --> Idle
  Idle --> Debouncing: completion notification
  Debouncing --> Debouncing: another notification resets timer
  Debouncing --> Reading: 200 ms elapsed or explicit refresh
  Idle --> Reading: initial load or explicit refresh
  Reading --> ReadingAgain: refresh requested
  ReadingAgain --> ReadingAgain: further requests coalesce
  ReadingAgain --> Reading: read finishes, fetch latest range
  Reading --> Idle: publish result or propagate error
  ReadingAgain --> Reading: failed read, fetch queued request
  Idle --> Disposed: dispose
  Debouncing --> Disposed: cancel timer
  Reading --> Disposed: discard late result
  ReadingAgain --> Disposed: discard late result
  Disposed --> [*]
```

</details>

The range query extracts the fields for display and settlement in SQL.
Dart selects the winner for each habit and recorded day using the comparator
above. The original synthetic benchmark and its reproduction are in [habit refresh costs](../../docs/perf/2026-09-05-habit-refreshes.md).

# The editor lives on the habits page

`HabitEditorPage` (`ui/pages/habit_editor_page.dart`) is where a definition is
written — reached from the tab's FAB (`/habits/create`), a press-and-hold on a
row body or the completion sheet's pencil (`/habits/edit/:habitId`), and still
from Settings › Habits, whose `by_id` / `create` routes mount the same page
with `returnPath: '/settings/habits'`. Creating is a two-step wizard (name and
description with example pills, then "how do we know it's done?"); editing is
one flat page with the same sections plus Favorite / Private / Active and
Delete.

How it is reached depends on the window. `openHabitEditor`
(`ui/pages/habit_editor_launcher.dart`) is the one doorway the FAB, the row
long-press and the sheet's pencil use: on a phone it beams to the route above;
on desktop (`isDesktopLayout`) it opens the same page **embedded in a
right-anchored side panel** (`SizedWoltSideSheetType` at
`kHabitEditorPanelWidth`, 800px, pushed on the root navigator) over the list,
with a scrim — a form the user closes in a moment should not navigate them
away from the list. Embedded (`HabitEditorPage.onClose`) the page renders no
scaffold or app bar; it takes the panel's height with the form scrolling in
the middle only when the window is shorter than it and the action row pinned
at the foot under a hairline; back, save and delete close the panel, and the
wizard's signals step carries its own *Back*.

On mobile, the `/habits/create` and `/habits/edit/:habitId` routes are terminal
editor surfaces: the app shell keeps its navigation bar mounted for the exit
animation but slides it fully off-screen, so the editor's pinned Continue or
Save action owns the bottom edge. Returning to `/habits` restores the bar.

The panel's layout came out of a design-review-panel loop (baseline 5.0 →
7.2). On the edit path at desktop widths the form is two columns weighted
3:2 (`habit-editor-columns`): the habit's story on the left — name,
description, the "How do we know it's done?" section and its signals card,
whose last row is the *Notify on auto-completion* switch (shown only once a
signal exists) — and the administrative column on the right: Settings (with
*Show from* / *Show alert at* paired on one row), Options, then a
danger-styled Delete. The create wizard stays a single column on both steps;
a short signals card and Settings alone are not two columns' worth. All
three sections share `SettingsFormSection`'s title grammar, the signals card
the settings cards' bordered recipe, the measurable rule's unit rides inline
beside its number, and the rule controls align to the row title's edge.
Deep links and Settings › Habits still mount the full route on any width.

The definition itself stays in `HabitSettingsController` (`FormBuilder` for
name, description and the three switches; setters for category, dates, the
rule and `autoCompleteNotify`). The page owns only the signal card's form:

![The editor lives on the habits page](diagrams/habits-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Rule"]}
  Rule["HabitDefinition.autoCompleteRule"] -- fromRule --> Form["HabitSignalsForm<br/>rows + composite"]
  Form -- every change: toRule --> Set["controller.setAutoCompleteRule"]
  Set --> Save["onSavePressed → PersistenceLogic"]
  Card["HabitSignalCard"] --> Form
  Picker["HabitSignalPicker<br/>measurables · health config · imported workout types"] --> Card
  Composite["HabitCompositePicker<br/>any / all / at least N"] --> Card
```

</details>

`HabitFormMapping` is the lossless bridge for the trees the card can show —
a leaf, or one `and` / `or` / `multiple` over measurable, health and workout
leaves. Anything else is read as faithfully as the card can show it (nested
composites flatten under the root, a two-bounded leaf keeps its minimum,
`habit` leaves are dropped because the card does not offer "another habit")
and rewritten to what the card shows on save. The property test pins
form → rule → form to the normalised form.

Each row's rule is a segmented mode — *Any entry / Total ≥ / Total ≤* for a
measurable, *Any reading / Daily ≥ / Daily ≤* for a health type, *Any
workout / Duration ≥ / Distance ≥ / Energy ≥* for a workout — with a
threshold in the signal's unit. A bounded row also chooses the value the bound
uses: *Today*, *7-day average*, or *Either*. The rolling average ends on the
day being evaluated and shares the signals package's averaging primitive with
the goal chart/detail computation. *Any entry* and the unbounded workout mode
remain presence checks for the evaluated day, regardless of the stored basis.
Steps default to *Daily ≥ 6,000*; everything else defaults to the record-based
"any" mode. Existing rules without a stored basis decode as *Today*. If a
measurable definition is later changed from numeric to choice, evaluation
normalizes any older stored minimum or maximum away recursively before reading
the signal. The choice's occurrence marker therefore keeps the same "any
entry" semantics immediately, even before the habit is opened and saved again.

# The data model is more ambitious than the schedule surface

The model supports `daily`, `weekly` and `monthly` schedules, but the UI is
effectively daily-first:

- New habits are created with `HabitSchedule.daily(requiredCompletions: 1)`.
- The editor exposes only `showFrom` and `alertAtTime`, for daily habits.
- `showHabit()` checks only the daily `showFrom` time when deciding between
  `openNow` and `pendingLater`.

This is stated plainly rather than pretending the weekly/monthly UI exists.

The same is true of the signal side. `HabitDefinition.autoCompleteRule` — the
`AutoCompleteRule` tree of measurable / health / workout leaves under
`and` / `or` / `multiple` — is the habit ↔ signal association: edited by the
signal card (below) and evaluated by the engine. Its decision rules, and what is
proven about them, are in [success semantics](../architecture/success-semantics.md).
The fields around it:

- `AutoCompleteRule.workout.valueType` (`WorkoutValueType?`) chooses which
  workout value a threshold applies to; `null` means "any workout of that
  type". An unknown value from a newer peer decodes to `null`.
- `AutoCompleteRule.health` / `measurable` / `workout` carry a
  `HabitSignalValueBasis` for bounded rules. Its backward-compatible and
  unknown-value fallback is `today`.
- `HabitDefinition.autoCompleteNotify` (default `true`) gates the
  auto-completion notification.
- `HabitDefinition.isMedicine` (default `false`) marks
  [a medicine](#a-medicine). An app version that does not know the field drops it
  when it saves the habit.
- `HabitCompletionData.source` (`manual` | `auto`, default `manual`, unknown
  values decode as `manual`) and `autoCompleteReason` record who wrote a
  completion.

# A medicine

A habit with `isMedicine` is taken as prescribed or it is not, and that is all the
app says about it ([ADR 0208](../../docs/adr/0208-measurements-apart-from-actions.md)).
It is set by the switch in the editor's Settings section, or by the guided goal
setup.

- **Words**: `ui/habit_outcome_words.dart` gives *Taken* and *Skipped*. There is
  no *Missed* to choose. The swipe that records a miss records a skip.
- **No streaks**: it counts in no streak on the tab or the heatmap, and its row
  shows none.
- **Not named outside the app**: the reminder reads "A reminder from you", and
  the auto-completion notice does not name it, since anyone can read a lock
  screen. The notice asks for the habit as it is when it is written, not as it
  was when it was checked off. An alarm already armed with the name is replaced
  on save, and on a peer when the mark arrives by sync
  (`NotificationPreferenceEffects.rearmMedicineReminder`). A habit saved without
  an alert time loses its alarm.

Read outcome labels through `habitOutcomeLabel`, never from the message catalog
directly, or a medicine is called missed.

# A habit checked off by its medicines

In the signal card's *Medicines from Apple Health* (iOS 26 on, `medication_picker.dart`) the user
picks medicines they shared from Apple Health and sets a standard dose for each.
`HabitSignalsForm.withMedications` makes them `AutoCompleteRule.health` leaves
under one `and`, each with the dose as its minimum. The
[engine](#auto-completion-the-engine-only-fills-empty-days) needs nothing new:

| The day | What happens |
| --- | --- |
| one of two medicines taken, or less than a dose | nothing |
| every dose reached | one success, `source: auto`, with the reason |
| the same doses imported again | nothing, the day has an outcome |
| checked off, or skipped, by hand before | the person's entry stays |

A dose taken back later corrects the stored total, not the check-off. How the
totals get here is in [health import](health_import.md#medicines).

# Auto-completion: the engine only fills empty days

`HabitAutoCompletionService` (`service/habit_auto_completion_service.dart`,
started from `registerSingletons`) checks habits off from recorded data. It
reads a seven-day window from the same journal series the goals runtime does,
through the neutral
[signals logic](../architecture/signals.md), and writes an ordinary
`HabitCompletionEntry` through `PersistenceLogic` with
`source: auto` — so the result syncs and renders like a manual one, and
settles below any entry the person made for that day.
When the Habits page opens, it also queues a delta import once for every
platform-health type watched by an active habit. This matches the Goals
surface: evaluation still reads journal rows, while the importer catches those
rows up in the background and their normal notifications refresh the page.

![Auto-completion: the engine only fills empty days](diagrams/habits-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Manual"]}
  [*] --> Empty: day has no completion
  Empty --> Auto: rule satisfied<br/>(engine writes success, source auto)
  Empty --> Manual: user records success / skip / missed
  Auto --> Manual: user records anything<br/>(a person's entry outranks auto)
  Manual --> Manual: user records again (newest wins),<br/>or another device's auto success syncs in<br/>(settles below the person's entry)
  note right of Manual
    On one device the engine never writes into
    a day that already has any completion.
    Across devices a day can look empty while
    the person's entry is still in flight, so
    the settlement order ranks any manual entry
    above any automatic one; together they make
    "manual beats auto" hold everywhere.
  end note
```

</details>

Triggers, in order of what actually happens:

1. **Launch.** `start()` runs a pass over every active habit with a rule.
2. **Journal updates.** The engine listens to `UpdateNotifications.updateStream`
   (local *and* sync batches) and matches the tokens `JournalEntity.affectedIds`
   emits — a measurable id, a health data type, a workout type, another
   habit's id — against each rule's `SignalNeeds.notificationTokens`. That
   set is the rule's series verbatim, except that a workout type expands to
   every spelling its rows may be stored under (`running` and `RUNNING`; see
   [health import](health_import.md#workout-types-keep-the-forks-spelling)):
   a workout notifies under its *stored* type, so a rule persisted in one
   era would otherwise never hear a run stored in the other. The status
   controller subscribes on the same set. A hit queues the habit; a 2 s
   debounce collapses an import of many samples into one evaluation.
3. **Midnight.** A timer to the next local midnight runs a full pass and
   re-arms, so a day whose data was already there is checked off as soon as it
   begins.

The engine serializes evaluations. On shutdown it cancels both timers and
the journal subscription, skips queued evaluations and waits for active
reads and writes. A late candidate read cannot restart the debounce.

Each evaluation covers **today and yesterday**: a health import that lands
after midnight still counts for the day it belongs to, and such a completion
is written at the last instant of that day (`23:59:59.999`) and flagged
`isLate` for the notification wording. Today's completion is stamped with
the current instant.

The `autoCompleteReason` stored on the entry names the satisfied leaves —
`Water · 750`, `Steps · 7412`, `running` — resolving measurable names through
`EntitiesCacheService` and health types through the dashboard health config,
so the habit row can say what checked it off without another read. A choice
measurable is named without its value: its day total is an occurrence count,
not something the user recorded.

Consumers: the `completions` stream and `autoCompletedToday`, which
`HabitsSummaryCard` consults so a day the engine finished does not play the
all-done flourish — the notification covers it.

`HabitAutoCompletionNotifier` (`service/habit_auto_completion_notifier.dart`)
is the stream's consumer. It drops habits whose `autoCompleteNotify` is off,
collects the rest for 3 s after the first completion of a batch — a health
import that completes three habits should be heard about once — and writes
**one durable inbox row per batch and day** through
`NotificationRepository.createHabitAutoCompletion`, which the scheduler
projects to an OS banner on write (see
[notifications](notifications.md#where-a-notification-leads)). A single
completion reads `✓ {habit} done` / `Checked off automatically from {signal}.`,
without the name for a [medicine](#a-medicine);
a late one names the day it counted for; a group reads
`{n} habits checked off automatically` with the names as the body.
Disposal discards batches still in the grouping window, waits for writes
already started and prevents failures from scheduling another retry.

**Gotcha — its own write is a trigger.** The completion emits the habit's id,
which is a legitimate token for any *other* habit whose rule references this
one. The existing-entry guard, not token filtering, is what prevents a loop.

# Page composition

When Goals reuses the summary, it supplies the visible ids, successful ids
and an optional outcome caption for both text and screen readers. The
[Goals overview](goals.md) defines the counting rules. The Habits tab
keeps its own handled-today count and Done label.

`HabitsTabPage` is a `CustomScrollView` of **three slivers**. Reading content —
header, summary, single-column habit list, chart — sits in a centred column
capped at **1100 px**: once the window exceeds that plus side padding, horizontal
padding becomes `(width - 1100) / 2`, and below it the padding is one spacing
step.

The consistency heatmap and completion chart each occupy their own sliver but
share the same centred width and horizontal padding as the reading content.
The chart's final sliver adds
`DesignSystemBottomNavigationBar.occupiedHeight(context)` beneath its ordinary
spacing token on mobile, so at the end of the scroll the chart clears the
floating navigation bar, the running-timer island above it and — through
the bottom inset the bar already counts — the recording strip below it.
Desktop gets
zero from that helper because its sidebar replaces the bottom bar. The page's
outer `SafeArea` leaves its bottom disabled because `occupiedHeight` already
includes the system inset; consuming both would create a second home-indicator
gap.

Tab rows are **action rows**: icon, name, the handover's history strip —
the last seven days on a phone and fourteen on a desktop window as squares
(`habitHistoryMarks` with `habitHistoryDays`, read off the state's per-day
completion sets), a tick on a successful day, an orange dash for a skip and a
red cross for a recorded miss — both on neutral outlined squares — the
two-letter weekday on an empty day, each naming
its date and outcome on hover, and
each opening the completion sheet **for its own day** on tap; then the flame
and the current streak — swipe, and one-tap complete. The dashboard habit
chart draws the same strip over its own range. Both go through the shared
day-indicator squares ([day indicators](../architecture/day-indicators.md))
so they match a goal's habit squares. A row
whose completion today came from the engine wears an **auto** pill and a
caption naming the signal and the time (`HabitsState.autoCompletedToday` and
`autoCompletedAt`); tapping it still opens the sheet, because a manual entry
always overrides.

The completion sheet is also where a habit reaches its goals' reflections:
for every active goal whose spec names the habit
(`goalsWatchingHabitProvider`), it offers *Reflect on this day in ‹goal›*,
opening that goal's reflection sheet for the day being recorded — a
backfilled day judges that day, not today. Goals depend on habits, so the
sheet does not build these actions itself: it reads them from the
`habitReflectionsProvider` slot, which the composition root wires to the
goals feature's `goalHabitReflections`.

# The completion sheet shows the habit's own signals

`HabitCompletionSheet` (`ui/sheets/habit_completion_sheet.dart`, opened from
the row body, the done check and the long-press "other day" path) replaced
the old dialog that embedded a whole linked dashboard. It renders **one
`HabitSignalRow` per leaf of the habit's `autoCompleteRule`** — status pill
("≥ 500 ml · 250 so far", "any workout · done"), quick-record chips for a
measurable (its three most-logged values, from the same ranking the
measurement dialog uses, plus *Other* for the full capture — whose saved
entry, when it is for today, counts exactly like a chip tap: the row shows it
recorded and a rule it meets flips the outcome), and a two-week
`SignalSparkline` — above the unchanged form (date, comment, Success / Skip /
Missed, Record). The rows are cards one elevation step above the sheet
(`dsCardSurface` on `dsPageSurface`), as the handover draws them. On a
desktop window a habit with three or more signals lays the rows out **two
abreast in a wider card** (`kHabitCompletionSheetTwoColumnSignals`,
`kHabitCompletionSheetWideWidth`), an unpaired last row spanning both
columns, so the signals stay above the form instead of pushing it below the
fold; a phone, or fewer signals, keeps the single column. A row whose pill
already reads "N so far" omits the `today:` caption rather than repeat the
number. A **choice measurable** offers every active choice as a chip
instead of suggestions — the set is the vocabulary, not a ranking — records
one occurrence of the tapped choice (`MeasurableQuickValue`, the number-or-
choice shape the chips, row and sheet pass around), reports today as *logged*
rather than as a count, and in the editor its only rule is *any entry*: the
threshold modes are numeric and are not shown for it.

![The completion sheet shows the habit's own signals](diagrams/habits-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Eval"]}
  Open["row tap"] --> Sheet["HabitCompletionSheet"]
  Sheet --> Status["habitSignalStatusProvider(habitId)"]
  Status --> Reader["SignalReader.read(rule, now, 14 days)"]
  Reader --> Eval["HabitRuleEvaluator"]
  Eval --> Rows["HabitSignalRow × leaves"]
  Rows -- chip tap --> Write["PersistenceLogic.createMeasurementEntry"]
  Write --> Refresh["controller.refresh() — in place"]
  Refresh --> Status
  Status -- satisfied & outcome untouched --> Flip["outcome → Success + banner"]
```

</details>

The status provider is the sheet's single source: it reads through the same
`SignalReader` and `HabitRuleEvaluator` the engine uses, so the pill shows the
same rule-satisfaction result as the engine; the engine additionally writes
only when the day has no completion yet. It refreshes **in place** on
journal updates touching the rule's series (never a loading shell), and a
chip tap refreshes it explicitly after the write. A chip that satisfies the
rule flips an *untouched* outcome to Success and shows the auto banner; an
outcome the user picked is never overridden, and the sheet stays open so a
comment can still be added. Only today shows signals — a past `dateString`
gets the plain form.

# Write paths are shared

Read access is abstracted behind `HabitsRepository`, but **habit-definition saves
and completion writes both go through shared `PersistenceLogic`** — and definition
saves additionally schedule notifications.
