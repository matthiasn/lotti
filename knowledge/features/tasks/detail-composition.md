---
type: Feature Module
title: Task detail composition
description: The band order on the detail page, the header's two lanes and edit states, the section surfaces, and the scroll-stability scope that keeps read position steady.
resource: ../../../lib/features/tasks/ui/header
tags: [tasks, detail, header, scroll-stability, design-tokens]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-29T23:00:00Z }
stale_after: 2027-03-02
sources:
  - id: header
    resource: ../../../lib/features/tasks/ui/header
    title: Desktop task header, metadata section, fly-out and details column
    last_modified: 2026-12-31
  - id: project-creation
    resource: ../../../lib/features/agents/service/project_creation.dart
    title: createProjectWithAgent — the project and its agent, shared by the form and the picker
    last_modified: 2026-12-10
  - id: linked-task-row
    resource: ../../../lib/features/tasks/ui/linked_tasks/linked_task_row.dart
    title: Linked task row
    last_modified: 2026-08-10
  - id: pages
    resource: ../../../lib/features/tasks/ui/pages
    title: TaskDetailsPage, TasksRootPage and TaskForm
    last_modified: 2026-08-28
  - id: first-run
    resource: ../../../lib/features/tasks/ui/widgets/task_first_run_actions.dart
    title: First-run actions block
    last_modified: 2026-08-03
  - id: tokens
    resource: ../../../assets/design_system/tokens.json
    title: aiCard and proposalKind tokens
    last_modified: 2026-07-26
  - id: compact-app-bar
    resource: ../../../lib/features/tasks/ui/task_compact_app_bar.dart
    title: TaskCompactAppBar
    last_modified: 2026-08-12
  - id: expandable-app-bar
    resource: ../../../lib/features/tasks/ui/task_expandable_app_bar.dart
    title: TaskExpandableAppBar
    last_modified: 2026-08-15
  - id: cover-art
    resource: ../../../lib/features/tasks/ui/cover_art_background.dart
    title: CoverArtBackground and the full-screen viewer
    last_modified: 2026-08-12
  - id: one-liner
    resource: ../../../lib/features/tasks/state/task_one_liner_provider.dart
    title: taskOneLinerProvider and taskOneLinersProvider
    last_modified: 2026-08-12
  - id: scroll-stability
    resource: ../../../lib/widgets/layout/viewport_stable_animated_size.dart
    title: TaskScrollStabilityScope and ViewportStableScrollController
    last_modified: 2026-12-29
  - id: estimate-quick-pick
    resource: ../../../lib/features/tasks/ui/header/estimate_quick_pick_chips.dart
    title: Estimate quick-pick chips
    last_modified: 2026-09-03
  - id: estimate-suggestions
    resource: ../../../lib/features/tasks/state/task_estimate_suggestions_controller.dart
    title: taskEstimateSuggestionsControllerProvider
    last_modified: 2026-09-03
---

# Band order

`TaskForm` stacks the reading bands in a deliberate order: the identity header,
the optional legacy body (set off by a hairline rule and `sectionGap`), then
the `AiSummaryCard`, then the user's **own work** (`ChecklistsWidget`,
`LinkedTasksWidget`), and last the two bands that appear only when they have
something to hold: `TaskPullRequestsSection` once the task tracks pull
requests ([GitHub pull requests](../github.md)), and `TaskDocumentsSection`
while the task holds a document ([Task documents](../documents.md)). Each of
those two is a band only when shown — the entrance staggers by position, so a
band that renders nothing would still delay it — and each sits under a focus
key the page scrolls to when the user turns it on (`TaskFocusTarget.pullRequests`,
`TaskFocusTarget.documents`).

The AI card renders **directly below the header** so a reader lands on "what
is this task about and where does it stand" before scrolling into the work.
The model attribution lives only inside the agent internals panel — nothing
renders a standalone attribution strip under the title, and the card itself
carries no model, schedule or automation controls.

Below the form, the dated log-entry history (linked entries plus reverse
links) sits inside an **expanded-by-default** `TaskHistorySection`: the log is
what a reader opens a task to read, so the disclosure exists to fold a long
log away, not to hide it. The page owns the expansion state, resets it per
task, and force-expands the section when a focus intent targets an entry
inside it — a collapsed section has no mounted entry keys to scroll to. On a first-run
task the section (header included) stands down entirely.

## The guide band

Another feature can stand a guide on one task's page: `taskPageGuideProvider`
(`lib/features/tasks/ui/widgets/task_page_guide.dart`) holds at most one
`TaskPageGuide` — a task id and a builder — and `TaskForm` draws it as a band
of its own directly under the header, above the legacy body and the AI card,
on that task's page only (`watchTaskPageGuide`). Like the pull-request and
documents bands it is a band only while there is something to draw, so a page
nobody guides staggers in exactly as before. The band is wrapped in a
`ViewportStableSizeReporter` like the header, so a guide whose text grows, or
a guide leaving, while it is scrolled out of view does not move what is on
screen.

The page knows nothing about who is guiding or why, and the slot is not
persisted. Onboarding is the one guide today: it walks a new user through
their first task here instead of on a surface of its own
([onboarding](../onboarding.md#the-first-task-on-the-real-task-page)). The
slot exists because tasks rank below onboarding in the layer order and may
not import it; the dependency is inverted through the provider.

## The first-run band

A task with **no content at all** — no checklists, no body text, no agent, as
decided by `TaskFirstRunActions.isBlank` — gains one more band at the bottom:
`TaskFirstRunActions`, a single card of worded rows a `sectionGap` beneath the
header.

Order is **Write a note → Add a checklist → Record a voice note → Assign an
agent**. Writing leads because it is what a journaling app's user came to do, and
because it was the one path an empty task did not offer: `EditorWidget` renders
only for a task that *already* has entry text, so the plain-text route existed
solely behind the action bar's unlabelled overflow glyph.

All four rows are unconditional. The agent row in particular is *not* gated on a
template existing: `AgentTemplateSeeding.seedDefaults()` runs at startup, so a
fresh install already has task-agent templates, and gating on an async check
would only flash the row in and out on first paint. What a fresh install can
still be missing is an inference provider and its key — a prerequisite the
picker itself reports, not this band.

The band as a whole is conditional, by the rule **a section must not offer what
cannot happen**: it disappears the moment the task has any content, so a
returning user never meets it twice on the same task.

`watchTaskFirstRunState` decides that, and it answers in **three** states —
`unresolved`, `firstRun`, `established` — because every consequence below is
layout-bearing and both boolean guesses reflow the page a frame after it
paints. Reading unresolved as "no content" flashed the first-run offer onto a
task that has an agent; reading it as established flashed the *established*
layout onto every newly created task, which then collapsed into the first-run
one — the create-a-task flash. `TaskDetailsPage` therefore holds its loading
shell while the answer is `unresolved`, so the first content paint is the
final one.

Three answers are given without waiting, all for the same reason — a hold that
might never end is worse than a stale guess:

| Input | Answer | Why |
| --- | --- | --- |
| The task carries its own content (checklist or body text) | `established` | An agent or a linked note can only ever *add* content, so the lookups cannot change this |
| A lookup failed | `established` | An error never resolves |
| A link whose target never resolves | `established` | A dangling edge leaves the resolved count permanently short |

`watchTaskIsFirstRun` is the boolean view of the same state, for callers that
already render inside a page which held.

While this band renders, `TaskForm` passes `showAssignCta: false` to
`AiSummaryCard`: the band carries the same offer, and two "assign agent"
affordances on one screen is one too many. The AI card's own band padding also
collapses to zero in that state, so a card that renders nothing does not still
charge the page for the gaps around it.

Two composition rules follow from the block, and both live on the *page*:

- **`TaskDetailsPage` adopts the block's 520 pt measure** for the whole content
  column while it renders, so the title field, the chip lane and the block share
  one right edge. At the full reading width the three disagreed by hundreds of
  points and the only card on the page floated far left of the window's centre.
- **The first content sliver grows to at least the remaining viewport** and
  settles the group slightly above centre, so the space below reads as margin
  rather than as a page that stopped rendering. Deliberately *not*
  `SliverFillRemaining(hasScrollBody: false)`: that measures the child's
  intrinsic height, and the subtree contains `LayoutBuilder`s that cannot answer
  an intrinsic query. A `minHeight` constraint plus an `Align` composes the same
  way without ever asking, and being a floor rather than a fixed height it still
  scrolls normally at large text scales. Once the task has content the sliver
  eases back and swaps to a plain adapter. A `GlobalKey` carries the form across
  that swap, so the first checklist keeps its open field and what is typed in it.

Row affordances say what the tap does: **`+` where the row creates something in
place** (note, checklist), **a chevron where it opens a picker** (voice note,
agent). Four identical chevrons over four different behaviours told the user
nothing — and two of those rows retire the whole card from under the finger.

**"Write a note" publishes a `TaskFocusIntent`** so the new note scrolls into
view. `EntryCreationService.createTextEntry` navigates only for an *unlinked*
entry; linked to a task it writes a row into the linked entries below and
returns, which left the row looking like a dead button that silently made an
empty note per tap.

While the block renders, `TaskActionBar` is passed `compact: true` and drops the
mic, checklist and image glyphs: those actions already have a worded home a few
centimetres higher, and two surfaces with overlapping-but-unequal membership
left users unable to tell which was the real list. An *active* recording
overrides it — the mic is the only way to stop a session in progress.

**`TaskDetailsPage` owns the content gutter, once** (`spacing.step5` on both
slivers). The header, its breadcrumb segments and the sliver each used to add a
little of their own, which put five different left edges in the top hundred
points of the page. The header now contributes vertical padding only.

`TaskDetailsPage` composes `TaskSliverAppBar` and `TaskForm`. Lifetime AI
cost, energy and CO₂e for tasks with recorded AI calls surface as the
**AI spend** row in the metadata fly-out (hidden entirely for tasks
without recorded calls). Tapping the row in the fly-out closes the sheet and opens the
agent internals in its place. An `EditorWidget` appears **only** for legacy tasks
that already have non-empty entry text.

# The header

`DesktopTaskHeaderConnector` concentrates the whole metadata band. It watches
`entryControllerProvider`, `projectForTaskProvider`, `taskOneLinerProvider` and
the labels stream, maps the task to an immutable `DesktopTaskHeaderData`, and
wires the crumb's category/project taps to the shared `TaskMetaPickers` while
every other edit routes through the metadata fly-out (`TaskMetaFlyout.show`).
When the task agent has published a one-liner, the header renders it as
complete wrapping text directly between the title and metadata. Its ink is
`aiCard.accent`, matching the AI summary card instead of neutral task metadata.

`LinkedTasksWidget` resolves every linked task's one-liner through one
`taskOneLinersProvider` batch and passes the results into both plain and typed
rows. The batch watches the shared agent-update topic, so a local or synced
report refreshes the card without one query and stream subscription per row.
When the linked-id set changes, the widget retains the last resolved taglines
for ids that remain in the card while the new batch key loads; added rows can
arrive without a subtitle, but established rows never flash back to empty.
A row shows the whole title and up to three lines of the AI subtitle; a screen reader
hears all of both. Status is carried once by the leading glyph of the task list; its localized
meaning is available from the glyph tooltip on hover or long press and remains
part of the row's accessibility label, instead of consuming inline text space.

**Extended actions — share, speech modal — belong to the pinned app bar's
`more_horiz` button, not the header.** There is no ellipsis inside the header.

## Title states

![Title states](diagrams/detail-composition-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Editing"]}
  [*] --> ReadOnly: title set
  [*] --> Editing: title blank (connector passes initialEditing)
  ReadOnly --> Editing: tap title / keyboard activate
  Editing --> ReadOnly: check button / Primary+S / Primary+Enter → onTitleSaved
  Editing --> ReadOnly: Enter / keyboard done action → onTitleSaved
  Editing --> Editing: Shift+Enter → newline
  Editing --> ReadOnly: focus lost → commit (deferred one frame)
  Editing --> ReadOnly: close button / Esc → revert
  Editing --> ReadOnly: title arrives from outside while the field is blank → adopt, unfocus
```

</details>

**A blank title opens straight into the editor.** The connector passes
`initialEditing: data.title.trim().isEmpty`, keyed by task id so the decision is
re-made per task. Naming the task is the one thing every new task needs, and the
title was previously a read-only label whose only affordance was a hover cursor.

**A title set elsewhere reaches an open editor only when it holds nothing.** The
task agent often names a blank task moments after it opens, while the auto-opened
editor is still focused and empty. `didUpdateWidget` then closes the editor, drops
focus and shows the new title — blank text would be discarded on commit anyway, so
nothing is lost. Anything the user typed wins: the editor stays open and keeps its
text and focus. With the editor closed, the controller just follows the title.

**ReadOnly** renders as plain text in Heading 2 Bold at 1.15 line-height, so a
wrapping multi-line title reads as one cohesive block. **The whole title is the
edit target — there is deliberately no trailing pencil glyph**, because a
persistent pencil drifted into a dead gutter beside short or wrapping titles. The
affordance is carried by the hover click-cursor, an "Edit title" `Semantics`
button, and keyboard activation. The title spans the full content width and wraps
freely; no control rides this line.

A **blank** title is the exception: it renders an imperative prompt ("Name this
task") at `text.mediumEmphasis` and `w400` inside real field chrome — a
`decorative.level01` hairline on `surface.enabled`, `step4`/`step3` padding. It
used to show the same "No title" *report* the task list shows, in italic, with no
box: the largest mark on a new task's page announced an absence and offered
nothing. The lighter weight matters as much as the paler ink — at the title's own
weight, readers took the prompt for the task's actual name.

**Editing** uses the identical box with the border escalated to
`interactive.enabled`, so focusing changes colour and nothing else — no text jumps
under the caret. Its nearest `AppCommandScope` owns catalog-driven Primary+S save
and Escape cancel, so the command palette sees the same actions and platform
binding as the rest of the app.

Three rules govern getting *out* of edit mode:

- **Bare Enter commits, on every platform; Shift+Enter is the newline.** Typing a
  name and pressing Return is the most common action on this screen, and it used
  to bury a line break in the title and leave the editor open with no feedback.
  Primary+Enter and Primary+S are kept as aliases, since they were the documented
  gesture and the command palette still advertises Primary+S. The newline moves
  to Shift+Enter — a keyboard that has a Shift to press is the only one that
  wanted a multi-line title in the first place. A phone keyboard's `done` action
  commits too, since that is the control a thumb actually reaches for.
- **Losing focus commits**, deferred one frame and re-checked. Tapping the ✕ takes
  focus away *before* the cancel handler runs, so a synchronous commit would save
  the very text the user asked to discard; by the next frame `_cancelEdit` has
  cleared the flag and the listener backs off. Committing rather than discarding
  is the less surprising of the two outcomes — the text is in front of the user
  and they typed it.
- **The ✓/✕ pair stays hidden until the field differs from the title it opened
  on.** On an auto-opened blank task both would be no-ops, and an enabled-looking
  ✕ on a task the user just created reads as "delete it". The check uses
  `interactive.enabled`, not `alert.success` — that hue is the app's own *Done*
  status, and spending it here put two unrelated greens in one small box. Both
  targets are `step9` (48 pt).

## The metadata summary, the fly-out and the column

The header body is Crumb → Title → AI one-liner → Summary:

1. **Crumb** — `category / [project | No project]` separated by a literal `/`.
   No label chips here.
2. **Title** — full width, tap to edit.
3. **AI one-liner** — an optional, fully wrapping AI-accent summary. It
   preserves the last value during background refresh and grows vertically
   rather than truncating useful context.
4. **Summary** — one compact lane (`TaskMetaSummaryLine`) of informational
   read-outs plus the "Details" fly-out trigger. The trigger renders **only
   when a fly-out is on offer**: `DesktopTaskHeaderConnector` passes a null
   `onOpenDetails` where a details column already carries those rows, and the
   lane then ends at its facts.

**Without a category the crumb renders nothing at all**, and the summary lane
carries a dashed "Set category" offer (verb-form, muted shell, fully-rounded
— it is an action) that opens the category picker directly; the fly-out's
Category row covers the same edit once a category exists. The crumb segment
and the dashed offer never coexist. A project is scoped to a category —
`ProjectRepository.linkTaskToProject` refuses a cross-category link — so an
uncategorized task cannot acquire one, and the connector passes a null
`onProjectTap`; the separator and the project segment appear only once a
category is set.

**The project picker is the project adapter over the shared
`EntityPickerSheet`** (`ProjectSelectionModalContent`), so it looks and
behaves like the category and label pickers rather than being a bare row
list: a design-system search field filters the category's
privacy-compatible projects by title, the project the task is in is pinned
first and marked by the selected band alone — no check, so its status chip
lines up with every other row's — and a "No project" row to unlink sits under it — offered
only while the task *has* a project, and suppressed when a search has
filtered that project out, the same rule the category picker applies to its
Clear row. Each project row carries its status chip, folded into the row's
accessible name. A pick writes through `ProjectRepository`, and a write the
repository refuses (category or privacy no longer agree) keeps the picker
open with an inline error callout above the search field instead of closing
on a link that did not happen. A category with no projects says so in the
sheet's empty state rather than reporting a search that found nothing.
While the Projects tab is reachable, every project row — the pinned current
one included — also carries an open action at its trailing edge, named after
its project: it closes the picker *without* writing a link and beams to
`/projects/<id>`. Reachable means both gates a beam passes through: with
`enable_projects` off, `NavService` resolves the path to the first enabled
tab's root (Tasks) instead, and while wide lockdown hides Projects
(`NavService.isDelegateAllowed`) it refuses the beam outright. Either way the
arrow would not open the project, so it is not offered.

**A typed title no project carries offers to create it.** The sheet's create
row (`project-picker-create`, worded *Create project “<typed>”* through
`EntityPickerSheet.createLabel`, so it never reads as an existing project) appears for a query that is not, compared whole
and ignoring case, the title of a listed project; tapping it (or Enter) calls
`createProjectWithAgent` (`lib/features/agents/service/project_creation.dart`,
shared with the Projects tab's create form): an open project titled as typed,
in the task's category and with the task's privacy — the only kind this picker
lists and `linkTaskToProject` accepts — plus the project agent a template
provides. The picker then links the task to it and closes. The category's
list reloads on its own schedule (the write's notification invalidates it, so
the reload can land before or after the link), so the body keeps the new
project in `_created` and merges it into the rows, the create offer and the
pick until the list carries it; a failed link can then be retried from its
row instead of creating a second project. A refused or failed create keeps the sheet open with a
callout; a picker dismissed while the project is being made still links the
task to it (`TaskMetaPickers.linkCreatedProjectAfterDismiss`), since the sheet
will no longer pick it — but only while the task's project is still the one
the picker opened with, so a choice made in the meantime is never overwritten. To refine the name, status or target date the user reopens the picker
and uses the new row's open action, which beams to the project's page.

**Metadata is set once and rarely changed, so it no longer wears
always-visible button-styled chrome.** The summary lane is read-outs only:
`[status] → [blocked-by?] → [priority] → [due?] → [estimate?] → [labels?] →
[people?] → [AI cost?] → [Set category?] → Details`.

**A task that no longer exists says so.** While the entry loads, the page
holds its quiet loading shell; once the load has finished (or failed) without a
task, it shows *This task no longer exists* rather than a shell that would wait
forever. An agent card whose agent failed to load shows one quiet line with
*Try again* (`AiSummaryLoadError`) instead of vanishing as if the task had none.

**Narrower than `kActionListContentMaxWidth` (520), the lane is two lines, not
one wrapped lane.** One lane wrapped into three uneven rows on a phone, with
Details stranded alone on the last. The decision facts — status, blocked-by,
priority, due — take the first line; the rest the second, where two or more
labels read as their count (`2 labels`), and two or more people as theirs
(`2 people`), so the line fits in English and German.
A due date within a day of today reads as the list's own section words (`Due
Today`, `Due Tomorrow`, `Due Yesterday`); further out, the device's numeric
date.

**The estimate is a read-out in the lane, not only a fly-out row.** "How big
is this, and how far along?" is answered at the same glance as "when is it
due?": the tag reads tracked-of-estimated as compact units (`45m of 1h 30m`)
behind the timer glyph, with the 36×6 `TaskEstimateProgressBar` the
pre-redesign header chip carried — the same bar `TaskMetaSection`'s Estimate
row draws, so the two densities never disagree. Overtime escalates the tag to
the tinted alert shell, the way an overdue due date does. A null estimate, or
one under a whole minute (which the units could only render as `0m`), leaves
no trace, the way a missing due date does. The tracked figure
comes from `taskProgressControllerProvider` through the connector, read with
`.value` so a time-entry write recomputes without blanking the tag.

**The AI cost sits in that lane, not behind a panel.** What the machine has
cost on this task is readable at the same glance as its status, through the
shared `AiCostIndicator` in its compact leaf-and-amount form. It is a fact
about the *open* task, so it lives on the detail surfaces only — the browse
list stays a list of tasks, not of invoices. It renders nothing until the task
has recorded AI
calls, so the lane is unchanged for a task that never met the machine. Its tap
opens the task agent's `AgentInternalsPanel` — the per-model token breakdown
with input, output and cached tokens and the cache-hit rate, which no task
surface shows. A task without an agent has no internals, so there the tap
falls back to the fly-out; where the details column is already mounted the
connector passes `TaskAiCostIndicator.inDetails`, which drops that fallback
for the same reason the Details trigger stands down there. The section's own **AI spend**
row keeps the fuller cost / energy / carbon read-out — the same fact at two
densities, not two facts.
Every read-out wears `DsPillShape.tag` — the tight `radii.xs` (4) corner —
so a fact can never be mistaken for the fully-rounded filter/action pills
elsewhere on the page. The one lever in the lane, the **Details** trigger,
keeps the fully-rounded interactive pill shape. Tapping any **editable**
read-out — status, priority, due, estimate, labels, people — opens the same fly-out, so a tap on
the fact lands on its editor. The AI cost is the exception: it has no editor, and
its tap opens the agent's token breakdown rather than the task details, which
stay on the Details trigger and the editable read-outs.

### One section, two hosts

`TaskMetaSection` lists every attribute as a descriptive **label + value**
row — Status, Priority, Category, Project (once a category exists), Due date,
**Estimate**, Labels, Goals (while `enable_unified_goals` is on), People (while
`enable_relationships` is on), and an AI
spend row for tasks with recorded AI calls. People are the relationships
feature's `RelationshipLink`s to the task — the rows that put it on each
person's timeline — read through `taskPeopleProvider` and changed through
`taskPeopleEditorProvider`, two seams in
[`task_people_ports.dart`](../../../lib/features/tasks/state/task_people_ports.dart)
the composition root fills, since tasks rank below relationships. There is no
people field on `TaskData`: the link is the one record, so the task and the
person's page cannot disagree. Goals are the goals feature's `GoalLink`s to
the task (ADR 0194), behind the same kind of seam
([`task_goal_ports.dart`](../../../lib/features/tasks/state/task_goal_ports.dart),
filled by
[`task_goal_wiring.dart`](../../../lib/beamer/task_goal_wiring.dart)): the row
names the goals the task serves and opens the goal picker, and the task's
*Linked from* list leaves goals out. Each editable row opens its picker through the shared
`TaskMetaPickers` (also used by the crumb). In the fly-out the picker slides in as the
sheet's next page, and creating a category or label from it is one page further;
nothing opens on top. From the crumb and the column, where there is no sheet yet, the
same picker opens a sheet of its own. The section watches the task
so a persisted edit updates the open host immediately. The Estimate row keeps
the `{tracked} of {estimate}` read (`1h 30m of 2h`, never a clock-like
`01:30 / 02:00`) plus the small progress bar, escalating to error ink when
tracked exceeds the estimate.

### The estimate picker answers in one tap

Opening Estimate lands on a row of **quick-pick chips** above the duration
wheel, not on the wheel alone. The chips are the same affordance the habit
completion sheet gives a measurable — `DsPillVariant.outline` at the canonical
28pt shell, `spacing.step2` apart in a `Wrap`, `spacing.sectionGap` down to the
wheel — because the problem is the same one: a user reaches for the same
handful of values over and over, and a wheel charges a scroll for each of them.

![The estimate picker answers in one tap](diagrams/detail-composition-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Committed"]}
    [*] --> Open: tap the Estimate read-out
    Open --> Committed: tap a chip (writes, pops)
    Open --> Open: tap the chip already holding the estimate (pops, no write)
    Open --> Spun: scroll the wheel
    Spun --> Committed: Done
    Open --> Cleared: Clear
    Open --> [*]: dismiss
    Committed --> [*]
    Cleared --> [*]
```

</details>

A chip **commits and closes** — pop first, then await the write, the order
`Clear` already used — so the common case costs one tap rather than a scroll
plus a confirm. Re-tapping the chip that already carries the task's estimate
closes without writing, so a confirming tap does not push an update or a sync
message. The wheel stays for everything else and is deliberately **unframed**:
it is the fallback now, and the bordered card it used to wear made the escape
hatch the largest object in the modal.

The four values come from `taskEstimateSuggestionsControllerProvider`, which
ranks the estimates actually set on tasks over the last 90 days
(`JournalDb.getRankedTaskEstimates`) — popularity picks the set, duration sorts
it shortest-first, and a history too thin to fill the row is topped up from a
30m / 1h / 2h / 4h starter ladder so a fresh install still opens on chips. The
query honours the `private` flag like every other task read, and only ranks
whole-minute durations, which is what lets the row key on `inMinutes` without
two values colliding. Because the row is kept alive for `dashboardCacheDuration`,
the controller also *subscribes* to that flag and invalidates itself when it
changes: a cached row would otherwise outlive the visibility decision that
produced it.
Labels use `formatRangeDuration`, the same compact form the header's estimate
read-out speaks, so tapping `2h` produces a header that says `2h`.

The chip matching **the value on show** reads `selected` — the task's own
estimate as the modal opens, then whatever the wheel is spun to, so the row and
the wheel can never state two different answers to "what is the estimate". This
chip *overwrites* rather than appends, so the selection doubles as the read-out
of what is about to be replaced. Making that visible needed a design-system fix:
`DsPillVariant.outline` had ignored `selected` in everything but label weight,
and now takes the `surface.selected` fill and the full-alpha interactive border
the other variants do — which the habit sheet's quick-record chips inherit.
Selection carries no leading glyph, deliberately: fill, border and weight say it
in three channels without changing a chip's width, so spinning the wheel moves
the selection between chips without reflowing the `Wrap`.

A caption above the row — **"Tap to save and close"** — states the commit
contract in terms of the outcome rather than the gesture, because a `Done`
button sits at the bottom of the same sheet and otherwise teaches that nothing
is saved until it is pressed. Until the ranking lands, the row renders
the starter ladder in `DsPillVariant.muted`, the design system's placeholder
variant: the real row's shape and height at any text scale, and not tappable.

The section has two hosts, and `TaskMetaDensity` is the only difference
between them:

| Host | Density | When |
| --- | --- | --- |
| `TaskMetaFlyout` (`SheetPages.show`) | `wide` — label column (`step12` = 96) beside a value column | Everywhere the column does not fit: phone, narrow pane, list pane visible |
| `TaskMetaColumn` | `narrow` — label stacked above its value | Focused task, pane ≥ `kTaskMetaColumnMinHostWidth` |

The narrow density stacks rather than narrowing the label column: at
`kTaskMetaColumnWidth` (320) a fixed 96 pt label column either starves the
values or clips a long localized label — German "Fälligkeitsdatum" does not
fit beside its own date.

**A status pick closes a dismissible host.** The status write is the one edit
in the section that plays a *celebration* — `TaskStatusSummaryTag` wraps the
header's status read-out in `CompletionCelebration`, so moving a task to Done
blooms a glow and throws a spark burst on the pill directly behind the panel.
`TaskMetaSection.onStatusPicked` is how the host gets out of its way:
`TaskMetaFlyout` closes its sheet, the persistent column passes
nothing. `TaskMetaPickers.showStatusPicker` fires it the instant the picker
returns a status and **before** `updateTaskStatus`, so the panel's exit runs
during the write rather than over the burst it triggers. No other row reports
back — editing a second attribute in the same visit stays possible.

Dismissing the host takes the picker's `context` and `ref` with it, so the
[Blocked follow-up prompt](relationships.md#where-it-surfaces)
is set up *before* the pick: the blockers are read through the
`ProviderContainer`, and the prompt is presented on the hosting navigator's
**overlay** context — a descendant of the navigator, so `Navigator.of`
resolves back to it, and it outlives every route on it. Without that, a write
slower than the panel's exit animation would silently swallow the prompt.

### The details column

`TaskMetaColumn` is the Linear-shaped layout for a **focused** task: once the
list pane is collapsed, the freed width buys a third column rather than a
wider task. `TasksRootPage` mounts it as a peer to the task page — its own
title, a hairline left rule, and its own scroll, so glanced-at metadata does
not move when the task beside it scrolls.

Four conditions, all required:

- the task chat companion is closed (see [query chat](../agents/query-chat.md));
- no document of the task is open: it [stands there](../documents.md#beside-its-task-or-over-it);
- the list pane is collapsed **and** a task is selected — the column is the
  focus-mode layout, not a permanent fourth column; and
- the detail pane measures at least `kTaskMetaColumnMinHostWidth` (960).

The gate reads the **pane's own constraints**, not `MediaQuery`. The
navigation sidebar can be collapsed, so a window width answers the wrong
question by up to 256 points. Below the floor the metadata falls back to the
fly-out rather than squeezing the work it describes.

The pane keeps **one tree shape in every state** — always a `Row`, with the
column as an optional trailing child. Swapping between "task" and "Row(task,
column)" would rebuild `TaskDetailsPage` from scratch on every collapse,
losing its scroll position and its state.

Summary-lane treatment carries over the accessibility decisions the old pill
lanes earned:

- **The status read-out is the lane's only tinted accent** (active statuses
  keep their 18% wash; Open and Rejected use the neutral filled + bordered
  shell, Rejected struck through at medium emphasis); priority carries urgency
  via a coloured glyph; the due read-out escalates to a tinted accent only
  when due today or overdue, and reads at high emphasis otherwise.
- **The status label text stays at the high-emphasis text colour, not the
  accent** — accent-on-accent-tint fails WCAG. Its colour identity is carried
  by the translucent tinted fill plus a per-status glyph.
- **Priority spells the level out** (Urgent / High / Medium / Low) rather than
  the opaque `P2` code. The compact `P{n}` form is retained only for picker
  rows and AI-context strings.
- Neutral filled tags carry the quiet 1 px `decorative.level02` border for a
  legible boundary against the near-same-tone surface.
- **Labels compress into one read-out** — two names plus a `+N` suffix, led by
  their colour dots — instead of a lane of per-label pills; the full list
  lives in the fly-out's Labels row. **People** read the same way behind the
  people glyph, with their own People row.
- The **blocked-by chip** (link-derived readiness, ADR 0042 §4) stays on the
  page beside the status read-out: it is an alarm, not routine metadata, and
  navigates to the blocker rather than opening the fly-out.

Spacing encodes grouping: inter-tag gaps (`step2`) are tighter than each tag's
internal padding (`step3`) so the lane reads as one anchored cluster, and
**run spacing is a step looser than the inter-tag gutter** (`step3` against
`step2`) so a wrapped lane still shows its row break. Vertically, `step4`
separates the breadcrumb from the title and a tighter `step3` bonds the title
to its metadata; the header's own bottom padding is only `step2`, because
whatever section follows brings its own leading padding.

**Nothing in the header adds horizontal inset** — not the outer padding, not the
crumb segments. The page owns the gutter (see above).

`TaskCompactAppBar` and `TaskExpandableAppBar` surface the task title in
`subtitle2` once the scroll offset passes a threshold, so the title stays visible
as the header scrolls away. Both app bars also carry a desktop-only
knowledge-graph entry point (`Icons.hub_outlined` → `TaskKnowledgeGraphPage`,
gated by `knowledgeGraphEntryPointEnabledProvider`), so the graph is one tap
from the task without competing for header space on mobile.

On desktop, list focus mode conditionally adds the restore-list overlay inside
a stable `Stack` parent. The task detail subtree never changes parent while the
list hides or returns, preserving scroll position and other local widget state.
The restore control remains distinct from Back, which continues to traverse the
linked-task detail stack. The desktop split also owns the primary search command:
invoking it from the focused detail restores the offstage list, then delegates
to the still-mounted tab to expand and focus task search on the next frame.

A cover is chosen three ways: *Set cover* in a linked image's `•••` menu, a
generated one from a linked recording, or *Paste as cover* in the task's own
`•••` menu, which reads the clipboard only
once tapped. The paste imports
the picture as an image linked to the task — collapsed, since the cover
already shows it, and in the task's category — then sets `coverArtId`.

When the expandable app bar has cover art, the whole artwork is an interactive
image surface. A tap opens the same full-screen, zoomable viewer used by linked
image entries, including rotation, download and zoom controls. The cover uses a
task-specific Hero tag so an expanded linked image lower on the same detail page
cannot become the transition source by mistake. While the cover's file is not
on disk yet — a demo cover still downloading — `CoverArtBackground` draws the
image's ThumbHash stand-in under the same scrim with nothing to tap, and the
picture fades in over it once the file watcher sees it land; a cover without a
hash collapses to nothing, as before. The same `ThumbHashBackedImage` handles
the list thumbnail and the linked-image card (see
[demo mode](../demo.md#the-stand-in-while-it-downloads)). On a wide detail workspace the
art remains centred at the shared detail-content maximum width instead of
stretching across the whole window. Once the cover scrolls away, the compact
title renders on the toolbar's level-01 surface and therefore uses the standard
high-emphasis toolbar text token in both themes.

The header is exercised in isolation under **Widgetbook → Tasks → Desktop task
header**, whose Playground drives priority, status, category, due date, labels and
the editing flag through in-page controls — no Riverpod needed, because the
presentational widget takes plain data and emits callbacks.

# Section surfaces

Most section cards render on `TaskDetailSectionCard`: solid `background.level02`,
`radii.l`, a subtle `decorative.level01` border, **no gradient and no drop
shadow**. This matches the task-list item surface, so the detail page reads as
part of the same system.

**Linked tasks, pull requests, documents and checklists are `DsEdgeActionCard`s**: a `DesignSystemSectionCard`
whose one action, a `DsEdgePill` on the top border, also names it, so the card has
no title and no other header control. A checklist's pill is
[its name, ring and count](checklists.md#one-control-the-name-on-the-cards-edge), and opens what can be done with it. Above `TextScales.large` the pill moves inside
the card. The room the pill's upper half needs belongs to the widget, or taps there
would be lost. Its lower half is kept clear by a strip above the card's content,
which `childClearsPill` drops where the first row's own padding does that (documents),
so the row's hover fill meets the border. The linked-tasks card groups its rows by relation and shows five of
them until *Show all* is tapped.

**A section with nothing in it shows nothing**, so no button stands on the page
by itself. The first of each kind is added from the action bar's Add sheet
(`CreateEntryModal`), and what is added there shows on the page at once:

| Row | What appears | Focus target |
|---|---|---|
| Add a checklist | the stored checklist, [open with its first item's field ready](checklists.md#one-control-the-name-on-the-cards-edge) | `newChecklist` |
| Add linked task | [an empty linked task](relationships.md#the-empty-linked-task), with the sheet that fills it on top | `linkedTaskDraft` |
| Write a document | the document, in its editor | `documents` |
| Link a pull request | the link sheet; the section once [one is linked](../github.md#a-task-that-tracks-pull-requests) | `pullRequests` |

The page scrolls to it: each target has a `GlobalKey` on the page, and
`_scrollToSection` retries until what it marks has mounted.

**The AI Summary card is the deliberate exception.** It is
[`AgentCardShell`](../agents/ui-surfaces.md#the-shared-card): the page's own
`dsCardSurface` fill inside a violet `aiCard.edge` outline with a flat
`aiCard.edgeHalo` ring. Proposal-kind chips draw from `color.proposalKind.*` so
chip colours stay tokenized, and all accents route through
`color.aiCard.accent`.

Some text styles inside the card override the base token's line-height to hit the
spec's tighter rhythm. **That gap is a documented follow-up** — the eventual fix
is a `compact` density tier in `tokens.typography.styles.*` rather than continued
call-site tuning.

# Scroll stability

The page opens in one step: `FirstLoadHold` keeps its loading shell up until
`taskPageReadyProvider` has every read that decides a band's height
([the rule](../../conventions/stay-while-reload.md#reading-not-read-yet-as-none)).
What follows is about changes after that.

`TaskDetailsPage` wraps its scroll view in `TaskScrollStabilityScope`, which has
three region-adapter modes over one `ViewportStableScrollController`:

| Adapter | Behaviour |
|---------|-----------|
| `ViewportStableAnimatedSize` | Animates generated entry text and nested AI-response height, arming only when the region is fully above the viewport |
| `ViewportStableSizeReporter` | No motion — used by the header band, the guide band and the AI card band, because their content already owns its own animations. **Fully above the viewport, it absorbs every height change by itself, with no hold armed.** Still in view, it reports only while a suggestion-resolution hold is armed; whichever edge the page pins lies *below* both bands, so their deltas are then absorbed unconditionally |
| `ViewportStableSizeReporter(offscreenOnly: true)` | Wraps the checklist, linked-tasks, pull-request and documents bands, absorbing by itself once the band is fully above the viewport, and while still in view reporting only while the page armed the hold with `includeOffscreenRegions` — i.e. while the card is fully above the viewport and `_belowCardAnchor` pins the linked-entries seam. While the card is visible, a checklist or linked task growing *below* it is the visible reflow — new content appearing, only what lies under it moving |

The animated adapter measures its bottom edge in the containing viewport's own
coordinate space. It does not traverse route transforms above that viewport:
when Back reattaches a retained page, Cupertino's new `FractionalTranslation`
can still be unsized while `AnimatedSize.attach` invalidates the retained
region. Measuring globally at that point asserts before the route can lay out.
Detached or unsized regions/viewports do not arm a hold; subsequent off-screen
resizes retain the usual pre-paint correction.

**A band nobody can see never moves the page.** Each reporter measures its own
bottom edge when a relayout is requested and, if the band sits fully above the
viewport, takes the delta out of the scroll offset in that same layout pass.
That does not depend on the page having heard about the cause. It used to: the
page armed a timed hold when the open-proposal *count* changed, so a summary
rewritten by an agent wake, an unmet-request callout or the history band
resized the card with nothing armed, and the single box sliver shoved
everything under it (2026-11-28).

For a band still **in view** the reporters deliberately do not decide for
themselves: there the page has to pick a matching `ScrollAnchor` from the same
answer, and two mechanisms deciding independently would disagree over the
padding between their reference points and then fight each frame. A user's
scroll releases those holds, but not the above-viewport rule — an off-screen
collapse still running after a drag is taken out of the offset, so the content
follows the finger and nothing else.

## Which edge holds

The page arms exactly one post-frame `ScrollAnchor` per resolve, chosen by
whether the AI card band has scrolled fully above the viewport:

![Which edge holds](diagrams/detail-composition-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["visible"]}
  resolve["proposal resolves\n(tap, swipe or Confirm all)"] --> q{"card band bottom\nabove viewport top?"}
  q -- no --> visible["_cardBottomAnchor\npins the card band's bottom edge"]
  q -- yes --> off["_belowCardAnchor\npins the linked-entries seam"]
  visible --> h["header + card report\ndeltas pre-paint"]
  off --> h2["header + card + checklist +\nlinked tasks report pre-paint"]
```

</details>

**Card visible — the card's bottom edge.** Every resolved row collapses *inside*
the card, and on a Confirm-all the rows collapse one after another from the top.
Pinning the card's bottom keeps the rows still to come, the Confirm-all rail and
everything below the card exactly where they were; the collapse is paid for above
them, by the summary sliding down into the space the rows leave. The previous
design pinned the proposals section's *top*, which sent the whole visible page
racing upwards by the collapsed height — five rows is well over half a phone
screen — because the collapsing rows sit between that edge and everything the
user is looking at. Both the off-screen predicate and this anchor read the same
edge (`_cardRegionBottomGlobal`), so the decision and the point held can never
disagree.

**Card fully above the viewport — the seam below the work bands.** The user is
reading the linked entries; the card absorbs its own change, a checklist or
linked-tasks band still straddling the viewport top reports through the armed
hold, and `_belowCardAnchor` catches whatever slips past.

The two anchors are never armed together: they sit either side of the work
bands, so the correction that holds one moves the other by exactly those bands'
height change, which the other then reads as drift and undoes on the next
post-frame.

The guide, pull-request and documents bands come and go, and their reporters
do not: a reporter that is not mounted cannot report its band's arrival. So
each stays, empty, inside the entrance of a band that is always there — the
guide's with the header, the other two with the linked tasks — because an
entrance of its own would delay the ones after it. The app bar, which grows
when a cover arrives, sits in a `ViewportStableSliver`.

Each band carries a distinct, task-scoped `ValueKey`. `StaggeredEntrance` wraps
each child in a `flutter_animate` entrance and **keys that wrapper by the child's
own key** (wrapped, so a finder for the band still finds one widget). The column
therefore matches keyed bands by identity: a band that comes or goes ahead of
another — the guide being dismissed, the legacy body toggling — moves the later
bands rather than remounting them, so their state survives and no band's render
object, with its measured height baseline, is reused for another to emit a bogus
delta. An unkeyed band is still matched by position.

All adapters feed exact region-height deltas into the viewport's own layout cycle,
so **the content currently being read never paints at an intermediate displaced
position**. The scroll position also retains a temporary trailing extent when a
simultaneous shrink below the anchor would otherwise clamp the viewport; that
extent disappears once the user scrolls inside the real range. User scrolling
cancels the hold immediately, and the standalone journal-entry detail page stays
outside the scope. At the scroll origin the correction clamps: what a collapse
cannot give back above the viewport, the content below it moves up by.

What the card itself does to stay collapse-only — no unmount in a single frame
anywhere in the section — is the card's contract, in
[agent UI surfaces](../agents/ui-surfaces.md#proposal-acceptreject-motion).

## Known gap: insertions inside the below-card sliver

Both `ScrollAnchor`s pin **the top of a container** and are structurally incapable
of seeing an insertion or removal *inside* it. That is why the AI card's own
collapse needed the card band to report — and the same blindness remains one level
down: `_belowCardKey` sits on the `Center` wrapping the whole below-card column,
so it cannot see the linked-entries list change from within.

This is reachable from the agent's time-tracking proposals:
`sortedLinkedEntriesProvider` defaults to `newestFirst`, so a confirmed
`create_time_entry` or `update_time_entry` inserts at the **top** and pushes every
visible entry down.

The obvious fix — a `ViewportStableSizeReporter` around the linked-entries region
— **is unsafe as written**, because that region already contains
`ViewportStableAnimatedSize` wrappers reporting through the animated-size channel;
nesting the two would double-count every delta while a hold is armed. Two
candidate fixes, neither implemented: add nesting protection so an inner adapter
defers to an outer one, or anchor the topmost *visible entry* using the
`_entryKeys` map the page already maintains for scroll-to, which is correct under
top-insertion where a container anchor is not.

# AI integrations are consumed, not owned

The feature consumes AI-adjacent capabilities rather than owning them: the
AI-running animation wrapper, the automatic image-analysis trigger on dropped
media, AI-generated content in linked entries, and agent reports and pending
change sets displayed on task pages but generated elsewhere.

**That separation is deliberate.** The task feature owns the task experience; it
should not become a secret duplicate of the AI feature.
