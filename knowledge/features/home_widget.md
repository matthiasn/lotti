---
type: Feature Module
title: Home screen widgets
description: How the app feeds the iOS WidgetKit extension one JSON snapshot through an App Group, and follows the widgets' taps back into the app.
resource: ../../lib/features/home_widget
tags: [home-widget, ios, widgetkit, deep-link, privacy]
status: draft
generated: { by: claude-code/fable-5.2, at: 2026-12-23T16:30:00Z }
stale_after: 2027-06-13
sources:
  - id: src
    resource: ../../lib/features/home_widget
    title: Snapshot, links and publisher
    last_modified: 2026-12-21
  - id: host
    resource: ../../lib/beamer/home_widget_host.dart
    title: App-side wiring
    last_modified: 2026-12-21
  - id: ios
    resource: ../../ios/LottiWidgets
    title: WidgetKit extension
    last_modified: 2026-12-21
---

# Home screen widgets

![Home screen widgets](diagrams/home_widget-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  Changes[Update notifications, locale, resume, pause] --> Publisher
  DB[(JournalDb)] --> Builder[buildHomeWidgetSnapshot]
  Builder --> Publisher[HomeWidgetPublisher]
  Look[Companion look and flag] --> Portrait[renderCompanionPortrait]
  Portrait --> Publisher
  Publisher --> Group[(App Group: snapshot, companion portraits)]
  Group --> Kit[LottiWidgets extension]
  Kit -- "lotti://...?homeWidget" --> Host[HomeWidgetHost]
```

</details>

`HomeWidgetHost` sits below the app's localizations and publishes on iOS only.
The extension cannot open the database, so every number a timeline entry
draws comes from the `snapshot` string in `group.com.matthiasn.lotti`. Only
the placeholder, and the add-widget gallery when the snapshot has no block
for today, show sample counts. It cannot run the
companion's rig either: the app paints stills of the chosen character
(`renderCompanionPortrait`, one per `CompanionPortrait`) into
`home_widget/companion_<name>.png` in the same container, files each path
under `companion_<name>`, and removes them when `enable_companion` is off.
The plain portrait wears the chosen outfit; each capture portrait wears one
of the character's next outfits and shows her, small at the bottom, holding
up that button's tool. The tool is drawn after the glyph the app uses for
that kind of entry and never covers her: it is what tells the buttons apart.

The extension's look is the app's: `LottiTheme.swift` and `Assets.xcassets`
restate the tokens it uses (colors per appearance, spacing steps, radius, the
type ramp), and Inter is bundled into the extension through `UIAppFonts`.

## Invariants

- `enable_home_widgets` gates the whole feature and is off by default. While
  it is off the host publishes a snapshot with `enabled: false`, no `days`
  and the labels, removes the portraits, and drops every widget tap, the
  launch tap for good. The extension then draws "turn on widgets in Lotti"
  in all three widgets. iOS lists the widgets in its gallery either way.
- The snapshot leaves the app's own storage and is visible on the home screen:
  counts, localized labels and, only with `home_widget_titles`, task titles.
  Never entry text. Private tasks and habits are excluded whatever the
  `private` flag says.
- Publishes are debounced, serialized, and skipped when the snapshot is
  unchanged, because WidgetKit budgets reloads.
- A refresh that fails tries to withdraw the snapshot, so the widgets ask for
  the app instead of keeping titles the user has since switched off. This is
  best effort: if the storage cannot be cleared either, the old snapshot
  stays. A host that leaves, as on a profile switch, retires the snapshot the
  same way. Publishers share one queue of work per bridge, so that clearing
  always runs before the next host's first write.
- With no snapshot at all (never written, or withdrawn) every widget asks
  for the app, Capture included: its buttons show only once the app has said
  the widgets are on.
- Without `home_widget_titles` a day carries counts only: no task rows, so no
  task id leaves the app.
- The snapshot holds one block per `day`, today and tomorrow. The extension
  draws the block of the day it is, with a timeline entry at each of the next
  two midnights, and on any other day shows no counts and asks for the app to
  be opened.
- The tap that launched the app is followed once per process: the plugin
  keeps returning it, and a profile switch mounts a new host.
- The Capture widget's voice button opens the companion's chat already
  listening (`frontChatListeningOpenerProvider`) while `enable_front_agent`
  is on and the app is not under lockdown: what is said there she files, as
  a task in a category if asked. Otherwise it starts a plain recording, as
  before. The flag is read once from the database at the tap, since the tap
  can be what starts the app.
- A task made from the Capture widget starts in the category the task list
  was last narrowed to, when that is exactly one, and gets that category's
  agent (`taskListCreationCategoryProvider`). The widget's tap can be what
  starts the app, so the read waits for the saved filter
  (`JournalPageController.persistedFiltersLoaded`) rather than taking the
  controller's defaults. Only the category is inherited, not the status,
  project or labels the list's own button passes on.
- The companion is drawn in full colour only; on a tinted or clear home screen
  the widgets fall back to glyphs.
- Widget wording comes from the snapshot's `labels`, in the language chosen
  in the app. The gallery's names and descriptions, and every label before
  the app has written a snapshot, come from `Localizable.xcstrings` in the
  extension, in the phone's language. A new label goes into both.
- `FlutterDeepLinkingEnabled` is false in `Info.plist`, so widget URLs reach
  the plugin and are not also pushed into the router.

## Pitfalls

- A change to the snapshot's fields has to be made in Dart and in
  `LottiWidgets.swift` together; nothing checks them against each other. The
  same holds for a design token and its copy in `LottiTheme.swift`, and for
  the portrait names the extension reads.
- A capture tool that changes its glyph in `LottiIcons` has to be redrawn in
  `companion_portrait.dart`.
- WidgetKit keeps a rendered timeline across an app reinstall with the same
  binary. On a simulator, seeded data shows only after `chronod` restarts.
- Both targets need the App Group on their provisioning profiles, and the
  extension needs its own bundle id (`…lotti.widgets`). The TestFlight
  workflow (`.github/workflows/flutter-ios-testflight.yml`) signs each target
  with its own profile, from the secrets `IOS_APPSTORE_PROFILE_BASE64` and
  `IOS_WIDGETS_APPSTORE_PROFILE_BASE64`.
- The embed phase must stay before Flutter's "Thin Binary" script, or Xcode
  reports a dependency cycle.
- A change made while the app is not running reaches no widget until the app
  is opened.
