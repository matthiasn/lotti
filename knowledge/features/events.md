---
type: Feature Module
title: Events
description: A first-class destination for meaningful moments — its own entity rather than a task subtype, with a pure view layer and locale resolved at the presentation boundary.
resource: ../../lib/features/events
tags: [events, memories, view-models, localization]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-31T12:00:00Z }
stale_after: 2027-04-13
sources:
  - id: src
    resource: ../../lib/features/events
    title: Events feature source
    last_modified: 2026-11-01
  - id: from-a-post
    resource: ../../lib/features/events/service/post_event_maker.dart
    title: PostEventMaker — an event of an imported post, its photos and notes
    last_modified: 2026-12-29
  - id: from-a-moment
    resource: ../../lib/features/events/service/moment_maker.dart
    title: MomentMaker — an event of a moment picked from Apple's suggestions
    last_modified: 2026-12-30
  - id: apple-moments
    resource: ../../lib/logic/apple_moments.dart
    title: AppleMoments — the picker of Apple's Journaling Suggestions
    last_modified: 2026-12-30
  - id: photo-library
    resource: ../../lib/logic/photo_library.dart
    title: PhotoLibrary — the photos of the device, asked by date
    last_modified: 2026-12-29
  - id: story-video
    resource: ../../lib/logic/video/slide_video.dart
    title: encodeSlide — slides that move past and fade, as H.264 in Dart
    last_modified: 2026-12-31
  - id: share-director
    resource: ../../lib/features/events/state/event_share_director.dart
    title: EventShareDirector — changes to what is shared, proposed from what the user says
    last_modified: 2026-12-31
  - id: timeline
    resource: ../../lib/features/events/ui/widgets/event_timeline.dart
    title: EventTimeline — the event's rows on DesignSystemTimelineRow, its photo thumbnail and the unlink menu
    last_modified: 2026-12-21
  - id: inference-withheld
    resource: ../../lib/features/events/state/event_inference_setting.dart
    title: eventInferenceWithheldProvider — why a category's settings keep automatic inference off an event
    last_modified: 2026-12-21
  - id: framing
    resource: ../../lib/features/ai/helpers/image_analysis_framing.dart
    title: frameImageAnalysis — which skill an image runs, and the event it is read in
    last_modified: 2026-11-02
  - id: photo-analysis
    resource: ../../lib/features/events/ui/widgets/event_photo_analysis_sheet.dart
    title: The sheet a timeline photo opens — its whole analysis
    last_modified: 2026-12-07
  - id: places
    resource: ../../lib/features/events/ui/widgets/event_places_section.dart
    title: EventPlacesSection — the map of where the event was, and the sheet that widens it
    last_modified: 2026-12-26
  - id: report-writer
    resource: ../../lib/features/events/service/event_report_writer.dart
    title: EventReportWriter — the report from what the user says about the event, and changed by what they say of it
    last_modified: 2026-12-25
  - id: report-page
    resource: ../../lib/features/events/ui/pages/event_report_page.dart
    title: EventReportPage — reading, checking, closing and editing the report
    last_modified: 2026-12-24
  - id: share-pages
    resource: ../../lib/features/events/logic/event_share_pages.dart
    title: EventSummaryPaper — a shared event on as few A4 pages as it takes
    last_modified: 2026-12-30
  - id: share-files
    resource: ../../lib/features/events/service/event_share_exporter.dart
    title: What is ticked of an event as files, and how they are handed over
    last_modified: 2026-12-30
  - id: plan
    resource: ../../docs/implementation_plans/2026-11-01_event_agent_record.md
    title: Event agent record plan — image analysis, on-device search, person links
    last_modified: 2026-11-01
---

Events are the meaningful moments — a birthday, a trip, a wedding, an upcoming
race — promoted from a bare journal entry type to their own destination with a
memory-forward overview and a photographic detail page.

**Gated behind `enableEventsFlag`.** With it off, events are hidden *everywhere*:
the logbook query drops the `JournalEvent` type, `EntryDetailsWidget` renders a
linked event as nothing, the tab, create-event and type-filter affordances are
absent, and the Daily OS timeline's recorded lane — and the planner's
recorded-time lookback behind it — leave events out. The one exception is a
meeting planned with a person: an event linked from a live `RelationshipEntry`
shows on that person and on the Day view whatever the flag says (see
[relationships](relationships.md)).

# An entity, not a task subtype

An event stays its own `JournalEntity.event` with `EventData`. It **reuses** the
generic infrastructure tasks happen to use rather than **inheriting** task
semantics — so it gets linking, categories and the entry substrate without
acquiring statuses, checklists, estimates or a task agent's contract.

# The view layer is pure

![The view layer is pure](diagrams/events-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["DV"]}
    DB[(JournalDb + EntitiesCacheService)]

    subgraph Overview
      ESP[eventsOverviewControllerProvider<br/>EventsFilter<br/>EVENT + LINK_CHANGED + pending cover refresh<br/>loadResolvedEventsPage paged] -->|ResolvedEvent page| OP[EventsOverviewPage]
      OP -->|eventCardDataFromEvent<br/>+ groupEventsIntoSections| OV[EventsOverviewView]
      OV --> CARD[EventCard]
    end

    subgraph Detail
      EC[entryControllerProvider] --> DP[EventDetailPage]
      RLE[resolvedOutgoingLinkedEntriesProvider] --> DP
      DP -->|eventTimelineEntryFor<br/>linked Task entities| DV[EventDetailView]
      DP -->|bottomBar| BAR[EntryActionBar<br/>add a task · record · Add sheet]
    end

    DB --> ESP
    DB --> EC
    OV -->|tap card → /events/:id| DP
    OP -->|New event → createEvent → /events/:id| DP
    DP -->|timeline open → /events/:eventId/entries/:id| LEGACY[EntryDetailsPage over the event<br/>linkedFromId = event · confirmed unlink]
```

</details>

Presentational widgets render plain view models; **pages own the glue** — they
watch providers, apply the locale-dependent labelling and grouping the view models
cannot, and feed the result to the widgets. The pure mapping and grouping logic is
unit-tested in isolation.

**Status and relative-date labels are resolved at the presentation boundary** from
the active localizations and locale-aware formatter. Persistence stores only
stable status enums and timestamps, **never rendered copy** — so changing the app
language updates both surfaces immediately without migrating an event.

# Finding an event

The overview header is the shared `TabSectionHeader` the Projects and
Logbook tabs use — title and bell, a full-width search field, and the *Filters*
pill (`TabFiltersPill`, the one Tasks shows too) leading the lane beneath it, with the
chips of what narrows the list after it — and the page, header and card grid share one content column
(`detailContentInsets` at `kEventsContentMaxWidth`, wider than the reading
column because the page is pictures), so the title, the field and the first card start on
the same edge. There is no events-only chip row: the filters work the
way the Tasks filter does.

**Where an event is created follows the pane.** From `kEventsWideMinWidth` up the
header carries a *New event* button (`TabSectionHeader.titleAction`). A narrower
pane beside the sidebar keeps the floating button, and a compact window hands the
action to the menu button's row (`mobileNavigationLauncherOwnsPageActions`). With no
events and no filter the page says so and offers the first one.

**An upcoming event shows weekday, date and hour** (`eventWhenLabel`, the
label of its own page). A past one shows the day alone (`eventDateLabel`).
Its card names every status but *Completed*, so a past event still *Planned* says
so. Under *Upcoming*, *Planned* and *Tentative* go without saying (`EventCard.upcoming`).

**Every event is the same card**, whatever its section and the window's width
(`EventCard`): title, date with the rating, and one quiet line of how soon it is, status
and category, each only when there is something to say. The titles share one edge, so the
list can be scanned down. A date is prominent only while it is ahead. A cover is a small
photo at the card's end, sized to the three lines beside it, so a card is as tall with one as without; an event without a cover gets no
stand-in. The status is an icon and a word, never a colour alone. A note shows only while
a search is on, which may have matched it. A row seats up to three cards, as many as
keep a phone's width each, and they share a height.

**Two looks, one list.** The switch at the end of the first section heading
(where the Tasks tab has its own) shows every event of every section as a photo tile
(`EventTile`) instead: the cover at 16:9 with the category on it, then title, date, note,
rating and status. `eventsListDensityControllerProvider` keeps the choice on the device
(`EVENTS_LIST_COMPACT`), apart from the filter, as it is how events are shown and not
which. Compact is the default.

**A date leaves the year to its heading.** Section headings (`PinnedHeaderSliver`) stay at
the top while their events scroll under them, so a past event says `16 Jul`, and an
upcoming one names the year only when it is not the current one. Within a week an upcoming
event also says how soon it is (`eventsInDays`, by calendar days;
`taskDueDayProvider` rebuilds the page at midnight), unless it is not
taking place.

**Search and filters are never an archive away.** The header is a `SliverFloatingHeader`,
as on the Tasks tab: it leaves with a scroll down and returns with the first scroll up.

![Finding an event](diagrams/events-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["AF"]}
    Field[Search field] -->|every edit| SQ[setQuery]
    Funnel[Filters pill] --> Modal[showEventsFilterModal<br/>status, category,<br/>without a final report]
    Modal -->|Apply| SC[changeFilter]
    Chip[ActiveFilterChip] -->|remove one| SC
    ClearAll["Clear all"] --> CF[clearFilters]
    SQ --> AF[_applyFilters<br/>generation++]
    SC --> AF
    CF --> AF
    AF --> Load[loadResolvedEventsPage<br/>first page]
    Load -->|generation still current| State[EventsOverviewState]
```

</details>

**Search is a substring match over the title and the note text, run in Dart.**
The full-text index does not carry event titles (`Fts5Db.insertText` indexes a
title only for tasks), so matching there would miss the one field a user
searches by. `loadResolvedEventsPage` always reads the whole category scope, keeps the
hits and pages *those*: even the unfiltered list leaves cancelled events out, so a page
of the database would not be a page of the list. Covers resolve only for the returned page.

**Every keystroke reloads, and only the newest one lands.** Like the Tasks
search there is no debounce; `_applyFilters` bumps the generation that already
guards `loadMore` and sync refreshes, so a slow earlier keystroke cannot
overwrite a later result. Filter changes merge against the *requested* filter
(`_requested`, an `EventsFilter`), which runs ahead of the committed
state while a load is in flight — otherwise a category picked before the query
landed would drop the query, and a clear typed before it landed would look like
a no-op. A sync refresh reloads that requested filter too, and every committed
reload bumps the generation once more, so a `loadMore` page read under the old
filter cannot land on the new list. The previous list stays on screen while a reload
runs, and a filter that matches nothing shows an empty state that offers
**Clear all** rather than a blank page.

**What narrows the list is one `EventsFilter`, and its parts narrow together.**
`showEventsFilterModal` is the shared `showDesignSystemFilterModal` with two fields and
a switch:

- **Status**, multi-select: *Still to complete* first, then every `EventStatus`. The
  first stands for what took place or is to (`EventStatus.tookPlace`) and is not
  completed, the same events the Day page asks about; a cancelled, missed or postponed
  one is found by its own status. Several add up.
  **With none picked the list holds every status but *Cancelled***, and the sheet's row
  says so (*All except cancelled*, `DesignSystemTaskFilterFieldState.noneSelectedLabel`).
  The status page has the same default as its first row, checked while nothing else is.
  Picking *Cancelled* lists them, and so does a tap on the *N cancelled* pill beside
  *Filters*: `loadResolvedEventsPage` returns how many match in all but being cancelled,
  so an archive of cancelled events never reads as empty. A search with no status picked finds
  them too, named as cancelled on the card, so that one looked for by name does not seem
  to be gone (`EventsFilter.matchesStatus`).
- **Category**, multi-select: Unassigned (`''`) first, then each with its icon and colour.
- ***Without a final report***, whatever the status. A report is final while the version on
  show is the one the user closed (`TaskDocumentData.isClosed`), so a draft and a report
  changed since count as none. Of two on one event the newer decides, as on its page. `JournalDb.getHolderIdsOfClosedDocuments` reads this
  through the same links the event's page does, and does not leave out private reports:
  an event whose report is only hidden is not listed as having none. Closing a report
  need not write the event, and one unlinked belongs to an event that is not on the list,
  so while this is on the list also reloads on `TASK_DOCUMENT` and on any link change.

What is applied shows as `ActiveFilterChip`s in the order of the sheet, the Filters pill
is selected, and from two narrowings up — the query counts as one — a **Clear all** chip
ends the session. *Clear* in the sheet takes back the switch too, as its toggle
`narrows`.

**New event**, where it floats, is a `DesignSystemFloatingActionButton`, a bare glyph
like Projects'. The launcher's row takes it as `eventsTabDockAction`. The launcher itself leaves on an event's own page
(`isEventDetailRoute`), which docks the entry action bar in its place — see
[Adding to an event](#adding-to-an-event).

# One way in

There is **one** way to open an event: `/events/<id>`. Every entry point routes
there — the overview, a logbook card tap, a person's timeline and their *Before
you talk* card, a freshly created event, a linked
event inside a task's timeline, and the event's block on the Daily OS Day
timeline. A linked event renders as a compact summary card resolved the same
way the detail page resolves its cover, **not** the generic entry editor.

# On the day

An event with a span of up to a day is recorded time on the Daily OS Day timeline: it sits on
the recorded lane at the start and end the date line gave it, titled and
coloured as the event itself — never as a task it hangs off — and its block
opens the event page. A cancelled, missed or postponed event stays off the
lane. The
query, the flag gate and the status rule live with the lane, in
[Daily OS UI surfaces](daily_os_next/ui-surfaces.md#tracked-time).

The Agenda lists the events of the day with their status, and today also those of the
two days before that took place and are not completed (`DayEventsSection`). A block of the
day's plan can hold an event, linked or made in the block editor; it is then listed under
Plan instead ([ADR 0239](../../docs/adr/0239-a-planned-block-can-hold-an-event.md)).

# From a post

A [post in the time tunnel](time_tunnel.md#imported-posts) can become an event
([ADR 0235](../../docs/adr/0235-a-post-becomes-an-event.md)). `showPostEventSheet` is the
one sheet for it: a name, the photos of the device from those days, and a voice note.

![From a post](diagrams/events-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Draft: sheet opened
  Draft --> Draft: name, days, photos, category, voice note
  Draft --> [*]: closed, and kept until the app ends
  Draft --> Saving: Save event
  Saving --> Failed: no event, or its post could not be linked
  Failed --> Saving: Save event
  Saving --> [*]: event made, missing photos named
```

</details>

- **The draft outlives the sheet** (`postEventControllerProvider`, one per post), so a sheet closed
  by accident opens as it was. A second tap on *Save event* gets the event of the first.
- **`PostEventMaker` links the post first**, then the photos and videos it came with, then imports the
  chosen photos and links the voice notes. The photo linked first is the
  cover until the user picks one, so the post brings it. An event whose post cannot be
  linked is deleted again; a photo that cannot be read is counted and the rest go on.
- **The photos are asked for by date** (`PhotoLibrary`, two weeks either side). `busyDays` finds the run of days
  with at least four photos that is nearest to the post. *Only Nuuk* reads where each photo
  was taken, eight at a time, as Android keeps that in the file.
- **Android's own date filter asks when a file came to the device**, which after a change of phone is one day for
  all of them. `photosTakenBetween` asks when they were taken.
- **A recording goes on the post**, as there is no event yet. One that still runs is saved first.
- **Saving analyses no photo.** The import gets no `analysisTrigger`. A photo without an analysis is
  offered in the agent's card, and the [catch-up at the next start](ai/inference-backfill.md) takes it
  along if the event has an agent and its category analyses photos on its own.
- **A post is added to an event whole or not at all.** When one link fails, the ones made before it are
  taken out again; what the event had already stays.

An event of several days shows its first and last day in the header and no time.

# From a moment

On an iPhone (iOS 17.2) or iPad (iPadOS 26) the Add menu has *Pick a moment*
([ADR 0240](../../docs/adr/0240-an-event-of-a-picked-moment-waits-for-a-yes.md)). It opens the picker
of Apple's Journaling Suggestions (`ios/Runner/AppleMoments.swift`), and what is picked
there becomes the draft of an event, or for one of Apple's questions the draft of an entry.

![From a moment](diagrams/events-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Picking: Pick a moment
  Picking --> [*]: closed without a choice, which Apple does not report
  Picking --> Draft: picked
  Draft --> Draft: name, category, photos, videos, place, people, note
  Draft --> Closed: sheet closed, Reopen offered
  Closed --> Draft: Reopen
  Closed --> [*]: another moment picked, copies deleted
  Draft --> Saving: Save
  Saving --> Draft: not stored, says so
  Saving --> [*]: stored and opened, copies deleted
```

</details>

- **`AppleMoments` answers with what is picked.** The native `pick` only says whether the picker opened; the
  moment comes later as `picked`, with the number of its `pick`, so a slow answer is not taken for a later one's. A picker that was closed ends the wait with the next `pick`.
- **One draft at a time** (`momentControllerProvider`), kept until it is saved or replaced. Its photos and videos are copies
  among the temporary files, so whoever ends the draft deletes them, with the preview pictures of the videos.
- **A video is a `MomentPhoto` with `isVideo`** ([ADR 0244](../../docs/adr/0244-a-video-of-a-picked-moment-comes-along.md)),
  imported by [`VideoImporter`](journal/videos.md) under the path of its copy, so a deleted one can be picked again.
- **What an event has no field for becomes its note** (`momentNotes`): steps, workouts, what was heard, the
  mood, contacts who are not people in Lotti, and at saving the name of the place.
- **`MomentMaker` logs what fails after the event is stored** and goes on: missing photos, videos and people are counted and said.
- **The parts of the sheet are shared** with that of a post (`event_draft_parts.dart`).

## From a notification

From iOS 26 on a tap on Apple's own journaling notification opens Lotti
([ADR 0242](../../docs/adr/0242-apples-journaling-notification-opens-lotti.md)), if the user chose it under
*Settings › Notifications › Journaling Suggestions › Customize Notifications › Open Notifications With*.

- **The link is a universal link** (`JSNotificationURLFormat` in `Info.plist`). Its host, path and parameter are
  in the entitlements and in `AppleMoments.swift` as well; `ios_moment_link_test.dart` compares them.
- **The native side keeps the tap** until `takeTapped` asks for it, once. `MomentNotificationHost` asks after the
  first frame, on each return to the app and when told `tapped`, and only with the app in front.
- **It opens the picker, not a draft.** The id of the moment goes along with `pick`; without one the picker opens
  as from the Add menu. While a draft is open (`MomentController.isShown`), or without the events flag, nothing opens.

## Held back from models

`EventData.modelConsent` says whether a model may read the event. Without it the event is like any other.

![Held back from models](diagrams/events-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> asked: made of a picked moment
  asked --> declined: Not now
  asked --> free: Yes, or an agent assigned
  declined --> free: Let an agent read it
  free --> [*]
```

</details>

`isHeldFromModels` is true for `asked` and `declined`, and for a value this version does not
know. **Whatever hands events to a model on its own has to ask it.** These do:

- `categoryAutomationLookupProvider` and `autoAssignCategoryEventAgentWith`, so nothing starts on its own;
- `EventAgentWorkflow`, whose wake ends at once, for an agent an older version made on another device;
- `QueryAccessSnapshot` for the front chat and the biographer;
- `DayAgentChatContextService` for the planner, and the picker of a block's event, as the block takes its title;
- the episode facts of the project agent, whose log renders no events, and the relationship agent.

`EventConsentCard` asks on the page and stands in place of the recap card. A yes gives the event the agent of its
category and lets the photos catch up; without such an agent the picker opens, and the event
is free only once one is chosen. An agent the event has already is kept, and wakes on the change.

# Back returns to where the event was opened

An event opened from another tab — a person, the Day page, a task — goes back to that
tab, as it was left, and the Events tab is left at its list. Looking at one of its
entries keeps the way back. A task does the same
([how](../architecture/navigation.md#back-returns-to-where-a-task-or-event-was-opened)).

# The hero is the interaction surface

**The cover stands in the page's own column.** What decides is the pane the page is
given, not the window (`LayoutBuilder` in `EventDetailView`):

- From `kEventsWideMinWidth` up, the cover is a rounded picture as wide as the
  content column, under a plain bar whose back and menu glyphs stand on the
  column's edges.
- Below it, the cover runs across the pane behind the bar, and its words stand on
  the page's gutter.

`_HeroCover` draws both. Its words set the least height, so larger text makes the
cover taller. `_HeroLayout` keeps what they measured for `_HeroBar`: a `SliverAppBar`
has to be told how far it opens, and the bar shows the event's name only once the
cover's title has scrolled away. Its key also moves the words between the two forms,
so a title half typed outlives a resize.

Every control over the photo is a `_HeroTarget`: a button of `TapTargets.minimum`
height for touch, keyboard and screen reader, drawn as a smaller pill inside it. The
pills and the stars stand on one black fill (`EventOverlayPill.fillAlpha`), so they
read on a bright photo too.

Title is tap-to-edit; category and status pills open shared pickers (the
status picker in `event_status_picker.dart` is the titled, icon-led
`DesignSystemSelectionRow` list the task and project status pickers use, and
re-picking the current status resolves to `null` so nothing is written).
**An event is completed by picking *Completed*, or by closing its report**
([ADR 0228](../../docs/adr/0228-an-event-is-completed-without-a-report.md)).
The pick is written first (`JournalRepository.changeEventData`). Only then, and only
when the event has no closed report, a toast says that there is none yet and offers
**Write report**: the draft's page when there is one, or else the editor for a report
written by hand. It leaves by itself or when closed, and never touches the status. When
the event's only report is hidden as private it says nothing.
Every status surface takes its icon and colour from `EventStatusColors` in
`lib/themes/event_status_colors.dart` — the task icon palette, deeper on light
surfaces; the hero pill always asks for the dark shade because it sits on a
black chip over the cover photo. The date
line opens the shared date-time modal and is **the single source of the event's
when** — the body no longer repeats it.

**The event's language sits in the state row too.** `EventData.languageCode`
is the language its record is kept in; the event agent sets it from the first
voice memo (see [project and event agents](agents/project-and-event-agents.md#setting-the-language))
and the user can change or clear it at any time. Set, it is a pill named in
the reader's locale (`SupportedLanguage.localizedName`) that opens the shared
language picker (`showLanguageSelectionModal`, the one tasks, goals and
categories use, its rows running edge to edge of the sheet); unset, a "+ Language" chip does, as the category's does. The pick goes
through `EntryController.updateEventLanguage` as the user's
(`languageSource: user`), which the agent never overrides; clearing hands it
back to the agent.

**Rating stars only appear once the event is completed** or already carries a
rating, so a fresh or tentative event is not pushed gold stars. When they do,
they sit **in the state row** — category, status, stars — a `Wrap` that
reflows on a phone rather than overflowing. `EventStarRating` makes each star
its own `DsQuietInk` target: a tap sets that many stars, a long press the half
below, and hovering lifts only the star under the pointer. Nothing paints
across the row as a whole; the third-party `StarRating` it replaced gave every
star an ink radius as wide as the star itself, so its hover spilled over the
neighbours and read as one highlight around the group.

**Under the hero, the event asks how new it was**: *Routine*, *A bit
different* or *First time* (`EventNoveltyQuestion`, `EventData.novelty`), from
the moment it can be rated until it is answered. It is a second question on
purpose: the stars say how much the user liked it, and a dear habit can be
routine. One tap answers. The word then stands beside the stars, and a tap on
it takes the answer back. It is optional and never guessed. The
[time tunnel](time_tunnel.md#depth) turns it into room for that week.

**Under the title, the event agent says what happened.** The hero carries the
`oneLiner` of the agent's newest report; the recap card below the hero carries
its `tldr`. Both are tiers of the one report the agent writes (see
[project and event agents](agents/project-and-event-agents.md#event-agents)),
read by the page through `eventAgentProvider` → `agentReportProvider`. `.value`
keeps the last line through a background reload. With no agent, or no
one-liner yet, the hero is title and date alone — the user's own note never
stands in for it.

**The recap is the task agent's card, on the page.** With an agent attached,
`EventAiSummaryCard` renders it in place — no link, no sheet — on
[`AgentCardShell`](agents/ui-surfaces.md#the-shared-card): `TldrBody` folded to
the TLDR (its disclosure opens the full recap), Listen speaking in the event's
language through `SummaryReadAloudButton.taskVoice`, and the freshness pill,
whose *Update* re-wakes the agent through `EventAgentService.triggerReanalysis`.
The menu opens the agent's details. The card watches its providers, so a recap
the agent finishes in the background lands in place.
The agent's open proposals follow inside the same surface, their history
only with the full recap: `EventSuggestionsBand` reads
`eventSuggestionListProvider` (pending items deduped, the proposal ledger as
history) and renders the task card's `ProposalsSection` and `ProposalRow` —
kind chip, sentence, the words it came from, ✕/✓ and *Confirm all* — through
the event's `ChangeSetConfirmationService`; a suggested **note** of what
happened carries the whole note under its row as `FoldedWords`, and confirming
adds it to the timeline as the user's own note; the history shows only with
the full recap. After the agent's proposals come the event's
[backfill rows](ai/inference-backfill.md) — *Run image analysis in event
context for the image from …* for a photo whose automatic analysis never ran
(likewise a recording's transcript or summary) — which queue that run on ✓
and hide on ✕; nothing runs because the card is shown. Before the first recap
the body is the awaiting hint; a failed load says so instead; a first load in
flight shows the card without words. Without an agent, the passive summary (the
event note or the newest linked AI response) sits on the plain
`EventPassiveSummaryCard` — the design-system section card under a
`PlainCardHeader`, since no agent wrote it — and offers no refresh. Below it (or on
its own, when there is no passive summary) sits the task page's *Assign Agent*
row, `AssignAgentCta.event`, so an event created before its category had a
default event agent can still be given one; it appears only once
`eventAgentProvider` has settled on "no agent", never while that lookup loads
or after it fails.

**A category that withholds automatic inference says so on the card.**
Under the recap, or under *Assign Agent*, `EventInferenceWithheldCallout`
reads `eventInferenceWithheldProvider` for the event and its category: the
category's *Automatic inference* switch off (an unset switch reads as off),
or on with no profile the event resolves to that automates image analysis or
transcription — the same `ProfileAutomationService.hasAutomatedSkillType`
consent the automatic triggers and the catch-up answer to. It is a design-
system inline callout naming which of the two it is, with *Edit category*
beaming to `/settings/categories/<id>`; it never changes the setting. The
provider watches `categoriesStreamProvider`, the event's agent and the
inference profiles, models, providers and skills and the Settings default
profile, so a category edit, an agent assigned or a profile changed clears
or raises it in place; the recap
keeps one parent either way, so an open recap stays open; an event without a category, or a category the app
cannot read, shows none. This is how a photo that was never analysed reads
as a choice, not as a propagation failure.

**Cover art becomes automatic then explicit**: while there is no linked photo,
an "add cover photo" action opens the create-entry menu; the **first photo
added** (`defaultEventCover` in `lib/logic/event_cover.dart`, which the time
tunnel shares: the earliest *link* to this event — the page
and `LinkedEventCard` read their links' `createdAt` from
`linkedEntriesControllerProvider`, the overview the same serialized
`EntryLink` time from its `LinkedDbEntry` rows (the `created_at` column keeps
whole seconds only) — the photo's own `createdAt` only for
a link without one, the id breaking a tie) then stands in as the cover — a default a later photo, pasted or picked from the
camera roll, never moves, on the overview card and the detail hero alike
(`_resolveEventCovers` and `eventDetailDataFromEntities` both call it, so the
two never disagree). It is not the earliest capture (`dateFrom`): a
camera-roll photo can carry an older capture date than the cover already
showing. Nor the photo's own `createdAt`: a camera-roll photo Lotti imported
once before reuses that entry, older than the cover it would otherwise
displace. A cover becomes *chosen* only through `coverArtId`, and the view
model says which is which on the gallery's photos: `EventPhoto.isCover` (chosen only, never the default — so a `coverArtId`
pointing at an unlinked or deleted photo counts as no choice). Three surfaces
set it, all through `EntryController.updateEventCover`: the overflow menu's
picker (`showEventCoverPicker`) — the only cover control on the hero once any
cover stands, chosen or default — and the full-screen viewer's
"Set cover" pill for the photo in view (`EventPhotoGalleryViewer.onSetCover`,
forwarded through `EventPhotoStrip`). The viewer sits on the root navigator
with a snapshot of the photos, so it advances its own cover id optimistically
to flip the pill to "Cover" at once and awaits the write. The controller's
event edits (`_updateEventData`) return the persistence layer's verdict and
roll their own optimistic state back on `false` (the entity is gone); the
viewer takes the pill back on `false` or on a thrown error — the latter also
captured under the `event_photo_gallery` log domain like the download button
does — and shows the shared save-failed line. One gap is deliberate and lives
below this feature: `updateEvent` logs a storage exception and, by its
documented contract (pinned in `persistence_logic_test`), reports `true`, so
such a failure is invisible to every event edit on the page, not only to the
cover; the strip's "Cover"
badge follows on the page's next resolve. The viewer chips — counter, date, badge, labelled action — all sit on one
`ImageViewerPill` shell in the journal's image-viewer widgets.

**The photos come first**, right under the cover: `EventPhotoStrip`, one row pulled
sideways by finger or mouse, before any question, the recap or the people. It is as wide
as the cover, so on a phone the photos pass through the page's gutters. It has no heading.
Without a tasks rail the tasks stand above the timeline, which can be long.

A tap opens a swipeable, zoomable full-screen gallery. The gallery contains each image without changing its aspect
ratio, downloads the currently visible file, shows its capture/file date, hides
all chrome on a single tap, and keeps pinch zoom/pan while rotation is disabled.
It participates in the shared mobile image-viewer orientation lifecycle described
in [shared widgets](../architecture/shared-widgets.md).

**The timeline is the goal and person timeline.** `EventTimeline` puts each
linked entry on a `DesignSystemTimelineRow`, the row Goals and People hang on
their rails: a neutral tile naming the kind (note, photo, voice note, time
recording, imported post), a `time · kind` meta line (a voice memo adds its length), the
words as `FoldedWords`, a voice memo as what was said rather than a player —
its `RecordingTranscript` led by the one-liner of its newest audio summary
(`audioSummaryOneLiner`), the whole transcript a *Show more* away, or the
transcript folded when there is no summary; it plays from its entry — a recorded
span as its `TimeSpanBar`, one spoken sentence per row, and the whole row as
the door to its entry (`onOpenTimelineEntry`, inert without one). A recording
missing its span labels reads as a note. With `onUnlinkTimelineEntry` set, each row
with an entry ends in a triple-dot menu (`AgentSurfaceMenuButton`) whose one
row, *Unlink*, asks the entry page's confirmation and then removes only the
link from the event (`LinkedEntriesController.removeLink`): the entry keeps
its category, analyses and other links, and the link notification drops the
row — for the wrong photo added. A row of
another day than the first of the event says which (`18 Sep, 10:30`). The rows sit in one
`DesignSystemSectionCard`, as a goal's day and a person's section hold theirs,
so the timeline is the same card material as the rest of the page.

**The Tasks section is the task page's linked-tasks card.** Each linked `Task`
is a `LinkedTaskRow` (status glyph and title) in one
`DesignSystemSectionCard`, divided by `DesignSystemDivider`, and opens through
`onOpenTask`. A task therefore looks the same on an event as on the task it is
linked to.

What stays the event's own is the photo: a photo row carries the picture in
its footer as an **uncropped thumbnail** (`EventTimelinePhotoThumbnail`) —
the whole photo fitted into a square whose edge is 40 % of the row, held
between 112 and 200 logical pixels, so a landscape photo is that wide and
shorter and a portrait one that tall and narrower. Beside it, to the right,
its caption, in the words' own tier (`FoldedWords.wordsStyle`, the
`bodySmall` a task's transcripts and AI results wear), is the photo's
**one-line summary** — the `oneLiner` of its
newest image analysis (`imageAnalysisOneLiner`, the same source the journal's
collapsed image row uses), falling back to the user's note — held to four
lines. Until the picture has a frame, and when it fails to load, a neutral
landscape-shaped fill holds its place. The page watches each photo's
analyses, so a caption appears in place
when an analysis lands after the photo; the pure mapping receives them as
`imageSummaryFor`.

**Every picture on the page is decoded at the size it is shown, never at
the photograph's own.** The timeline is a plain column inside one sliver, so
it is not lazy: every photo linked to the event is resolved and decoded as
soon as the page opens, on screen or not. The thumbnail therefore wraps its
provider in a `ResizeImage` bounded to its square at the device's pixel
ratio, rounded up to the next 64 physical pixels so a window resized by the
pixel does not decode every photo again on every frame (`decodeExtentFor`).
The grid tile and `EventCoverImage` bound theirs the same way. Handing
`Image` the raw `FileImage` here once held forty camera photos at
4032 × 3024 — about 1.9 GB of decoded pixels — and the app was closed on
opening the event on a phone; bounded, the same forty take about 20 MB.
Only the full-screen viewer decodes a photo whole, one page at a time.

# A page that stays put

The page opens in one step, and nothing written again above the reader moves
what they read ([stay while reload](../conventions/stay-while-reload.md#moving-what-is-being-read)):
`FirstLoadHold` waits for `eventPageReadyProvider` — before, the page offered
to add a cover, people and a project the event already had. The hero and the
photo strip under it are each a `ViewportStableSliver`, and the recap, the
report and the timeline are keyed children of one `ViewportStableColumn`. The words a recap would
replace (`fallbackSummary`) show only once the event is known to have no agent.

# Where it was

Once a linked entry has a usable location (`Geolocation.isPlottable`), a
**Places** section between the people and the photos shows it on a map:
`EventPlacesSection`, over the [shared map](../architecture/shared-widgets.md#the-map-asks-openstreetmap).
The event's own location is not on it: that is where the event was typed in.

**It opens on what was recorded while the event ran**
(`EventDetailData.placesDuringEvent`), because an entry linked afterwards can
hold the user's home. *Show all linked entries* adds the rest
(`EventDetailData.places`): a switch in the `DsActionModal` behind the section
header's `⋮`, never stored. It starts off when there are places from during the event. `wasRecordedDuring`
(`lib/logic/event_places.dart`) decides which is which, and leans towards hiding. The
[time tunnel's mini map](time_tunnel.md#the-mini-map) follows it too:

- **Both times must fall in the event**, its first and last instant included:
  the entry's `dateFrom` and its location's `createdAt`. A note typed at home
  and dated back into the event keeps the location of where it was typed; only
  the second time gives it away.
- **No span, nothing during it.** A new event starts and ends at the same instant, and
  an end before the start brackets nothing.
- **With nothing from during the event, all are shown**, and the switch is on. Only the
  entries linked to this event are ever read, so no other event's places can appear.
  Switched off, the card says that no place was recorded between start and end, and no
  map mounts, so no tile is requested. The mini map has no such fallback.
- Without any usable location there is no section.

The page scrolls over the map; how the map itself is moved is
[the same everywhere](../architecture/shared-widgets.md#scrolling-is-the-pages).

# The report

The report is the user's own account of an event, confirmed and closed by them
([ADR 0217](../../docs/adr/0217-an-event-has-one-closed-report.md)). It is stored as a
[document](documents.md) linked from the event, so it has versions, a history and a
merge without a user-facing conflict. An event has one. The section
(`EventReportSection`) shows above the agent's recap;
`eventReportProvider` is the document.

![The report](diagrams/events-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Draft: said how it was, or written by hand
  Draft --> Draft: edited, or changed as the user said
  Draft --> Closed: confirmed by the user
  Closed --> Changed: edited, or later recordings added on request
  Changed --> Changed: edited, or changed as the user said
  Changed --> Closed: confirmed again
  Draft --> [*]: deleted
  Closed --> [*]: deleted
  Changed --> [*]: deleted
```

</details>

- **It is offered once the event has started** (`eventHasStartedProvider`), unless that
  was cancelled, missed or postponed, and shown wherever there is one, whether the event
  is completed or not.
- **It is made of what the user says about the event**
  ([ADR 0221](../../docs/adr/0221-a-report-is-as-long-as-what-was-said.md)). The section asks
  how it was. The memo recorded from there (`EntryCreationService.startRecording`) is
  written up as soon as it has a transcript. `EventReportWriter.write` takes the newest
  voice memo or note on the event, so *Use what I said last* does the same with one from
  before, also after a failed try or when the user had left. The model of the category's
  profile is asked once and gets that one entry as `<said>`, and the event's title, time
  and people as source 1. **It does not see the other recordings**, which count as read
  all the same. Photos, their analyses and their captions are never read. A report
  written by hand is stored with its first text, not before.
- **Its length follows from the number of words said** (`_wordsFor`), and is named in the
  call as a limit. Nothing cuts an answer that is longer.
- **Every sentence names its sources.** The answer is JSON (`parseEventReport`). A
  number the model was not given is dropped, and a sentence left without one is an
  unsourced `DocumentPassage`: underlined on the page (`EventReportProse`) and listed
  as something to check, until the user keeps it (`confirmed`), changes it or takes
  it out. A sentence the user typed or changed is no passage any more.
- **What is said later is a wish or something to add** (`EventReportWriter.addTo`). The
  model gets the numbered report, the new entries as `<said>`, and what was said before
  as sources. It answers with the whole report: `{"keep": 4}` for a sentence that stays
  word for word, or a new one, with the numbers of those it was made `from`, whose
  sources it takes over. **What the answer does not name is gone**, the user's own words
  included; the model is told to keep those unless the wish is about them. An answer
  that only repeats them is not taken over. While the report is open, a recording made on
  its page (`takeEnded` of the recorder) goes in by itself, and only that one; others are
  offered. On a closed one all are offered, and an answer that changes nothing leaves it
  closed.
- **A private entry stays out of a report that is not private** (`materialOf`), also
  when the event became private later, and the page says how many were left out while
  it is open. While private entries are hidden in the app it says nothing of them. A
  report that is hidden itself is not written over (`hasReport`). When an entry is
  made private or deleted, or the event opened to others, while the model writes, the
  answer is dropped (`_mayStillShow`).
- **Confirming and closing** (`showEventReportClosing`) names what is still open and
  asks how new the event was and how strongly it was felt (`EventData.intensity`).
  Both can stay open. The closing goes on the version on show and completes the event
  on the event as stored
  (`JournalRepository.changeEventData`); when the report changed meanwhile, nothing is
  closed, rated or completed. An event stays completed while its report is changed or
  deleted later.
- **The agent does not write to a closed report by itself.** The user can edit it, or
  ask for later recordings to be added. The page then says "changed since", leads to
  the version that was closed, and has *Confirm and close* back for the new one. When
  the user closes it while the model writes, the answer is dropped.
- **Its page** is `/events/:eventId/report/:reportId`, on the document page's own
  bar, editor and history. A source opens over it.

The [time tunnel](time_tunnel.md) shows the text confirmed last on the event's card
and in the event's own tunnel.

# What a photo shows

A photo added to an event is analysed automatically, through the event's
agent profile, its own or its category's default — the image-analysis skill
the profile automates. Every seeded profile automates the **task-context**
image skill, which asks what the image means for the task and says, salty,
when it is "nothing related to a task"; outside a task that is the wrong
question. So `frameImageAnalysis` reads the subject the run was framed by: a
task keeps the assigned skill and its task JSON; anything else runs the plain
image skill instead, and an event frames it — its title, when, and its note
under an *Event Context* heading, read as the scene's setting, never as
something the image must be relevant to — in the event's language. The
publish tool and the tier rules are worded for an image
(`imageAnalysisSummaryTool`): the one-liner is the photo's caption, saying
what it shows, never a remark about relevance. The analysis then wakes the
events that hold the photo, deliberately, as it wakes their tasks.

![What a photo shows](diagrams/events-7.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["F"]}
    P[Photo added to the event] --> T[Automatic image analysis<br/>subject = event]
    T --> F{frameImageAnalysis}
    F -->|subject is a task| TS[Task-context skill<br/>+ task JSON]
    F -->|subject is an event| ES[Plain image skill<br/>+ Event Context + language]
    F -->|anything else| PS[Plain image skill]
    ES --> R[AiResponseEntry<br/>oneLiner · tldr · response]
    R --> CAP[Timeline caption]
    R --> W[Event agent wake<br/>photo digest]
    CAP -->|tap the photo| SHEET[What the photo shows<br/>the whole analysis]
    SHEET -->|Open photo| ENTRY[/events/:eventId/entries/:id/]
```

</details>

**A tap on a timeline photo opens what it was seen as.** The band and its
caption are a target of their own (`EventTimeline.onOpenPhoto`, announced as
the photo's analysis): the page opens `showEventPhotoAnalysis` with the
newest analysis (`latestImageAnalysis`) — the photo as its band, the
one-liner, the whole analysis as markdown, and *Open photo* on to the photo's
entry, where it can be analysed again. A photo without an analysis yet opens
its entry straight away. The rest of the row still opens the entry.

A photo added **before** the event had a category is analysed once the
category is set: `EntryController.updateCategoryId` moves the event's notes,
photos and voice memos into the category (`EntryCategoryMove`, private ones
included while private entries are hidden) and queues their missing media
under the new category's automation, with or without an agent
([inference backfill](ai/inference-backfill.md)). A photo added **after**
takes the event's category as it is created. A gallery photo the journal held
already, picked again for the event, is linked rather than created: it takes
the event's category when it has none, and its missing analysis is queued on
its own. Nothing runs while the category's automatic inference is off or no
profile automates the skill. One whose analysis still never ran, or failed,
is offered as a backfill row in the agent's card.

The overview controller refreshes its loaded window for event entity
notifications and for `LINK_CHANGED` notifications whose endpoint ids include
an event currently loaded in the overview. Photo links are separate rows from
the event, so listening only for `EVENT` leaves fallback covers stale after
local linking or sync; gating by endpoint avoids reloading covers for unrelated
task and journal links.

Sync can apply the event→photo link before the photo's own entry (links are
also sent as their own messages, and `linked_entries` has no foreign keys). The
refresh then finds no photo, and the photo's later apply notifies only its own
id and `IMAGE`. So `_resolveEventCovers` reports every `coverArtId` or linked id
whose row is missing as `ResolvedEvent.pendingCoverIds`, and the controller also
refreshes when a notification names one of them.

The photo's bytes travel separately again: its entry can apply before the file
lands, and nothing is notified when the file does. `EventCoverImage` therefore
shows the fallback while a `FileImage`'s file is missing and watches for it
(`FileWatcherMixin`, which also covers a date directory that does not exist yet
and the atomic rename sync writes with); decoding early would leave the failed load in the image
cache under that key, where every later card for the photo would find it.

Opening a timeline source stays in the Events tab:
`/events/<eventId>/entries/<entryId>` stacks `EntryDetailsPage` over the event
page (`EventsLocation`, `popToNamed` the event), on every screen size, so back
returns to the event — never to the Logbook, which a `/journal/<id>` hop would
make the active tab. The route carries the event id, handed to the entry page
as its `linkedFromId`. The entry detail resolves that exact live link
and exposes the existing confirmed unlink action; once removed, the link
notification updates the event timeline, gallery, and overview cover without
deleting the photo entry.

**When a callback is null the corresponding control is read-only or hidden**, so
the same widget renders cleanly in screenshots and tests. An empty event renders
the Timeline header over a quiet hint naming what the bar below adds — and no
Tasks section at all.

# Found by asking

An event is in the on-device search index (once the embedding model is downloaded,
[embeddings and search](ai/embeddings-and-search.md)) twice over: the event
itself, as its title and note (`kEntityTypeEvent`, re-embedded on every
`EVENT` notification), and its agent's recap, keyed to the event — the recap
is what names who was there and what happened. A meaning hit on either
resolves to the event (`VectorSearchRepository.searchRelatedEntries`), and the
front agent's journal crawl reads events while `enableEventsFlag` is on
(`QueryJournalCrawler.eventSourceType`), as a document of its note, else its
title. So "when did we last go to the ice garden?" can be answered from the
journal; a cited event opens on `/journal/:id`, whose linked-event card opens
the event page.

# Who it was with

An event's people are the people whose timeline holds it: the live
`RelationshipLink`s **from a person to the event** — the same rows that put
it on that person's page ([relationships](relationships.md)). There is no
second "attendee" list to keep in step; adding someone to an event *is*
putting the event on their timeline, so "what did I do with this person"
(read from the person) and "who was at this event" (read from the event) are
one fact. Once the event has begun and took place it is contact with each of
them: their check-in cadence counts from it as from a check-in
([ADR 0200](../../docs/adr/0200-an-event-with-a-person-counts-as-contact.md)).

![Who it was with](diagrams/events-8.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["E"]}
    P1[RelationshipEntry Pip] -- RelationshipLink --> E[JournalEvent]
    P2[RelationshipEntry Rocko] -- RelationshipLink --> E
    E -->|relationshipLinkSources| ROW[EventPeopleRow on the event page]
    P1 -->|personTimelineLinkTargets| TL[Pip's timeline]
    E -->|getTypedLinksForTaskIds| CTX[Event agent: ### People]
```

</details>

- **Read.** `peopleOnEntryProvider(eventId)` reads
  `PersonTimelineRepository.getPeopleOn` — the link sources, resolved with
  the private filter, by name — and re-reads when a link to the event is
  written or tombstoned (both notify the event's id), when a person shown
  changes, and when private entries are shown or hidden. The page reads it
  with `.value`, so the row never blanks while it re-reads.
- **Show.** Under the recap, a *People* section of `DesignSystemChip`s, each
  with the person's `PersonaAvatar` and name, opening `/people/<id>`, then an
  *Edit people* chip. With no one linked there is no section, only an *Add
  people* chip — people are an attribute of the event, like its category,
  not content the action bar adds.
- **Change.** The chip opens `editPeopleOnEntry`, which a task's People
  row shares: `showPersonPicker`, the multi-select
  `EntityPickerSheet` over the People list (search by name or nickname,
  staged until *Apply*). `PersonTimelineRepository.setPeopleOn` writes only
  the difference: `addToTimeline` for each person added, `removeFromTimeline`
  for each one dropped. A write that did not land raises
  `eventsPeopleSaveFailed` above the bar; the row re-reads either way, so it
  shows what was stored.
- **Suggested.** Name someone in a note or a voice memo and the event
  agent can suggest adding them: it looks them up among the People with
  `list_people` and proposes `suggest_person`, a row inside the agent's
  card to confirm or dismiss — confirming writes the same link the chip would (see
  [project and event agents](agents/project-and-event-agents.md#suggesting-who-was-there)).
  A dismissed person is not suggested for that event again.
- **Recap.** `EventAgentContextBuilder` lists the people first in the
  linked-entries digest (see
  [project and event agents](agents/project-and-event-agents.md#event-agents)),
  and a link write notifies the event id, so the event agent wakes to name
  who was there.

# What it was part of

An event belongs to at most one project, and needs no task in between
([ADR 0219](../../docs/adr/0219-an-event-belongs-to-a-project-directly.md)). The
link is the `BasicLink` from the project to the event which the plus button on a
project page writes, so an event created there belongs to the project already.

![What it was part of](diagrams/events-9.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
    PLUS[Plus button on a project page] -->|BasicLink project → event| L[(linked_entries)]
    PICK[showEventProjectPicker] -->|EventProjectRepository.setProjectOf| L
    L -->|projectsOfEvents| ROW[EventProjectRow on the event page]
    L -->|projectsOfEvents| TUN[Time tunnel: the line the event hangs on]
    L -->|projectsOfEvents| EP[ProjectEpisodeFacts: the closing paragraph]
    L -->|finishedProjectsWithEvent| RE[A finished project is told again]
```

</details>

- **Read.** `projectsOfEvents` is the one reader. It takes the link from either
  side. Of several live ones the latest `updatedAt` counts, then the greatest id,
  so every device shows the same project. It does not look at privacy: whoever
  names the project does. `EventProjectRepository.getProjectOf` gives null for a
  private one while private entries are hidden.
- **Show.** Under the people, a *Project* section with a chip that opens
  `/projects/<id>` and a *Change project* chip. Without a project there is only
  an *Add to project* chip beside *Add people*. While the Projects tab cannot be
  reached (`watchProjectsReachable`) the name opens nothing and the add chip is
  gone, but the event can still be taken out.
- **Change.** The picker is the one tasks have (`ProjectSelectionModalBody`),
  over every project the user may see, finished ones included, those of the
  event's category first. `setProjectOf` writes the new link first and then
  removes every other one between the event and a project. When the new link is
  not stored, the event keeps the project it had and the picker says so.

# Adding to an event

An event is a `JournalEntity`, so its page ends in the very same
`EntryActionBar` an entry's page does ([journal
overview](journal/overview.md#create-import-and-paste)): `EventDetailPage` hands
it to `EventDetailView.bottomBar`, which docks it in the Scaffold's
`bottomNavigationBar` slot over an extended body and consumes its height with a
trailing `SliverPadding`, exactly as `EntryDetailsPage` does. Left to right:

* **Add a task** — `EntryCreationService.createTaskAndOpen` creates the task
  linked *from* the event and in its category (so the event shows under the
  task's "Linked from"), hands it the category's default agent and opens it. A
  task made here is the event's preparation or follow-up.
* **Record** — the shared `GlassRecordButton`
  ([recording UI](speech/recording-ui.md)), wrapped in the task bar's
  `ActionBarRecording`: while a take linked to *this* event runs, the mic
  moves into the recording row, beside the actions on a wide bar and under
  them on a narrow one (live dot, level, time,
  pause, Stop) on every screen size — no modal, no strip. A recording made
  here is the event's voice memo.
* **Plus** — the Add sheet (`CreateEntryModal`) with `linkedFromId` set to the
  event, for photos, notes and the long tail.

Above the actions the bar carries the task bar's **AI running** bars and,
under them, the line naming the run (`AiRunningDecoderBars`,
`AiRunningLabel`) while anything the event holds is in image analysis,
audio transcription or audio summary — the runs an event's media go
through; an image generation on a linked entry does not show there. A transcription
reports its status on the recording alone (its `linkedTaskId` is null outside
a task), so the page watches every linked entry's id and then the event's,
and points both at the first one running; they collapse when none is.

The sections carry **no add buttons of their own** any more, and the **Tasks
section exists only once a task is linked** — on a wide body the tasks rail
appears with the first task, and an event without one reads as a single column
at every width. The one add affordance outside the bar is the hero's cover pill
while there is no cover ("Add cover photo", which opens the same Add sheet),
because the cover is the hero's own concern.

Two consequences follow the entry page's lead. The page nests a
`ScaffoldMessenger` so a toast raised on it — the delete-failed line, anything
the recap or change-set cards show — floats above the bar rather than at the
window's bottom edge under it. And the mobile shell **unmounts the launcher on
`/events/<uuid>`** — menu button, docked create action and activity island
alike — so the bar docks flush with the home indicator
([navigation](../architecture/navigation.md#chrome-rules-are-pure-functions-of-router-state)).
Go back to reach the overview and its launcher, as on a task or an entry.

# Shown to somebody else

*Share summary* in the header's menu makes a PDF of the event, or a 9:16 video for a
story ([ADR 0243](../../docs/adr/0243-only-what-was-ticked-leaves-an-event.md),
[ADR 0245](../../docs/adr/0245-a-story-of-an-event-is-a-video-made-in-dart.md)). It is
there once the event holds something. `showEventShareSheet` is the one sheet for both.
What goes out is picked by ticks, by framing a photo, or by saying what should change
([ADR 0246](../../docs/adr/0246-a-summary-is-changed-by-saying-so-and-agreeing.md)).

![Shown to somebody else](diagrams/events-10.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Choosing: Share summary
  Choosing --> Choosing: tick, name a stop, frame a photo, undo, PDF or story
  Choosing --> Thinking: said or typed what should change
  Thinking --> Choosing: stopped, failed, or nothing to change
  Thinking --> Deciding: changes proposed
  Deciding --> Deciding: take one off, pick a photo, draw its frame
  Deciding --> Choosing: Apply or Cancel
  Thinking --> Making: Share or Save, the answer is dropped
  Choosing --> Making: Share or Save
  Making --> [*]: closed, nothing handed over
  Making --> HandingOver: file made
  Making --> Choosing: failed, and says so
  HandingOver --> Choosing: dialog dismissed
  HandingOver --> [*]: shared or saved
```

</details>

- **`eventShareStops` puts the linked entries into stops**: a new one begins more than
  100 m on, on another day, or once the event is over; where a place is missing, after
  an hour without an entry. A stop goes by the id of its first entry, and has no
  name unless the user gives it one: Lotti does not know what places are called.
- **`EventShareChoice` is what the user ticked, `EventSummary` what comes of it.** Both
  formats are laid out from the summary, which holds nothing that was not ticked. The
  choice is kept until the app ends (`eventShareChoiceProvider`, one per event).
- **What starts unticked is a rule, not a taste**: private entries, words that were said
  or imported, what a model wrote about a photo, people, a report that is not closed, and
  what was recorded after the event. *All* leaves private photos out.
- **A photo's description is ticked by itself, and goes only with its photo**
  (`EventShareChoice.captions`). `EventSummary` drops it with the photo.
- **With a map, only the stops on it have a number** (`eventStopNumbers`). Without one,
  all stops of the event do.
- **A dot needs something ticked that was recorded there**, by the rule of
  [the places](#where-it-was) and without its fallback. A place with a `reach` gets none.
- **A page is a list of marks** (`EventSummaryPage`), painted by `EventSummaryPainter` on the
  screen and into the file. The page is 1.4 units to a point, so the app's own text styles
  print at 8 to 25 pt.
- **`EventSummaryPaper` lays out a front, pages and a close.** Rows of a stop stay
  together: the pages are cut where the rows come closest to the size they want to
  have, and a row is only cut in two when a stop is longer than a page. A photo on the
  front is on its page too, but for the cover.
- **A slide is two pages one over the other**: `back` holds the photo or map, as wide as
  it is, and `front` the words. `EventStoryView` plays them on the screen,
  `eventStoryVideo` in the file, both by `videoOffset`, `videoShare` and `videoWords`.
- **`EventMapFlight` says where the camera over the map is at a moment.** The slide of the
  map has a `flight`, which gives a whole page for each frame, and then stands as the
  page itself. The first frame and the last must be what the slides before and after
  fade with. Street names come only once the ground stands, and `mapLevelBlend` takes
  the tiles from one level to the next without a jump.
- **What is said becomes a proposal, never a change.** `EventShareInstructor` turns it into
  `EventShareEdit`s, `eventShareRows` into the rows to decide on, and `applied` makes them.
  `EventShareDirector` holds the rows, and the choices to go back to. The preview shows
  `EventShareDirection.over`, the same function *Apply* uses. The sheet's footer has either
  *Apply* or *Share*, never both.
- **The prompt holds stop names, times and handles** (`P1`, `T1`, `S1`), and no id, photo,
  text, caption, title or place. Private entries are left out of it altogether, so no handle can
  mean one. An unknown handle is dropped.
- **`EventShareCaution` is why a row starts off**: what is said or imported, from after
  the event, or people. A new kind of entry that starts unticked needs one too.
- **The voice is `ChatRecorderController` without `onTake`**, which drops the
  recording. `EventShareInstruction` takes only what it started itself (`_isOwn`), for the
  recorder is shared by the whole app. The words land in the field, and wait there to be sent.
- **What is seen of a photo is `PhotoMark.part`**, from 0 to 1 of its width and height
  (`photo_window.dart`). A crop, the detail in a PDF and each frame of a way into a photo are
  such a part, and the painter draws nothing else. `EventPhotoFrame` lets the user
  draw one, no closer than the photo is sharp.
- **`PhotoWay` says what is seen at a moment of the way into a detail and back.** It is a
  `flight` like the one over the map, and ends where the photo then stands or moves past.
  `EventPhotosInFlight` keeps the photo for it: reading one takes longer than drawing a frame.
- **The preview keeps its pages** while the photos of the next are read, four at a time.
  Tiles that do not come within 15 seconds, or not at all, mean a page without a map, and
  the *Map* switch says why.
- **`drawEventPage` reads each photo again**, as large as its box needs at 300 dpi, and
  only pixels go on: the camera's metadata does not. `picturesToPdf` wraps a JPEG per page.
- **A video is encoded slide by slide**, each in an isolate and with the start of the next
  one for the fade, two at a time on phones and four on computers. `mp4Of` puts the
  parts together. The frames of a flight are drawn one by one and go to a `FrameIsolate`,
  never more than two at a time. `H264Encoder` is told the motion of each place, in even
  steps, and searches for none. Filmed scenes would come out large.
- **Phones share from a folder that is emptied before the next time**, not after: the
  app that gets the files may still be reading. Computers save through a dialog.

# Related

* [Project and event agents](agents/project-and-event-agents.md) - the recap writer, and the human-only rating/cover invariant.
* [Event agent record plan](../../docs/implementation_plans/2026-11-01_event_agent_record.md) - the proposed next steps: people on the event page, events and recaps in on-device search.
