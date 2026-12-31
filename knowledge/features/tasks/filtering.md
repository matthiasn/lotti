---
type: Feature Module
title: Filtering and saved filters
description: The browse page's shared query stack, the adaptive filter modal, the Overdue / Due today smart views, saved filters as task-local navigation with their urgency markers, and the desktop keyboard commands.
resource: ../../../lib/features/tasks/state/saved_filters
tags: [tasks, filters, saved-filters, due-dates, keyboard]
status: stable
generated: { by: codex/gpt-6, at: 2026-12-31T12:00:00Z }
stale_after: 2027-03-02
sources:
  - id: density
    resource: ../../../lib/features/tasks/state/task_list_density_controller.dart
    title: Task list density
    last_modified: 2026-12-14
  - id: saved-filters
    resource: ../../../lib/features/tasks/state/saved_filters
    title: Saved-filter model, persistence, controller
    last_modified: 2026-10-28
  - id: ui
    resource: ../../../lib/features/tasks/ui/saved_filters
    title: Saved-filter surfaces
    last_modified: 2026-10-28
  - id: due-views
    resource: ../../../lib/features/tasks/ui/widgets/task_due_views_strip.dart
    title: Overdue / Due today smart views
    last_modified: 2026-10-28
  - id: due-ids
    resource: ../../../lib/database/database_task_due_queries.dart
    title: Open-task due-window id lookup
    last_modified: 2026-10-28
  - id: tasks-tab-page
    resource: ../../../lib/features/tasks/ui/pages/tasks_tab_page.dart
    title: Task list page — header and search field
    last_modified: 2026-12-08
  - id: design-system-search
    resource: ../../../lib/features/design_system/components/search/design_system_search.dart
    title: DesignSystemSearch — the glass variant and its focus ring
    last_modified: 2026-12-08
  - id: adr-0030
    resource: ../../../docs/adr/0030-desktop-keyboard-command-system.md
    title: ADR 0030 — Desktop keyboard command system
    last_modified: 2026-07-15
---

# The query stack is shared

![The query stack is shared](diagrams/filtering-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["PageCtl"]}
  Route["/tasks"] --> Root["TasksRootPage"]
  Root --> Redesign["TasksTabPage"]
  Redesign --> PageCtl["JournalPageController(showTasks: true)"]
  PageCtl --> Paging["PagingController + PagedSliverList"]
  PageCtl --> Filters["Task filter model + persistence"]
  PageCtl --> Search["Search (words, then meaning) / sort"]
```

</details>

`TasksTabPage` owns **no** pagination, query execution or filter semantics — it
transforms the already-loaded visible slice into section presentation metadata,
so the tab keeps handling thousands of rows.

Grouping is sort-dependent: due-date sort produces `Due Today` / `Due Tomorrow` /
`Due Yesterday` / dated buckets / `No due date`; priority sort produces `P0`–`P3`
buckets; creation-date sort produces creation-day buckets.

# The filter modal

**Search keeps its row to itself.** Nothing sits in or beside a search field;
the filter entry is a *Filters* control leading the chip lane, selected while
any clause narrows the list. `TabSectionHeader` stacks the title row, the
field and a *Filters* pill (`TabFiltersPill`, shared with Tasks) for Projects, Logbook and Events;
Tasks composes the same title row itself, because its search field floats at
the foot of the pane (behind a glyph on a phone, always there on desktop), and its *Filters* entry shares a lane
with the due views (below).

The Filters chip opens **one** adaptive `showDesignSystemFilterModal` route — a
bottom sheet on compact layouts, a dialog on wide. The overview and its status,
category, label and project pages **share one mutable draft**, so navigating
deeper never stacks another modal. Child pages return with Back or Done; Apply and
Save remain overview actions. The overview footer is the shared
`DesignSystemFilterActionBar`, the same Clear / Apply bar the linked-entries
filter on a task detail page commits with
(`lib/features/journal/ui/widgets/linked_entries_filter_modal.dart`), so a
draft is committed only through Apply and every other close route — the close
button, the barrier, Escape, system back — discards it. The transition
coordinates the content fade with the Wolt page-size animation, and returning
**restores keyboard focus to the field that opened the child page**.

**A flow with a single field skips the overview.** When the state carries exactly
one field and nothing else to set — no sort, priority, agent, search-mode or
toggle controls, and no save flow — the overview would be one navigation row
leading to that field's page. The route then opens directly on the field's
selection page under the flow's title, and that page carries the Clear / Apply
bar itself: open, pick, Apply. Tasks, Projects and Events, with more than one
field, keep the overview.

**Clear leaves a display toggle alone.** A toggle that hides rows says so with
`DesignSystemTaskFilterToggle.narrows`: it then counts as applied, and Clear switches
it off. Events' *No final report* does.

Project choices use a **stale-while-revalidate catalog**: the route opens from the
last snapshot immediately, refreshes after its first frame, and updates the draft
without replacing established content with a loading shell. Category grouping and
the project search field stay available when the first snapshot is empty. Each
project row contains only its title, because the category heading already supplies
that context.

At compact breakpoints the overview reserves token-backed scroll clearance for its
sticky action bar, **including a larger allowance at 200% text**, so the final
display toggle can move fully above the footer.

## Persisted concerns

Selected statuses, priorities, labels, categories and projects; sort option;
due-date, creation-date, cover-art, projects-header and distance display; the
agent-assignment filter; and the due clause (`TaskDueFilter`, below). Every enum
decodes an unknown value to its default rather than failing the filter, so a
saved filter synced from a newer build stays readable.

Persistence uses `TASKS_CATEGORY_FILTERS`, keeping tasks-tab filter state
**separate from the journal tab** while sharing semantics and controller methods
via `JournalPageController`.

`TaskListDensityController` keeps compact mode in its own local key,
`TASK_LIST_COMPACT_MODE`, so switching saved filters preserves the layout.
A toggle wins over a pending read and remains visible if its save fails.

Active status, category, label and project clauses are shown only by the removable
filter-chip row. **Empty category or label ids render as the localized
*Unassigned* chip** rather than disappearing.

# Due-date smart views

Two views ride the top of the task list on every layout — **Overdue** and
**Due today** — rendered by `TaskDueViewsStrip` between the search row (and, on
mobile, the saved-filter rail) and the clause chips. Each is a value of the
`TaskDueFilter` clause on `TasksFilter` / `JournalPageState`, not a separate
filter: tapping one narrows **whatever the list already shows** to its open
tasks, and tapping it again lifts the clause.

Due-ness is **day-granular in local time** and **open work only**: a task due
at 09:00 today is due today at 18:00, and a done or rejected task is never
overdue. One read decides it everywhere — `JournalDb.getOpenTaskIdsByDueWindow`
splits the coalesced, index-pinned open-tasks-due superset (the one
`getTasksDueOn` uses) at local midnight into both windows at once, so Due today
is `[start, end]` of today and Overdue ends one microsecond before it;
`getOpenTaskIdsForDueFilter` picks one window of it for the list. **The two windows are
disjoint**; an overdue task never appears in, or counts toward, Due today.

![Due-date smart views](diagrams/filtering-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Ids"]}
  Ids["getOpenTaskIdsByDueWindow<br/>(both small id sets, one read)"]
  Ids --> Runner["JournalQueryRunner<br/>∩ full-text ids → ids restriction"]
  Ids --> Repo["SavedTaskFilterCountRepository<br/>one id list per filter ∩ both windows"]
  Runner --> List["task list rows"]
  Repo --> ViewCounts["taskDueViewCountsProvider<br/>(strip numbers)"]
  Repo --> Urgency["savedTaskFilterDueUrgenciesProvider<br/>(saved-view markers)"]
  Day["taskDueDayProvider<br/>ticks at local midnight"] --> ViewCounts
  Day --> Urgency
  Day -->|active view only| Refresh["TasksTabPage → refreshQuery"]
```

</details>

The due set rides the **same `ids` restriction full-text search uses**, so it
composes with every other clause and both sort paths without new SQL; an empty
intersection returns no rows without a query. What search by meaning adds
rides the same restriction, after the matches (ADR 0149), so the due view
narrows it too; the distance map stays whole, as the search's result set.
While a query is typed, the counts use only the scope clauses the search keeps:
category and due. The status, label, priority, project and agent selections
are dropped, as the list drops them (ADR 0149). The counts restrict to the
same search: the tasks the full-text search found
(`taskFullTextHits`, through their own text or what belongs to them) and the
ones meaning added (`JournalPageState.relatedByMeaningIds`)
(`SavedTaskFilterCountRepository.count(…, restrictToIds:)`). A pasted pull
request link restricts them to the tasks it is linked to (see
[browse and linking](../journal/browse-and-linking.md#a-pasted-pull-request-link-is-a-lookup)). The filter modal
has no due control, so saving or updating from it carries the live due clause
unchanged. Because the strip's number for a
view is the live filter with that view's clause swapped in, **the pill counts
exactly what tapping it lists**, and the other view stays countable while one is
active.

![Due-date smart views](diagrams/filtering-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Active"]}
  [*] --> Hidden
  Hidden --> Shown: count > 0
  Shown --> Hidden: count drops to 0
  Shown --> Active: tap
  Active --> Shown: tap (clause lifted), count > 0
  Active --> Hidden: tap (clause lifted), count 0
  Active --> Active: count drops to 0 (stays, shows 0)
```

</details>

- **Absent when empty.** A view with nothing in it is not rendered; with
  neither, the strip takes no space. The exception is the **active** view, which
  stays at `0` with a close glyph, so finishing the last overdue task never
  strands the list in an empty filter with no visible way out.
- **Two loudness steps, never colour alone.** Overdue is the page's one
  `DsPillVariant.solid` pill (`alert.error.defaultColor` behind
  `text.onInteractiveAlert`, AA in both themes); Due today is the tinted
  urgent-due shell the task header's due chip uses (`alert.warning.ink`). Each
  carries its own glyph and name.
- **The day is an input.** At local midnight due-today tasks turn overdue
  without a row changing, so no task notification fires. `taskDueDayProvider`
  (a timer to the next local midnight) re-emits the date; the counts and
  markers watch it (saved-filter counts only while some saved filter carries
  a due clause), and `TasksTabPage` refreshes the list then if a view is
  active.
- A due view counts as **one narrowing clause** in
  `taskFilterNarrowingClauseCount`, takes part in the saved shape, and is
  lifted by *Clear all*; it has no chip of its own, because the strip already
  shows it selected and closable.

**An empty list says why, and how to get out.** `TaskListEmptyState`
(`widgets/task_list_states.dart`) picks by cause: a search that found nothing
names the search and offers *Clear search*; a filter miss offers *Clear
filters* (the same reset as the chip row's *Clear all*, search untouched); with
nothing narrowing it says *No open tasks* — the default view hides closed
tasks, so not "no tasks" — and keeps the demo offer. The Unassigned category the
controller selects by itself when no categories exist does not count as a
filter here, so a fresh install gets the demo offer. Loading is the
design-system spinner (`TaskListSpinner`), and a page that failed to load shows
`TaskListErrorState` with *Try again* instead of the pagination package's
default.

Rows say the opposite fact quietly: an open task **without** a due date carries
a grey *No due date* item on its meta line (whenever due dates are shown and
the list is not grouped by due date, where the section header says it).

**A row has three tiers, so its title leads.** `TaskRowContent` sets the title
in `subtitle1`, the agent one-liner on one line in the AI accent, then one quiet
caption-tier meta line: status, priority as its word (*High*, not *P1* — the
same word the header chip and the filter use), dates, the category as its
colour swatch and name, and tracked time once there is any. Nothing on the row
is a filled colour block. On large text (`TextScales.large`) the cover
thumbnail steps aside so the title keeps its width.

# Saved filters

Saved task filters are **task-local secondary navigation**. Desktop places them
under the active Tasks destination so important queues and their counts stay
visible while the task pane stays dedicated to search, active clauses and results.
Mobile keeps a compact rail above the list because it has no persistent sidebar.

**A matched saved filter replaces its underlying removable clause chips**; those
chips remain visible only for an ad-hoc `Custom` filter.

## The model

- **`SavedTaskFilter`** (`{id, name, filter: TasksFilter, pinned}`) is a Freezed
  JSON-serializable model. **The ephemeral `match` (search text) field is
  deliberately not part of the saved payload** — it stays on live page state and
  is preserved across activations. **`pinned` is part of the definition**, so it
  syncs like a rename; a payload from a build that predates it decodes as
  unpinned.
- **`SavedTaskFiltersPersistence`** writes the ordered list as a single JSON blob
  to `SettingsDb` under `SAVED_TASK_FILTERS`. **Position in the list is the sort
  order.** The pinned-only switch sits beside it under
  `SAVED_TASK_FILTERS_PINNED_ONLY`.
- **`savedTaskFiltersControllerProvider`** (`keepAlive: true` async notifier)
  exposes `create`, `rename`, `updateFilter`, `togglePin`, `delete`, `reorder`;
  each mutation
  persists through `SavedTaskFiltersRepository`, which also syncs every
  definition to the other devices (see
  [the message model](../sync/message-model.md#saved-task-filters-per-item-not-sequence-tracked)).
  The controller reloads on `SAVED_TASK_FILTERS_CHANGED`, so a filter synced in
  from another device appears without a restart, and `reorder` hands the
  repository only the ids, which it applies to what is stored — order is
  per-device, and a reorder must never overwrite a filter the controller has
  not loaded yet.
- **`savedTaskFiltersPinnedOnlyProvider`** holds the **per-device** pinned-only
  switch. Like the order it is a view of the list, not part of any definition:
  `SavedTaskFiltersRepository.savePinnedOnly` persists it and notifies
  `SAVED_TASK_FILTERS_CHANGED` but never enqueues a sync message, so a phone can
  keep to its pinned few while a desktop shows everything.
- **`shownSavedTaskFiltersProvider`** is the one place the switch is applied: the
  stored list, or its pinned members in stored order. The sidebar and the sheet
  both read it. Until the switch has loaded it reads as off, so a list never
  starts out emptier than it ends up.
- **`SavedTaskFilterActivator`** applies a filter to the live controller via
  `applyBatchFilterUpdate`, and `clearToDefault()` resets every clause while
  **preserving the search query**.

Two derived providers wire the UI to live state:

- `currentSavedTaskFilterIdProvider` — the id whose persisted shape matches the
  live filter, ignoring display-only fields, or `null`.
- `tasksFilterHasUnsavedClausesProvider` — true when the live filter has clauses
  but matches nothing saved, letting navigation distinguish an ad-hoc **Custom**
  from **All tasks**. The filter modal does **not** use this live-state provider
  for its Save button; it evaluates the route-scoped draft so availability updates
  immediately as the user edits.

Both derive the live snapshot via the top-level helper
`liveTasksFilterFor(JournalPageState)` — there is no `liveTasksFilterProvider`.

## Counts

`savedTaskFilterCountsProvider` fans out **one `repo.count` per saved filter**,
recomputed on `taskNotification`. Because each recompute is one query per filter,
notification-driven invalidations are **debounced 300 ms** so a sync burst —
already coalesced upstream into ~1 s/100 ms batches — collapses into a single
recompute. **The initial computation is never debounced.**

`allTasksTotalCountProvider`, `currentTasksFilterCountProvider`,
`taskDueViewCountsProvider` and `savedTaskFilterDueUrgenciesProvider` share the
same repository and the one debounce helper, `invalidateOnTaskNotifications`.
`currentTasksFilterCountProvider` additionally **expands an empty status
selection to every status** before counting, mirroring how the live list treats
"no status filter" as "all statuses", so the Custom pill's number agrees with the
list; `taskDueViewCountsProvider` does the same.

A clause the journal table cannot see — project, agent, or due — moves the count
from `COUNT(*)` to the id-list path intersected in Dart, mirroring the list's
post-filter loop. A due window with no open tasks short-circuits to `0` without
the id fetch.

The due-date reads run on every task change, so they are batched rather than
asked view by view:

| Call | Serves | Queries |
|------|--------|---------|
| `dueViewCounts(filter)` | both smart-view pills | 1 due-window read + 1 id list |
| `dueUrgencies(filters)` | every saved-view marker | 1 due-window read + 1 id list per filter, plus one shared agent-link read when any filter has an agent clause |

Each filter's id list is fetched **once** and checked against both windows,
and nothing is fetched at all when nothing open is due by tonight. A marker
reads **overdue if anything the filter matches is overdue, else due today, else
normal**, honouring the filter's own due clause (a saved Due today view is never
marked overdue).

## The save flow

![The save flow](diagrams/filtering-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Choice"]}
  [*] --> Overview
  Overview --> Name: Save filter…<br/>(ad-hoc draft)
  Overview --> Choice: Save filter…<br/>(existing saved filter)
  Choice --> Updating: Update filter
  Choice --> Name: Save as new
  Name --> Creating: valid name + Save
  Name --> Choice: Back / Escape<br/>(existing filter flow)
  Name --> Overview: Back / Escape<br/>(ad-hoc flow)
  Choice --> Overview: Back / Escape
  Updating --> Closed: persistence succeeds<br/>apply draft
  Creating --> Closed: persistence succeeds<br/>apply draft
  Updating --> Choice: persistence fails<br/>show inline retry
  Creating --> Name: persistence fails<br/>show inline retry
```

</details>

**Save is another page in the existing Wolt route** — never an anchored popup or
second modal. An ad-hoc draft moves directly to a focused name page; a draft
opened from an existing saved filter first presents two explicit operations:
*Update filter* changes clauses without renaming, *Save as new* preserves the
existing filter.

**Persistence must succeed before the route applies the draft and closes.**
Failures remain inline on the current page for retry.

## Surfaces

![Surfaces](diagrams/filtering-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["State"]}
  State[SavedTaskFiltersController<br/>ordered saved filters]
  PinnedOnly[SavedTaskFiltersPinnedOnlyController<br/>per-device switch]
  Shown[shownSavedTaskFiltersProvider<br/>all, or pinned only]
  Counts[Live count providers]
  Desktop[SidebarSavedTaskFilters<br/>first five + expandable remainder,<br/>or every pinned filter]
  Mobile[SavedTaskFilterRail<br/>compact MRU quick jumps]
  Sheet[SavedTaskFiltersSheet<br/>switch + pin + rename + reorder + delete]

  State --> Shown
  PinnedOnly --> Shown
  Shown --> Desktop
  Shown --> Sheet
  Counts --> Desktop
  State --> Mobile
  Counts --> Mobile
  Desktop -->|Manage| Sheet
  Mobile -->|open Filters| Sheet
  Sheet -->|reorder defines sidebar order| State
  Sheet -->|pin toggle| State
  Sheet -->|Pinned only switch| PinnedOnly
```

</details>

- **`SidebarSavedTaskFilters`** renders `All tasks` plus the first five saved
  filters in persisted order, each with a live trailing count and, when the
  view holds urgent work, a 12px `SavedFilterDueMarker` disc beside it (red:
  something overdue; orange: something due today) whose meaning is also appended
  to the row's semantics label. *More* expands the
  remainder in place. **With pinned only on, it shows every pinned filter and
  nothing else — no five-row cap and no More**, because pinning is already the
  user choosing what stays in view; with nothing pinned it still shows `All
  tasks` and Manage, so the way back is in reach. The enclosing navigation
  column scrolls, so an expanded collection can use as much vertical space as
  the user chooses while Settings, activity and sync stay pinned. **The
  sidebar's scroll region takes its horizontal gutter inside the scroll view**,
  so its `DesignSystemScrollbar` runs down the sidebar's own edge in the gutter
  instead of painting over the rows' trailing counts.
- Labels and counts use the caption token. Counts retain **tabular figures**, show
  `0` at low emphasis, cap at `999+`, and read stale `AsyncValue.value` during
  background refresh instead of flashing a placeholder. Category colours are a
  leading dot **and** category names are in semantics, so meaning is never
  colour-only.
- **`SavedTaskFilterRail`** is the mobile entry surface: the Filters disclosure,
  `All`, the current saved/custom filter, width-permitting MRU quick jumps, and
  `Save filter` for an ad-hoc filter; saved pills carry the same due marker as
  the sidebar rows. Large text keeps the current anchor and
  reset in one horizontally scrollable run. **Mobile MRU state is in-memory and
  per-device** — it does not alter desktop order.
- **`SavedTaskFiltersSheet`** is the switcher and manager for filters that
  exist, built as **one sliver group in the modal's own scroll view** (a
  sliver Wolt page), so the sheet has a single scroll — never a list scrolling
  inside it. **It does not create filters**: saving the live query belongs
  where the query is built, the filter modal's Save filter flow and the
  rail's Save chip. A `SavedTaskFiltersSheetBar` pins to its top on the app's
  standard glass (`DesignSystemGlassStrip` docked to the top, hairline below):
  the *Pinned only* `DesignSystemToggle` on the leading edge and Edit / Done
  as a tertiary `DesignSystemButton` on the trailing one. Normal rows are
  single-select ≥48dp targets with live counts and **multi-channel selection**
  (selected surface, radio, bold name), and end in a ≥48dp
  `SavedTaskFilterPinToggle` — filled accent pin when pinned, outline when not,
  swapped through a short scale-and-fade — which flips `pinned` at once with no
  confirmation and is its own button to a screen reader, outside the row's
  merged semantics. `All tasks` keeps an empty pin slot so its count stays in
  the column.
- **Normal rows swipe.** A swipe right flips the pin and snaps the row back; a
  swipe left asks the delete confirmation and removes the row only on a yes.
  The revealed fills are tokens — `interactive.enabled` under the pin it is
  about to set, `alert.error.defaultColor` under the delete glyph — and the row
  slides inside its own rounded rect. Swipes have no screen-reader
  equivalent, so each row also carries *Delete {name}* as a custom semantics
  action. **There is no trash button.** Edit mode replaces selection controls
  with a ≥48dp drag handle plus Rename (and drops the pin and the swipes,
  since dragging there reorders) while retaining a small active-status dot.
- With pinned only on, both modes list the pinned filters only; a drag among
  them is placed by id, so unpinned filters keep their places, and an empty
  pinned set says how to fill it. Both row builders pass a
  `findChildIndexCallback`, so an unpin there does not rebuild the rows below
  it — except in Edit mode, where `SliverReorderableList` keys its items by
  index itself. **Deleting the active filter resets the live query to `All`.**

The redesigned browse page preserves the existing non-filter behaviour:
pull-to-refresh, the create-task FAB
and auto-assign flow, and `/tasks/:taskId` navigation on row selection.

# The header floats, the search waits behind its glyph on a phone

The task list's header has two states on every layout, and the scroll position
moves between them rather than a timer:

- **Compact** — `TabSectionTitleRow` alone: the title, a suffix naming what
  narrows the list, the search glyph (phone only) and the notification bell. It
  sits above the scroll view and never moves.
- **Expanded** — the title row plus the filter lanes: the mobile saved-filter
  rail, one lane holding the *Filters* chip and the due-date smart views, and
  the active-filter chip row.

*Filters* is the `leading` of `TaskDueViewsStrip`, so it and the *Overdue* /
*Due today* pills are one `Wrap`: on one line while they fit, the pills
wrapping under it only when the pane is too narrow. In this lane it is drawn
as a `DsPill`, the component the due views are, so the three share one height
and label size — a `DesignSystemChip` beside them is a visibly shorter pill.

The lanes are the scroll view's first sliver, a `SliverFloatingHeader`: they
leave with a downward scroll and come back with any upward one, 1:1 with the
gesture, anywhere in the list. A gesture that ends with them half shown is
finished by the sliver's snap (`MotionDurations.medium1` on
`MotionCurves.standard`; no tween under reduced motion) in
`FloatingHeaderSnapMode.overlay`, so the lanes slide over the list instead of
reflowing the rows being read — which is why they paint the page's own opaque
plane. The sliver takes its extent from its child, which a `SliverAppBar`
cannot: the lanes wrap and come and go with the filter state.

![The header floats, the search waits behind its glyph on a phone](diagrams/filtering-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TB
  %% draw: {"focal":["Lanes"]}
  Title["TabSectionTitleRow — static, above the scroll view"]
  subgraph Scroll[CustomScrollView]
    Lanes["SliverFloatingHeader — saved-filter rail, Filters chip + due views, clause chips"]
    Line["PinnedHeaderSliver — seat hairline"]
    List[PagedSliverList of tasks]
    Lanes --> Line --> List
  end
  Title --> Scroll
  Search["DesignSystemSearch(glass) — over the foot of the pane; desktop always, phone while focused or holding a query"]
  Title -- phone: search glyph focuses --> Search
  Scroll -. scrolls under .-> Search
```

</details>

The seat hairline is a `PinnedHeaderSliver` placed *after* the lanes. A pinned
sliver paints at the overlap its predecessor leaves, so the line rides the
lanes' bottom edge while they show and rests under the title row once they are
gone: both states end in one line that never pops in or out.

**Search floats at the foot of the pane, behind a glyph on a phone and always
present on desktop.** The field is `DesignSystemSearch(glass: true)` — a
backdrop blur behind `dsGlassCardFill` and the glass hairline — positioned
over the list one step above the mobile launcher's row
(`DesignSystemBottomNavigationBar.occupiedHeight`, so just above the
keyboard). On desktop it is simply there — the pane has the room and no
keyboard to cover the list — and the title row has no glyph. On desktop it stands one
step above the *Add a task* pill, which the scaffold floats alone, at any pane
width or text scale — one layout, nothing to squeeze. While the field
has focus the glass variant of `DesignSystemSearch` draws an accent edge
(`interactive.enabled`) instead of its hairline — a translucent field has no
fill step to show focus. On a phone it shows on one rule:

![The header floats, the search waits behind its glyph on a phone](diagrams/filtering-7.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
    [*] --> Hidden
    Hidden --> Shown: search glyph tapped, or Primary+F (field takes focus)
    Shown --> Hidden: focus lost while the query is empty (glyph tapped again, list dragged)
    Shown --> Shown: focus lost while a query is typed
    Hidden --> Shown: a query arrives without focus (restored state, Recents)
```

</details>

That is `searchFocusNode.hasFocus || state.match.isNotEmpty` (on desktop
`isDesktopLayout` makes it constantly true), read in the page's build — no
flag of its own — so a typed query can never be hidden. The field stays
mounted while hidden (no taps, no semantics), which is what lets the glyph and
Primary+F be plain focus requests; it rises and fades in over
`MotionDurations.short4`. The glyph wears the activated treatment while a
query narrows the list, the scroll view dismisses the keyboard on drag, and
the list ends in a spacer that lets the last row scroll clear of the field.

The title suffix states *what* narrows the list while the lanes are off
screen: an active saved view shows its **name** (`Tasks · Errands`, mirroring
the lanes, which suppress clause chips for a resolved saved view); an ad-hoc
filter is a localized clause count (`Tasks · 4 filters`). A typed query needs
no echo — the field holding it stays on screen.

The chip row itself never echoes the *default* open-work status
set — an unfiltered list renders zero chips, keeping the chip count and the
title's clause count in agreement — and once two things are narrowing,
clauses or the search query, it ends with a "Clear all" chip that resets both.
While a query is typed, the chips for clauses a task search looks past
(status, label, priority, project and agent, ADR 0149) are `muted`. Each keeps
its hue at `SurfaceAlphas.muted`, its label at low emphasis, and a "Search
looks past this filter" tooltip, and it stays removable. Category chips keep
full strength, because category still scopes the search.
Every count comes from the one `taskFilterNarrowingClauseCount` predicate in
`saved_task_filter_activator.dart`, agent-assignment clause included, so the
*Filters* chip's selected state, the title suffix and the chip row cannot
disagree. The rail's "Filters" opener carries no numeral (a
saved-filter inventory count read as a false "1 active"); every number in the
header means *active narrowing*.

The task-list page contributes commands **only while its pane owns focus**:

![The header floats, the search waits behind its glyph on a phone](diagrams/filtering-8.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Scope"]}
  Focus[Task list focus] --> Scope[Tasks AppCommandScope]
  Scope --> Search[Primary+F]
  Scope --> Refresh[Primary+R]
  Scope --> Create[Primary+Shift+N]
  Scope --> Expand[Right Arrow on focused row]
  Search --> Field[Glass search field FocusNode]
  Refresh --> Controller[journalPageControllerProvider true]
  Create --> Callback[TasksTabCreateTaskCallback]
  Expand --> Detail[ListDetailFocusTraversal detail region]
```

</details>

| Binding | Action |
|---------|--------|
| Primary+F | Focus the task search field |
| Primary+R | Refresh the paged query, keeping visible items rendered |
| Primary+Shift+N | Create a task with the single selected category, when one can be inferred |
| Right Arrow on a focused row | Open the task in the adjacent detail pane and transfer focus there, without landing on the divider |

Global Primary+1 navigation and Primary+T task creation are owned by the app
shell; entry-detail save remains owned by the journal entry-detail scope.
