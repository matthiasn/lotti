---
type: Feature Module
title: Projects
description: The middle layer between categories and tasks — a denormalized membership column, coalesced reads, and health that is agent-authored rather than locally guessed.
resource: ../../lib/features/projects
tags: [projects, grouping, health, agents]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-23T20:26:56Z }
stale_after: 2027-03-01
sources:
  - id: project-actions
    resource: ../../lib/features/projects/ui/widgets/project_recommendations_panel.dart
    title: Consolidated next steps and pending project actions
    last_modified: 2026-09-05
  - id: src
    resource: ../../lib/features/projects
    title: Projects feature source
    last_modified: 2026-12-23
  - id: queries
    resource: ../../lib/database/database_project_queries.dart
    title: Project queries and the coalescing wave
    last_modified: 2026-12-23
  - id: adr-0106
    resource: ../../docs/adr/0106-the-task-link-graph-across-devices.md
    title: ADR 0106 — The task link graph across devices
    last_modified: 2026-09-27
  - id: overview-providers
    resource: ../../lib/features/projects/state/project_providers.dart
    title: Overview snapshot, agent sidecars and the visible-groups filter
    last_modified: 2026-09-29
  - id: lifecycle
    resource: ../../lib/features/projects/service/project_lifecycle_service.dart
    title: Coordinated project deletion and agent compensation
    last_modified: 2026-09-04
---

Projects group related tasks, power the projects tab, and integrate with the
agent system so a project accumulates health signals, recommendations and
update-driven reports instead of just acting as a nicer folder.

**The visible experience is gated by `enableProjectsFlag`.** With it off there is
no top-level tab, no category projects section and no task project chip. Routes
may still exist, but the normal ways in are hidden.

![projects](diagrams/projects-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Repo"]}
  ProjectEntry["ProjectEntry"] --> Repo["ProjectRepository"]
  Repo --> Journal["JournalDb + PersistenceLogic"]
  Repo --> Links["EntryLink.project"]
  Links --> Tasks["Task membership"]

  Repo --> Overview["Projects overview snapshot"]
  Overview --> Filters["ProjectsFilterController"]
  Filters --> Tab["Projects tab UI"]

  Agent["Project agent"] --> Health["projectHealthMetricsProvider"]
```

</details>

# The data model

A project is a `JournalEntity.project` variant. `ProjectData` carries `title`,
`status`, `statusHistory`, `targetDate`, `dateFrom` and `dateTo`, plus free-form
body text through `entryText`.

**`ProjectStatus` has six variants**: `open`, `active`, `monitoring`, `onHold`
(with a **required reason**), `completed`, `archived`.

`monitoring` marks a project that is not closed but has **no time actively
scheduled** — touched only when something comes up before it can be declared
done. Day planning tiers by status: `active` forms the scheduled pool;
`open`/`monitoring`/`onHold` stay available at lower priority so something
noticed along the way can still be planned; `completed`/`archived` are
unavailable.

## Membership is denormalized

Tasks link to projects through `EntryLink.project`, **and** the database keeps a
denormalized `project_id` on tasks.

That column is the read path for "project of a task":
`JournalDb.getProjectForTask` resolves through `journal.project_id` (indexed)
rather than joining `linked_entries` and sorting. **It is kept in lock-step with
the latest non-hidden `ProjectLink` on every link and entity write**, so the
result is identical to the old join without its
`USE TEMP B-TREE FOR ORDER BY` sort.

## One project per task, across devices

A task is in at most one project, but the rule is enforced where each link is
written, and two devices that file the task under different projects while
offline each write one. Both links arrive everywhere. Every device still shows
the same project: the one shown is **a function of the stored rows** — the live
link with the latest `updatedAt`, then the greatest id — in
`_projectIdSubquery`, `projectLinkForTask` and
`JournalDb.getLiveProjectLinksForTask` alike. The other link stays live
underneath it.

So every project write reads **all** of the task's live links, not the one
shown, and replaces them in one transaction that first checks they are still
the ones it read
([ADR 0106](../../docs/adr/0106-the-task-link-graph-across-devices.md)):

- `linkTaskToProject` retires every live link to another project. When a live
  link to the target is already among them — the one underneath — it keeps
  that link instead of writing a second one for the same pair.
- `unlinkTaskFromProject` retires every live link, and with
  `onlyIfPrivacyMismatched` every link whose project differs in privacy from
  the task. The transaction derives that set again from its own snapshot and
  writes only when it is unchanged; when sync moved a link or a privacy flag
  in between, the unlink starts over from what is stored (three attempts).

Retiring only the link shown let the one underneath take its place: an unfiled
task appeared in the other project, filing it under that project did nothing,
and a move lost to a link stamped later by a device whose clock ran ahead.
`specs/tla/TaskLinkGraph.tla` (`TaskLinkGraphProjects`) found all three.

![One project per task, across devices](diagrams/projects-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["TwoLive"]}
  [*] --> Unfiled
  Unfiled --> Filed: linkTaskToProject
  Filed --> Filed: move (retires every other live link)
  Filed --> TwoLive: another device filed it elsewhere, offline
  TwoLive --> Filed: move, on any device
  TwoLive --> Unfiled: unfile, on any device
  Filed --> Unfiled: unfile
  note right of TwoLive
    Both links live; every device shows
    the later updatedAt, then the greater id
  end note
```

</details>

## Membership is scoped to category and privacy

`linkTaskToProject` re-reads both entities and refuses a link whose two sides
disagree on category or privacy. The fresh privacy check closes the async gap
between resolving a project for task creation and persisting its link: if sync
changes project privacy in between, the link is rejected and the creation path
soft-deletes the new task. Nullable privacy is normalized with `?? false`, so
legacy `null` and explicit `false` are both public and remain link-compatible.
`createTask` also rejects conflicting explicit-project and linked-entity privacy
before writing anything; it does not silently downgrade either context. If an
assignment race requires cleanup and that cleanup cannot be confirmed, creation
throws instead of claiming success. The Tasks tab catches that failure, shows a
localized error, and does not navigate to the failed task.
The task header filters its project picker to the same normalized privacy, so
it does not offer a choice the repository must reject. Project-agent
`create_task` calls pass the project's privacy into task creation before
linking. A category can still move after linking, and that
write is nowhere near the link, so the category rule has to be re-checked there
too.

**`EntryCategoryMove` does that for the task side**: it drops the project link
of every task it moves when the new category is not the project's own, after
the category writes. A move the app died in before the unlink is finished at
the next start (`EntryCategoryMove.replay`), so a crash does not leave the task
in one category and its project in another (ADR 0122).

![Membership is scoped to category and privacy](diagrams/projects-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Linked"]}
  [*] --> Unlinked
  Unlinked --> Linked: linkTaskToProject (same category and privacy)
  Linked --> Linked: task category re-picked unchanged
  Linked --> Unlinked: task category changed or cleared
  Linked --> Linked: project category change rejected
  note right of Linked
    Membership always resolves to one category
  end note
```

</details>

The comparison is against **the project's** category, not the task's previous
one — re-picking the category the task is already in leaves the two in
agreement, so there is nothing to drop. It stays a comparison when the category
is cleared: a project that carries a category is dropped, and an uncategorized
project is kept, since `null == null` is exactly the pairing
`linkTaskToProject` would still accept. Uncategorized projects are real —
`createProject` takes a nullable category, and `createTask(projectId:)` copies
the project's category onto the new task, `null` included.

The lookup deliberately does **not** go through `getProjectForTask`. That read
honors the private gate, so a private project resolves to null while private
entries are hidden; a cleanup reading that as "no link" would skip the stale row
and let it reappear the moment they are shown. `getLinkedProjectForTask`
resolves the live `ProjectLink` and its project entity directly, neither of
which is privacy-filtered.

A task whose category write did not land is not swept. A failed write means the
entity was not found — deleted since it was read, or never there — so it keeps
the category it had, and its project is still correct for it.

Privacy toggles follow the same invariant. After a task privacy write commits,
`EntryController.togglePrivate` requests a conditional repository unlink. Its
transaction rechecks the membership and both entries without the private gate;
a concurrent replacement link or newly matching privacy is preserved.
The cleanup does not run after a failed privacy write, so a task that stayed
public cannot lose a still-valid public-project membership.

The sweep covers the entries the same call re-categorized, not just the edited
one. `getLinkedEntities` is **not filtered by link type**, so the propagation
loop rewrites the category of linked *tasks* along with the timers and images it
is aimed at; each of those gives up a now-foreign project too. A `ProjectLink`
runs project → task, so a task's own project never appears in that list.

Only the task detail header changes a task's category
(`CategorySelectionIconButton` excludes tasks and events explicitly), so the
controller is the single funnel this rule has to sit in.

**Project category changes are guarded, not bulk migrations.**
Both editors save through `ProjectRepository.updateProject`, which rejects a
category change while any task remains linked or any live project agent exists.
Updates share the per-project mutation coordinator with agent provisioning, so
the cross-store guard cannot race a locally created agent.
The task guard uses unfiltered denormalized membership, including hidden private
tasks. Neither editor rewrites task categories, attachments, membership or
agent permissions as a side effect of changing the project category.

Synced category moves are reconciled through `ProjectActivityMonitor`.
`ProjectAgentService.updateProjectAgentScopes` shares the provisioning/deletion
coordinator, rechecks the current journal scope after waiting, and reads agent
identities and assigned templates inside its transaction. Only global or
matching-category templates retain their agents; missing, deleted, wrong-kind,
or incompatible templates cause retirement without granting the new scope.
Unchanged valid scopes produce no writes or notifications, and unrelated
identity preferences are preserved. Reconciliation
does not classify the remote edit as local activity or schedule a wake.

# Two hot reads are shaped for bursts

**`getProjectForTask` is microtask-coalesced.** `projectForTaskProvider` is an
autoDispose family, so a task list mounts one lookup per visible row. Instead of
N single-task queries, concurrent callers in the same microtask merge into **one
wave**:

![Two hot reads are shaped for bursts](diagrams/projects-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant Rows as "N task rows (projectForTaskProvider)"
  participant DB as "JournalDb.getProjectForTask"
  participant Wave as "_PendingProjectForTaskWave"
  Rows->>DB: getProjectForTask(taskId) xN (same microtask)
  DB->>Wave: merge taskId
  Note over Wave: one scheduleMicrotask per wave
  Wave->>DB: getProjectIdMapForTasks({all task ids})
  Wave->>DB: getJournalEntitiesForIdsUnordered({distinct project ids})
  Wave-->>Rows: each caller resolves its project from the map
```

</details>

**`watchProjectsOverview` debounces refetches.** `UpdateNotifications` already
coalesces sync bursts (~1 s) and local edits (100 ms); the repository adds a
300 ms debounce so remaining back-to-back batches collapse into a single rebuild.
The first fetch on subscribe stays immediate, and the in-flight
`fetching`/`pendingRefetch` guard is preserved.

# The overview is grouped DTOs

The tab is driven by `ProjectsOverviewSnapshot`, `ProjectCategoryGroup`,
`ProjectListItemData`, `ProjectTaskRollupData` and `ProjectsFilter` — **not raw
entities** — so the UI renders grouped rows without recomputing counts,
categories and rollups in each widget.
Each row's project-agent sidecar — the one-liner, whether an agent exists, and
the name of the inference profile that agent is assigned — is resolved in bulk
reads when the snapshot is assembled (links and latest reports, plus — only
while the profile switch below is on — identities and one cached read per
distinct profile), then stored on each
`ProjectListItemData`. Rows therefore render a stable subtitle without one
provider/query chain per card, and local search matches the same one-liner text
that the list displays. Both the project row and the task row show their
one-liner in full, however many lines it takes. The named profile is the one the agent
runs on: `AgentConfig.assignedProfileId` (a profile the user gave it, nothing
for a disabled setup, the legacy `profileId` otherwise; template and model
fallbacks are not assignments), and for an agent that follows its category the
profile the row's category names now — read from the snapshot's
`CategoryDefinition` — else the Settings default. The filter sheet's *Show inference profile* switch
(`ProjectsFilter.showInferenceProfile`, off by default and kept by
`resetToCurrent`) puts it on each row as a tag — the profile name, a muted
*No inference profile* for an agent without one, or a warning *Inference
profile missing* for an agent assigned a profile that no longer resolves (its
wakes abort) — so agents still on the template's built-in model can be found
one by one. Flipping the switch reloads the overview, which keeps the list on
screen while it does. `ProjectListItemData.inferenceProfileLoaded` records
whether a row's profile fields were actually looked up: until the switched-on
reload lands — or when it fails and the row falls back to a sidecar cached
while the switch was off — the row shows no tag rather than passing unread
fields off as *No inference profile*. While the switch is on the overview also
watches `AiConfigRepository.watchProfiles()` and reloads when a profile's
id → name map changes, since profile edits emit no project or agent
notification; a rename shows the new name and a deletion (local or synced)
turns into the missing warning, while edits to a profile's model slots do not
reload. It is a display switch, so it never counts as an active
filter and the name is not searchable.

The same sidecar carries `ProjectListItemData.reportStale`, from one batched
`getAgentStatesByAgentIds` read: whether the agent's summary is out of date
(see [stale reports](agents/project-and-event-agents.md#stale-reports-and-update-slots)).
A stale row leads its meta line with a warning glyph and *Out of date*, ahead
of the progress, so a narrow row truncates the progress rather than the
warning. The filter sheet's *Only out-of-date summaries* switch
(`ProjectsFilter.onlyOutOfDate`) narrows the list to those rows. Unlike the
profile switch it is a filter: it counts as active, shows a removable chip,
offers *Clear filters* when it empties the list, and `resetToCurrent` turns it
off. Background enrichment
listens through `projectAgentOverviewUpdateStreamProvider`, which bulk-resolves
the affected agent IDs and emits only when at least one is a project agent;
unrelated task, event, day and improver writes therefore do not rebuild the
project query, task rollups, links and reports. Background enrichment
reloads preserve the last rendered snapshot, category-filter metadata, and
create affordance until the replacement is ready. Every relevant agent update
rebuilds `projectsOverviewProvider`, which puts it in a reloading state that
still carries the previous value; `visibleProjectGroupsProvider` maps that
value through the filter directly rather than with `whenData`, which in
Riverpod 3 turns a reload into a bare `AsyncLoading` and drops the value — that
made the whole list blink out and back on every agent update. If agent
enrichment fails, the replacement snapshot retains the last resolved sidecar
for each surviving project instead of dropping visible subtitles, their
searchable text or profile tags. If an
upstream repository refresh fails after data was rendered, the tab keeps that
previous list instead of replacing it with a full-page error.

`ProjectTaskRollupData.timeSpent` is the time tracked on the project's visible
tasks, shown on its own line of the row; a project without tasks shows none.
`ProjectRepository` reads it from the same `getBulkLinkedTimeSpans` the task
rows' `TaskProgressRepository` uses and takes the **union** over the whole
project, so an entry linked to two tasks, or two that overlap, count once. The
total is therefore below the sum of the rows whenever tasks share time.
Logging time carries only the task's and the entry's own IDs, no project or
task token, so the snapshot keeps both in `timeSourceIds` and
`watchProjectsOverview` refetches when one of them changes. A running timer is
the one lag: the task row follows it live, the project total only once the
timer is saved.

The default `Current` scope keeps open, active, monitoring and on-hold work in
view; `All` restores completed and archived projects. Projects sort by
actionability, then target date and recent activity by default, with target
date, recent and name alternatives. Category sections are collapsible, and
completion uses the interactive accent rather than pretending low completion
is a health warning. Projects with no tasks say so instead of showing a red
zero-percent ring. First-run, current-empty and filtered-empty states each
explain the state and offer the relevant recovery action.

On desktop the overview and selected detail share the standard resizable
list/detail traversal. Once a project is selected, Hide list enters focus mode:
the list and divider go offstage without being disposed, and Show list remains
available over every detail state, including initial loading and errors. A
desktop project detail never renders the mobile Back affordance because the
split has no parent route to pop; Back remains on the standalone mobile detail
route. There it matches the task detail's top bar: the `BackWidget` chevron at
the leading edge and the overflow menu at the trailing one, while the desktop
split keeps the menu in the title row. The primary search command restores a hidden list before focusing its
search field, so keyboard search never targets an offstage control. Toggling
focus mode changes only the restore-button overlay; the detail subtree stays
mounted under a stable parent. Tasks and Projects share the persisted collapse
preference and expanded list width. The focused header and body are centered on
the shared 960 pt detail
measure with its one standard horizontal gutter, keeping report lines and cards
readable when the list releases a wide canvas without double-insetting mobile
content.

Project chat uses the retained companion described in
[query chat](agents/query-chat.md#ownership-and-entry-points). Opening it may
temporarily hide the list to make room without changing its saved collapse
preference; Show list or keyboard search restores browsing and closes chat when
the list and discussion cannot both fit. Automatic list restoration after Close
keeps focus on the Ask control; an explicit Show list action focuses browsing.

Project detail actions preserve workspace continuity. Edit uses the
Projects-owned `/projects/<id>/edit` route on mobile and desktop, with an
explicit return path back to the selected project. The editor owns the complete
user-authored project record — title, description, category, status and target
date — while the detail surface keeps compact quick edits for category, status
and target date. Both paths write through the same detail controller, so draft
rebasing and save-failure behavior stay consistent. Add task creates a
project-linked task with the project's privacy, serializes concurrent taps and
project saves,
awaits the category's default task-agent assignment, then opens the task. If
that optional assignment fails after creation, the page reports the error but
still opens the already-linked task, preventing a retry from creating another
blank task. Back, system-back, task-row navigation and the overflow menu remain
locked until this mutation settles, so the page cannot be disposed between
creating the blank task and opening its editor. If
the explicit project link loses a race with sync or otherwise fails, creation
soft-deletes the new task before surfacing the error, preventing blank orphans.
The inline editor rebases only locally changed fields onto a concurrently synced
project; title and description controllers synchronize independently, so a
dirty description does not leave a clean, remotely updated title stale. The
description rebase carries only the local plain text onto the synced
`EntryText`, preserving newer markdown, rich-text and geolocation payloads. Save
locks Cancel, Back and system-back until persistence settles, preventing a
discarded route from racing the still-running write. The controller invalidates
pending edits when sync reports that the project was deleted. Description edits
replace only `EntryText.plainText`, preserving any markdown, rich-text and
geolocation payload attached to the project. The project
lookup is applied before task rollups are loaded, so a
slow or failed task query cannot delay tombstone handling. Overlapping reloads
are generation-guarded, so an older read that finishes after a newer deletion
cannot repopulate the editor and resurrect the tombstoned project on save.
Cancel and system-back exits discard the shared
editor draft before returning to the still-mounted desktop detail, so canceled
values cannot appear there or leak into a later inline save.

`ProjectLifecycleService` owns project deletion independently of the widget. It
resolves every live linked project agent, aborts their running wakes and retires
all of them, cancels queued/drain-owned jobs, and waits for their underlying
executors to settle before soft-deleting the project. An abort signal releases
the runner without cancelling its Dart future; the settlement barrier prevents
late tool/report writes from following the project tombstone. Immediately before that tombstone
write it re-reads the project inside the shared mutation coordinator, so the
vector clock cannot come from the stale entity captured before the confirmation
modal. Duplicate identities, runtime subscriptions and pending work cannot
outlive the project. A
retirement error aborts deletion instead of claiming success; when that error
followed a committed lifecycle write, the deletion path re-reads the agent and
restores its exact prior lifecycle before returning; dormant agents remain
dormant and do not regain subscriptions. After a failed or throwing project
write, the path verifies the tombstone before compensation. A committed
tombstone is treated as successful deletion; if deletion cannot be confirmed,
the reversible agent retirement is compensated so a live project cannot lose
its automation because the verification read also failed. Lifecycle compensation
attempts every retired identity even if one restore fails, then restores active
subscriptions. The detail keeps the last resolved identity during provider
reloads; route disposal cannot interrupt the service operation.

![The overview is grouped DTOs](diagrams/projects-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Deleted"]}
  [*] --> ResolvingAgents
  ResolvingAgents --> RetiringAgents: lookup succeeds
  ResolvingAgents --> Failed: lookup fails
  RetiringAgents --> DeletingProject: retirements and executor settlement complete
  RetiringAgents --> RestoringAgents: retirement throws
  DeletingProject --> Deleted: tombstone confirmed
  DeletingProject --> RestoringAgents: tombstone unconfirmed
  RestoringAgents --> Failed: compensation attempted for every retired agent
  Deleted --> [*]
  Failed --> [*]
```

</details>

Task creation and deletion
each hold the shared detail mutation lock through completion, preventing
overlapping edits, task creation, or deletion.

# Health is agent-authored

![Health is agent-authored](diagrams/projects-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Report"]}
  Report["Latest project-agent report"] --> Metrics["projectHealthMetricsFromReport"]
  Metrics --> HealthProv["projectHealthMetricsProvider"]
  Recos["projectNextStepsProvider"] --> UI
  HealthProv --> UI["Unified project-agent summary card"]
```

</details>

The detail pages pull project entity data, linked tasks, the latest project-agent
report, parsed health metrics from it, scheduled wake state, active
recommendations, pending project change sets, derived presentation data, and
the wake controls. The read-first surface uses the same intelligence-card
chrome, identity route, report expansion, automation toggle, countdown,
run-now action and setup route as Task Details. Project health and durable
recommendation/change-set actions remain project-owned content inside that one
surface instead of becoming competing cards or duplicating the report in the
editor. The AI surface appears above the task list. Under the task list,
`ProjectTimelineSection` shows what is linked straight to the project —
`LinkedEntriesWidget` over the project with its tasks hidden
(`hasNonTaskLinkedEntriesProvider`), the same cards, filters and sort a task's
entries have — and is absent while nothing but tasks is linked. The project
agent reads the same entries ([memory and compaction](agents/memory-and-compaction.md#scope)).

`ProjectActionBar` docks at the page's foot (`Scaffold.extendBody`), the same
glass strip as the task and entry bars, built on the same
`ActionBarRecording`: the shared record button comes first, and while a take
linked to the project runs it becomes the Stop of the bar's recording row,
beside the buttons when the bar has the room and under them when not
([recording UI](speech/recording-ui.md)); **Write a note** makes a note linked to the project and opens it on its
own page, since the project page has no editor to land in; **Import image**;
and the plus opens the Add sheet (`CreateEntryModal`) for the rest, handing
it the project it holds (`host`) so its rules apply from the first frame
rather than after a lookup. On a project host that sheet leaves out the timer — time is tracked on the
project's tasks — and the linked task, which would not be one of them (the
tasks panel adds those), and its own note opens on its page too. The four
round buttons fit a phone's width, so none gives way.
`ProjectAgentSummaryCard` reads **verdict first**. The `TldrHeader` subtitle
carries the health band tag and the report's age ("updated 2 h ago", from
`ProjectRecord.reportUpdatedAt` against `projectDetailNowProvider`); the agent
is named by Agent details, not in the header. The summary is the headline, set
through `TldrBody.headlineStyle` in `bodyLarge` and capped at
`kProseMeasureWidth`. A blocked task is a chip that names the first blocked
task in the page's order ("Blocked: title +N more") with the task list's own
blocked glyph, and opens it; the health rationale and confidence sit behind
Read more through `TldrBody.expandedDetail`, which earns the disclosure on its
own. Without a report the rationale is the headline instead, so it is never
shown twice.

`ProjectRecommendationsPanel`
renders two bands inside the card, each a `ProjectCardBand` whose rows sit in
one `ProjectCardRowList` (one frame, hairlines between rows). **Needs your OK**
holds every proposal that changes the project itself: a status change reads
"Status Active → Monitoring" from the page's `currentStatus`, led by the
target status's own glyph (`projectStatusIconFor`), with a primary **Apply**
and a quiet **Keep as is**, and it never swipes — changing the project takes a
tap. **Up next** holds the newest run's steps (`ProjectNextStepRow`, priority
as the leading glyph, the rationale up to two lines) and every `create_task`
proposal (`ProjectProposalRow` in its task form: its priority glyph, a
*Proposed* label before its description, **Add task** / **Dismiss**). A
proposed task stands ahead of the first step it outranks, ties keeping the
steps first. While a change is pending when it first appears, Needs your OK
leads; the order is then held for the session, so deciding never moves the
row under the tap.

Compact or wide is the rows' own width, not the window's: the band's content
width capped at `TldrBody.maxReadingWidth`, against
`ProjectNextStepRow.wideBreakpoint`, measured the same way by the panel and the
rows. Wide, a row's words keep `kProseMeasureWidth` and its actions form one
right-hand rail with the band header's **Add all as tasks** / **Dismiss all**.
Compact, the actions hang under each row's text, the swipe hint sits under the
heading, and the bulk pair moves under the list on a line of its own. What
keeps the proposals from growing a fresh copy of the same suggestion on every
wake — the redundancy refusal, the dedup against open and rejected proposals,
and the agent's own `retract_suggestions` — is
[project and event agents](agents/project-and-event-agents.md#proposals-do-not-accumulate). A step offers
**Add task** and **Dismiss** as labelled controls, and on touch the same two
by swipe — right adds, left dismisses. A proposed task swipes the same way
(right confirms, left rejects), so the gesture means the same thing for every
row in Up next and on a task page. Both go through `DesignSystemSwipeActions`, the one wrapper
that owns the direction, the threshold and the *never actually dismiss*
contract; each surface supplies only its palette and its labels, and the band
it reveals names what letting go will do
(`DesignSystemSwipeActionBackground`).

**A dismissal removes the step from the band at once** — dismissed is
dismissed. An addition is what keeps its row, with an *Added* tag whose link
focuses the task in the list below (or *Done* when the service created no
task) and an Undo for eight seconds. There is no dismissed row state and no
inline undo for one: the step moves to the band's history, which is disclosed
under the open rows whenever any step has been decided, and the history row is
where the dismissal is taken back. A failed creation keeps the row with Retry
and the failure copy. A compact band shows three rows before "Show N more" —
one cap over steps and proposed tasks together, so expanding only appends;
more than one open item in Up next adds **Add all as tasks** and **Dismiss
all**, which run over the open steps and then the proposed tasks. The tap
authorizes the rows as they were shown: each is decided in turn even if
another device decided and undid the same proposal meanwhile. Undo windows
opened during a sweep start over when it ends, since every control is inert
until then. Proposed tasks with no run to sit in — no snapshot, an empty run, a
decided one — keep the same compact cap, Show more and swipe hint.

Proposals go through `ProjectProposalService` (`projectProposalServiceProvider`,
kept alive for the session): `confirm` and `reject` delegate to the change
set confirmation service, and `confirm` remembers what the tool changed — the
task a `create_task` created, the status an `update_project_status` replaced.
A decided proposal keeps its *Confirmed* or *Dismissed* tag and, for the same
eight seconds, an Undo while `canUndo` holds (always for a rejection; for a
confirmation only while this session holds the memo). `undo` hands
`ChangeSetConfirmationService.reopenItem` a revert closure: the record goes
first — the item's newest user decision is rewritten in place as `deferred`
(dated now, so it wins last-writer-wins and stops counting as feedback) and
the item returns to `pending` — and only then does the revert remove the
created task or restore the previous status and drop its history entry. The
status restore is guarded: it happens only while the project still sits in
the proposal's target status and the newest history entry is the status the
memo remembers replacing; a status that moved on since is left alone. A
refused or thrown revert makes `reopenItem` put the record back (verdict and
item status) and return `false`, so the effect and the record always agree;
the memo stays for another try.

The band never invalidates the agent's update stream. The service notifies
after each write, `projectNextStepsProvider` re-reads, and the row changes
state where it stands; per-row busy and failure state plus an optimistic
overlay cover the gap until the snapshot catches up, so a row never flickers
through "pending". A proposal decision refreshes only
`projectPendingChangeSetsProvider`; the proposal band shows the live sets'
open items plus the rows decided in this session, never siblings decided in
an earlier one. The card keeps the bands mounted while the page mutates and
hands the panel `enabled: false` instead, so an in-flight decision keeps its
row state; a disabled rail is inert with disabled semantics, not a no-op.
While a bulk action runs every other row is disabled too, so a manual tap
cannot race the sweep. A creation the service reports as consumed
(`nonRetryable`: the task exists but linking and rollback both failed) keeps
the row with the service's message and no Retry. A refused Undo leaves the
row, its undo window and its task link exactly as they were.

![Health is agent-authored](diagrams/projects-7.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["added"]}
  [*] --> pending
  pending --> busy: Add task / Retry
  busy --> added: task created
  busy --> done: created without a task id
  busy --> failed: creation refused
  failed --> busy: Retry
  pending --> dismissed: Dismiss (row leaves the band)
  failed --> dismissed: Dismiss (row leaves the band)
  added --> pending: Undo (within eight seconds)
  dismissed --> pending: Undo (from the history)
  done --> pending: Undo
```

</details>

The band collapses to `ProjectNextStepsSummary` — one line with the tally and
when the agent last looked, over the same history disclosure — in two cases:
the run was already fully decided when the page opened, or every row has since
been **dismissed**, leaving nothing on the list. An addition does *not* collapse
the band: an added step keeps its row and its link to the task it created, so a
run whose last open step was added stays expanded until the next visit. The
collapse decision is latched per run, and restoring a step from the history
lifts it again — otherwise an Undo on a run that opened decided would leave the
summary standing over a step that is open again. An empty run renders `ProjectNextStepsEmpty` with the same "last
looked" age. `ProjectNextStepsHistory` is the shared list behind both
disclosures; it renders one quiet row per decided step and offers Undo on the
dismissed ones. Every surface that shows an outcome takes a
`ProjectNextStepOutcomeReader` rather than reading the entity, so the panel's
optimistic overlay reaches the tally and the history rows too and a decision
made a moment ago counts before the snapshot carries it. The pure pieces
(outcome mapping, tally, phone cap, age buckets) live in
`project_next_steps_model.dart`. The
replacement, undo and migration lifecycle lives in
[project and event agents](agents/project-and-event-agents.md#tools-and-recommendations).

**There is no aggregator object** — each surface watches the providers it needs.

**If the latest report has no parseable health payload yet, the app shows a
neutral unassessed state** rather than falling back to invented local
heuristics. Once metrics exist, the card's header leads with the agent-authored band,
and the rationale and optional confidence stand behind Read more; it never converts a categorical assessment
into a fabricated numeric score. Task counts remain separate live rollups. Blocker navigation appears only when blocked tasks exist and opens
the first actionable blocker. A project with no agent gets distinct
provisioning guidance and an assignment action rather than an unavailable Run
report instruction.

The user-authored project description and the agent report are distinct fields
in the detail read model. A missing report renders the neutral report-empty
state; it never repeats the project description under an AI-authored heading
or presents the project's own modification time as report freshness.

# The task list groups and orders itself

A task's row leads with its cover art when it has one —
`TaskSummaryRow` draws the same `CoverArtThumbnail` square as the day
planner's agenda card, at `spacing.step9`, honouring the crop stored on the
task, so a picture identifies a task the same way in its project as in the
tasks list. `projectTaskCoverArtId` is what decides: a missing *or blank*
`coverArtId` reserves nothing and leaves the row exactly the width it had.

Its meta line sets tracked time against the estimate (*0h 50m of 2h 0m*) with
the task header's `TaskEstimateProgressBar`, from the same
`taskProgressControllerProvider`, so row and header always agree. Past the
estimate the text and the full bar turn red while the real value stays. A task
without an estimate shows its tracked time and *No estimate*, with no bar. A
grey middle dot sets the status apart, which `TaskStatePill` names in the
status's ink colour. The line carries no icons. Until the tracked time
is loaded the label reads *–*, never zero, and it reserves a two-digit time, so
neither loading nor a running timer moves the bar or the status.
Group headers and the panel header still total **estimates**.

`ProjectTasksSliverPanel` no longer renders one flat list. The pure model in
`ui/model/project_task_groups.dart` turns the record's task summaries into
`ProjectTaskGroup`s according to a `ProjectTaskListOptions` (grouping, sort
key, whether finished tasks stay in their groups):

| Group by | Order of groups | Header |
|---|---|---|
| creation month (default) | newest month first | month and year |
| status | actionability rank | the status label |
| priority | highest first | the priority label |
| due window | overdue, this week, later, no due date | the window |
| none | one header-less group | — |

With `keepDoneInGroups` off (the default) finished tasks — done or rejected,
the two terminal statuses — leave their groups for one trailing
`ProjectTaskDoneKey` group, which starts collapsed; with it on they sort among
their peers. Only the due-window grouping depends on the date, so the panel
keeps a timer for local midnight while that grouping is active and re-reads
the clock when it fires, rather than waiting for an unrelated rebuild to move
a task from "This week" to "Overdue". Within a group the sort key applies — actionability
(the same `compareTasksByActionability` the record provider uses for its
rollups), created, due date, estimate, priority, recently updated or title —
and every comparison breaks ties on title then id, so the result never depends
on input order. Empty groups are omitted. Which groups are folded is part of
the options too (`collapsedGroups`, keyed by the group's stable id, `done`
folded by default), so a fold is a change the host persists like any other.

The choice is remembered per project by `ProjectTaskListOptionsController`
(`projectTaskListOptionsProvider(projectId)`) under one `SettingsDb` key per
project, JSON-encoded and tolerant of unknown values. Riverpod owns the initial
read. An edit takes effect immediately and wins over a late read. The future
from `update` completes after the save attempt. A failed read leaves the defaults
in place and a failed write preserves the session choice. The detail page
watches it and hands the panel the controller's `update` as its single
`onOptionsChanged`: every pick in the "Sort and group" control and every fold
flows through it. The panel decides how the control opens — on a screen at
`kDesktopBreakpoint` or wider as a `DesignSystemPopoverAnchor` beside the sort
button, otherwise as the shared single-page sheet
(`project_task_list_options_sheet.dart`); both host the same
`ProjectTaskListOptionsSheetContent`, whose rows apply on tap and leave the
surface open for the next pick. Read-only showcases pass no callback, show no
control, and keep folds in the panel's own state.

Group headers are `SliverPinnedHeader`s inside a `MultiSliver` with
`pushPinnedChildren` (the `sliver_tools` package): a group's header stays at
the top of the viewport while its rows scroll past and is pushed out by the
next group's header. The header paints the card surface opaquely so rows
scroll beneath it. `DecoratedSliver` and `SliverMainAxisGroup` around the
groups are unchanged, and folding a group only removes its list sliver, which
`MultiSliver` handles without the geometry assertion the plain pinned
persistent header used to trip.

`DecoratedSliver` paints the panel's outline *behind* its slivers, so that
opaque full-width fill erases the card's left and right hairlines wherever a
group starts — the card outline looked cut open at every group header. The
header repaints them itself, as a **foreground** decoration: a border side in
`decoration` would inset the header's content by a hairline and knock its
label out of line with the rows beneath it, while a foreground decoration
paints over the fill without touching layout.

A `ProjectTaskFocus` (task id, request number, `scroll`) asks the panel to
light one row up — the hover wash, held for `highlightDuration` — and, with
`scroll` on, to bring it into view. The detail content owns the current focus
and exposes `focusTask` to the agent band builder: the band's "Added → title"
link calls it with scroll, a fresh creation calls it without, so the new task
is marked where it is without pulling the page away from the band. Scrolling
first unfolds the task's group through `onOptionsChanged`, then, because the
list is lazy, jumps to the group's header (always built) and looks for the
row on the following frames, stepping one viewport further each time until it
exists or `maxScrollAttempts` run out; the row is then eased into view with
`Scrollable.ensureVisible`.

The header reads left to right as *title, count badge*, then a trailing rail
of *total estimate, sort control, Add task*, all on one vertical centre. The
count badge belongs to the heading it counts; the estimate is a value of the
list, so it joins the controls rather than trailing the badge. One tight
`Expanded` around the heading owns all the slack, which is what keeps the rail
flush against the card's right edge — a `Spacer` beside loose `Flexible`s
split the free space three ways instead, stranding the controls mid-row with
unused space behind them.

`CountDotBadge` is a stadium with a minimum diameter, not a fixed circle: one
or two digits still read as the round dot, and a longer count grows the pill
instead of clipping. As a fixed circle a project with 153 tasks rendered as
"15", off-centre — the badge looked both wrong and mis-set. It takes a
`semanticsLabel` because the digits alone say nothing about what is counted.

The header survives what used to break it: the title truncates before
anything overflows, and in its compact form — below 480 pt of header width (a
phone, or a desktop pane narrowed past what the full header needs) or at a
text scale of 1.2× and above — the total estimate is dropped in favour of the
per-group estimates and Add task turns into the glyph-only icon action.

# When the project agent actually wakes

Project agents are stale and non-waking by default. They have no recurring
daily schedule; meaningful project activity, agent-assigned work, or an
explicit request creates one-shot work instead.

![When the project agent actually wakes](diagrams/projects-8.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["FullRun"]}
  Activity["Meaningful project or linked-task activity"] --> Pending["Persist pending work"]
  Pending --> Deferred["Persist one-shot wake deadline"]

  Creation["Create project agent"] --> CreationFallback["Persist creation fallback"]
  Creation --> Queue["Queue wake now"]
  Manual["Manual wake request"] --> Queue

  Deferred --> DueQueue["Queue wake when deadline is due"]
  CreationFallback --> DueQueue
  DueQueue --> FullRun["Load project, linked tasks, reports, run LLM"]
  Queue --> FullRun
  FullRun --> Outcome{"Wake succeeds?"}
  Outcome -->|yes| Persist["Persist fresh report + recommendations"]
  Outcome -->|no| Retry["Keep pending work and re-arm fallback"]
  Retry --> Deferred
  Persist --> Clear["Clear consumed work and deadlines"]
  Clear --> Stale["Stale / non-waking"]
```

</details>

The project detail read model exposes the active one-shot wake deadline beside
the agent report. Legacy recurring rows are retired by the agent subsystem and
do not become new daily wakes.

See [project and event agents](agents/project-and-event-agents.md) for the
workflow side.
