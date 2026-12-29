---
type: Feature Module
title: Journal
description: The shared entry substrate — two controller centers, the split-pane routing model, and the repository facade every entry type passes through.
resource: ../../../lib/features/journal
tags: [journal, entries, routing, split-pane]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-29T17:04:11Z }
stale_after: 2027-04-02
sources:
  - id: src
    resource: ../../../lib/features/journal
    title: Journal feature source
    last_modified: 2026-10-02
  - id: repo
    resource: ../../../lib/logic/repositories/journal_repository.dart
    title: JournalRepository facade
    last_modified: 2026-07-25
  - id: entities
    resource: ../../../lib/classes/journal_entities.dart
    title: JournalEntity union
    last_modified: 2026-07-22
---

The journal feature is Lotti's **entry workspace layer**. Most other product
features eventually depend on it, because this is where entries are loaded,
created, edited, paged, filtered, linked, highlighted and deleted.

Even when another feature owns the domain-specific widget, journal usually still
owns the surrounding runtime: the page shell, the controller, the repository
facade, the linked-entry plumbing, or the list substrate.

# Two controller centers

![Two controller centers](diagrams/overview-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["EntryCtl"]}
  DB["JournalDb"] --> Repo["JournalRepository"]
  DB --> PageCtl["JournalPageController"]
  FTS["Fts5Db"] --> PageCtl
  Settings["SettingsDb"] --> PageCtl
  Persist["PersistenceLogic"] --> Repo
  Persist --> EntryCtl["EntryController"]
  Notify["UpdateNotifications"] --> EntryCtl
  Notify --> PageCtl
  Editor["EditorStateService"] --> EntryCtl
  Time["TimeService"] --> EntryCtl
  Cache["EntitiesCacheService"] --> PageCtl
  Vector["VectorSearchRepository"] --> PageCtl

  Detail["EntryDetailsPage"] --> EntryCtl
  Detail --> Focus["JournalFocusController"]
  Focus --> Highlight["HighlightScrollMixin"]
  Detail --> Linked["LinkedEntriesWidget / LinkedFromEntriesWidget"]

  Browse["InfiniteJournalPage"] --> PageCtl
  Browse --> Create["CreateEntryModal / FAB flows"]
  Detail --> Bar["EntryActionBar"]
  Bar --> Create
```

</details>

- **`EntryController`** for one entry detail surface.
- **`JournalPageController`** for paged browse and search surfaces.

Everything else is glue around those two: entry-type dispatch, linked-entry
composition, create/import actions, and scroll/focus behaviour.

# The model boundary

The layer operates on `JournalEntity` **variants**, not one canonical entry type:
`JournalEntry`, `Task`, `JournalEvent`, `JournalAudio`, `JournalImage`,
[`JournalVideo`](videos.md), `MeasurementEntry`, `SurveyEntry`, `WorkoutEntry`, `HabitCompletionEntry`,
`Checklist`, `ChecklistItem`, `AiResponseEntry`, `RatingEntry`,
[`SocialPostEntry`](../social_import.md),
[`ListenEntry`](../social_import.md#what-was-listened-to), among others.

**That breadth is why the feature is large.** It is not "the text note feature" —
it is the shared create/edit/browse substrate for a whole family of entry types.

# Slots for what higher features own

Journal ranks below tasks, events and GitHub, yet its surfaces show their
widgets: a checklist's card and an item's row in the entry details, the
"linked from" checklists of an item, an event's card, a task's full page in
the knowledge graph sidebar, and the rows other features add to a task's Add
sheet (a linked task, a document, GitHub) and to its `•••` menu. Journal
declares each as a builder in `JournalDetailSlots`
(`lib/features/journal/state/journal_detail_slots.dart`), read through
`journalDetailSlotsProvider`. The composition root overrides it with
`appJournalDetailSlots` (`lib/beamer/journal_detail_slots_wiring.dart`),
which builds the real widgets. An unwired slot renders nothing, and the
task page falls back to the plain entry page.

# Split layout and routing

`journal_root_page.dart` is the responsive entry point at `/journal`.

Below the shared 960 px desktop breakpoint it is just the full-width
`InfiniteJournalPage`, and `JournalLocation` pushes `EntryDetailsPage` as its own
route on entry taps. On desktop it renders the same list beside a resizable detail
pane, with pane width from its **own** persisted `PANE_WIDTH_JOURNAL_LIST` key,
independent of the tasks and projects list widths.

![Split layout and routing](diagrams/overview-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["SelectedPane"]}
    [*] --> ListOnly: /journal
    state "mobile (<960px)" as m {
        ListOnly --> PushedDetails: tap row → beam /journal/id
        PushedDetails --> ListOnly: back
    }
    state "desktop (>=960px)" as d {
        EmptyPane: split, no selection
        SelectedPane: split, entry in right pane
        EmptyPane --> SelectedPane: beam /journal/id → notifier = id
        SelectedPane --> SelectedPane: tap another row (crossfade)
        SelectedPane --> EmptyPane: beam /journal → notifier = null
    }
```

</details>

**Selection is URL-driven.** Journal rows beam to `/journal/<id>`, while task and
event rows route to their **home tabs** (`/tasks/<id>`, `/events/<id>`).
`JournalLocation` branches on desktop mode and either pushes the details route or
writes `NavService.desktopSelectedEntryId` in a microtask. `CardWrapperWidget`
listens to the same notifier to highlight the selected row, and the detail pane
cross-fades between entries at 200 ms, matching tasks.

**There is one non-URL write.** `_AutoSelectNewestEntry` watches the feed's paging
controller and, whenever the selection is null and the feed has loaded, selects
the newest non-task/non-event entry post-frame — so the desktop split opens on
"read the latest entry" with zero taps. Tasks and events are skipped because they
open in their own tabs; their rows carry a small trailing `open_in_new` glyph with
a destination tooltip to signal that.

In the split, the detail page is embedded with `showBackButton: false` — the
list stays beside it, so there is nothing to go back to — but keeps its own
`EntryActionBar`: the list pane's create button makes a standalone entry, and
only the bar makes one linked to the open entry.

## Empty states share one grammar

All use `DesignSystemEmptyState` (glyph, `subtitle1` title, `caption` hint,
optional action). The list's zero-state distinguishes a **genuinely empty
logbook** — first-run copy plus an inline "Create new entry" button wired to the
same modal as the FAB, while the corner FAB hides so there is a single create
affordance — from a **search/filter-narrowed feed** ("No entries match" plus a
recovery hint, no CTA).

The desktop detail pane's empty state shows whenever no eligible entry is selected
— a genuinely empty feed, but **also** one whose loaded entries are all
tasks/events, since those are never auto-selected — and defers with a
caption-tier "New entries will open here." rather than echoing the list's title.

# Concepts

* [Entry detail and saving](detail-and-saving.md) - the entry controller, its state machine, the save path's double write, and the date-time editor.
* [Browse, search and linking](browse-and-linking.md) - the page controller, the search (words, then meaning), post-filter pagination, and the linked-entry machinery.

# The repository is a facade

`JournalRepository` is deliberately **not** a second persistence layer. It loads
entries by id, updates category ids and dates, soft-deletes, updates full
entities, creates text and image entries, updates and removes links, and fetches
outgoing, reverse and task-linked images.

It delegates actual storage and sync to `JournalDb`, `PersistenceLogic`,
`VectorClockService`, `OutboxService`, `NotificationService` and `TimeService`.

## Side effects that matter

The feature looks like basic CRUD until you follow the side effects:

- Deleting an image **clears the references pointing at it**: a task's
  `coverArtId`, and a relationship's `avatarImageId` / `bannerImageId`
  (the avatar's `avatarCrop` goes with the avatar, so a later photo does
  not inherit the deleted one's framing). Events and projects carry a
  `coverArtId` too and are **not** covered — a known gap, not a decision.
- Deleting a currently running entry **stops the timer**.
- Deleting an entry updates the badge through `NotificationService`.
- Updating a link emits `UpdateNotifications` **and** writes a sync outbox message
  with a fresh vector clock.
- Creating image entries can invoke higher-level callbacks such as automatic
  analysis.

That is normal for an entry hub. Quiet side effects would be stranger than visible
ones.

# Create, import and paste

The feature owns the generic creation surfaces above domain-specific creation
logic — `CreateEntryModal`, `FloatingAddActionButton`, `EntryActionBar`,
and `create_entry_items.dart` — covering text entries,
tasks, events, audio recordings, timer entries inside a parent, image and [video](videos.md) import,
screenshots, clipboard paste, and drag-and-drop onto the detail page.

Where a create starts decides what it is linked to. The logbook list creates a
*standalone* entry: `FloatingAddActionButton` on desktop, the launcher's docked
glyph on a phone. An entry's own page creates entries *linked to it* from
`EntryActionBar`, the sticky glass strip in its `Scaffold.bottomNavigationBar`
slot — the same strip, chips and rhythm as the task page's `TaskActionBar`
([task detail composition](../tasks/detail-composition.md)). Left to right: the
filled **Add a task** pill, which creates a task linked to the entry and in its
category, hands it the category's default agent and opens it — the Add sheet's
"Link a new task" row promoted, both going through
`EntryCreationService.createTaskAndOpen` so the journey has one definition;
the shared `GlassRecordButton` ([recording UI](../speech/recording-ui.md)),
which wears the alert fill while a recording linked to *this* entry runs; and
the plus, which opens the same Add sheet the floating button used to. The page uses `extendBody` so
the strip's blur samples the scrolling body, hosts the AI running strip in the
bar's activity slot, scopes its toasts to a nested `ScaffoldMessenger` so they
float above the bar, and consumes the bar's height with a trailing
`SliverPadding` so the last card scrolls clear of it. The mobile shell unmounts
its launcher on `/journal/<uuid>`, as on `/tasks/<uuid>`, so the bar docks
flush with the home indicator
([navigation](../../architecture/navigation.md#chrome-rules-are-pure-functions-of-router-state)).
An event's page docks this very bar, since an event is an entry
([events](../events.md#adding-to-an-event)).

Clipboard images are read in one place,
[`clipboard_images.dart`](../../../lib/features/journal/repository/clipboard_images.dart),
through `pasteboard` behind `clipboardImageReaderProvider`. The platform hands
over one image: PNG on macOS, iOS and Linux, a BMP on Windows (re-encoded as
PNG) and the copied file's own bytes on Android, so the format is read from the
leading magic bytes (PNG, JPEG, then HEIC/HEIF where the platform converts
them).

**The clipboard is read only when the user taps a paste.** So every paste is
always offered, nothing checks first whether there is an image, and a tap that
finds none says so in a toast. Every paste imports through
`importClipboardImage`:

| Where | Entry point |
| --- | --- |
| *Add* sheet of a task, event, check-in, project or logbook entry, and the logbook's own | `PasteImageItem` → `EntryCreationService.pasteImage` |
| A person's *Add* menu | `PersonCreateChoice.pastePhoto` → `EntryCreationService.pasteImage` |
| A task's `•••` menu, *Paste as cover* | `EntryController.pasteCoverArt` |
| A person's face and banner | `PersonPhotoActions.pasteAvatar` / `pasteBanner` |

The sheet itself is the design system's action modal — the same
`DsActionModal` shell, `DsActionRow` rows and row-owned spacing as the entry
`•••` menu, in the accent tone. See
[component contracts](../design_system/component-contracts.md#one-action-modal-two-sheets).

Three integration details are easy to miss:

- **Image import and paste can trigger automatic image-analysis callbacks**
  supplied by the AI feature.
- **Image imports preserve JPEG and PNG bytes.** On platforms with HEIC/HEIF
  conversion support, high-efficiency inputs convert to JPEG — **unless the HEIF
  metadata declares an alpha auxiliary image**, in which case they convert to PNG
  so transparency survives.
- **Creating a timer from a linked context polls for the new linked entry** and
  then publishes a focus intent, so the page scrolls to the fresh timer entry.

Image, video and audio entries add a desktop-only file-manager reveal action to the
existing Actions sheet without changing the entity model.

# Constraints

- The feature owns the shared surface, not every per-entity widget.
- Browse state for journal and tasks lives in **one** controller, because the
  pagination and search substrate is shared.
- Vector search depends on the embedding stack and only runs as a first-page
  mode.
- Cross-feature behaviours — AI, ratings, tasks, speech — are **layered onto**
  journal surfaces rather than reimplemented elsewhere.
