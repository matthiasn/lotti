---
type: Feature Module
title: Time tunnel
description: One year of the journal as a scene to travel through. Where each drawn thing comes from in the schema, how a date becomes a depth in memory time and calendar time, what is painted and what is a widget, and how a memory mark is stored.
resource: ../../lib/features/time_tunnel
tags: [time-tunnel, timeline, visualization, custom-painter, memory-mark]
status: draft
generated: { by: claude-code/fable-5.2, at: 2026-12-21T18:00:00Z }
stale_after: 2027-04-03
sources:
  - id: builder
    resource: ../../lib/features/time_tunnel/logic/tunnel_year_builder.dart
    title: buildTunnelYear — sources to view model
    last_modified: 2026-12-21
  - id: repository
    resource: ../../lib/features/time_tunnel/repository/time_tunnel_repository.dart
    title: TimeTunnelRepository — what is read, and the mark write
    last_modified: 2026-12-21
  - id: depth
    resource: ../../lib/features/time_tunnel/logic/tunnel_depth.dart
    title: TunnelDepths — weeks to depth and back
    last_modified: 2026-12-21
  - id: projection
    resource: ../../lib/features/time_tunnel/logic/tunnel_projection.dart
    title: TunnelProjection — depth to screen
    last_modified: 2026-12-21
  - id: motion
    resource: ../../lib/features/time_tunnel/state/tunnel_motion_controller.dart
    title: TunnelMotionController — travel, fling and the depth ease
    last_modified: 2026-12-21
  - id: page
    resource: ../../lib/features/time_tunnel/ui/time_tunnel_page.dart
    title: TimeTunnelPage — the layers of the screen
    last_modified: 2026-12-21
  - id: painter
    resource: ../../lib/features/time_tunnel/ui/tunnel_light_painter.dart
    title: TunnelLightPainter — everything made of light
    last_modified: 2026-12-21
  - id: metadata
    resource: ../../lib/classes/journal_entities.dart
    title: Metadata.memoryMark
    last_modified: 2026-12-21
---

# What it is

A full-screen, read-only view of the last 52 weeks, ending with the current
week. It opens from a Settings row that exists only while the
`enable_time_tunnel` flag is on, and is pushed on the root navigator so it
covers the desktop sidebar. The scene is always dark, whatever the app theme.

Product behaviour is in the
[feature README](../../lib/features/time_tunnel/README.md).

# From the databases to the screen

![From the databases to the screen](diagrams/time_tunnel-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  Journal[("JournalDb")] --> Repo["TimeTunnelRepository.load"]
  Agents[("Agent database")] --> Repo
  Repo --> Sources["TunnelSources"]
  Sources --> Build["buildTunnelYear"]
  Build --> Year["TunnelYear"]
  Year --> Scene["TunnelScene"]
  Scene --> Painter["TunnelLightPainter"]
  Scene --> Cards["TunnelCardLayer"]
  Year --> Motion["TunnelMotionController"]
  Motion --> Painter
  Motion --> Cards
  Opened["TunnelOpenedCard"] -- "setMark" --> Controller["TunnelYearController"]
  Controller --> Repo
  Controller --> Build
```

</details>

- **`TimeTunnelRepository.load`** is the only code that touches a database. It
  returns `TunnelSources`: plain values with no entity types in them.
- **`buildTunnelYear`** is pure. Same sources, same year: nothing in it reads
  a clock, a random number or a platform hash.
- **`TunnelYearController`** loads once when the screen opens. It does not
  watch the databases; a change made elsewhere shows on the next visit.
- **`TunnelScene`** is built once per loaded year and holds what does not
  change while travelling: the current paths, the placed moments, the month
  starts and the dust.
- **`TunnelMotionController`** owns the position in time and repaints the
  painter and the card layer through `Listenable`, without rebuilding widgets.

# What each drawn thing reads

| Drawn | Read from |
|-------|-----------|
| Project current | A `ProjectEntry` that was open at some point in the year. It ends at the `createdAt` of its completed or archived status. Its brightness per week is the time logged on the project's tasks that week |
| Trip current | A project whose category carries the travel or the airplane icon. A trip has no dates of its own, so it runs from its first to its last event |
| Person current | A `RelationshipEntry` with at least one contact in the year |
| Contact | A `CheckInEntry` for the person, or an event linked to the person that took place ([ADR 0200](../../docs/adr/0200-an-event-with-a-person-counts-as-contact.md)) |
| Moment | A `JournalEvent` that took place in the year |
| Moment on a current | The event is linked to a task of the project. For a trip, the event shares the trip's category while the trip is under way |
| Summary | The end of a project or trip inside the year |
| Cue and full text | `oneLiner` and `tldr` of the current report of the entry's event or project agent |
| Scene warmth | Daily `cumulative_step_count` entries, as a weekly average |
| Colour | A project or trip takes its category colour; a person takes `PersonaAccentHues.forId` |

Private entries are read only while the private switch is on. At most ten
project and trip currents and six people are drawn: the ones with the most
time and the most contacts.

**There is no step goal in the app**, so warmth is relative: the level of a
week is its average against the year's 90th-percentile week. A week without
data takes the median, and a year without data sits at the neutral middle.

**Brightness is relative to the project itself**: its busiest week is full
brightness, so a small project is as visible as a large one.

**A home spot is derived, not stored.** `_TunnelHomes` hashes the id (FNV-1a,
so it is the same on every device) into a region for the kind — projects
above, trips to the left, people to the lower right — and takes the first
candidate that keeps clear of every current alive at the same time, or the
clearest of twelve when none does.

# Depth

Time is measured in weeks back from now, `tau`. Depth `z` is where a `tau`
sits in the scene. `TunnelDepths` converts both ways and is piecewise linear
per week.

- **Calendar time** gives every week `tunnelCalendarWeekDepth`.
- **Memory time** gives a week room in proportion to its weight:
  `tunnelWeekWeight` sums the weights of its moments on a small base, adds a
  bonus while a trip is under way, and caps the result.
- **Both modes span the same total depth.** The scale that ensures it is
  computed from the weights *without* marks. So a mark makes the year longer or
  shorter in memory time, instead of quietly taking room from every other week.

`TunnelProjection` is a pinhole camera with the eye `tunnelEyeDistance` in
front of the plane in focus, so that plane projects at scale 1. The whole scene
sways on two slow sines of depth, which is what makes it read as a tunnel
instead of a straight corridor.

The property tests in `tunnel_depth_test.dart` and
`tunnel_projection_test.dart` hold the invariants: `zOf` and `tauOf` are
inverses, depth never decreases with time, both modes have the same total, and
the plane in focus projects at scale 1.

# Travel

`TunnelMotionController` keeps `tau`, not `z`. Switching the time mode eases
the week depths from one set to the other while `tau` stays, so the date in
focus does not move. A drag moves `tau` directly; on release the velocity
decays. A frame step is capped, so a stalled frame cannot throw the scene.

With reduced motion the release velocity is dropped and a mode switch applies
at once.

# What is painted and what is a widget

`TunnelLightPainter` paints space, the glow, the dust, the currents, the
contact beads, the threads from a moment to its card, the month names and the
current names. A current is four additive ribbon passes drawn with
`drawVertices`. Text is laid out once per scene in `TunnelLabels`, not per
frame.

Cards are widgets, because they hold text that must scale, wrap and be read by
a screen reader. `TunnelCardLayer` is a `Flow`: its delegate positions, scales
and fades each card from the same projection the painter uses, in the paint
phase, so travelling lays out nothing. A card that is not on screen stays in
the semantics tree, so a screen reader reaches every memory in date order.

On a window wider than a phone the scene keeps an upright shape and is
centred, with its sides fading into the dark.

# The memory mark

![The memory mark](diagrams/time_tunnel-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Unset
  Unset --> Mattered: This one mattered
  Unset --> Shrink: Shrink this
  Mattered --> Unset: tap again
  Shrink --> Unset: tap again
  Mattered --> Shrink: Shrink this
  Shrink --> Mattered: This one mattered
```

</details>

The mark is `Metadata.memoryMark` on the event, or on the project behind a
summary. It is written through `PersistenceLogic.updateMetadata` and
`updateDbEntity`, so it gets a vector clock and syncs like any other change to
an entry. Unset is stored as an absent key.

`TunnelYearController.setMark` rebuilds the year from the sources it already
holds, so the scene responds before the write returns, and rebuilds it back
when the write is not saved.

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
