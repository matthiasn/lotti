---
type: Feature Module
title: Browse, search and linking
description: One page controller shared by two tabs, one search that lists the word matches and then what meaning adds, a pull request lookup, post-filter pagination, SQL due-date sorting, and the linked-entry machinery.
resource: ../../../lib/features/journal/state/journal_page_controller.dart
tags: [journal, search, pagination, linked-entries, focus]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-29T17:04:11Z }
stale_after: 2027-02-01
sources:
  - id: page-controller
    resource: ../../../lib/features/journal/state/journal_page_controller.dart
    title: JournalPageController
    last_modified: 2026-10-29
  - id: query-runner
    resource: ../../../lib/features/journal/state/journal_query_runner.dart
    title: JournalQueryRunner — full-text, semantic and pull request lookups
    last_modified: 2026-10-29
  - id: pull-request-ref
    resource: ../../../lib/classes/github/pull_request_ref.dart
    title: pullRequestSearchRef — which queries are a pasted pull request link
    last_modified: 2026-10-29
  - id: linked
    resource: ../../../lib/features/journal/state/linked_entries_controller.dart
    title: LinkedEntriesController
    last_modified: 2026-10-04
  - id: db-queries
    resource: ../../../lib/database/database_task_queries.dart
    title: Task query paths
    last_modified: 2026-10-29
---

# One controller, two tabs

`InfiniteJournalPage` is hardcoded to `journalPageControllerProvider(false)` and
wired only into the journal route. The tasks tab has its **own page widget**,
`TasksTabPage`, watching `journalPageControllerProvider(true)`.

**What is shared between the tabs is the controller — keyed by `showTasks` — not
the page widget.**

The journal page body is a column: the shared `TabSectionHeader` (the same titled
header Tasks and Projects use) and the paged feed in an expanded scroll view. The
filter icon opens a two-page Wolt modal. **There is no sliver app bar on this page
any more.**

The controller owns the `PagingController`, filter state, and feature-flag
gating for entry types and search by meaning.

## What it persists

Selected entry types, category filters, task status filters, project filters,
label filters, priority filters, task sort option, visual toggles (creation date,
due date, cover art, projects header, vector distances), and the
agent-assignment filter.

**Tasks filter persistence is tab-aware**: `TASKS_CATEGORY_FILTERS` for the tasks
tab, `JOURNAL_CATEGORY_FILTERS` for the journal tab.

**A type added to `entryTypes` joins saved selections once, when it is
offered** (ADR 0064). The selection (`SELECTED_ENTRY_TYPES`) is stored
explicitly, so a type the filter gains later would otherwise stay hidden for
everyone who ever touched the filter. `ENTRY_TYPES_RECONCILED` records the
types a selection was made with: every save adds the types the filter offered
at that moment (`saveEntryTypes(offered:)`); a selection saved before the
record existed counts as made with
`JournalFilterPersistence.legacyReconciledEntryTypes`, the list before
`CheckIn`. The rest are **pending**
(`JournalFilterPersistence.loadPendingEntryTypes`): the controller adds a
pending type to the selection only while the feature flags allow it —
on load, or when a flag turns it on (`_adoptPendingEntryTypes`) — and the save
that follows records it, so a later deselection sticks. A type behind a flag
that is off stays pending instead of being added, stripped by the flag gating
and consumed unseen. An unchanged launch writes nothing.

**`quietEntryTypes` never join by themselves.** `Listen` is one: a day can hold fifty
songs, which would bury everything else. They are in the filter, left out of the default,
and only the user's choice, *All* included, brings them in. So "everything is selected"
means everything but these, both where a flag turns a type on (`applyJournalConfigFlags`)
and where the page asks whether the user narrowed the list.

# One search: the words, then the meaning

There is **no search mode to pick** (ADR 0149). Every query runs the full-text
search, and — while the vector-search flag is on and the embedding pipeline is
set up — search by meaning at the same time
(`JournalQueryRunner.meaningSearch`). One list shows both: **every word match
first, in the order it already had, then what meaning found that the words did
not**, nearest first, under a **Related by meaning** heading. The evaluation
behind that order is in ADR 0149.

![One search: the words, then the meaning](diagrams/browse-and-linking-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Run"]}
  Q["query"] --> W["fts5Search<br/>(the words)"]
  Q --> M["meaningSearch<br/>(when the flag is on)"]
  W --> J["word matches"]
  M --> R["related: meaning ids<br/>not among the matches"]
  J --> Run["runQuery: one page,<br/>every list clause"]
  R --> Run
  Run --> List["matches, then<br/>Related by meaning"]
```

</details>

The full-text side asks the search index (`JournalQueryRunner.fts5Search`) for
the best matches **the page can list**: the tasks tab asks for tasks and what
belongs to them (`taskFullTextHits`, shared with the due-view counts), the
journal tab for the entry types it shows, both in the selected categories and
with private entities only while private mode shows them, so the index's
limit keeps matches the page can show.

**A search is one page.** `_runQuery` runs both searches for page 0 only; a
later page of a search runs nothing. `runQuery` lists the word matches and
then the related ids (`relatedByMeaning`), both through the same clauses.

**A task search reaches every task in scope** (ADR 0149). While a query is
typed, `_buildQueryParams` drops the status, label, priority, project and agent
selections. They shape the browsing list, not what a search finds. Category
(and lockdown with it), the due view, starred and private mode still apply.
The logbook's own clauses (entry types, starred, flagged, private, categories)
apply to its search unchanged.

- **Tasks tab:** `_runBestMatchTaskQuery` runs the task query once, with room
  for every id, and puts the rows back in order: the index's best match first,
  then the related ones by distance. While a query is typed the list shows the
  matches in one **Results** section and the related ones in a **Related by
  meaning** section (`buildTaskBrowseEntries` with `searchResults` and
  `relatedByMeaning`), instead of the sort's priority or date sections. Each
  card carries the priority and due chips a section would otherwise state, and
  a match a snippet of where it matched (`TaskSearchSnippet`, from
  `JournalPageState.taskSearchHits`).
- **Journal tab:** the matches come newest first, as the feed sorts, then the
  related entries by distance; `LogbookRelatedByMeaningHeader` sits above the
  first related entry.

Clearing the query brings the chosen sort and its sections back. A pull request
lookup publishes no snippets and nothing related. What the index holds, how a
query is built and how matches rank is the
[search index](../search/full-text-index.md).

`JournalPageState` carries what meaning added: `relatedByMeaningIds` (the
heading and the due-view counts read it) and `vectorSearchDistances` for the
whole meaning result set (the distance read-out). Both are written only by the
latest query run (`_queryGeneration`), so a slower search for an earlier
keystroke never lands over a newer one, and the results on screen stay until
the next ones replace them. Pull-to-refresh does the same
(`refreshQuery(preserveVisibleItems: true)`, as on the Tasks tab): the entries
shown stay until the fresh page replaces them. Turning the vector-search flag
on or off refreshes the list, since it changes what a search shows.

# A pasted pull request link is a lookup

On the tasks tab, a query that is a whole pasted GitHub pull request link —
`https://github.com/{owner}/{repo}/pull/{number}`, with or without the scheme,
`www.` or anything after the number, or the `api.github.com` twin — is not
searched at all. `pullRequestSearchRef` decides; the
`owner/repo#12` shorthand, a link with other words around it, an issue or
repository link and a GitLab merge request link stay ordinary searches (linked
pull requests are GitHub's only, so a GitLab link would never find a task).
The journal tab searches every query as text.

`JournalQueryRunner.runPullRequestSearch` reads the holders through
`JournalDb.taskIdsHoldingPullRequest` — the `pullRequestAssignments` query that
linking already uses, indexed end to end (`idx_journal_type_subtype` on the
pull request row's `PullRequest` type and lower-cased `owner/repo#number`
subtype, then `idx_linked_entries_to_id_type`, then the task's primary key), so
no JSON is searched and no table is scanned, and nothing leaves the device.
The tasks come back **whole, on the first page**,
newest first, through the private-filtered id read. The category selection
(and lockdown with it) and the due view still scope them; the **status
selection does not** — a merged pull request's task is usually done, and the
default selection hides done tasks. One task or several, every live holder is
listed; when none is, the empty state says "No linked tasks found for this
pull request." instead of the no-results message.

![A pasted pull request link is a lookup](diagrams/browse-and-linking-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Link"]}
  Q["query"] --> Tab{"tasks tab?"}
  Tab -->|"no"| Text["search: words, then meaning"]
  Tab -->|"yes"| Link{"whole pull request link?"}
  Link -->|"no"| Text
  Link -->|"yes"| Holders["taskIdsHoldingPullRequest<br/>(indexed)"]
  Holders --> Scope["due view, category, private mode"]
  Scope --> Some{"any?"}
  Some -->|"yes"| List["linked tasks, one page"]
  Some -->|"no"| Empty["No linked tasks found"]
```

</details>

# Post-filter pagination

Two filters are **not** pushed into the main task query: selected projects, and
the agent-assignment filter.

When either is active, the controller fetches raw task pages from `JournalDb`,
filters them **in memory**, and tracks a **separate raw offset** so pagination
does not repeat or skip rows.

A small implementation detail with a large bug-prevention payoff.

# Due-date sorting happens in SQL

- The v41 migration backfilled a denormalized `due_at` column for every task with
  a non-null `data.due`, **regardless of status**.
- The partial `idx_journal_tasks_due_open` index covers the open-task subset;
  closed tasks stream from the priority/date task indexes.
- `JournalQueryRunner` routes `TaskSortOption.byDueDate` to
  `JournalDb.getTasksSortedByDueDate` — raw SQL ordering by
  `CASE WHEN due_at IS NULL THEN 1 ELSE 0 END, due_at ASC, date_from DESC` with
  `LIMIT`/`OFFSET`.

Because the ordering happens in the database against the indexed column,
**results are globally stable across page boundaries**. There is no separate
in-memory due-date comparator to drift from the live query path.

# Linked entries, focus and highlighting

The journal feature owns the **generic** linked-entry machinery used in detail
pages.

![Linked entries, focus and highlighting](diagrams/browse-and-linking-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Intent"]}
  Intent["JournalFocusController"] --> Mixin["HighlightScrollMixin"]
  Mixin --> Scroll["Scrollable.ensureVisible with retry"]
  Scroll --> Target["EntryDetailsWidget key"]
  Target --> Temp["Temporary highlight pulse"]

  Links["LinkedEntriesController"] --> Outgoing["LinkedEntriesWidget"]
  Reverse["LinkedFromEntriesController"] --> Incoming["LinkedFromEntriesWidget"]
  Timer["TimeService active entry ID"] --> Outgoing
```

</details>

Runtime details that matter:

- Outgoing links are fetched from `JournalRepository.getLinksFromId(...)`, and
  hidden links can be included or excluded without changing the rest of the page.
- **Hiding or collapsing a link changes the link as stored, never the card's
  copy** (`JournalRepository.changeLink`). A card can render a link that has
  since been removed, here or on another device; written from the copy, the
  toggle was the link's newest version and brought it back everywhere. A
  removed link is now left alone, and a flag another device set in between is
  kept (`specs/tla/EntryLinkIdentity.tla`, `EditOnStored`).
- The Filter & Sort modal can narrow the outgoing list to **flagged entries only**
  (`meta.flag == EntryFlag.import`). The check runs **per row** against the
  watched entry, so flagging or unflagging updates the filtered list reactively.
- Linked AI responses are drawn under their source entry by
  `NestedAiResponsesWidget`, on the entry's own gutter at full width. Each one
  names its job (*Summary*, *Image analysis*, a prompt's title) and collapses
  by itself; the stack has no header, count or toggle of its own, and says so
  when the responses could not be loaded. The generic outgoing list does not
  expose a second visibility toggle for them.
- **A collapsed recording's line says who wrote it.** An AI summary's one-liner
  reads in the agent's violet behind its sparkle; the transcript's opening
  line, which is what the user said, stays in neutral ink.
- **A collapsed photo is its thumbnail and one line.** Which model described it,
  and what that used and cost, is on the opened card only. The same goes for a
  collapsed response card under an entry: *Show more* brings the caption.
- In a task, opening the recording reveals the player and six lines of
  transcript. `FoldedWords` measures at the available reading width and text
  scale. Short transcripts keep the editor directly. Longer ones offer
  *Show more* to open that editor in place and *Show less* to fold it again.
  This choice is local to the row and leaves the stored link untouched.
- **Outgoing links are ordered by the linked entity's editable `dateFrom`, not by
  link creation time**, with a user-selectable direction via
  `LinkedEntriesSortController`. Links whose target has not resolved yet fall back
  to `link.createdAt`.
- **`LinkedEntriesWithTimer` only reacts to active-timer entry-id changes, not
  every timer tick.**
- **`HighlightScrollMixin` retries scroll-to-entry until the target widget is
  actually mounted**, then applies a temporary highlight pulse.

## The Filter & Sort draft

![The Filter & Sort draft](diagrams/browse-and-linking-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Drafting"]}
  [*] --> Closed
  Closed --> Drafting: open Filter & Sort<br/>snapshot controller values
  Drafting --> Drafting: change sort / hidden / flagged
  Drafting --> Applied: Done<br/>commit all values
  Drafting --> Closed: barrier or back<br/>discard draft
  Applied --> Closed: route exit completes
```

</details>

The modal snapshots sort, hidden and flagged state into **one route-local draft**.
Done commits all three together; barrier or back dismissal discards it. **The
notifier lives until Wolt removes the route subtree**, so its exit fade cannot
observe disposed state.

The sort trigger includes a visible count when Hidden or Flagged-only is active,
while its semantics name enumerates the active filters.

## Chip treatment

The activity kinds and the sort trigger are one row of the design system's own
filter chip (`DesignSystemChip`, `compactPill`, outlined), so they share a
height and a shape. **A kind carries no hue of its own**: it is neither a state
nor the agent's voice, so an active kind is the chip's neutral selected fill
(`quietSelection`) and a switched-off kind is the bare outline. Every kind is on
by default, which is why "on" is the quiet look. The sort trigger opens a sheet
and is never itself selected.

**Filters that hide every entry never leave a blank list.** While a kind is off
or flagged-only is on, `LinkedEntriesWidget` checks the resolved entries against
the same rule its rows apply; when none passes it shows *No entries match* with
*Clear filters*, which resets both the kind set and the flagged-only toggle.

**The Code chip only exists when at least one linked entry contains a coding
prompt.** Chips wrap as compact units rather than expanding into full-width rows.
