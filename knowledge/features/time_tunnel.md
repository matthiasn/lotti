---
type: Feature Module
title: Time tunnel
description: The journal back to its first entry as a scene to travel through. Where each drawn thing comes from in the schema, how older years are read and hung behind the last one, how a date becomes a depth by what its week held, what is painted and what is a widget, and how a memory mark and the place of a thread are stored.
resource: ../../lib/features/time_tunnel
tags: [time-tunnel, timeline, visualization, custom-painter, memory-mark]
status: draft
generated: { by: claude-code/opus-5.6, at: 2026-12-29T17:04:11Z }
stale_after: 2027-04-03
sources:
  - id: builder
    resource: ../../lib/features/time_tunnel/logic/tunnel_year_builder.dart
    title: buildTunnelYear — sources to view model
    last_modified: 2026-12-26
  - id: track
    resource: ../../lib/features/time_tunnel/logic/tunnel_track.dart
    title: TunnelTrack — the way from memory to memory
    last_modified: 2026-12-26
  - id: close-limit
    resource: ../../lib/features/time_tunnel/logic/tunnel_close_limit.dart
    title: TunnelCloseLimit — at most three memories up close in any second
    last_modified: 2026-12-24
  - id: rest
    resource: ../../lib/features/time_tunnel/logic/tunnel_rest.dart
    title: TunnelRestLayout — the large card and what stands around it
    last_modified: 2026-12-24
  - id: flight-view
    resource: ../../lib/features/time_tunnel/ui/tunnel_flight_view.dart
    title: TunnelFlightView — the words and controls over a flight
    last_modified: 2026-12-24
  - id: route
    resource: ../../lib/features/time_tunnel/logic/tunnel_route.dart
    title: TunnelRoute — the places of a flight, and what the mini map shows of them
    last_modified: 2026-12-25
  - id: outline
    resource: ../../lib/map/world_outline.dart
    title: WorldOutline — coastlines and borders where there are no tiles
    last_modified: 2026-12-25
  - id: map-tiles
    resource: ../../lib/widgets/map/map_tiles.dart
    title: MapTiles — which tiles are asked for, kept and let go
    last_modified: 2026-12-26
  - id: vector-tile
    resource: ../../lib/map/vector_tile.dart
    title: VectorTile — what is read of a tile of OpenStreetMap's vector map
    last_modified: 2026-12-25
  - id: years
    resource: ../../lib/features/time_tunnel/logic/tunnel_years.dart
    title: buildTunnelYears — one year behind the other, and where each begins
    last_modified: 2026-12-26
  - id: repository
    resource: ../../lib/features/time_tunnel/repository/time_tunnel_repository.dart
    title: TimeTunnelRepository — what is read, and the three writes
    last_modified: 2026-12-22
  - id: check-ins
    resource: ../../lib/features/time_tunnel/repository/tunnel_check_in_reader.dart
    title: TunnelCheckInReader — what the user said, and the way back to it
    last_modified: 2026-12-23
  - id: posts
    resource: ../../lib/features/time_tunnel/repository/tunnel_post_reader.dart
    title: tunnelPosts — imported posts as memories, with their picture and name
    last_modified: 2026-12-27
  - id: tab
    resource: ../../lib/beamer/tunnel_tab.dart
    title: TunnelTab — when the scene is there, and the ways out of it and back
    last_modified: 2026-12-23
  - id: routes
    resource: ../../lib/beamer/locations/tunnel_location.dart
    title: TunnelLocation — the scene, and an original over it
    last_modified: 2026-12-23
  - id: goal
    resource: ../../lib/features/time_tunnel/repository/tunnel_goal_reader.dart
    title: TunnelGoalReader — the goal whose good weeks light the scene
    last_modified: 2026-12-23
  - id: month
    resource: ../../lib/features/time_tunnel/service/tunnel_month_banners.dart
    title: TunnelMonthBanners — one banner per month, for all devices
    last_modified: 2026-12-23
  - id: month-pages
    resource: ../../lib/features/time_tunnel/logic/tunnel_month.dart
    title: TunnelMonth and TunnelMonthBook — what a month held, and which months there are
    last_modified: 2026-12-25
  - id: month-notes
    resource: ../../lib/features/time_tunnel/state/tunnel_month_notes.dart
    title: tunnelMonthNotesProvider — the notes on a month
    last_modified: 2026-12-25
  - id: biographer
    resource: ../../lib/features/time_tunnel/service/month_biographer.dart
    title: MonthBiographer — one turn of the conversation, and what it stores
    last_modified: 2026-12-25
  - id: month-facts
    resource: ../../lib/features/time_tunnel/logic/month_facts.dart
    title: monthFacts — what the biographer is told of a month, and what never
    last_modified: 2026-12-25
  - id: biographer-prompt
    resource: ../../lib/features/time_tunnel/logic/month_biographer_prompt.dart
    title: The biographer's instructions, tools and length limit
    last_modified: 2026-12-25
  - id: view
    resource: ../../lib/classes/tunnel_view.dart
    title: TunnelView — what the route asks for
    last_modified: 2026-12-25
  - id: threads
    resource: ../../lib/features/time_tunnel/logic/tunnel_threads.dart
    title: tunnelPlaces and tunnelThreadHome — where a category runs
    last_modified: 2026-12-22
  - id: currents
    resource: ../../lib/features/time_tunnel/logic/tunnel_currents.dart
    title: TunnelCurrentPath — where a line runs, how wide and how bright
    last_modified: 2026-12-26
  - id: depth
    resource: ../../lib/features/time_tunnel/logic/tunnel_depth.dart
    title: TunnelDepths — weeks to depth and back
    last_modified: 2026-12-24
  - id: projection
    resource: ../../lib/features/time_tunnel/logic/tunnel_projection.dart
    title: TunnelProjection — depth to screen
    last_modified: 2026-12-22
  - id: motion
    resource: ../../lib/features/time_tunnel/state/tunnel_motion_controller.dart
    title: TunnelMotionController — travel, fling and the depth ease
    last_modified: 2026-12-26
  - id: page
    resource: ../../lib/features/time_tunnel/ui/time_tunnel_page.dart
    title: TimeTunnelPage — the layers of the screen
    last_modified: 2026-12-26
  - id: around
    resource: ../../lib/features/time_tunnel/repository/tunnel_around_reader.dart
    title: TunnelAroundReader — all there is about one event, and its closed report
    last_modified: 2026-12-24
  - id: painter
    resource: ../../lib/features/time_tunnel/ui/tunnel_light_painter.dart
    title: TunnelLightPainter — everything made of light
    last_modified: 2026-12-26
  - id: moments
    resource: ../../lib/features/time_tunnel/logic/tunnel_moments.dart
    title: placeTunnelMoments and tunnelLayout — where a memory sits, and which ones are cards
    last_modified: 2026-12-26
  - id: ride
    resource: ../../lib/features/time_tunnel/logic/tunnel_ride.dart
    title: tunnelLanding, tunnelRideStops and TunnelRide — where travel by depth rests, and the ride
    last_modified: 2026-12-22
  - id: scene
    resource: ../../lib/features/time_tunnel/logic/tunnel_scene.dart
    title: TunnelScene — what does not change while travelling
    last_modified: 2026-12-22
  - id: space
    resource: ../../lib/features/time_tunnel/ui/space/year_space_world.dart
    title: YearSpaceWorld — the same year as a 3D world
    last_modified: 2026-12-23
  - id: cover
    resource: ../../lib/logic/event_cover.dart
    title: defaultEventCover — the cover rule shared with Events
    last_modified: 2026-12-22
  - id: metadata
    resource: ../../lib/classes/journal_entities.dart
    title: Metadata.memoryMark
    last_modified: 2026-12-22
---

# What it is

A full-screen view of the user's life, from the current week back to
the first entry. It is a tab of its own, `/tunnel`, while the `enable_time_tunnel` flag is
on. On a phone the menu row leaves for it, and its close button leads back to
where the user was; on a desktop the sidebar stays. The scene is always dark,
whatever the app theme; the [pages of the months](#the-pages-of-the-months) follow it. How it is entered and left is
[ADR 0210](../../docs/adr/0210-the-time-tunnel-is-a-place-in-the-app.md).

Product behaviour is in the
[feature README](../../lib/features/time_tunnel/README.md).

A second renderer draws the last year in 3D; see
[the year in space](#the-year-in-space).

# From the databases to the screen

![From the databases to the screen](diagrams/time_tunnel-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  Journal[("JournalDb")] --> Repo["TimeTunnelRepository.load"]
  Agents[("Agent database")] --> Repo
  Repo --> Sources["TunnelSources"]
  Sources --> Build["buildTunnelYears"]
  Build --> Year["TunnelYear"]
  Year --> Scene["TunnelScene"]
  Scene --> Painter["TunnelLightPainter"]
  Scene --> Cards["TunnelCardLayer"]
```

</details>

- **`TimeTunnelRepository.load`** is the only code that reads a database, with
  `TunnelCheckInReader` for what the user said. It returns `TunnelSources`:
  plain values, and of the entities only the recording a check-in plays.
- **`buildTunnelYears`** is pure. Same sources, same years: nothing in it reads
  a clock, a random number or a platform hash.
- **`TunnelYearController`** reads the last year when the screen opens and older
  ones on the way back ([Years](#years)). It does not
  watch the databases; a change made elsewhere shows on the next visit. Another
  view or another goal builds the tunnel anew from the sources it already holds, the
  goal's values aside, so the scene stays on screen meanwhile.
- **`TunnelScene`** is built once per `TunnelYear` and holds what does not
  change while travelling: the current paths, the placed moments, the month
  starts, the dust, the strands on the walls and where the tracked time of
  each week went.
- **`TunnelMotionController`** owns the position in time. The painter and the
  card layer repaint from it through `Listenable`, without rebuilding widgets.

# Years

`TunnelYear` holds everything read so far, however many years that is, and
`lifeWeeks`, the length of the whole tunnel
([ADR 0214](../../docs/adr/0214-the-tunnel-goes-back-to-the-first-entry.md)).

![Years](diagrams/time_tunnel-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Whole: nothing before the last year
  [*] --> Open: older entries
  Open --> Reading: traveller half a year from the end, or a year tapped
  Reading --> Open: read, and more to come
  Reading --> Whole: read down to the first entry
  Reading --> Whole: could not be read, until the next visit
```

</details>

- **It is read in blocks of 52 weeks**, counted from the end of today:
  `load(today, yearsBack:)`. `life` asks once for the first entry and for the
  calendar years that hold any. It goes a few days further, as a check-in can be
  filed under an earlier day (`goalCheckInDayChoices`). A block is read when the traveller is within half
  a year of a year not read yet (`_readAhead`), or for a label or a view that
  leads there (`TunnelYearController.reach`).
- **What was seen does not move.** `buildTunnelYear` builds each block on its own
  and `_join` hangs it behind the newer ones. The scales of a block (thread
  widths, the brightness of a project, the light of the goal, the depth of
  its weeks) come from its own 52 weeks, and `placeTunnelMoments` places it by
  itself. A line that is there already keeps its spot, since `_TunnelHomes.after`
  starts from the lines placed before. A person who joins a project in an older
  block does so within that block (`_easedIn`).
- **A day belongs to one block**, the one that holds its noon. Where the clocks
  change, a block ends an hour off midnight. Tracked time and check-ins follow
  the same rule, so none is lost or shown twice.
- **The controller counts in another kind of year** (`tunnelYearEdges`): first
  the last 52 weeks, then calendar years, down to the first entry. A rest of a
  year shorter than 13 weeks goes with its neighbour. `TunnelMotionController.year`
  is the one the traveller is in. The rail shows whole calendar years.
- **The years beside the middle button and in its list** are those that hold something.
  A recording of January that is filed under a day of December counts for that
  year. A tap flies to the last memory of that year, or goes there through the dark
  when it has not been read.
- **A frame looks only at what is in sight.** `tunnelMomentsInSight` cuts the
  moments by depth before layout and painting, and `TunnelCardLayer` mounts the
  cards of the years in sight alone. So ten years cost a frame no more than one.

# Ways in and back

![Ways in and back](diagrams/time_tunnel-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Gone
  Gone --> Scene: tab, or Show in time tunnel
  Scene --> Under: original with a page in this tab
  Under --> Scene: back, same spot
  Scene --> Waiting: original in another tab
  Waiting --> Scene: back to the tunnel, same spot
  Scene --> Gone: another tab
  Under --> Gone: another tab
  Waiting --> Gone: a third tab
```

</details>

- **The route says what the tunnel shows.** `tunnelViewOf` reads it:
  `/tunnel?person=<id>`, `?project=<id>`, `?category=<id>` and `?event=<id>`
  narrow the year, and so does `?month=2026-11`. `?months=2026` shows the covers
  of a year in place of the scene, and `?months=2026-11` the page of a month.
  `tunnelFilterPath` and `tunnelMonthsPath` write it,
  and `watchTunnelWayIn` gives a page its way in, or null while the tunnel is
  off. An event offers one only when `tunnelHolds` says that it took place, and
  a private one only while private entries are shown.
- **A view that starts in an older year** is dark until that year is read
  (`_arrive`). It opens at now when nothing of it is found.
- **An original opens over the scene, in this tab.** Its route is `/tunnel`
  followed by the route it has in its own tab, with the view kept:
  `/tunnel/events/<id>?person=<id>`. `TunnelLocation` stacks its page over the
  scene, so back uncovers the same spot. That is so for events, their report and
  entries, projects, people,
  check-ins, tasks and entries, each while its own tab is on.
- **A day and a chat open in their own tab.** `TunnelTab` then keeps the scene
  waiting while the user stays there, and drops it once they go elsewhere.
- **The scene is not kept with the other tabs.** The shell keeps every tab
  mounted, and this one reads a year and opens at now. So `TunnelTab` is an empty
  box until its route is active, and each visit starts afresh.

**A narrowed year** (`buildTunnelYear(filter:)`) keeps what belongs to the view:

| View | Moments | Beside them |
|------|---------|-------------|
| Person | events they were at, check-ins about them | the projects and trips of those events, with their categories |
| Project or trip | its events and its end | its category; its people as beads where they took part |
| Category | its events and the ends of its projects | its projects; people as beads |
| Around an event | the event, all that is linked to it, its closed report | who was there, as beads |
| Month | what the whole year holds of that month, unchanged | everything |

`tunnelMatching` decides what belongs. On a person every check-in has the room of
an unrated event and shows its words, since they are what the view is about; hard
ones still wait for a tap. The depth of a week counts only what is shown. The times of a
day keep all categories (`TunnelYear.categories`).

**A person's view opens at now**, with how things are with them: a card with the
`oneLiner` and `tldr` of the relationship agent's report. It is no memory, so it
cannot be marked, and no long flick ends at it. There is no way further to the front
than now, so a memory right behind it never pushes it aside, as it does other
weaker cards. Opened, it offers the next
meeting through `tunnelPlannerProvider`, which `lib/beamer/tunnel_plan_wiring.dart`
fills while People is on. The page listens to it all along: it is only read when
the card opens, and would not know yet whether People is on. A project or a category opens where something last came
of it: the newest memory that is not kept quiet, or the last week with tracked time. So nobody
lands in an empty scene.

**What is around an event** opens at the event
([ADR 0217](../../docs/adr/0217-an-event-has-one-closed-report.md)). What is told of it
can lie years before or after it, so it is not read with the years:
`TunnelAroundReader` reads all of it at once when the view is asked for
(`TunnelYearController._readAround`), and the event stands alone until it is there.
It is read again when some of it changes, as a report can be on the page over the
tunnel. What is older than the tunnel makes this view of it longer.
Recordings, notes and photos sit at their own dates and the report at its
last `closedAt`. They are `TunnelCheckInSource`s of kinds of their own, which take the
place of the year's check-ins, so they show and open like those. Of the photos two
a week are cards. The event's project stays away: the depth of a week counts the event
alone.

**It widens in steps** ([ADR 0211](../../docs/adr/0211-a-narrowed-year-widens-in-steps.md)).
The date in focus stays put through all of them. A view asked for from elsewhere,
such as *Our time* on a person opened over the scene, starts where it starts
(`_asked` tells the two apart).

![Ways in and back](diagrams/time_tunnel-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Narrowed: a way in
  Whole --> Narrowed: name on a card
  Narrowed --> Narrowed: name on a card, or an earlier step
  Narrowed --> WithWeek: chip
  WithWeek --> Narrowed: last step, or a name on a card
  WithWeek --> Whole: chip
  Narrowed --> Whole: All
  WithWeek --> Whole: All
```

</details>

- **`WithWeek`** is `buildTunnelYear(alsoWeek:)`: every event, check-in and
  finished project of the week in focus beside the view. It is state of the page, not part of the route.
- **`TunnelMoment.about`** holds who and what a memory is about. The opened card
  shows each as a chip, except what the year is narrowed to already.
- **A month has no such step.** Its weeks are whole already, so its chip goes
  straight to `Whole` (`_isMonth`).
- **The trail** (`TunnelTrail`) is the list of views this visit went through.
  Going back to one drops those after it. Only its last step is in the route.

## A month that is over

Once a month has ended, one banner says so in the
[banner dock](nudges.md): *Your November is ready.*
([ADR 0212](../../docs/adr/0212-a-month-that-is-over-says-so-once.md)).
`TunnelMonthBanners` raises it and takes it down;
`activeTunnelMonthNudgesProvider` is its source.

![A month that is over](diagrams/time_tunnel-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Speaking: month ended and holds a memory
  Speaking --> Dismissed: page of that month opened
  Speaking --> Quiet: seven days since the month ended
```

</details>

- **One row per month for all devices.** It is a synced `goalNudge` with the id
  `time_tunnel_month:2026-11`. A row in any state means that the month was
  announced. Two devices that raise it at once write the same row, and
  *dismissed* wins the merge. The later `staleAt` wins too, so it is derived from
  the month (`tunnelMonthQuietAt`): a device opened late raises nothing any more.
- **Only the month that ended last** is looked at, on start, on resume, when the
  month turns, on a change to the row and when a memory arrives or changes. `TimeTunnelRepository.holdsMemories`
  says whether it holds an event that took place or a check-in with words. It is
  asked again while the banner speaks, and when private entries are hidden.
- **The way in** is the page of the month
  ([ADR 0222](../../docs/adr/0222-a-month-has-a-page.md)).
- **`Quiet` is no stored status.** The row stays active with its `staleAt` in the
  past, and the source leaves it out. So it does with a snoozed one and one put off
  for the day, until a timer of its own brings it back: the dock does not redraw
  for an unchanged list.

## The pages of the months

`TunnelMonthsPage` stands in place of the scene while the route has `months`
([ADR 0222](../../docs/adr/0222-a-month-has-a-page.md)). `TunnelSwitch` at the top of
the flight and of these pages leads from one to the other; the tunnel without the
flight has a button instead.

![The pages of the months](diagrams/time_tunnel-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Month: banner
  Scene --> Covers: Months
  Covers --> Month: a cover
  Month --> Covers: All months
  Month --> Month: the month before or after
  Month --> OneMonth: Fly through
  OneMonth --> Month: Months
  OneMonth --> Scene: chip
  Covers --> Scene: Flight
  Month --> Scene: Flight
```

</details>

- **`TunnelMonthBook` reads the `TunnelYear` that is there**, so the pages and the
  scene agree, and going from one to the other reads nothing. The page takes any
  narrowing off first (`narrow(null)`). What is kept quiet, and a check-in
  that stays a point of light, are not in it.
- **`TunnelMonth` sorts what a month held**: `hero`, `events`, `ended`, `voice`,
  `others`, `times`. Each memory is in one of them only. `tunnelMomentRank` picks the
  hero, and which five of many show before *Show all*.
- **An older year is read when it is asked for** (`reach`). Until then its months
  have no number and do not say that they are empty (`isRead`). Where a year
  cannot be read there are no pages for it, and its covers say so (`isCut`).
  Beside the list, a year opens at its latest month with a memory (`openingOf`), once
  enough is read to know which.
- **The notes** (`tunnelMonthNotesProvider`) are the text entries and recordings that
  are linked from `tunnelMonthNotesId(month)`, `tunnel-month-2026-11`. No entry has
  that id, like the id of a day plan, so `createDbEntity` makes the link although it
  finds no entry; for any other id that means the entry was deleted. A recording is
  started with it as its `linkedId`, and `AutomaticPromptTrigger` transcribes it
  without asking a category or an agent.
- **What is being typed** and how saving it goes (`TunnelMonthDraft`) outlive the page,
  not the app. So a note on its way is not sent twice by somebody who went away and
  came back.
- **A narrowed month** (`TunnelFilter.month`) is built like the whole year and loses
  the other moments last, so weights, threads and what shows as a card stay the
  same. It opens at its last memory.
- **`TunnelTab` resets a route with a month to the root** when the tab is left: it is
  where one visit starts.

## The chapter of a month

After the events stands the chapter (`TunnelMonthChapterSection`,
[ADR 0223](../../docs/adr/0223-a-biographer-helps-with-the-chapter-of-a-month.md)).
On the screen it is called *Your
November*, never a chapter. Without one it offers to talk or to write. `MonthBiographerPane` is the conversation,
over the shared `AgentChatView`. With 820 px it stands beside the page, which shows the
chapter. Otherwise it covers the page, which stays mounted, and shows the chapter under
the latest reply. Back closes it.

<details>
<summary>Mermaid source</summary>

![The chapter of a month](diagrams/time_tunnel-7.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> None
  None --> Asking: Talk about it
  Asking --> Asking: an answer, up to three questions
  Asking --> Draft: enough was said, or Write it now
  None --> Draft: Write it yourself
  Draft --> Draft: a change asked for or typed
  Draft --> Confirmed: Confirm
  Confirmed --> Draft: a change asked for or typed
  Draft --> None: Delete
  Confirmed --> None: Delete
```

</details>

</details>

- **The chapter is a document** of `tunnelMonthNotesId(month)`, made with
  `createChapter` and found with `chapterOf`
  ([Task documents](documents.md)). Its id is derived from the month, so two
  devices make the same one. It is a draft while its shown version is not the one
  in its latest closing.
- **The conversation is an agent of its own**, `biographer_agent:2026-11`, kind
  `biographer_agent`. It is never woken: `open` and `say` run one turn while the user
  waits. The profile is the default one of Settings.
- **`monthFacts` decides what is told.** `isOpenToBiographer` checks each entry, its
  category, the people, the goal or person of a check-in and its recording against
  a strict snapshot (`QueryAccessSnapshot` with `showPrivate: false`), and leaves out
  what is quiet by now. It takes the 40 strongest memories, leaves out text that an
  agent wrote on an event, and has the full words only for the first question
  (`withWords`). The tracked time is read again without private entries (`loadOpenTime`),
  as that of the scene follows the private switch.
- **A reply remembers what it was made from** (`told` in its payload, ids alone), with
  what the earlier replies it was sent with were made from. Once
  one of these is private, quiet or gone, the reply is not sent again. The user still
  sees it in the conversation.
- **What was said sets the length.** `wordsMadeOf` counts the words of the user, their
  notes on the month included, and gives the limit. A chapter more than a quarter
  over it is asked for once more.
- **Nothing is stored from a stale answer.** After each call, and so before a second one,
  what is open, the notes and the chapter are read again. When something was closed or
  the chapter was changed or confirmed meanwhile, the turn fails as `changed`. The
  user's message stays, and `answer` runs the turn again. The id of a reply comes from
  the message it answers, so it is stored once.

# What each drawn thing reads

| Drawn | Read from |
|-------|-----------|
| Thread | A `CategoryDefinition` with tracked time, a project or an event in the block. Its width per week is **all** the time tracked in the category, on a project or not |
| Project current | A `ProjectEntry` that was open at some point in the year. It ends at the `createdAt` of its completed or archived status. Its brightness per week is the time logged on the project's tasks that week. Only a live task the owner may see right now counts, so time on a hidden private task lights up nothing |
| Trip current | A project whose category carries the travel or the airplane icon. A trip has no dates of its own, so it runs from its first to its last event |
| Start of a project or trip | The day it was created, or its first event that is linked with it directly, in any year, when that was before (`TunnelProjectSource.start`). A trip added after it was over begins with its first event |
| Person current | A `RelationshipEntry` with at least one contact in the year |
| Contact | A `CheckInEntry` for the person, or an event linked to the person that took place ([ADR 0200](../../docs/adr/0200-an-event-with-a-person-counts-as-contact.md)) |
| Moment | A `JournalEvent` that took place in the year |
| Moment on a current | In this order: the project the event is linked with directly, the project of a task it is linked with, then for a trip the event that shares its category while the trip is open ([ADR 0219](../../docs/adr/0219-an-event-belongs-to-a-project-directly.md)). A project that is hidden right now is as good as none. An event with none of them sits on the thread of its category, and one without a category beside a person who was there |
| Check-in | What the user said on a goal, with a person, about the day or on social media. See [Check-ins](#check-ins) |
| The report on an event | `readTunnelReports`: the document linked from the event that was closed, with the text that was confirmed last, also where it was changed since. In full, then two lines of the agent's text |
| Summary | The end of a project or trip inside the year |
| Cue and full text | `oneLiner` and [`episode`](agents/project-and-event-agents.md#the-episode), else `tldr`, of the current report of the entry's event or project agent |
| Photo on a card | The cover the Events pages show: `coverArtId`, else `defaultEventCover`, the photo linked first. A private photo is read only while the private switch is on. A photo whose file is not on this device yet leaves the plain card, and is kept as `awaitedPhoto`: once `updateStream` names it and the file is there, `TunnelYearController` puts it on the card without reading the year again |
| Colour of the walls | The date in focus alone: `TunnelStyle.season` blends the four `TunnelSceneHues.seasons` |
| Hours of a week, on its card and on the rail | `TunnelScene.weekTimes`: `TunnelYear.daySeconds` added up per category. The seconds come from `bucketize`, as in the time analysis: parallel timers in one category count once. Time in no category, or in one that does not show, is neutral |
| *All of that day* | `showTunnelDay`, for the day of the opened memory. Times come from the loaded year; what they were tracked on is read by `tunnelDayEntriesProvider`. An entry goes to the task that gives it its category: the newest one that has any. What was done on a task comes from `dayTaskNotesProvider` ([Task lines of a day](daily_os_next/task-lines.md)) |
| Scene warmth | The goal picked for the scene (`tunnelGoalProvider`), daily `cumulative_step_count` entries to begin with. See [The light of a goal](#the-light-of-a-goal) |
| Colour | A project or trip takes its category colour; a person takes `PersonaAccentHues.forId` |

Private entries are read only while the private switch is on. In each block at
most ten project and trip currents and six people are drawn: the ones with the most
time and the most contacts. One event is enough for a project to be among them,
without any time tracked. A project outside the ten leaves no summary card
either: a summary sits where its current ends.

## The light of a goal

`TunnelGoalReader` reads the goal through `GoalSignalReader`, the way its own
page does, so the two agree. A goal of several parts is lit by the first one that
is measured; one with none cannot be picked. A goal that was deleted, or that
is hidden right now, gives way to the steps. A light that cannot be read leaves
the year as it is, without one when it just opens. Picking the same goal again
reads it again, and only the newest read counts.

- **Warmth is relative to its block of 52 weeks, not to the target.** The level of a week is
  its average a day against the year's 90th-percentile week. Where less is more
  (`TunnelGoal.lessIsMore`), it is how far the week stays below the 90th
  percentile on the way to the 10th.
- **Today is left out**, since it is not over. Only the number of times a habit
  was done that week includes it: that is a count, not an average.
- **A week without data takes the median**, and a year without data sits at the
  neutral middle. A habit not done and an hour not spent count as zero from the
  first day there was one; a reading not taken does not.

**Brightness of a project is relative to itself**: its busiest week is full
brightness, so a small project is as visible as a large one. **The width of a
thread is relative to all threads**: the busiest week of any category is full
width, so two threads can be compared. The eight with the most time
(`tunnelMaxBrightThreads`) take the light; the rest stay faint lines.

# Where things run

**The place of a thread is stored, so a category is always found in the same
spot.** `CategoryDefinition.tunnelPlace` is a number, which `tunnelThreadHome`
turns into a spot. `tunnelPlaces` gives places away by age when the tunnel
opens, to every category, hidden ones included: showing private entries moves
nothing. Two devices can give one place away twice; the older category keeps
it. `_givePlaces` puts the place on the category as it is stored at the moment
of the write (`PersistenceLogic.updateCategory`) and keeps the old `updatedAt`,
so an edit made on another device meanwhile wins and the place is given again
on the next visit.

**A stream follows its thread.** A project or trip runs 20 to 60 units beside
the thread of its category (`TunnelCurrent.branch`) and lies on it where it
begins and ends. While it is open at the edge of the year it stays beside it.

**All other spots are derived.** `_TunnelHomes` hashes the id (FNV-1a, so it is
the same on every device) into candidates — around the thread for a stream, in
the lower right for people, above or to the left for a project or trip without
a category. It takes the first that keeps clear of every current alive at the
same time, or the clearest of twelve when none does. A stream always takes the
clearest.

# Depth

Time is measured in weeks back from now, `tau`. Depth `z` is where a `tau`
sits in the scene. `TunnelDepths` converts both ways and is piecewise linear
per week.

- **An event weighs how new it was** (`tunnelEventWeight`), in the user's own
  word: a routine little, a first time the most, an unrated one in between. How
  strongly it was felt, asked when its report is closed, adds to that. A
  finished project or trip weighs nearly as much as a first time.
- **Its stars are its light** (`tunnelEventGlow`), not its room. The two are
  independent: a loved habit is bright and short, a dull first time long and
  dim.
- **A week has room in proportion to its weight**:
  `tunnelWeekWeight` starts from a small base, adds the heaviest moment in
  full and each further one half as much as the one before, adds a bonus while
  a trip is under way, and caps the result. So forty routine events do not
  outgrow one first time. A mark always counts in full.
- **Every 52 weeks span the same depth**, `tunnelCalendarWeekDepth` for the
  average week. The scale that ensures it is computed from the weights *without*
  marks. So *This one mattered* makes the year longer, instead of quietly taking
  room from every other week. A quiet memory keeps its room.

`TunnelProjection` is a pinhole camera with the eye `tunnelEyeDistance` in
front of the plane in focus, so that plane projects at scale 1. The whole scene
sways on two slow sines of depth, which is what makes it read as a tunnel
instead of a straight corridor.

**A window wider than a phone is filled, not stretched.** One scale serves
both axes. The walls and the dust reach out to the edges (`projectWall`);
currents and memories take part of the extra width (`project`).

The property tests in `tunnel_depth_test.dart` and
`tunnel_projection_test.dart` hold the invariants: `zOf` and `tauOf` are
inverses, depth never decreases with time, a year without marks has the same total
however it is filled, and
the plane in focus projects at scale 1.

# Travel

`TunnelMotionController` keeps `tau`, not `z`. When the weights of the weeks
change, such as after a mark, their depths ease over while `tau` stays, so the
date in focus does not move. A frame step is capped, so a stalled frame cannot throw the scene.

**One ranking decides what matters**: `tunnelMomentRank`, the weight of a
moment, twice its light, a bonus for the *mattered* mark and a smaller one for
a photo. People who were there, then photos and recordings, settle a tie
(`tunnelEventEdge`); a summary stands behind its equals. It
picks where a flick lands, which memories come up close at speed and where the ride of
the year in space stops. Quiet memories are left out of all three.

## From memory to memory

The tunnel is flown by memory, not by depth
([ADR 0220](../../docs/adr/0220-the-tunnel-flies-from-memory-to-memory.md)). The
page gives `TunnelMotionController.setWeeks` a `TunnelTrack`. Without one, as in
the year in space, or while nothing in view is a stop, travel goes
[by depth](#by-depth).

![From memory to memory](diagrams/time_tunnel-8.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Resting: at the newest memory
  Resting --> Dragged: finger or trackpad
  Resting --> Turned: wheel
  Dragged --> Slowing: let go
  Turned --> Slowing: no turn for a moment
  Resting --> Flying: key
  Slowing --> Dragged: finger
  Slowing --> Flying: key
  Flying --> Dragged: finger
  Slowing --> Resting: on its memory
  Flying --> Resting: on its memory
```

</details>

- **The track is one number line of steps** (`TunnelTrack`), about one for each
  memory. `depthAt` turns a step into a depth: a cubic curve through all memories that never turns
  back. `tau`, `cameraZ` and `speed` follow from it, so the painter reads what it
  always did. `TunnelMotionController.step` is the source, `tau` is derived.
- **`tunnelFlightMoments` decides what is a stop.** Crowding is about room on one
  canvas, so nothing is crowded here. What was said on the day of an event is, unless
  the tunnel is narrowed: it stays a point of light that opens on a tap.
- **`landing` chooses the memory a flick rests on**, and the decay that ends there. How
  things are with someone now is never chosen by a long flick.
- **Each memory has a level**, 0 to 7: the strongest of every 2, 4, 8 … steps. `tunnelUpClose`
  compares it with the pace. Of each level there is at most one memory in a block, so at a
  steady pace at most three come up close in a second.
- **`TunnelCloseLimit` holds that limit while the pace changes.** It counts each memory
  as it is drawn more than half of the way up close, also before it is in focus
  (`tunnelCloseShare` says how far), and holds one too many back at half of the way until there
  is room. With reduced motion a key held down stays where it is meanwhile, while a flick goes on
  and its memory waits at half. **Do not loosen this**: it is a
  limit for people sensitive to flashing. `TunnelMotionController.closenessOf` is what is drawn.
- **`tunnelFlightLayout` stands in for `tunnelLayout`.** `TunnelMotionController.layoutOf`
  picks one of the two, and `inSight` what it has to look at. A memory comes
  out of its point of light, then goes up close through the middle, or past at the side.
  Threads to the points are not drawn, since a card is not where its thread ends.
- **An older year moves nothing.** Steps count from now, so those already there stay, and the
  memories in sight keep their level (`keepingLevels`). Any other change, such as a memory kept quiet, keeps the traveller at the same memory
  (`_rebase`), and a glide under way goes on to its own.
- **`away` says how much of the flight shows**: 0 at rest on a memory, 1 on the way. The
  resting view fades by it, and the photo in focus goes from the middle of the flight to
  its place on the large card (`TunnelMotionController.rest`), so nothing jumps. It stays
  1 while a memory is held back.
- **`flyTo` and `flyToWeek` fly there** from a card beside, a dot of the rail or a year.
  A year that has not been read is gone to through the dark, as before.
- **`onPass` tells of each memory that comes up close in focus**, and not of what a jump
  leads to. The light tick (`tunnelTickProvider`, stored per device) follows it.
- **A view that is narrowed goes to the memory nearest in time**, newer or older.
- **`_readAhead` keeps 48 steps ahead**, or all of it. One hard flick covers 24.
- **The wheel has no end.** It counts as at rest after 0.17 seconds without a turn, and goes on
  to the memory it was turned toward, so one notch is enough.
- **Up, down and the page keys fly.** Left and right pick among the memory in focus and the
  points of light near enough to open, and the pick wears a ring; that is how two of one
  moment are both reached. Enter and Space open the pick, or the memory in focus.
- **With reduced motion or a screen reader** each step is taken at once, and a screen
  reader hears the memory it comes to.
- **There is no ride.** To go through a year by itself it would need more than single
  memories to stop at, such as a summary of each month.

## By depth

This is how the year in space is travelled.

A drag moves `tau` directly; on release the velocity decays. `dragEnd` works out where the decay would stop,
asks `tunnelLanding` for the best memory around it, and sets the speed that
decays exactly there. A summary is chosen only with no event near. Each frame
moves by the exact integral of the decay, so the landing is the same at any
frame rate. Flicks are capped (`maxFlingSpeed`); one whose memory lies past that reach slows down more gently instead. A slow release
settles only on a memory right beside it.

**The ride** (`TunnelRide`) is a function from seconds to depth, computed once
when it starts. `tunnelRideStops` takes the oldest event, those marked as
having mattered, the best of each eighth of the year, then the best of the
rest, at most eight and with room between them. Travel eases between the stops
and drifts slowly past each one. A longer way takes longer, so the top speed
has a ceiling however full the year is.

**Between the stops nothing pops up.** While riding, `focus` names the stops,
and `tunnelLayout` keeps every other memory a point of light; the dust draws no
streaks. In fast manual travel the same holds for all but the memory a flick
lands on. The others ease back in once it is over. `isFast` goes on above one speed and
off below a lower one, so nothing flickers.

The ride ends on the oldest memory of the year and rests there. The page
then fades to dark and goes back to now. *Today* goes there the same way.

![By depth](diagrams/time_tunnel-9.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Resting
  Resting --> Gliding: flick
  Gliding --> Resting: on a memory
  Gliding --> Resting: touch
  Resting --> Riding: play, from here on
  Riding --> Fading: rests on the oldest
  Resting --> Fading: Today
  Fading --> Resting: at now
  Riding --> Gliding: touch or key
```

</details>

A ride that is taken over ends where it is, or glides to a memory right beside
it. `play` goes on from there: only the stops further back are left. With none
left it starts over from now, through the dark.

The camera stops a fixed *depth* short of the tunnel's end (`maxTau`), not a
share of the last week. A last week made deep by marks would otherwise keep
its oldest cards too far away to ever turn from a point of light into a card.

A mark taken off can bring `maxTau` nearer than the date in focus. The date then
stays where it is until the traveller leaves it.

With reduced motion the release velocity is dropped and new week depths apply
at once. With reduced motion or a screen reader the play button of the year in space is
*Next memory*. It goes to `nextStop` behind a dark veil, and the memory is announced. The
stops are the ones of the ride.

# What is painted and what is a widget

`TunnelLightPainter` paints space, the light at the far end, the walls, the
month rings, the dust, the currents, the contact beads, the points of light
with their threads. The walls, their
strands, each ring and each ribbon are one `drawVertices` call of added light,
with the soft edge in the vertex colours instead of a blur. A thread is lit
evenly across, so its width reads; a stream is bright in the middle. A fling draws the
dust out into streaks by its speed.

Cards are widgets, because they hold text that must scale, wrap and be read by
a screen reader. `TunnelCardLayer` is a `Flow`: its delegate positions, scales
and fades each card from the same projection the painter uses, in the paint
phase, so travelling lays out nothing. A card that is not on screen stays in
the semantics tree, and each card carries an `OrdinalSortKey` of its place in
the year, so a screen reader reaches every memory in date order wherever the
cards float on screen.

Cards are dark glass in both app themes, because the scene is always dark.
`TunnelPhoto` decodes a cover at 1080 px at most, and a card holds its photo
only while it is within half the far depth, so a year of photos is never in
memory at once.

## Over a flight

`TunnelFlightView` lies in the gesture detector of the scene, so a drag can start on a
card. It holds everything that is read or pressed:

| At rest | On the way | Always |
|---|---|---|
| `TunnelRestCard`, the large card | the month, with its year when it is an older one | the rail and the controls |
| `TunnelNeighbourCard`, before and after | the title of the memory passing by | close and *View options* |
| `TunnelWeekCard`, the hours of that week | | |
| `TunnelBeginsCard`, at the first entry | | |

- **`TunnelRestWords` measures its words before the layout is made**, with the styles they
  are drawn in. `TunnelRestLayout` gives them their room first, then the photo, then the
  rows around it. Change a style there and the measure follows.
- **The light has no names, and a card with a photo no words.** The cards of what the
  flight stops at are not in the semantics tree either: the resting view reads them out.
- **A screen reader finds the large card, the memories around it by date, that week, then
  the controls** (`OrdinalSortKey`). The rail is a slider that names a memory.
- **Every word has a contrast of 4.5:1** to the frame behind it. A test measures that over
  white photos, so the shades and the ground of the small cards cannot get lighter.
- **The list behind the middle button** (`showTunnelPlaces`) has the years, the trail and
  `TunnelYearController.places`: who and what there is, the memory in view first.

### The mini map

`TunnelMiniMap` is there once a stop of the flight has a place (`TunnelMoment.places`), at
rest and on the way. `tunnelMapPlace` takes its room out of what the resting view gets:

- On a wide screen up to 320 × 272 px at the top right, beside the cards and the photo that
  is up close in a flight; the cards stand in the middle of what is left.
- On a phone a strip above the controls. The rows of cards give way to it as they do to a
  photo, and the month and the title end above it.
- Where a photo and its words would no longer fit, a stamp in the top bar
  (`tunnelMapStamp`).

How it works:

- **It follows the tunnel as if on a spring** (`TunnelMapTraveller.follow`), so it sets off
  and arrives softly, and turns without a jerk when a drag or a key changes the way. In a
  town it arrives half a second after the tunnel, as the large card does, and later on a
  long way. With animations off, or when other memories are chosen, it is there at once.
- **What it shows follows from the traveller's step and pace alone** (`TunnelRoute.viewAt`).
  Between two stops that is the path of van Wijk and Nuij (`wayAt`), which goes out, on and
  in as one movement that is as even to the eye across an ocean as across a town. The map
  leads the dot a little, and on a long way lingers where the whole of it shows. At speed it
  is a whole stretch (`reachAt`), or the map would pump in and out with every memory.
- **It has to stay mounted while the cards around it go and come**, or the flight starts
  over in the middle: hence the key of the resting view in `TunnelFlightView`.
- **At rest it shows 1 to 8 km**, less the closer the nearest other place is. That one is
  just out of view, so a flight across a town goes out and in too.
- **At rest on an event it shows everywhere that was** (`TunnelStop.trail`), with a line
  from each place to the next in the order they were recorded. The map goes as far out as
  they need (`TunnelStop.span`, for the shape of the map: `TunnelRoute.through` takes its
  aspect), and no less than 1 km. What was recorded within some 100 m is one place. The
  traveller rests on the first one, so the map is centred beside them
  (`TunnelStop.centre`). The trail fades in and out with the memory
  (`TunnelRoute.lightOf`), and in fast travel there is none.
- **A place is never guessed.** An event was where things were recorded while it ran
  (`eventPlaces`, the rule of the [event's own map](events.md#where-it-was)). A check-in was
  where it was recorded, if that was on the day it stands on (`tunnelPlaceOf`). A closed
  report, a finished project and a day only the planner summed up have none. The map passes
  such a memory between the stops around it, and at rest there is no dot.
- **The dot is where the traveller is**, on a curve from the stop they were at last
  (`TunnelMapTraveller`) to the one ahead. The part behind them is bright. This line is
  there on the way only.
- **What the flight does not stop at is not on it**, so a quiet memory gives no place away.
- **The app draws the map itself**, from OpenStreetMap's vector tiles
  (`vector.openstreetmap.org`, the Shortbread schema): water, parks, streets, rails and
  the names of places and streets, in the colours of the tunnel. `VectorTile` reads them, and
  [`MapTiles`](../architecture/shared-widgets.md#the-map-asks-openstreetmap) draws each once into an image. Names show once the map all but stands:
  six places at most, and the
  [streets](../architecture/shared-widgets.md#names-of-streets) there is room for.
- **The server learns roughly which areas are flown over**, and when: a request names the
  tiles and the app and comes from the address of the device. It carries no coordinates,
  titles or dates of a memory. It is the server of
  [every other map](../architecture/shared-widgets.md#the-map-asks-openstreetmap). Its
  [usage policy](https://operations.osmfoundation.org/policies/vector/) asks for the same:
  the name of the app, an attribution in sight, tiles
  [kept](../architecture/shared-widgets.md#how-long-a-tile-is-kept) (`mapTileFrom`), and no more than is looked at.
- **What is asked for** is what is in view and the next place, from the start of the way
  (`TunnelRoute.viewsAround`), so that it is there on arrival. On a long way that is
  some of the scales it rushes through, not every one. A traveller who stands still asks
  only for what is in view. In a long flick it is only what is
  in view, which is far out, and not the places rushed past.
- **Where a tile is missing**, those further out or closer up stand in. Without any there is
  `WorldOutline`, Natural Earth's 1:50m coastlines and borders from
  `assets/map/world_outline.lines`, which `tool/world_outline/build_world_outline.py`
  writes. They are true to a few kilometres, so they fade out below 100 km: offline, a town
  that was never seen is an empty ground with the dot on it. A tile that failed is asked for
  again within a minute, also at rest.
- **The way across the date line is the short one**: `TunnelStop.at` goes on past the edge
  of the world, and the painter draws the turn of it that is in view.

`TunnelReadout`, `TunnelActions` and `TunnelRide` are for the year in space.

# Which memories are cards

In a flight `tunnelFlightLayout` decides it from the track
([From memory to memory](#from-memory-to-memory)). `tunnelLayout` does without one. The
card layer, the painter and the keyboard all read the result. This is `tunnelLayout`, with
what holds for both:

- A memory is a point of light until it is near (`tunnelCardAppearScale`),
  then turns into its card, and flies off once passed.
- **One memory at a time takes the screen.** In focus an event grows into the
  middle between the controls (`TunnelPlacement.takeover`), a photo to nearly
  the full width. Of several close together the highest ranked does; the
  others give way. Equals of one day do not grow and stay side by side.
  Summaries never grow, and make room for an event that comes into focus.
- **A quiet memory never becomes a card**, unless the user asks for it. Near
  enough, its point takes a tap (`tunnelIsOpenPoint`) and says only that it is a
  quiet memory and when. *Show quiet memories* in the view options lets them all be
  cards, for this visit:
  `showQuiet` sets `TunnelMoment.showsQuiet`. What shows reads `isHushed`, what
  travel stops at reads `isQuiet`, so a ride and a flick pass them by either way.
- **The nearer card wins.** A card that would lie under it stays a point until
  the nearer one is nearly gone.
- **Memories of the same days are placed side by side**, by
  `placeTunnelMoments`: finished projects first, since they are few, then
  events with a photo or the *mattered* mark, then the first check-in of each
  week, then the rest by rank, each on the first spot that is clear of every card within a
  week of it. One that finds none, or that has `tunnelMostCards` around it
  already, is `isCrowded`: a dimmer point of light for good, which opens on a
  tap like a quiet one but says its title. `_pointSpot` puts each point beside
  the cards and the other points of its days, so none hides another's tap.
- **Depth is the date and nothing else.** A crowded memory is never moved along
  the path to make room. That was tried, and put memories months from their
  date in a full year.

An opened card leads to `/events/<id>`, `/projects/<id>` or the page of the
check-in while that tab is on (`NavService.canBeamTo`); see
[Ways in and back](#ways-in-and-back).

# Check-ins

`TunnelCheckInReader` reads what is stored and asks no model:

| Kind | Entries | Summary | Leads to |
|------|---------|---------|----------|
| Goal | recordings and typed entries linked from a `GoalEntry`, on the day they are about (`GoalCheckIn.day`) | the recording's audio summary, else `whatHappened` of the coach's `GoalCheckInSummary` | `goalCheckInPath`, or the entry while the goal has no agent |
| Person | a `CheckInEntry` with words or a recording; the newest recording speaks for it | the recording's audio summary | `/people/<id>/check-ins/<id>` |
| Post | a `SocialPostEntry`, read by `tunnelPosts`; see [Imported posts](#imported-posts) | none | `/journal/<id>` |
| Day | recordings linked from the day's plan ([Planning chat](daily_os_next/planning-chat.md#what-was-said-about-the-day)), else the planner's summary of the day | `DaySummaryEntity` | `/calendar/plan/<date>` |

A check-in shows its [best moment](speech/best-moment.md), else its summary,
else how it begins. A recording filed under two goals is one light.

- **Two of a week show their words** (`tunnelCheckInsPerWeek`): those marked as
  having mattered, then those with a best moment, then those of a day that also
  held an event, then the newest. The rest stay lights that open on a tap.
- **Some stay lights whatever the week holds**: a talk that was strained or
  difficult, a day only the planner summed up, and a recording nobody has
  written down. The words of a hard talk are in no list either, before its
  light is tapped.
- **A check-in is not an event.** It weighs nothing, never grows into the
  screen, and no ride stops at it; a flick lands on one only with no event
  near. The mark gives it room as it does an event. `TunnelMoment.isEvent`
  is the one test for all of this.
- **Words are read before a photo covers them.** An event starts to grow only
  after the check-in in front of it, down to a shortest run-up (`_reachOf`).

## Imported posts

[Posts imported from social media](social_import.md) are check-ins of the kind `post`, and
the day the user joined a platform is one of the kind `joined`. `TunnelCheckIn.isPost` is the
one test for both.

- **They have two cards a week of their own**, so they take none from what the user said
  to the app: the day of joining first, then the posts with a photo. The rest are
  lights. They never lead a week and come last where cards need room
  (`_placingRank`).
- **A post is named by its platform**, and one on somebody else's timeline by that too:
  "Facebook → Olive" (`SocialPostData.whereabouts`). A story is an "Instagram story". The name comes from Facebook's own line
  about the post, whose wording is known in English and German only. The card shows its text, else its title, its
  town, or that it is a photo or a video, in the language of the app. Its picture is the first of
  `SocialPostData.mediaIds` whose file is on this device.
- **The tunnel begins with them.** `getEntryYears` counts posts, so the timeline
  goes back to the day of joining.
- **A switch hides them**: *Show social media posts* in the view options
  (`tunnelPostsProvider`), on until it is turned off and kept on this device. A second one,
  *Only posts with photos or videos* (`tunnelPicturedPostsProvider`, off), leaves out birthday
  wishes and the like; a photo the user added counts, and the day of joining stays. Both come
  to one of `TunnelPosts`. The controller reads the length of the life for each of those, so a
  switch reads nothing again.
- **They stay out of what is told.** `monthFacts` and `monthFactIds` skip them, so the
  biographer never sees one ([ADR 0230](../../docs/adr/0230-imported-social-posts-are-entries.md)).
  They are no reason for a banner of the month and never the voice of an event.
- **A post can become an event** ([ADR 0235](../../docs/adr/0235-a-post-becomes-an-event.md)). `tunnelPostActions` is
  what both cards offer while Events are on: *Add to …* when `tunnelEventForPost` finds an event of the same trip that
  already holds a post, else *Make it an event*; the opened card has both. The [sheet](events.md#from-a-post) is the
  events feature's, behind `tunnelPostEventsProvider`. Afterwards `TunnelYearController.readAgain` reads the years
  around that day once more, with what is shown staying until then, and the flight goes to the event.
- **An event stands for the posts in it.** `_postsInEvents` leaves those out that a live event which took place holds,
  and they are back when it is deleted, does not hold them any more, or is private and hidden. Their words are
  among what there is around the event (`TunnelAroundReader`).

**An opened check-in can be heard.** `TunnelQuotePlayer` plays the best moment
with a player of its own (`playerFactoryProvider`), from the start to the end
of the passage, with a short fade at both; the app's player can only play a
whole recording, and does so here through `RecordingPlayback`. Whichever starts
stops the other, and both stop when the card closes.

Another passage is chosen among the sentences that were spoken, or the best
moment is taken away. `TimeTunnelRepository.setHighlight` writes the choice on
the recording as it is stored at that moment, and the scene shows it once it is
saved.

# The memory mark

![The memory mark](diagrams/time_tunnel-10.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Unset
  Unset --> Mattered: This one mattered
  Unset --> Quiet: Keep this quiet
  Mattered --> Unset: tap again
  Quiet --> Unset: tap again
  Mattered --> Quiet: Keep this quiet
  Quiet --> Mattered: This one mattered
```

</details>

The mark is `Metadata.memoryMark` on the event or the check-in, or on the
project behind a summary. A day that only the planner summed up has no entry to
carry one, so its card offers none. Unset is stored as an absent key, and *quiet* as `shrink`, its name in
1.1.145. A long press on a card, or its
semantics action, sets *quiet* straight away with an undo in the toast.

![The memory mark](diagrams/time_tunnel-11.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  Card["TunnelOpenedCard"] -- "tap a mark" --> Controller["TunnelYearController.setMark"]
  Controller -- "shows it at once" --> Year["TunnelYear"]
  Controller --> Repo["TimeTunnelRepository.setMark"]
  Repo --> Update["PersistenceLogic.updateEntity"]
  Update -- "saved or not" --> Controller
  Controller -- "saved or not" --> Card
```

</details>

- **The write is `PersistenceLogic.updateEntity`.** It puts the mark on the
  entry as it is stored at the moment of the write, under a new vector clock,
  so the mark syncs and an edit that lands meanwhile is kept.
- **The scene responds before the write returns.** `setMark` rebuilds the
  year from the sources it already holds.
- **Saves run one after another**, in the order asked, so storage ends on
  the mark asked for last whichever card instance asked. The queue
  (`TunnelSaves`), which best moments go through too, outlives the screen, and
  the next visit waits for it before it reads the year.
- **Only the latest request for a memory rolls back**, and to the mark that
  is stored, not to an earlier unsaved one. An older save that fails late
  changes nothing, even when the newer request set the same mark again. An
  error is logged, not thrown: nobody awaits a tap.
- **The opened card saves one mark at a time** and shows the mark the year
  has, so it follows a save that fails, also one from before it was opened.
- **Editing a project keeps its mark.** `ProjectRepository.updateProject`
  takes `memoryMark` from the stored row, because an editor's copy can be
  older than the mark.

# All of a day

*All of that day* on an opened card opens a sheet with what the day held
(`showTunnelDay`): the time per category, its events, the people met and the tasks worked
on. Opening it is what writes the missing [task lines](daily_os_next/task-lines.md) of that
day. Above the rows it has a map of where that day was, the
[day's own map](daily_os_next/ui-surfaces.md#the-map-tab) standing still on all of it. A
day without a saved position has none, and it can be hidden there as well. The
[music](social_import.md#what-was-listened-to) of the day is one row that unfolds its songs.
The flight has no cards for it.

# The year in space

`YearInSpacePage` is a second renderer for the last year: a 3D world on the
graphics card with the companion riding along. It is a prototype with its own
flag, `enable_year_in_space`, and its own Settings row.
Neither needs the other, and the canvas tunnel does not know about it.

![The year in space](diagrams/time_tunnel-12.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  Year["tunnelYearControllerProvider"] --> Scene["TunnelScene"]
  Scene --> Canvas["TimeTunnelPage — canvas and cards"]
  Scene --> Space["YearInSpacePage"]
  Motion["TunnelMotionController, one per page"] --> Canvas
  Motion --> Space
  Space --> View["YearSpaceView — gestures, SceneView"]
  View --> World["YearSpaceWorld — rings, panes, camera"]
  Animator["CompanionAnimator and CompanionPainter"] -->|"WidgetTexture"| World
```

</details>

- **What is shared.** The last year (`TunnelYearController.lastYear`), the depths, the ride and its stops, the
  readout, the buttons and the opened card (`openTunnelMoment`). A memory mark
  set on either page is the same mark.
- **What is drawn.** A ring per month with a tick per day, and memories as panes
  of glass. `yearSpaceMemories` keeps the strongest and leaves 0.6 of depth
  between two. A check-in with words has a pane where events and projects leave
  room. The others, the quiet ones and the check-ins that stay a light do not
  show yet. The page picks
  them once and gives the same list to the world and to the motion controller, so
  travel never rests where there is no pane. At most 26 panes are up at once.
- **Her.** Nothing about her is modelled in 3D. The app's own painter draws her
  into a texture every frame, and `companion.fmat` lights it, so she wears what
  the companion settings say.
- **A refresh keeps what is up.** `YearSpaceWorld.show` keeps every ring and pane
  both years hold, and paints a face again only when it reads differently.
- **The camera** rests behind her shoulder and flies a 26-second round about
  her during a ride (`yearSpaceRound`). With
  reduced motion the world's clock stands still.
- **One button for a screen reader.** The world is pixels, so the page puts a
  semantic button over it for `yearSpaceAtHand`, the memory beside the traveller,
  and announces it after *Next memory*.
- **Shaders** are the `.fmat` files in `assets/shaders/year_in_space/`. The build
  hook in `hook/build.dart` compiles them into `flutter_scene_generated/`, which
  is not checked in. A compile error is in
  `.dart_tool/hooks_runner/lotti/*/stderr.txt`, not in the build output.
- **Flutter GPU** has to be on for the engine, which each platform's runner or
  manifest does. It opens the API and changes nothing for the rest of the app.
  Where the world cannot start, the page says so in one line. That covers
  Dart errors while it loads, not a native crash and not a draw that fails later.
- **To find where it dies on a device**, run `tool/year_in_space_probe.dart`. It
  climbs from the graphics context to the whole world over a made-up year, and
  the next launch names the step that did not come back.
- **No lens blur.** `flutter_scene`'s depth of field works in tiles, and their
  edges show as squares in this scene.

# Pitfalls

- **An older build drops the mark.** A build from before the field existed
  does not know the key, so when it saves the entry again the mark is gone.
- **Week boundaries are spans of 7 × 24 hours back from the end of today**, not
  calendar weeks. Across a daylight-saving change a boundary sits an hour off
  midnight.
- **The step buckets are keyed by UTC days.** The builder reads only their
  year, month and day.
- **Work and private projects look alike.** Nothing in the schema tells them
  apart.
- **More than about thirty memories of one day** leave less than a finger's
  width between their points, so a tap can reach the one beside it.
- **A large text size** makes a card without a photo taller than the room the
  layout keeps for it, so its lower edge can reach over a neighbour. Cards stop
  at `tunnelCardTextScale`; the opened card follows the system size.
