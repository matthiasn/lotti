---
type: Feature Module
title: Nudges
description: The kind-agnostic banner channel — one view over two entity variants, one visibility contract shared with the shell's top banner lane, one rotating dock, and interaction writes that converge losslessly.
resource: ../../lib/features/nudges
tags: [nudges, banners, agents, sync, crdt, attention]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-30T11:53:56Z }
stale_after: 2027-03-01
sources:
  - id: src
    resource: ../../lib/features/nudges
    title: Nudges feature source
    last_modified: 2026-11-28
  - id: vocabulary
    resource: ../../lib/classes/nudge_models.dart
    title: The kind-agnostic nudge vocabulary
    last_modified: 2026-08-16
  - id: entity
    resource: ../../lib/classes/agents/agent_domain_entity.dart
    title: goalNudge and relationshipNudge variants
    last_modified: 2026-08-16
  - id: resolver
    resource: ../../lib/features/agents/sync/agent_concurrent_resolver.dart
    title: Lifecycle dominance and accumulator merge
    last_modified: 2026-08-16
  - id: shell
    resource: ../../lib/beamer/beamer_app.dart
    title: Dock mounting in the shell's top banner lane
    last_modified: 2026-08-16
  - id: adr-0059
    resource: ../../docs/adr/0059-relationship-agent-runtime-and-nudge-generalization.md
    title: ADR 0059 — Relationship agents on the shared runtime, kind-agnostic nudge substrate
    last_modified: 2026-08-15
  - id: adr-0055
    resource: ../../docs/adr/0055-banner-nudge-attention-channel.md
    title: ADR 0055 — The banner nudge attention channel
    last_modified: 2026-08-08
  - id: private-copy
    resource: ../../lib/features/nudges/logic/nudge_private_copy.dart
    title: nudgeDisplayBrief — private banner words behind the private flag
  - id: adr-0060
    resource: ../../docs/adr/0060-banner-dock-as-app-shell-structural-band.md
    title: ADR 0060 — The banner dock as an app-shell structural band
    last_modified: 2026-08-20
---

A **nudge** is one banner an agent puts in front of the user: model-authored
copy, a code-owned animation and accent preset, and a whole recorded life —
activations, snoozes, day dismissals, per-activation ratings, and accumulated
screen time. The channel is quiet by default and dismissal is data, not a
delete (ADR 0055).

This module owns the **channel**. Each agent kind owns its **producer**: what
generates a nudge, what its banners advertise, and where a tap lands. Nothing
here imports a producing feature — the coupling runs one way, through a
registry (ADR 0059 Decision 6).

# Two variants, no supertype

`AgentDomainEntity` carries `goalNudge` and `relationshipNudge` as sibling
freezed union members with identical banner-facing fields. Freezed gives them
no common supertype, and inventing one would mean changing the persisted union.
So the substrate reads and writes through **`NudgeEntityView`**, an extension
type over `AgentDomainEntity` whose only constructor path is `of`:

```dart
NudgeEntityView? view = NudgeEntityView.of(entity);   // null for anything else
```

Three properties of it are contract rather than detail:

- **`of` is the only gate.** A non-nudge entity never becomes a view, so every
  getter's internal fold is total and its `default` branch unreachable.
- **It is zero-cost.** An extension type erases at runtime; a
  `List<NudgeBannerEntry>` holds the real entities, and equality is the
  underlying entity's.
- **`copyWith` distinguishes "not passed" from "explicitly null"** with an
  `_unset` sentinel, because a snooze must *clear* `dismissedForDayAt` and a
  day dismissal must *clear* `snoozedUntil`. Only the fields the substrate
  writes are exposed.

# One channel, one source per kind

![One channel, one source per kind](diagrams/nudges-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["MERGE"]}
  subgraph producers["producing features (never imported here)"]
    G["goals:<br/>activeGoalNudgesProvider"]
    R["relationships:<br/>activeRelationshipNudgesProvider"]
    E["daily_os_next:<br/>activeEveningPlanNudgesProvider"]
    M["settings:<br/>activeAiModelWatchNudgesProvider"]
    T["time_tunnel:<br/>activeTunnelMonthNudgesProvider"]
  end
  G --> REG
  R --> REG
  E --> REG
  M --> REG
  T --> REG
  REG["nudgeBannerSourcesProvider<br/>(overridden in app_bootstrap)"] --> MERGE
  MERGE["activeNudgeBannersProvider<br/>merged, newest-first"] --> VIS
  VIS{"visibleNudgeBannerEntries<br/>surface · stale · snoozed ·<br/>dismissed-for-day · local suppression"}
  VIS --> DOCK["NudgeBannerDock<br/>(one instance, shell-mounted)"]
  VIS --> LANE["_NudgeBannerTopLane<br/>top-of-shell inset handling"]
```

</details>

Each source is a `FutureProvider<List<NudgeBannerEntry>>` producing that kind's
**active** banners, newest first. `app_bootstrap.dart` overrides the registry
with the list — the `agentWakeRunnersProvider` pattern. **A source missing from
that list simply never speaks**, which is what makes the registry testable: the
default is empty, so headless containers need no override.

A `NudgeBannerEntry` is the substrate's whole view of a tenant: the nudge, the
subject's title (a goal title, a person's name, an AI provider's name, the name
of a month), its `NudgeBannerKind` (`goal`, `relationship`, `aiModels` or
`month`), and the route a tap opens. Nothing downstream knows the kind's domain.

The merge preserves a single source's order untouched and only re-sorts when
more than one kind contributes — with goals and relationships both registered,
the multi-kind re-sort is the live path. Each source's retained value survives its
own background refresh (`.value` on a reloading `FutureProvider`), so the dock
never flashes empty on sync. A refresh that yields the same entries does not
notify at all: `ActiveNudgeBanners.updateShouldNotify` compares the merged list
element by element (entries are records over freezed entities), so a background
sync write mid-scroll does not rebuild the dock and the top lane around every
shell page.

**Each source refreshes only on writes that can change its banners.** The
global `agentNotification` token rides along with every agent write in the app,
so neither source re-reads its rows on it:

- **Relationships** watch `relationshipBannerUpdatesProvider`, the update stream
  filtered to a `relationship_agent:` id (its deterministic id is in every
  write by or synced for the agent), `relationshipNotification` (a person
  renamed or deleted) and `privateToggleNotification` (person reads are
  private-filtered).
- **Goals** have random agent ids, so the source still learns about new goal
  agents from `activeGoalAgentsProvider`, which re-lists on the global token.
  It selects only each agent's id and display name from that list, so the
  per-goal reads re-run only when a goal agent appears, goes or is renamed, or
  on the agent's own token.

- **New AI models** watch no agent token at all. The source follows the
  device-local record of seen models (`modelWatchControllerProvider`) and the
  provider list — whose synced per-provider switch says which providers are
  watched at all — and writes its own rows — see
  [AI settings](ai/settings-ui.md#new-model-notices).
- **A month that is over** watches the time tunnel's flag and the token of its
  own owner id, and re-reads on resume, when the month turns and when memories
  arrive — see
  [Time tunnel](time_tunnel.md#a-month-that-is-over).

Interaction writes notify nothing. The dock invalidates the sources itself
(`invalidateNudgeBannerSources`), and the timed boundaries (stale, snoozed,
dismissed for the day) re-run a source from its own deadline timer. A source
generation that was disposed while it read arms no timer.

# Visibility is one function, used twice

`visibleNudgeBannerEntries` is the render-time contract, and the shell's
`_NudgeBannerTopLane` calls the *same* function. That is deliberate: if the lane
decided a banner was speaking by a different rule than the dock renders by, it
would strip the child's top padding for a banner that never appeared — leaving
the shell tucked under the status bar with nothing covering it.

An entry is visible when **all** of these hold:

| Gate | Rule |
|------|------|
| Surface | `nudgeKindShowsOn(kind, surface)` — goal, new-AI-model and month banners on Tasks / DailyOS / Habits, relationship banners everywhere including People. A `null` surface skips the gate, for subject-owned pages like a goal's detail page. |
| Staleness | `staleAt` is unset or still in the future. Stale copy never renders, even from retained data. |
| Snooze | not inside a persisted quiet interval (`nudgeBannerIsSnoozed`). |
| Day dismissal | not on the same **local calendar day** as `dismissedForDayAt` — component-based, so a DST day stays 23 or 25 hours. |
| Local suppression | not in `locallySnoozedNudgeDeadlinesProvider` **for this activation**. A chat-committed snooze suppresses the row before the async projection reloads; a *newer* activation of the same row is never suppressed by an older deadline. |

# The dock's rotation

One dock instance is mounted by the shell and **survives tab switches**; the
shell swaps its `surface` property rather than remounting it. Its rotation is
therefore state that outlives any single page.

![The dock's rotation](diagrams/nudges-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["rotating"]}
    [*] --> collapsed
    collapsed --> single: first tenant adopted
    collapsed --> rotating: two or more tenants
    single --> rotating: another tenant appears
    rotating --> single: falls to one tenant (tenure stops)
    rotating --> paused: hover or touch (countdown rewound), or app backgrounded (frozen)
    paused --> rotating: released (a whole new tenure) or resumed
    paused --> paused: dot or swipe → chosen banner
    rotating --> rotating: tenure elapsed → advance to successor
    rotating --> rotating: dot or swipe → chosen banner, fresh tenure
    rotating --> rotating: fresh activation jumps the queue
    single --> collapsed: last tenant leaves
    rotating --> collapsed: last tenant leaves
```

</details>

The reconcile pass (`_reconcile`) is what keeps that machine honest:

- **Cold start adopts, it does not jump.** The first snapshot after mount fills
  the seen-activations map without treating any entry as an acknowledgment.
  The flag is captured *before* the loop, or entry #2 would read entry #1's
  insertion as evidence the dock was already rotating.
- **A fresh acknowledgment jumps the queue** — a re-run (higher
  `activationCount`) or a banner that appeared after rotation began. Entries
  arrive newest-first, so the first match wins.
- **A departed tenant advances to its successor**, resolved against the last
  rendered order, never rewinding to the first entry — rewinding would replay
  a banner the user just moved past.
- **A surface change is a reconcile.** A surface where every tenant is filtered
  out (People, until a relationship agent ships) empties the dock with no
  provider event behind it; without reconciling on `didUpdateWidget` the tenure
  would elapse there, the advance would bail on the empty list, and the
  rotation would never restart on the way back.

# Pausing and paging by hand

The rotation is the dock's default, never the only way through it. Three
rules, all in `ui/nudge_banner_dock.dart` and `ui/nudge_banner_dock_swipe.dart`:

- **A hover or a hold rewinds the countdown; it does not freeze it.** The
  pointer resting anywhere on the carousel — card or dots — or a finger holding
  it stops the tenure and resets it to zero, so the hairline empties: the
  visible sign that the rotation has stopped, on a body that otherwise paints
  no hover state at all (it is a `DsQuietInk` doorway). Release starts a whole
  tenure. The earlier freeze left a part-run hairline that said nothing, and
  resuming from it let the dock advance a moment after the pointer left —
  taking a banner away just as the user turned to act on it. Backgrounding the
  app still freezes rather than rewinds: nobody was reading.
- **The dots are buttons.** They sit *below* the card, outside its frame —
  overlaid on the tenant's bottom inset they crowded the CTA and read as part of
  the copy — each a `DsQuietInk` on a 24 dp (`step6`) hit box, the WCAG 2.2
  minimum target size, announced as *Show banner n of m* with its selected
  state. A ring the pointer or keyboard focus rests on rises from `muted` to
  `linework`, the one way a dot can say it is clickable. Choosing one shows that
  banner with a fresh tenure. The row wraps rather than overflows — the queue
  has no upper bound, and a dozen 24 dp targets outrun a narrow phone — and
  each dot is keyed by its banner on the row's direct child, so a queue change
  moves the button, and the keyboard focus it holds, with its banner. The dot row grows the dock by its height when a
  second tenant arrives: the card itself never changes height.
- **A horizontal swipe pages, one banner per gesture, wrapping.** Content
  follows the fingers: a leftward swipe shows the next banner. Two input
  routes carry the same gesture. A *drag* — a finger, or two fingers on a
  trackpad that the platform reports as a pan — goes through a horizontal drag
  recognizer counted from where the pointer landed (`DragStartBehavior.down`,
  so the touch slop is part of the swipe), paging past
  `nudgeBannerDockSwipeDistance` or on a fling; a mouse drag is excluded,
  because pressing the dock is a tap. *Horizontal scroll signals* — a trackpad
  that reports the swipe as scrolling, a tilt wheel — are claimed through the
  pointer-signal resolver only when their horizontal part dominates, so the
  page still scrolls vertically under the dock; one burst pages once, and the
  next swipe starts after `nudgeBannerDockSwipeGap` of quiet, measured on the
  events' own timestamps. With one tenant the handlers are off but the wrappers
  stay, so a second tenant arriving never remounts the first.

# The lane is structural, not an overlay

The dock is mounted **once**, at the top of the shell, by `_NudgeBannerTopLane`
— above the desktop sidebar and above the mobile content, immediately beneath
the demo-mode strip when both are up (the lane nests inside `DemoModeScaffold`,
so the two stack with no coordination between them).

It is the first child of a `Column` whose second child is the whole shell, so a
speaking banner **displaces** everything below it. Three properties follow from
that, none of which needed code of their own:

- scrolling content cannot pass underneath the banner — there is no space under
  it to scroll into;
- the banner cannot collide with the bottom navigation bar or a page-owned
  action bar, because it is nowhere near the bottom edge;
- rotation and window resizes re-lay-out normally; the lane holds no cached
  geometry.

The lane absorbs the top safe-area inset itself (a `SafeArea` around the dock)
and hands the shell a zero top padding via `MediaQuery.removePadding` — the
same mechanism, for the same reason, as the demo strip one level up.

Both follow `speaking`, and flip in the same frame. So the strip **leaves at
once** when the last banner goes (`reverseDuration: Duration.zero` on the
dock's collapse switcher): the inset is back with the page the moment nothing
speaks, and a strip still animating out would slide up underneath the status
bar — which is what the old card did. Arriving is still animated; the inset is
already the lane's by then.

**The shell's slot never changes shape.** `Column` → `Expanded` →
`MediaQuery.removePadding` → shell is the hierarchy in every case, including a
surface no banner speaks on; only `removeTop` follows whether a banner speaks.
Wrapping the shell only while a banner is up would change the widget type in
that slot, so Flutter would deactivate the subtree and inflate a fresh one —
and a banner arriving from sync mid-edit would reset the shell's Beamers,
scroll offsets and in-progress input.

The dock's slot is stable *within* an eligible surface — `SafeArea` stays
mounted, only its `top` varies — which is what carries the dock's rotation and
tenure state across a tenant arriving or leaving. On an ineligible surface the
slot holds a `SizedBox.shrink()` and no dock at all, exactly as the bottom dock
behaved. A `Column` reconciles positionally, so that slot changing type cannot
disturb the shell beside it.

**The strip speaks above lists, never above a detail page.** `_isDetailRoute`
in `beamer_app_layout_part.dart` hands the lane a `null` surface while the
active tab shows one task, person or habit, so the slot is the ineligible one
above and the page keeps its own safe-area inset. On desktop a selected task or
person is such a route too, so the strip leaves although the list stays beside
it, and returns when the selection is cleared. The dock is unmounted meanwhile
and starts a fresh rotation.

# The strip and its larger view

In the shell a banner is **a band of chrome, not a card**: `_DockTenant` is
one row at every width — the persona chip, the subject's name over ONE line
of the headline (`NudgeBannerAnimatedText` with `maxLines: 1`, so a long
headline ends in an ellipsis), and a chevron — on a `TapTargets.minimum`
floor. A headline that already opens with the subject's name stands alone
(`nudgeHeadlineNamesSubject`, shared with the larger view); the name twice
cost a phone strip most of its line. It carries no buttons.

The headline is set in **the agent's ink** — `aiCard.accent`, the violet of
the agent one-liners in the task rows beneath — at `body.bodySmall`. In the
neutral high-emphasis ink at subtitle weight it read as one more task title,
and as a second page heading above the real one; the Two Voices rule is what
tells a reader an agent wrote this line. The chevron follows the text rather
than the far edge (the copy column is `Flexible`, not `Expanded`), so on a
wide window the cue stays beside its sentence; the whole row is still the
target, and its semantics node is a button.

The band is full-bleed and square, with no fill, border or radius of its own.
The lane paints `background.level01` — the page level of the surfaces beneath
— behind it and behind the status-bar inset above it, and the dock closes
with a bottom hairline in `decorative.level01`, the one the page headers use.
Its side padding is the pages' `step5` gutter, so the chip lines up with the
page title below. The persona chip is the only place the banner's register
accent shows: the tenure hairline and the pagination dots are neutral ink at
the same alphas, since a row with an amber chip, violet text and amber dots
said three things in colour. A rounded, tinted card here sat one tonal step off the header under it
and floated in a band nothing painted; it read as a notification laid over
the app rather than a row of it. The card it replaced showed the CTA, Rate and Snooze
inline and took about a fifth of a phone's height above every page it spoke
on.

The whole row is a quiet doorway (`DsQuietInk`): no hover wash, the chevron
lifts to high emphasis under the pointer or keyboard focus. A tap opens the
**larger view**, `showNudgeBannerSheet` (`ui/nudge_banner_sheet.dart`), a
modal bottom sheet with the whole banner — whose it is (left out when the
headline opens with the name), the full headline, the tagline — and
everything that can be done with it:

- the way forward as the primary button, labelled with the banner's own CTA
  words, or a plain Open when the brief has none;
- Snooze, outlined, beside it;
- Rate, quiet, only while `NudgeInteractions.ratingDue`.

They are one left-aligned `Wrap` of buttons that hug their labels on padded
tap targets, like the snooze sheet's choices: three full-width slabs gave a
short prompt the weight of a form, most of all in a desktop-wide sheet. Fill
carries the order — filled, outlined, quiet.

Each button closes the sheet with its choice, and the choice then runs
through the shared entry points in `ui/nudge_banner_actions.dart`
(`openNudgeBanner`, `showNudgeBannerSnoozeSheet`,
`showNudgeBannerRatingSheet`) — the sheet adds no write path of its own. If
the dock was unmounted while the sheet was up (a tab switch), nothing runs.
The rotation holds while the sheet is open (`_sheetOpen`, a third pause
beside hover and touch) and starts a whole new tenure when it closes, so the
banner in the band is still the one that was read.

A hold on the strip pauses the rotation and its release is not a tap: the row
owns the long press, so a touch user does not open the sheet by letting go.
The tenure hairline overlays the tenant's top edge and the dots sit below the
frame (see *Pausing and paging by hand*), so a second tenant never changes
the strip's height. The goal banner card and the larger view keep the tinted
accent recipe (`nudgeBannerStyle`); the band takes only its chip.

# The card's action group: one filled control, two quiet ones

The goal's own page still shows its banner as a card (`GoalBannerCard`) with
its three controls inline — the CTA, the rating star and Snooze — and their
visual weight is an invariant. The CTA pill (`NudgeBannerCtaPill`) is the
**only filled control** and the **only place the accent appears at full
strength**: the `washControl` fill over the register-tinted surface, edged in
the undiluted accent, so it is the one element that advertises pressability
(design handover 1a). Everything else in the hue stays below it — the chip at
`washChip`, the border at `washBorder`. Rate and Snooze are
`NudgeBannerQuietActions` (`ui/nudge_banner_quiet_actions.dart`): the same
`quiet` dense `DesignSystemButton` twice, star and snooze glyph, in the
neutral medium-emphasis ink on one `TapTargets.minimum` floor with no fill at
rest, Snooze's button frame — not its label — meeting the host's trailing
inset, mirroring the persona chip on the leading edge. Both are labelled: a
lone glyph reads as a state, and on touch there is no hover to explain it.
Only on a phone-width host above `TextScales.large` does the pair fall back
to named glyphs, because two scaled labels no longer fit the caption row.

The card's body is a quiet doorway too, and follows the host's CTA override
exactly as the pill does — one doorway, one verb. Rate keeps its footprint
while hidden, so the header never reflows after a rating.

# Interactions: serialized, transactional, durably committed

`NudgeInteractions` is the user's side of the contract: snooze, dismiss for
today, rate once per activation, and account exposure. Every mutation is a
read-modify-write of the whole row, which forces three rules:

- **Per-nudge serialization.** A `_writeTail` future chain per nudge id; two
  overlapping calls would otherwise both read the same snapshot and the later
  upsert would drop the earlier increment — or a dismissal. The stored tail
  swallows its own errors, or every later write would rethrow the first one.
- **Read and write inside one transaction.** `upsertEntity` awaits before the
  actual write, so without the transaction a synced terminal state could land
  in that gap and be clobbered by a bookkeeping upsert carrying a newer clock —
  unrecoverable by the resolver. The host key is resolved *outside* the
  transaction and cached, because it is immutable for the install.
- **A durable commit is success, even on a thrown error.** Each path re-reads
  the row and treats "my event id is already in the history" as done. Reporting
  failure would prompt a retry that the idempotency guards silently drop, and
  the user would be told their choice did not stick when it did.

Exposure is metered per episode, not per frame, and stamped at the *start* of
the episode (`now - visibleFor`): stamping `now` would push `firstShownAt` past
a dismissal that raced the disposal flush and corrupt time-to-dismiss metrics.
The flush is fire-and-forget from `dispose`, so its failure is logged, never an
uncaught async error.

Interaction writes go through the sync service, which deliberately does **not**
notify. The UI handlers therefore call `invalidateNudgeBannerSources` after a
visibility or rating action.

**Opening a banner; for a relationship reminder it also pauses.** The larger
view's primary button and the goal card both go through `openNudgeBanner`: it opens `tapRoute` first, and for a
relationship banner then writes a one-hour snooze
(`relationshipReminderOpenedSnooze`) with `reason: NudgeSnoozeReason.opened`,
hiding it on this device at once like the snooze sheet does (ADR 0063, which
amends ADR 0055 Decision 6 for this kind only). Every snooze event carries its
`NudgeSnoozeReason`: null means chosen, as for all events recorded before
reasons existed, and an unknown future reason decodes as none. The merge's
snooze order ranks a present reason first, so a copy an older client stripped
never wins over the one that kept it. A reader asking why a banner is quiet
takes the event *in force* (`nudgeBannerEffectiveSnooze`: the one whose return
is the current deadline), not the newest — concurrent snoozes keep the later
deadline, which an earlier event may have set. A failed pause
is logged and only leaves the banner showing; the page has already opened.

# Concurrent sync: dominance first, then a lossless join

Two devices editing one nudge without seeing each other produce concurrent
vector clocks. Whole-row LWW alone would erase one side's exposure counters and
rating outcomes — and those accumulate across years of activations, so losing
one side is permanent damage rather than noise.

The resolution runs in two stages, both shared by every variant and applied
per-variant:

1. **`resolveConcurrentNudgeLifecycle`** picks the winning row by dominance,
   in order: a dismissal is terminal and outranks everything; supersession
   (the subject itself moved on) outranks even a higher activation; the higher
   `activationCount` is the newer run and its lifecycle metadata must win; and
   at equal activation, terminal states beat concurrent live writes. Returning
   `null` defers to ordinary LWW.
2. **`mergeNudgeAccumulators`** then joins the convergent fields into that
   winner: G-counters element-wise, snooze and day-dismissal histories unioned
   by stable event id, ratings collapsed to **one outcome per activation**, and
   the shown-at watermarks widened. Its clock is the *join* of both branches —
   keeping only the winner's would let that device's next pre-merge write
   causally dominate and overwrite the other branch through the ordinary path.

The variants have no supertype, so `NudgeAccumulatorView` — a plain record —
is the working set, and thin per-variant adapters project into it and apply the
result back with `copyWith`. **The merge rules exist exactly once.** A
cross-variant id collision matches no adapter and defers to the standard
whole-row path.

Every ordering used in that merge is a *total* order over all distinguishing
fields. Replicas build these sets local-first, so a comparator tie between two
distinct records would let them serialize differently on two devices and
diverge permanently under equal-clock sync.

# Private words

A banner is seen outside its subject, so its stored `NudgeBrief` holds words
safe anywhere. Words drawn from the user's own entries ride beside it in
provenance under `privateHeadline` and `privateTagline`, and
`nudgeDisplayBrief` (`logic/nudge_private_copy.dart`) shows them only while the
`private` config flag ("show private entries") is on (ADR 0147). Every render
site — the goal banner card, the dock's strip and the larger view — calls it; anything else that reads
the brief, from history to an OS alert, shows the safe words.

The swap happens at render time and never on the entity: interactions write
the view's entity back, and a swapped brief would persist the private words
into it.

# Gotchas

- **Mixed fleets are safe by construction, not by care.** A peer too old to
  know `relationshipNudge` decodes it as `AgentUnknownEntity` and never
  surfaces it. Existing `goalNudge` rows are never converted or renamed.
- **The vocabulary is kind-agnostic, some copy is not.** The snooze and rating
  sheets read `nudgeBanner*` strings, which are deliberately kind-neutral. The
  semantic label is per kind (`goalBannerSemanticLabel`,
  `relationshipBannerSemanticLabel`, `aiModelWatchBannerSemanticLabel`,
  `timeTunnelMonthBannerSemanticLabel`)
  because it names the subject.
- **The dock may mount on a surface with nothing to say.** It renders
  collapsed there: People shows only relationship banners, so it stays empty
  until a relationship agent has something to raise.
- **Validation lives at the decode gate, not in constructors.** Assertions
  vanish in release builds, so `_validateNudgeJson` refuses a malformed
  rating, snooze, or day-dismissal payload with a `FormatException` for every
  nudge variant.

# Related

- [Goal agents](goals.md) — the first producer, and the goal-owned banner card.
- [Relationships](relationships.md) — the second subject kind; its agent
  workflow produces `relationshipNudge` rows and registers
  `activeRelationshipNudgesProvider`.
- [Planning chat](daily_os_next/planning-chat.md) — a third source that is
  not an agent kind of its own: the "Plan tomorrow" `goalNudge` row owned by
  the Daily OS planner, shown as a goal-kind banner, whose tap opens
  tomorrow's planning chat.
- [AI settings](ai/settings-ui.md#new-model-notices) — a fourth source,
  with a kind but no entity variant of its own: a host-scoped
  `goalNudge` row per watched provider with new models, shown as an
  `aiModels` banner whose tap opens that provider's settings page.
- [Time tunnel](time_tunnel.md#a-month-that-is-over) — a fifth source, also a
  kind over `goalNudge` rows: one row per month for all devices, shown as a
  `month` banner whose tap opens the tunnel at the end of that month.
- [Agents](agents/) — the runtime that writes these rows and the sync layer
  that replicates them.
- [ADR 0060](../../docs/adr/0060-banner-dock-as-app-shell-structural-band.md) —
  why the dock moved from a bottom mini-player to the top structural band.
