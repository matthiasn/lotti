---
type: Architecture
title: Shared widgets
description: "The widgets that belong to no single feature — app-bar chrome, modal presentation, selection primitives, media lifecycle policy, the entity picker and settings scaffolding."
resource: ../../lib/widgets
tags: [widgets, shared, modals, selection, picker, media, orientation]
status: stable
generated: { by: codex/5, at: 2026-08-05T01:02:35+02:00 }
stale_after: 2027-01-11
sources:
  - id: src
    resource: ../../lib/widgets
    title: Shared widgets source
    last_modified: 2026-10-05
  - id: map
    resource: ../../lib/widgets/misc/map_widget.dart
    title: MapWidget — trail, camera fit and gestures on the ground
    last_modified: 2026-12-26
  - id: map-ground
    resource: ../../lib/widgets/map/map_ground.dart
    title: MapGround — the vector map the app draws itself
    last_modified: 2026-12-26
  - id: startup-orientation
    resource: ../../lib/main.dart
    title: App startup orientation policy
    last_modified: 2026-08-05
  - id: ios-orientations
    resource: ../../ios/Runner/Info.plist
    title: iOS-supported interface orientations
    last_modified: 2026-08-05
  - id: android-orientations
    resource: ../../android/app/src/main/AndroidManifest.xml
    title: Android large-screen orientation compatibility policy
    last_modified: 2026-08-05
---

`lib/widgets/` holds the reusable widgets that belong to no single feature.
Anything with a token-backed visual identity lives in
[the design system](../features/design_system/) instead; what remains here is
composition and app-shell chrome.

# What lives here

| Group | Contents |
|-------|----------|
| `app_bar/` | Back and glass action buttons, the sliver settings header, title bars |
| `modal/` | `ModalUtils` over `wolt_modal_sheet`, the confirmation modal, and small list/card animation widgets |
| `selection/` | Reusable selection-modal primitives and the unified toggle family |
| `settings/` | The settings page grid and detail scaffold every editor sits on |
| `picker/` | `EntityPickerSheet`, shared by categories, labels, projects and the task link pickers |
| `nav_bar/` | The bottom navigation shell and its FAB clearance wrapper |
| `media/` | The lifecycle scope that temporarily permits landscape in full-screen image viewers |
| `day_indicators/` | The `DayMark` model and the day cells, strip and track geometry goals and habits share |
| `misc/` | The sidebar activity summary, `MapWidget` and similar cross-feature pieces |

**Buttons are not here.** They all come from `DesignSystemButton` and its
relatives.

**That table is the documented subset, not the directory listing.** `lib/widgets/`
holds sixteen groups; the eight not described above — `cards/`, `charts/`,
`create/`, `date_time/`, `flags/`, `form/`, `search/`, `ui/` — are
undocumented here. Read them directly, and do not infer from this concept that a
widget has no shared home just because it is absent.

# The map asks OpenStreetMap

Every map is drawn by the app from OpenStreetMap's vector tiles; there are no picture tiles.
`lib/widgets/map/` is the ground under all of them: the
[time tunnel's mini map](../features/time_tunnel.md#the-mini-map), the
[map of a day](../features/daily_os_next/ui-surfaces.md#the-map-tab), and `MapWidget`, the map
of a page. The camera belongs to each map.

- `MapTiles` fetches, keeps and draws the tiles of `vector.openstreetmap.org`, in the colours
  of the theme: one `mapTilesProvider` for each brightness. The maps of a theme share it, so
  a map that can be open beside another says which tiles are its own (`want(by:)`) and
  `leave`s: what any of them shows is kept, the rest makes room.
- `MapGround` paints them for any view, with `WorldOutline` where there are none, up to
  six names of places, and the [names of streets](#names-of-streets).
- `MapCredit` is the attribution.

## The trail

An event, a day and an entry look the same on every map: a teal dot on each place
and one line through them in the order they were recorded (`MapGround.paintTrail`). What was
recorded within some 100 m is one place. The place that is looked at is white with a glow
(`paintHere`): the traveller of the tunnel, and what the list of a day has in view. A map of a
page has none.

A place known only to a kilometre or worse (`Geolocation.reach`, from its `accuracy`) has a
ring around its dot on the map of a page: it is probably somewhere in there. The camera
holds the whole ring when it is the only place.

## Names of streets

They are on the tiles anyway (the layer `street_labels`), so they cost no request: main roads
from level 12 on, side streets at 14. Only streets the map draws are named.

- **`VectorTile.decode` finds where a name can run**: the longest stretch of a street
  without a turn, joined with the pieces of the same name that go on from it in line, over a
  crossing but no wider gap: in one, as at a bridge with a name of its own, there is no street to
  name. The server cuts streets at crossings, and most pieces are too short for a name. It is
  done once for a tile, so that a name does not move when the map does. A street that goes on in
  the next tile is not joined.
- **`MapGround.paintNames` places them on every frame**, after the places: the largest
  streets first, each name once, along the middle of its stretch or else a quarter and so
  on. A name that does not fit its street, or meets a dot, another name or the credit, is
  left out. Room is the only limit to how many there are.
- The mini map of the tunnel shows them at rest only, like the places, and on a stamp none.

## What the server asks for

The server has a [usage policy](https://operations.osmfoundation.org/policies/vector/):

| The policy asks for | Here |
|---------------------|------|
| Visible attribution, linked to the licence | `MapCredit` on every map |
| A distinct, stable `User-Agent` | `com.matthiasn.lotti` |
| Tiles kept as the cache headers say, or else at least 7 days | `mapTileFrom` keeps them [90 days](#how-long-a-tile-is-kept) |
| No bulk download, prefetch or offline packs | Only the tiles in view, and on a map that moves by itself those it is on its way to |

The server learns the address of the device, the name of the app and which tiles, so roughly
which area is looked at and when. A request has no coordinates, titles or dates of an entry.
Mount a map only with something to show. The server is donated and may refuse an app that
outgrows it. Another provider is then the way out, and that is an account, a key and a second
party that learns where the user was: the owner's decision.

## How long a tile is kept

The server calls a tile fresh for five minutes, but streets seldom change. `mapTileFrom` goes
by the age of the file:

| Age | What the map gets |
|-----|-------------------|
| up to 80 days | the file; the server is not asked |
| 80 to 90 days | the file, and a new one is fetched in the background for the next time |
| over 90 days | a new one, or the old file where that fails |

The files are in a cache of their own (`mapTiles`, 1000 tiles: an estimated 250 MB if all are
from the middle of a large city), so that other downloads do not push them out: which areas were
looked at can be told from it on the device. `MapTileClient` lets no tile into it that cannot be
read, so a broken download leaves the old one in place. `MapTiles` keeps those drawn last in memory.

## The map of a page

`MapWidget` shows an entry's own location and an
[event's places](../features/events.md#where-it-was). It is a `flutter_map` for the camera
and the gestures, over a layer with the ground and the trail. It fits the camera to the
places and the lines between them, never closer than zoom 15, and to a single place at 14, where
side streets have names. It refits only when there are other places, so a rebuild leaves the
user's view alone.
On desktop the fit leaves the strip free where the zoom buttons come up.

**The tiles end at level 14.** Closer up they are enlarged, so the zoom stops at 17. The
app draws no buildings.

## Scrolling is the page's

Every `MapWidget` sits in a page that scrolls, so it is moved the way a map embedded in
a web page is. `MapGestureLayer` decides by the kind of pointer, which `flutter_map`'s own
flags cannot. `MapGestures` is that layer on a `flutter_map`; the
[map of a day](../features/daily_os_next/ui-surfaces.md#the-map-tab) has it on a camera of its own:

| | The page | The map |
|---|----------|---------|
| Mouse, and a trackpad's click | wheel | drag moves; Cmd or Ctrl with the wheel zooms at the pointer; `+` and `-` show while it is pointed at |
| Trackpad | two fingers sliding, whichever way | pinch zooms at the pointer |
| Touch | one finger | two fingers move and zoom |

Where nothing scrolls around the map (`isInPage: false`), as beside the list of a day, the
map takes the first column too: the wheel zooms by itself, two fingers on a trackpad move
the map, and so does one on a screen.

A double click or double tap zooms in; that one is `flutter_map`'s. Nothing
turns the map, since nothing on it would turn it back.

**A second finger claims the map when it lands, not when it moves.** A page
starts to scroll after half the movement a two-finger drag needs to be told
apart, so waiting loses every vertical one to the page.

# Day indicators are the one cross-feature data figure

`day_indicators/` is the exception to "composition and chrome only": it is a
small data-visualisation vocabulary — one day square, a strip of them, the
column geometry — shared by goals and habits so a day is drawn the
same way wherever it is judged. It has its own concept:
[day indicators](day-indicators.md).

# Image viewers temporarily widen the mobile orientation policy

App startup requests portrait on iOS and Android. On iPhone and Android phones,
`ImageViewerOrientationScope` temporarily changes the preferred set to portrait
plus both landscape directions while a full-screen image viewer is mounted. It
reference-counts viewers, so closing a nested viewer cannot restore portrait
under a parent that is still visible, and it reasserts the viewer policy when
the app resumes from the background. Disposing the final scope restores
portrait. On desktop the controller is a no-op; window orientation remains a
desktop concern.

iOS must declare the three phone orientations in `Info.plist` before Flutter's
runtime preference can select between them. Android uses the same runtime
controller for portrait-only and viewer-specific sets. Because the app targets
API 36, `MainActivity` also declares Android's temporary restricted-resizability
compatibility property; without it, Android 16 ignores orientation requests on
`sw600dp` and larger displays. That property stops applying at API 37, so the
non-viewer UI must become fully adaptive before that target upgrade rather than
assuming the portrait lock can remain enforceable on large screens.

Resizable iPad windows are deliberately outside the phone-scoped lock guarantee.
iPadOS can ignore runtime orientation preferences while multitasking, and Lotti
does not set the deprecated `UIRequiresFullScreen` compatibility key because
that would restrict or rescale iPad multitasking. The viewer layout remains
responsive when iPadOS chooses another orientation.

![Image viewers temporarily widen the mobile orientation policy](diagrams/shared-widgets-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["ViewerOpen"]}
    [*] --> PortraitOnly: app starts on iOS or Android
    PortraitOnly --> ViewerOpen: first image viewer mounts
    ViewerOpen --> ViewerOpen: nested viewer mounts or closes
    ViewerOpen --> ViewerOpen: app resumes, policy reapplied
    ViewerOpen --> PortraitOnly: final image viewer disposes
```

</details>

# Every Wolt sheet opens through one entry point

`ModalUtils` is the **only public export** of `lib/widgets/modal/`, and it is how
every adaptive sheet is presented: a draggable bottom sheet on narrow layouts, a
centred dialog on wide ones, from one call. It backs the single-page pickers and
the multi-page settings flows. `SheetPages` (`sheet_pages.dart`) builds on it for
a sheet whose pickers slide in as its next pages, each with its own title, back
button and action bar. The task details, the new-document sheet and the shared
pickers opened from them (category, label, project, date, duration, people,
goals) work this way. Three things follow from Wolt building only the page that
shows:

- a page the user may come back to keeps what they typed outside its widgets;
- after `await SheetPages.push(…)` the caller's `mounted` is false, so what it
  still needs (a messenger, a controller) is read before the push;
- a page answers through its `done` callback. `Navigator.pop` closes the whole
  sheet.

Centralizing it is what keeps the responsive contract consistent — a feature that
builds its own sheet has to re-derive the breakpoint, the insets, the barrier
behaviour and the glass footer treatment, and will drift. It is also what keeps
**Escape** working: `ModalUtils.showWoltModal` is the one call to
`WoltModalSheet.show` in `lib/`, and it wraps every page in a `ModalEscapeScope`,
without which a focused field inside a sheet swallows Escape
([modal dismissal](../conventions/modal-dismissal.md) has the mechanism).
`test/architecture/wolt_modal_entry_point_test.dart` fails on any other direct
call.

Flows whose layout genuinely differs still go through it, passing their own type
or decorator rather than calling Wolt themselves:

| Flow | What it supplies |
|------|-----|
| The shared side sheet ([`side_sheet.dart`](../../lib/widgets/modal/side_sheet.dart)) | A right-anchored, full-height **side panel** over the scrim on a wide window, a bottom sheet on a phone. `sideSheetModalType` is the responsive type; `showSideSheetPane` hosts a pane that draws its own chrome — agent internals, the goal and person agent chats. Because the pane owns its header, the host shows **no drag handle**: Wolt lays the handle over the page as an opaque hit target 48 px tall and the full sheet width, which would swallow the pane's close button. Drag to dismiss still works on the whole sheet |
| [The Daily OS planning modal](../features/daily_os_next/ui-surfaces.md) | Its own step pages, pushed with `WoltModalSheet.of(context)`, and a type from the shared `sideSheetModalType`, full height on a phone |
| [What's New](../features/whats_new.md) | One page per release, its own tall dialog type, a darker scrim and a shadowed decorator |

Every yes/no question — delete, roll back, discard — is `showConfirmationModal`,
built on the same sheet, rather than a hand-built `AlertDialog`.

# Selection primitives exist to stop duplication

The selection widgets were extracted because several modals — AI modality
selection, the Gemini thinking-mode picker, and others — had each grown their own
option row with slightly different padding, selection markers and semantics.

They now share one option anatomy, which is also what
`DesignSystemSelectionRow` builds on. See
[component contracts](../features/design_system/component-contracts.md).

# A picker that starts with a name

By default the "create from search" row comes last. `createFirst` puts it first
and leaves Enter without effect while the field is empty; `belowSearch` holds a
row of chips under the field, `listHeading` names the entities that follow, and
`height` keeps the sheet's size as results change. The add-linked-task sheet is
the one user ([relationships](../features/tasks/relationships.md#one-sheet-to-create-or-find)).
In every picker, Enter skips rows that cannot be picked.

# The entity picker shows one query's answer at a time

`EntityPickerSheet` is the search-and-pick body behind the category, label,
project and task-link modals. Its rows, its "create from search" row, its empty message and
what Enter acts on are all derived from **one** query — the *settled* query,
which is not necessarily what is in the field right now.

That distinction only matters for a picker whose results need loading. The
category, label and project pickers filter a list already in memory, pass no
`onQueryResolve`, and apply every keystroke immediately. The task pickers
(`TaskSearchPickerBody`) need a full-text lookup, supply the hook, and get this
instead:

![The entity picker shows one query's answer at a time](diagrams/shared-widgets-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Superseded"]}
    [*] --> Settled
    Settled --> Debouncing: keystroke
    Debouncing --> Debouncing: another keystroke (timer restarts)
    Debouncing --> Resolving: idle for searchDebounce
    Debouncing --> Resolving: Enter (flush)
    Debouncing --> Settled: field emptied
    Resolving --> Settled: onQueryResolve completes or throws
    Resolving --> Superseded: a newer keystroke supersedes it
    Superseded --> [*]: result discarded, never committed
    note right of Debouncing
        Screen still shows the SETTLED query's
        rows — no recompute, no resize.
    end note
```

</details>

Enter does not shortcut to `Settled`: it cancels the timer and resolves the
typed query immediately, then acts only if the sheet settled on exactly that
query. An emptied field is the one transition that skips `Resolving` outright,
because there is nothing to look up.

The rule the diagram encodes: **for a non-empty query on an asynchronous
picker, nothing on screen moves until the next answer is complete.** An empty
query and a picker with no `onQueryResolve` both apply at once and are outside
the rule. Recomputing on each keystroke against results still in flight is what
made the link modal claim "No tasks found" mid-word, withhold the create row,
and then repopulate a frame later — resizing the sheet twice per character. It
also opened a fresh Drift subscription per keystroke.

Two consequences worth knowing before changing this:

* **The create row is labelled from the settled query too.** Its label, its
  eligibility, and the rows beside it must describe the same query, or the sheet
  offers to create a name nothing has checked for duplicates.
* **Enter flushes rather than waits.** It resolves the typed query first and
  then acts, and does nothing at all if a further keystroke overtook the flush —
  acting on the older answer would commit the wrong entity.

Both the sheet and `TaskSearchPickerBody` carry their own generation counter, so
a lookup for an abandoned query cannot commit over a newer one that landed
first. The body's counter is not redundant with the sheet's: without it a stale
lookup still writes its matches into the body's fields, and the next rebuild —
for any unrelated reason — then finds them describing the wrong query and drops
the current query's results.

# The mobile navigation is app-level

`MobileNavigationLauncher` (the menu button and the docked page action), the
sidebar drawer it opens (`MobileNavigationDrawerHost`), the activity island,
the clearance contract
(`DesignSystemBottomNavigationBar.occupiedHeight`) and its FAB clearance wrapper
live here rather than in the design system, because the launcher is **an
app-level overlay floating over each tab's page stack**, not a
`Scaffold.bottomNavigationBar`. Its height contract — and the clearance any
screen-level FAB must respect — is documented in
[component contracts](../features/design_system/component-contracts.md).
