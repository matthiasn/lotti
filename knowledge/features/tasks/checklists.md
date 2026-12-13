---
type: Feature Module
title: Checklists
description: The checklist subsystem, how its membership lists are written and read across devices, its celebration and collapse motion contract, and the sorting state machine.
resource: ../../../lib/features/tasks/ui/checklists
tags: [tasks, checklists, motion, accessibility, tla]
status: stable
generated: { by: claude-code/opus-5.5, at: 2026-10-04T12:00:00Z }
stale_after: 2027-01-25
sources:
  - id: ui
    resource: ../../../lib/features/tasks/ui/checklists
    title: Checklist widgets
    last_modified: 2026-09-22
  - id: task-details
    resource: ../../../lib/features/tasks/ui/pages/task_details_page.dart
    title: Task details toast scope
    last_modified: 2026-08-30
  - id: report-todos
    resource: ../../../lib/features/tasks/ui/widgets/report_todo_checklist_action.dart
    title: ReportTodoChecklistAction — a report to-do onto the task's checklist
    last_modified: 2026-11-23
  - id: report-todo-titles
    resource: ../../../lib/features/tasks/state/task_checklist_titles.dart
    title: The task's active checklist titles, and adding a to-do to them
    last_modified: 2026-11-23
  - id: checklist-feature
    resource: ../../../lib/features/checklist
    title: Correction capture and undo
    last_modified: 2026-07-26
  - id: motion
    resource: ../../../lib/features/design_system/components/motion
    title: SizeFadeCollapse and SizeFadeEntrance
    last_modified: 2026-07-25
  - id: sorting-state
    resource: ../../../lib/features/tasks/state/checklists_sorting_controller.dart
    title: Checklist sorting controller
    last_modified: 2026-08-02
  - id: membership
    resource: ../../../lib/classes/membership_list.dart
    title: Membership list changes
    last_modified: 2026-09-26
  - id: repository
    resource: ../../../lib/logic/repositories/checklist_repository.dart
    title: ChecklistRepository — writes on the stored row
    last_modified: 2026-10-04
  - id: intents
    resource: ../../../lib/logic/repositories/checklist_membership_intents.dart
    title: Checklist membership intent log
    last_modified: 2026-09-26
  - id: membership-spec
    resource: ../../../specs/tla/ChecklistMembership.tla
    title: ChecklistMembership TLA+ spec
    last_modified: 2026-10-04
  - id: shown-items
    resource: ../../../lib/database/shown_checklist_items.dart
    title: The items a checklist shows
    last_modified: 2026-09-27
  - id: replication-spec
    resource: ../../../specs/tla/ChecklistReplication.tla
    title: ChecklistReplication TLA+ spec
    last_modified: 2026-09-27
  - id: conflict-merge
    resource: ../../../lib/features/sync/ui/widgets/conflicts/conflict_merge.dart
    title: A conflict's resolution joins membership lists
    last_modified: 2026-09-27
---

Checklists are one of the main reasons the tasks feature exists as a feature
rather than a loose set of task helper widgets.

# The runtime model

`ChecklistController` loads a checklist entity, subscribes to it and to all
linked item ids, updates title and item order, handles dropping existing and new
items into a checklist, unlinks and relinks items, and deletes the checklist —
removing its id from the parent task, then the checklist and its items. Its
state is the checklist as the screen shows it: `linkedChecklistItems` replaced
by the items it shows (see below), never the base of a write.

![The runtime model](diagrams/checklists-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Ctl"]}
  Checklist["ChecklistCardWrapper"] --> Ctl["ChecklistController"]
  Ctl --> DB["JournalDb"]
  Ctl --> Repo["ChecklistRepository"]
  Ctl --> Notify["UpdateNotifications"]

  Drag["Drag/drop item"] --> Ctl
  Ctl --> Reorder["Reorder within checklist"]
  Ctl --> Move["Move item across checklists"]
  Ctl --> Create["Create new checklist item from drop payload"]
```

</details>

# Membership is changed on the stored row

Which checklists a task shows is `TaskData.checklistIds`, in its order. Which
items a checklist shows is read from the items: the live ones whose back-link
names it (see [which checklist shows an item](#which-checklist-shows-an-item)),
in the order `ChecklistData.linkedChecklistItems` gives. So a checklist id
dropped from the task's list is a checklist nobody sees, though its row lives
on; the item lists only order.

**A membership write states an intent, never a whole list.** Add an id
(`withMember`), remove one (`withoutMember`), or show these in this order
(`inVisibleOrder`, which keeps ids the screen never saw) — the pure helpers in
`lib/classes/membership_list.dart`. The intent is applied to the
list *as stored*, through `writeOnStored` (`lib/logic/write_on_stored.dart`):

![Membership is changed on the stored row](diagrams/checklists-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant W as Writer (screen or agent)
  participant R as ChecklistRepository
  participant DB as JournalDb
  W->>R: updateChecklist(change) / updateTaskChecklistIds(change)
  loop while the stored row keeps moving
    R->>DB: read the stored row
    R->>R: change(stored list), next clock on the stored row
    R->>DB: write, precondition: row is still the version read
    alt a version landed in between
      DB-->>R: refused — build again on the new row
    else refused, row unchanged (a conflict)
      DB-->>R: refused — stop, report failure
    else
      DB-->>R: applied
    end
  end
  R-->>W: the checklist as stored (the controller's new state)
```

</details>

**`ChecklistRepository.updateTaskChecklistIds` is the one writer of a task's
checklist list.** Every other task write keeps the stored list:
`PersistenceLogic.updateTask` — which every task field write goes through,
the agent's field tools included — applies its change to the stored task and
keeps its `checklistIds`, and `PersistenceLogic.updateEntity` — the toggles,
the category, date and geolocation writes — does the same for a write that
sets no task field, as does the agent's label assignment
([ADR 0119](../../../docs/adr/0119-every-task-write-is-a-change-of-the-stored-row.md)).
So a status, a star or a label saved from a copy of the task cannot drop a
checklist the agent or sync added since. Conflict resolution joins both
sides' lists, and applies only while the stored task is still the side the
user was shown.

**The screens' copies are never the base of a write.** `ChecklistController`
and `ChecklistItemController` state is refreshed by an update notification
some time after its row changes, so it only decides *what* to change: an item
check, rename or archive is a change of those fields applied to the stored
item (`ChecklistRepository.updateChecklistItem`), so it never writes an old
back-link or title back. The agent's item tools write the same way. `ChecklistsWidget` keeps the order of a drag only until the
task's own list changes, so a checklist that arrives later is shown.

**An operation that writes several rows records its intent first.** Creating
and listing items, moving an item (its back-link, the target's list, the
source's), deleting an item across its swipe-undo window, creating or
deleting a checklist, resolving a checklist's conflict, and sweeping the items
of a deleted checklist each save a device-local settings row
(`ChecklistMembershipIntents`) before their first write and remove it after
their last. At startup `ChecklistRepository.replayMembershipIntents` finishes
whatever the app died in the middle of; each intent is a set of idempotent
changes to stored rows, so replaying a finished one is harmless. An operation
whose delete did not land — `JournalRepository.deleteJournalEntity` reports a
tombstone write that failed or was refused — keeps its intent too, and the
next start finishes it.

![Membership is changed on the stored row](diagrams/checklists-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Applying"]}
  [*] --> Recorded: record(intent) before the first write
  Recorded --> Applying: operation writes its rows
  Applying --> [*]: clear(key) after the last write
  Applying --> Pending: app dies
  Applying --> Pending: a delete is not stored (kept)
  Recorded --> Pending: app dies
  Pending --> Replayed: next start, replayMembershipIntents
  Replayed --> [*]: clear(key)
  Replayed --> Pending: replay throws or dies (kept)
```

</details>

A swipe-deleted item's intent spans the undo window: `beginItemDeletion`
records it, unlists the item, clears its back-link — a checklist shows the
items naming it, so unlisting alone would leave it shown here and on every
other device — and times the window in the (keep-alive) repository — not in the row, which leaves the screen with the item and used
to cancel the delete with it, leaving swiped items alive forever. Either
`completeItemDeletion` (window closed) or `undoItemDeletion` (Undo, which
lists and names the item again — or, its checklist deleted meanwhile,
completes the deletion) clears it; a crash in between completes the deletion
the user last saw. An
operation whose writes were refused or failed keeps its intent too, and the
next start finishes it.

Why each rule exists — the counterexamples TLC found when it was missing — is
in `specs/tla/ChecklistMembership.tla` and its README section, and the
decision in [ADR 0089](../../../docs/adr/0089-checklist-membership-on-the-stored-row.md).

# Which checklist shows an item

Membership is held three times over, in three kinds of journal row, and sync
replaces each whole, one row at a time and in any order; two devices' versions
of one row become a conflict the user resolves by keeping a side. So a
checklist's list can name an item that has moved on, lack one whose listing
has not arrived, or lose one to a resolution. The rules that make two devices
agree (`specs/tla/ChecklistReplication.tla`,
[ADR 0105](../../../docs/adr/0105-a-checklist-shows-the-items-naming-it.md)):

- **An item is in the checklist its back-link names first**
  (`homeChecklistId`). A checklist shows those items — found through
  `JournalDb.checklistItemsNaming` and the index
  `idx_journal_checklist_item_home` — listed ones first in list order, the
  others after, oldest first (`shownItemIds`,
  `readShownChecklistItems` in
  `lib/database/shown_checklist_items.dart`). Every reader
  goes through it: the checklist screen, completion counts,
  `getChecklistItemsForTask`, the AI and agent contexts, the graph.
  An item names one checklist, so it is shown and counted once. A move writes
  the back-link naming the target alone.
- **A resolved membership list keeps what either side listed**
  (`joinMembers` in the conflict page's `_resolved`).
- **Keeping a checklist in a conflict writes it onto its task again**, in a
  new version even when listed (`ChecklistRepository.resolveConflict`), so an
  unlisting not received yet becomes a conflict instead of winning.
- **A checklist's items go with it.** Deleting a checklist unlists it from its
  task, deletes it, then deletes the live items naming it — found by
  back-link, not by its list. The same sweep follows a resolution that keeps a
  deletion, an item listed on a checklist deleted meanwhile, and, on the
  receiving device, either the deletion or the item arriving
  (`settleReceived`, run by the sync processor after it applies a row).

![Which checklist shows an item](diagrams/checklists-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Res"]}
  Del["deleteChecklist"] --> Unlist["unlist from task"] --> Kill["delete checklist"] --> Sweep
  Res["resolution keeps a deletion"] --> Sweep
  Late["item listed on a checklist deleted meanwhile"] --> Sweep
  Rx["sync applies a checklist deletion, or an item naming a deleted checklist"] --> Settle["settleReceived"] --> Sweep
  Sweep["delete live items naming it (checklistItemsNaming)"]
```

</details>

A replayed move or deletion does not repeat a write of its own that landed:
the intent records this device's counter on the row that decides it (`mark`),
and a later version there is another device's choice. The mark is taken
right before the write it stands for — for an item deletion when the undo
window closes, not at the swipe, so an edit to the item inside the window is
never read as the deletion having landed; a deletion without a mark is one
the app died inside the window of, and its replay deletes the item.

When a user renames an item, `ChecklistItemController.updateTitle` fires a
fire-and-forget `correctionCaptureService.captureCorrection(...)` with the
before/after title and the item's category, and the rename surfaces an undo
affordance. **That before→after pair becomes category-scoped AI guidance** — the
the checklist feature owns the capture and undo logic.

The pending correction is shared UI state, but each editable details surface
owns exactly one `CorrectionCaptureToastListener`. Task details mounts it
immediately below its nested `ScaffoldMessenger`; the standalone journal entry
details page mounts one around its scaffold so checklist edits there retain the
undo affordance. Individual `ChecklistCardWrapper`s never listen for it.

The app shell keeps inactive tabs mounted with `TickerMode` disabled, so each
page listener ignores correction updates while its tab is offstage. This keeps
the active task undo toast inside the detail pane on desktop, above the sticky
action bar on every platform, without letting an offstage journal page dispatch
the same provider update through the app-wide messenger.

# The sorting state machine

![The sorting state machine](diagrams/checklists-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Sorting"]}
  [*] --> Normal
  Normal --> Sorting: enterSortingMode(preExpansionStates)
  Sorting --> Normal: exitSortingMode()
```

</details>

In sorting mode checklist cards collapse, large drag handles appear, pre-sort
expansion states are stored, and widgets restore their previous expansion when
sorting ends.

# Celebration

Checking an item fires a light haptic, an `easeOutBack` checkbox pop, a spark
burst at the checkbox, and a left-to-right strike-through wipe on its title.

**The burst is fired imperatively from the tap** via `spawnCompletionBurst`, not
from the widget edge — so it still plays when checking the *last* open item
collapses the row away.

Reaching 100% blooms a soft, low-intensity glow around the card with a medium
haptic — and **no** card-wide burst, since the completing item's own checkbox
burst already carries the sparks. Marking the whole task Done fires the full
celebration on the status pill.

**Visual beats are gated** on the user's celebration switches
(`.checklistItems` for the item pop/burst, wipe and 100% glow; `.tasks` for the
task-done beat) and on system reduce-motion.

**Those switches do not silence haptics** — but a separate haptics preference
does, honoured by passing `onCelebrate: null`. Every beat fires only on the
not-done → done transition.

# The checkbox is one square inside a 44×44 target

The row's checkbox is the design system's `DesignSystemCheckbox`
(`ControlSizes.checkbox`), centred inside a `TapTargets.compact` (44) `InkWell` —
clearing the touch-target minimum without enlarging the box, so users with
reduced motor precision can hit the surrounding ring instead of aiming at the
square. **Both the box and the ring route through the row's single
`applyCheck` handler**, so toggle behaviour stays in one place. The ring lights
up under a pointer or a press.

It used to sit in a resting circular "well" that made the target visible at rest
— which drew a square inside a circle, two shapes for one control. The well is
gone; the target is not.

# Filters and swipes are the design system's

Open / Done / All are `DesignSystemChip`s (compact pill) on the card's leading
edge — a filter control, not a filled tab band. A row swipes through
`DesignSystemSwipeActions`: right archives (or restores an archived item), left
deletes with the undo window described above; each revealed band names its
action, and the row snaps back while its own state does the rest. The trigger
distance is the shared `DesignSystemSwipeActions.threshold`. The AI completion
suggestion opens as a `DsActionModal` with a `DesignSystemModalActionBar`.

The drag-grip icon sits at a low 0.2 alpha (a long-press anywhere on the row
starts the drag), so the repeating grip texture does not compete with the checkbox
and title. **The empty checkbox draws its outline at medium emphasis / 2 px**, not
the faint low-emphasis 1.5 px it used to: an unchecked control must stay visible
against the dark card for low-vision users. That is control legibility, not the
metadata-chip emphasis tiering.

# A chat approval is credited on the row

When a task chat approval still backs any part of an item's current state —
its check, title or archival — `ChecklistChatApprovalCaption` sits under the
title: a chat glyph and "Approved by you in chat · <date>" in the low-emphasis
caption style. It exists so a change the agent applied on the user's say-so no
longer reads as the agent's own edit. The row reads
`ChecklistItemData.currentChatApproval`, so a later direct edit of that field
removes the caption on the next render; what counts as "still backs" is defined
in [chat checklist approval provenance](../agents/task-agents.md#chat-checklist-approval-provenance).

The caption sits outside the title's tap-to-edit gesture and gives way to the
editor. The date wraps onto a second line on a narrow row, because the glyph is
an inline `WidgetSpan`, instead of being truncated. While task chat is enabled,
tapping the caption selects the approval's conversation in
`queryChatControllerProvider` and opens the task's companion pane — the same
switch the chat's Ask button flips.

# A report to-do joins the checklist on a tap

An open to-do in the task agent's report — on the task page or quoted by the
companion — carries `ReportTodoChecklistAction`. It watches
`taskChecklistTitleKeysProvider`, composed from the task's checklist and item
controllers, so it follows every add, rename and removal: a to-do whose
`checklistTitleKey` (plain words, lower case, no closing punctuation) the
active items already hold shows a quiet mark; any other shows *Add to
checklist*. A tap writes through `addTodoToTaskChecklist`: the plain title
(`plainChecklistTitle` drops link and emphasis marks) as an open item of the
task's first checklist, or a new checklist holding it when the task has none.
The user's tap is the consent, so nothing is proposed or confirmed.

![A report to-do joins the checklist on a tap](diagrams/checklists-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Add"]}
  Todo["Open report to-do"] --> Keys["taskChecklistTitleKeysProvider"]
  Keys -->|holds its key| Mark["On the checklist"]
  Keys -->|does not| Button["Add to checklist"]
  Button -->|tap| Add["addTodoToTaskChecklist"]
  Add -->|first checklist| Item["addItemToChecklist"]
  Add -->|no checklist| New["createChecklist with the item"]
  Item --> Keys
  New --> Keys
```

</details>

# Stale-while-revalidate rendering

The row reads `itemAsync.value` — the retained value — rather than
`itemAsync.map(loading: …)`, so a *reloading* item keeps its current state
instead of blanking to `SizedBox.shrink` for a frame. That flicker appeared when
an accepted AI suggestion updated the checklist. A genuine first mount or deletion
still collapses, and a hard load error with no prior value still surfaces an
`ErrorWidget`.

Relatedly, checklist cards are keyed by **identity** (`Key('checklist-$id-…')`,
not the list index), so inserting or reordering keeps every other card's element
and state instead of shifting indices and re-fetching.

Both checklist ids and linked-item ids **seed their existing set on first
render**; only ids arriving later play the one-shot entrance, so background
refreshes do not replay initial-load motion.

Card expansion uses **width-stable cross-fade endpoints**: the hidden endpoint
keeps the card's full horizontal constraint and collapses only height, preventing
Flutter from relaying out the outgoing body at progressively narrower widths.
Filter-empty summaries are limited to one ellipsized line, so completion and
collapse animations cannot stack individual letters under narrow or scaled
layouts.

# Checking an item off under a filter

Under the Open filter (`hideIfChecked`) or Done filter (`hideIfUnchecked`), a row
that stops matching leaves the list. It holds its completed state for 1150 ms —
long enough to read the checkmark and strike-through — then collapses over 300 ms
through `SizeFadeCollapse`.

**`SizeFadeCollapse` drives the reserved height, the paint scale *and* the opacity
from a single tween**, so the row leaves as one piece: checkbox, title, drag grip
and edit affordance all shrink by the same factor at the same instant. The scale
and height share one anchor (top-start), which keeps painted size equal to
reserved size on every frame.

**That coupling is the entire point.** A clip-based collapse — `SizeTransition`,
or an `AnimatedCrossFade` to a zero-sized second child — shrinks the *box* while
the child keeps its full layout size, so the fixed 44×44 checkbox held its
original dimensions and got sliced by the clip as the row closed around it.
`AnimatedCrossFade` compounded it: because the outgoing row stops being the sizing
child, it was re-laid-out against the zero-sized second child's constraints and
its contents jumped — measured at roughly 180 px right and 18 px down — on the
very *first* frame, before any size animation had run. The row also narrowed from
both sides under the card's loose width constraints. `SizeFadeCollapse` keeps the
box at full width and scales instead of cropping.

Reduced motion snaps the collapse. A collapsing row is `IgnorePointer`ed,
`ExcludeFocus`ed and `ExcludeSemantics`ed **as soon as it starts leaving**, so it
can neither be tapped nor announced — but its subtree keeps ticking, so an
in-flight strike-through wipe or checkbox pop is not frozen half-played.

**The collapse is reversible**: unchecking under the Open filter, or a filter flip
that makes the row match again, runs the same tween backwards.

`SizeFadeCollapse` is the exit counterpart to `SizeFadeEntrance` and lives in the
**design system**, not in checklist code.
