---
type: Feature Module
title: Component contracts
description: The repeating patterns that are contract rather than coincidence — token-first sizing, one field surface, shell-aware spacing, and accessibility enforced at construction.
resource: ../../../lib/features/design_system/components
tags: [design-system, components, accessibility, layout]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-30T19:21:00Z }
stale_after: 2027-05-14
sources:
  - id: components
    resource: ../../../lib/features/design_system/components
    title: Design-system components
    last_modified: 2026-11-12
  - id: rows-card
    resource: ../../../lib/features/design_system/components/cards/ds_rows_card.dart
    title: DsRowsCard — a short list of rows on one rounded card
    last_modified: 2026-11-10
  - id: timeline-row
    resource: ../../../lib/features/design_system/components/timeline/design_system_timeline_row.dart
    title: DesignSystemTimelineRow — one row of a timeline, on its rail
    last_modified: 2026-10-15
  - id: timeline-card
    resource: ../../../lib/features/design_system/components/timeline/design_system_timeline_card.dart
    title: Timeline card header and slices
    last_modified: 2026-11-30
  - id: contact-row
    resource: ../../../lib/features/design_system/components/navigation/design_system_contact_row.dart
    title: DesignSystemContactRow — the support footer both navigation surfaces close with
    last_modified: 2026-08-05
  - id: action-modal
    resource: ../../../lib/features/design_system/components/action_modal
    title: Action modal — the shell, row and toggle chip behind both task-detail menus
    last_modified: 2026-08-21
  - id: on-screen-ticker-mode
    resource: ../../../lib/features/design_system/components/motion/on_screen_ticker_mode.dart
    title: OnScreenTickerMode — animate only what is actually on screen
    last_modified: 2026-10-19
  - id: modal-utils
    resource: ../../../lib/widgets/modal/modal_utils.dart
    title: ModalUtils — sheet presentation and the width-driven navigator choice
    last_modified: 2026-08-22
  - id: datetime-picker
    resource: ../../../lib/widgets/date_time/datetime_field.dart
    title: pickDateTimeModal — the shared date/time sheet and its self-dismissal
    last_modified: 2026-08-22
  - id: time-wheel-rollover
    resource: ../../../lib/features/design_system/components/time_pickers/time_wheel_rollover.dart
    title: TimeWheelColumnDriver — minute-to-hour rollover shared by every time drum
    last_modified: 2026-09-26
  - id: picker-wheels
    resource: ../../../lib/features/design_system/components/time_pickers/design_system_picker_wheels.dart
    title: DesignSystemTimeWheel and DesignSystemDurationWheel — the drums built on the driver
    last_modified: 2026-09-27
  - id: navbar
    resource: ../../../lib/widgets/nav_bar/design_system_bottom_navigation_bar.dart
    title: Bottom navigation shell
    last_modified: 2026-09-15
  - id: chat-input
    resource: ../../../lib/features/design_system/components/chat_input/design_system_chat_input.dart
    title: DesignSystemChatInput — the one input for typing and talking
    last_modified: 2026-11-08
  - id: voice-waveform
    resource: ../../../lib/features/design_system/components/chat_input/design_system_voice_waveform.dart
    title: DesignSystemVoiceWaveform — the app's one voice waveform
    last_modified: 2026-11-23
  - id: section-card
    resource: ../../../lib/features/design_system/components/cards/design_system_section_card.dart
    title: DesignSystemSectionCard — the neutral card surface and its status edge
    last_modified: 2026-12-04
  - id: leading-band
    resource: ../../../lib/features/design_system/components/cards/ds_leading_band.dart
    title: DsLeadingBand — the band down a card's leading side
    last_modified: 2026-12-04
  - id: page-header-band
    resource: ../../../lib/features/design_system/components/headers/ds_page_header_band.dart
    title: DsPageHeaderBand — a list page's header above its scroll view
    last_modified: 2026-12-04
  - id: measurement-capture
    resource: ../../../lib/features/dashboards/ui/create_measurement/create_measurement_dialog.dart
    title: Measurement capture sheet — the hero value field and the box that focuses it
    last_modified: 2026-08-25
---

# Token-first sizing and styling

Representative components — `DesignSystemButton`, `DesignSystemCheckbox`,
`DesignSystemSplitButton` — derive padding, radii, icon size and text style from
`context.designTokens`, **not local magic numbers**. Glyph and stroke
dimensions come from the hand-authored sizing set (`ControlSizes`,
`TapTargets`, `IconSizes`, `BorderWidths` — see
[tokens and theming](tokens-and-theming.md)), never from `spacing.stepN`: a
spacing step that happens to equal 24 retunes every icon the moment the gap
scale moves.

`DesignSystemButton` sizes run `dense` → `small` → `medium` → `large` → `jumbo`.
**`dense` is the caption tier**: its label is
`typography.styles.others.caption`, so it reads as a button through its glyph, ink
and hover fill rather than by out-weighing the text around it. Use it for actions
that live inside metadata rows and settings zones, where a `small` button would
share a type tier with the surface's primary action.

A button pays its own content inset, which puts its *label* — not its box — off
the column when it sits first on a leading edge. `alignsLabelToLeadingEdge`
cancels exactly that inset, direction-aware, so a button can start a shared
column without a call site open-coding a `Transform`; its mirror
`alignsLabelToTrailingEdge` ends a row instead — a text action closing a line
of copy, whose label must end where the row's other trailing content does
(the check-in composer's *Undo*, *Try again* and footer *Dictate*). A button
takes one edge, never both.

A label that carries a live value — a countdown — sets `tabularFigures`, so
every digit shares one advance and a changing digit cannot resize the button.

`DsPill` carries the corner-radius convention through its `shape` parameter:
the default `DsPillShape.pill` (fully-rounded, `radii.badgesPills`) is the
*interactive* grammar — filters, levers, pickers — while `DsPillShape.tag`
(`radii.xs`, 4) marks *informational* read-outs, so a fact can never be
mistaken for a button. The task-detail metadata summary is the reference
consumer of the tag shape.

The variants carry the rest of the grammar, one meaning each:

| Shape / variant | Means | Example |
|---|---|---|
| `tag` · `filled`, bordered | a set fact that edits in place | a check-in composer's *Call*, *Now · 14:05* |
| `tag` · `tinted` | a state, in its own colour, always with a glyph | *5 days overdue*, a sentiment |
| `muted` (dashed) | an empty slot — a value not set yet — or the one lever of a lane | *Duration*, *How did it feel?* |
| `pill` | a choice or a filter | the cadence choice, timeline filters |

A dashed pill is never an action unrelated to the facts beside it: an edit
command lives in the page's menu instead (the check-in page's *Edit
check-in*). Where facts are read rather than set — a saved check-in's page —
they are words with their glyphs, not tags at all
(`CheckInMetaSummaryLine(readOut: true)`); each still opens its picker on a tap.

`DesignSystemChip` is the canonical interactive filter token. Its `selected`
flag owns both the activated surface and selected semantics; feature code does
not repaint selected chips with local status colours. A count or status that
travels with the filter uses the chip's trailing slot with a `DsPill`. When the
chip's semantic label already includes that value, the pill is excluded from
semantics so a screen reader announces the count once. The opt-in `outlined`
treatment keeps idle filters transparent with a decorative border; selection
uses the same activated surface and an interactive border. Hover and press
retain the shared state palette.

Visible control size and interaction size are separate contracts.
`MaterialTapTargetSize.padded` gives `DesignSystemButton` a 48dp interaction
shell while leaving its token-derived pill unchanged and centred inside it.
Adoption is deliberately opt-in: use it only where the parent already owns that
height, so accessibility does not silently make a compact list or action bar
airier. The default remains `shrinkWrap`.

`DesignSystemModalActionBar` is an actual-fit footer in **both** layouts: it
measures the rendered actions and keeps one row only while they genuinely fit,
rather than comparing the available width against a breakpoint. A width
threshold cannot see a long translation, so the German and Romanian catalogs
could satisfy it and still overflow the row — and with `dominantPrimary`, whose
primary took whatever width was left, that left the confirm action at zero
width.

The two layouts differ only in how the primary is sized. `compactPrimary` keeps
the primary at its intrinsic width, so spare width opens up between the groups.
`dominantPrimary` gives the primary the width the secondaries leave, separated
by the wider `spacing.step5` gutter, and stretches it full width once the groups
wrap. Either way the secondary group stays on the leading edge, the primary on
the trailing edge, and each action is bounded by the footer width, so an
unusually long translation ellipsizes instead of producing render overflow.

The measurement is a dry layout at unbounded width, not `getMaxIntrinsicWidth`.
Two things make the intrinsic query wrong here: a `fullWidth` primary centres
its content, so laying it out against loose constraints reports the width it was
offered rather than the width it needs; and `RenderWrap` omits its own `spacing`
from its intrinsic width, which under-measures a multi-action secondary group
and lets the primary encroach on the gutter.

`DesignSystemFilterActionBar` is the footer every filter modal commits with:
`DesignSystemModalActionBar` in glass and `compactPrimary`, Clear as the leading
secondary, Apply as the trailing primary carrying the confirm glyph, and an
`extraSecondary` slot between them for the task filter's Save. A `null` handler
disables its button rather than hiding it, so a Clear with nothing to clear
stays where the hand expects it. Its `stickyClearance` is the scroll allowance
a scrolling overview reserves under its last control when the bar floats — the
bar's height on a bottom sheet, more once large text stacks the bar, less in a
dialog — which is why no filter modal computes that inset itself. A sheet short
enough to show everything at once (the linked-entries filter) lays the bar in
flow under its last control instead, so nothing is reserved and no dead space
sits above the footer. The task list, projects and linked-entries filters all
commit through it, and the close button on each is a plain close that discards
the draft; no modal commits through its close button.

`DesignSystemFilterToggleRow` paints no hover or press ink. Next to the choice
pills, whose hover *is* a token fill, a filled toggle row read as a selected
state rather than a pointer resting on it; the toggle's own animation is the
feedback, and the keyboard focus ring is the only decoration the row draws.

The compact `DesignSystemCheckbox` is a 24dp control with no outer inset. A
feature that needs a mobile-sized option target should not pad seven independent
checkboxes into a loose stack; it should use
`DesignSystemSelectionRow.multiSelect`. That component owns the full-row target
and keeps labels on the left and checkboxes on the right. The checkbox is the
row's only selected state: a multi-select row wears no selected band and no
hover fill, so a ticked row never looks heavier than the box that says it is
ticked. Keyboard focus still draws its border, and checked semantics and the
full-row action are unchanged. `showSelectedBackground` applies to
single-select rows only.

A selection row that needs a second command — opening the entity a picker row
stands for — takes it as `secondaryAction`, never as an interactive widget in
`trailing`. The row excludes its visual subtree from semantics, so a button
inside it would be unreachable by assistive tech, and a small glyph squeezed in
after the trailing marker reads as a stray mark rather than a control. The row
keeps the pick across its content and puts a full-height, 48dp-wide button at
its trailing edge carrying `LottiIcons.openPage` (an up-right arrow) — not the
navigation chevron, which steps deeper into the same flow, and not
`openExternal`, which leaves the app. The row stays one surface: its hover fill
and selected band are painted once, by the split row itself, under the full
width including the button, and no rule separates the two — a hairline would
bisect the band that says "this is one row". The button adds its own circular
hover and pressed ink on top, so it still reads as a target within the row; a
tap on it never reaches the row's. It is its own button node named by the
action's label (which names the entity, "Open Garden"), and a disabled row
disables it. `PickerItem.action` passes it through `EntityPickerSheet`.

`showSelectedMarker: false` (also on `EntityPickerSheet`) drops a single-select
row's check where the selected band alone is the selected state and the rows
carry trailing metadata: a check would push the selected row's status chip out
of line with every other row's. Selection semantics are unaffected. The project
picker sets it, with or without its open segments.

`ResizableDivider.layoutWidth` exposes its reserved row width for fit
calculations; its wider pointer hit target overflows without consuming space.
`ResizableDivider.reverse` controls a pane on the divider's right: dragging or
pressing Left grows that pane, while the semantic Increase action always grows
the announced width. Pointer direction and value direction are separate.
`ResizableDivider.axis` is `Axis.horizontal` between columns; `Axis.vertical`
splits rows for a finger — a band `hitTargetWidth` tall that it really lays
out (the overflowing target would be the 3 px it occupies, since a widget is
only hit-tested inside its own size), a `spacing.step8` grip at its centre,
the row-resize cursor and Up/Down from the keyboard.

The same rule applies to structural and operational surfaces:
`DesignSystemProgressBar` owns determinate progress and its visible value,
`DesignSystemSectionCard` owns grouped page content, and
`DesignSystemTextInput` owns editable settings fields. Its default rounded
shell uses `background.level01`; inside a modal sheet a field passes
`filled: false`, so the sheet's raised `background.level02` shows through
and the hairline alone frames it rather than punching a darker well into
the sheet. `shape: pill` uses `surface.enabled` and
`radii.badgesPills` for conversation composers. The hairline itself is
`designSystemFieldBorderColor` — error, then focus (the accent, 2 px), then
hover, then a faint high-emphasis ink at rest — which multi-line fields that
draw their own frame (the check-in narrative field) share. A value that is picked rather than typed — a category, a date — is a
`DesignSystemPickerField`: the text input's label tier over a box of the same
radius, field height, fill and hairline, holding an optional leading mark, the
value (or its placeholder in the hint ink) and a trailing chevron, so an
editor stays one column of one field silhouette. `emphasizeTrailingIcon` gives
the actionable suffix the interactive fill, preserving its tooltip, enabled
state, and button semantics. Placeholder hints remain a single ellipsized line
inside the field, including at enlarged text scales; their full accessible label
remains on the editable node. The sync maintenance
progress views, statistics page, and this-device profile are canonical
adopters: feature code supplies state and copy, while these components supply
the visual and semantic grammar. A progress header gives its label and trailing
value bounded shares of a narrow row; either may ellipsize visually, while the
bar's semantics retain the complete label and value. `DesignSystemListItem`
remains an interactive row; rendering a read-only value with no callback puts
it into its disabled treatment, so static metadata should use token-styled text
instead. Its leading and trailing glyph slots and its text block share **one**
vertical axis — all three centre on the row — so a single-line row beside a
taller reserved rail keeps its label level with the glyphs flanking it, and a
two-line row anchors both rails to the whole text block rather than to the
title's first line.

**`DesignSystemSectionCard` fixes its own fill** to `background.level02`, which
is what makes it a *surface* rather than a container. A card whose fill carries
meaning therefore cannot adopt it. `matrix_stats/metrics_grid.dart` is the
worked example: each `MetricTile` tints itself by outcome — conflicts, drops,
routine throughput — and moving it onto the section card would flatten that
three-tone scale to one neutral. It stays a token-styled `Container`, taking
`radii.m` and `decorative.level02` by hand. Reach for the section card when the
grouping is structural; keep a container when the fill is information.

**A section card that carries a state says it on its leading edge**, not in
its fill: `accentColor` draws a rail `spacing.step2` wide down the card's
leading side (the right one in a right-to-left layout), clipped to the
rounded corners, over the padding rather than beside it — a marked card lays
its content out exactly as an unmarked one, so a stack of cards with and
without a state keeps one text rail. The rail ignores pointers, so a tappable
card is tappable on it. No surface passes it at present: the Goals list's
per-goal Today cards, its first adopter, became rows of grouped cards.

The rail is `DsLeadingBand`, one geometry for any card that wants a band: it
does not clip, so it goes inside the card's own clip, and a null colour draws
none while keeping the child's place in the tree. The second adopter is the
goal page's AI summary, which wears the goal's status in the same
`unifiedGoalStatusColor` as its card in the list. The band always says a
state; it is never the agent's violet, and it is not part of the shared AI
chrome — every other AI card keeps its outline alone.

**A list page's header is a `DsPageHeaderBand` above the scroll view**, not
the first thing in it: the title and its controls inside the page's `step5`
gutter and its content column (`maxContentWidth`, centred), then a
`DesignSystemDivider` across the whole pane. The header stays put while the
list moves and the hairline is the edge the list passes under — the seat the
Tasks tab's title row ends in. The band has no fill: it sits on the page, and
nothing scrolls behind it. `UnifiedGoalsPage` is the adopter.

**A section card's title sits `step4` under its top edge**, whatever sits
beside it. A title row with no controls is the title under `step4` of
padding; one carrying a button or menu is `DesignSystemSectionCard.titleRowHeight`
tall — the title's `subtitle2` line with `step4` above and below — with its
controls centred on that line and capped at that height. The line is measured
at the reader's text scale, and a title that can wrap (the To-dos title while
it is edited) takes the height as a floor, so a row grows rather than crops. Centring the title
in a row as tall as its controls instead put it 8pt lower beside a 36pt
button and 14pt lower beside a 48pt menu, so the To-dos, linked-tasks and
pull-request cards on a task each headed at a different depth.

**A short list read as one thing is a `DsRowsCard`**: its rows on one
borderless `background.level02` card at `radii.l`, a `DesignSystemDivider`
between each two and none outside. The card is a `Material`, so a row's ink
(a tap, an editable title) paints on the card rather than on whatever lies
behind its opaque fill, and it clips, so that ink and any full-bleed edge
marker stop at the rounded corners. Each row travels with the divider
above it under the row's own key, so a keyed row inserted or removed above
another keeps that row's state instead of rebuilding it as whatever now sits
in its slot — the stay-while-reload rule, kept by the card rather than by
each caller. The companion's lists of tasks (`FrontTaskList`,
`FrontClosedTaskList`) are its first adopters. See
[design tokens and theming](tokens-and-theming.md) for why the tint could not
be expressed as a `colorScheme.*Container` either.

`DesignSystemToast` clips its background, countdown bar, and leading tone
gradient to one token-derived rounded outline, then paints the border in the
foreground. The order is part of the component contract: both tone layers reach
the interior edge of the curve, but neither can overpaint the outline and create
a doubled or discontinuous corner.

`DesignSystemContextMenu` follows the same single-outline rule. An optional
quiet header can name the concrete date or object being acted on, and item
identity, selected, toggle (`checked`) and group (`startsGroup`) semantics
travel with each row. The rows carry no outer inset: the hover and press ink is
painted by an inner Material and clipped by the menu outline, so the first and
last rows reach the rounded top and bottom edges instead of leaving an
unhighlighted strip inside the border. There is no padded variant to opt into —
a padded menu is exactly the defect a pull request row's menu once shipped.

Every ⋯/⋮ menu and every dropdown picker is this surface, under one of two
hosts. A page's or a row's overflow menu opens through `AgentSurfaceMenuButton`
(`lib/features/agents/ui/agent_surface_menu.dart`), raised over the shared
modal scrim — features ranked below `agents` cannot import it and use the anchor
instead; `showAgentSurfaceMenu` is its imperative form, which the agent list's
Group by and Sort pickers await. A picker that opens under its own label — the
Insights period unit, the knowledge-graph density, a chart's aggregation —
opens through `DesignSystemContextMenuAnchor`, with `fitContent` so a short
list does not take the default width, and the current choice as its one
`isSelected` row. The anchor re-wraps each item to close before it fires, and
carries every item field across, groups and toggles included.

**Pickable rows climb one primary ladder.** A context-menu row and a
single-select `DesignSystemSelectionRow` — the task, project and event status
pickers and every other single-select modal — hover in
`DesignSystemListPalette.hoverFill` (`interactive.enabled` at
`SurfaceAlphas.tint`, 8 %), wear `surface.selected` (about 16 %) when selected,
and press in `DesignSystemListPalette.pressedFill` (`surface.active`, about
24 %), all in the primary hue, with no splash. The order is the contract — hover
under selected, pressed over it — and `design_system_list_palette_test.dart`
holds it in both themes. Keyboard focus on a menu row, which has no outline,
takes the stronger neutral `surface.focusPressed` so it never reads as a mere
hover. A plain `DesignSystemListItem` keeps the neutral
`surface.hover` / `surface.focusPressed`: a navigation row is not a choice.

`DesignSystemContextMenuAnchor` opens that surface beneath a caller-built
trigger, whose `toggle` is the ordinary way in. A trigger that must open the
menu where the pointer is — a right-click, or a long press on a touch screen,
over an image in a pull request description — passes its own `MenuController`
as `controller` and calls `open(position:)` on it with the offset within the
trigger; the toggle keeps working on the same controller, and the anchor owns
one of its own when none is given. Every anchored menu keeps the page's
`spacing.step5` gutter from the screen's trailing edge — an invisible end inset
on the panel that pushes back a menu that would otherwise sit flush against
it. `consumeOutsideTap` makes the tap that closes the menu stop there, for a
menu opened over the very buttons that would act on it.

`DesignSystemPopoverAnchor` (`components/popovers/`) is the same anchored
overlay — `MenuAnchor` beneath a caller-built trigger, dismissed by an outside
tap or the trigger — but hosts a widget instead of menu rows, on
`DesignSystemPopoverSurface`: the context menu's `background.level01` fill,
`radii.s` corners and `DsShadows.floatingSurface`, at the menu's default width
unless widened. It is how a desktop control opens in place what a phone opens
as a sheet; the project task list's "Sort and group" panel is the adopter. The
content decides when it is done — nothing inside closes the popover — so a
picker that applies on tap stays open for the next pick. A scrollable inside
it must not claim the page's primary scroll controller.

`DesignSystemSwipeActionBackground` (`components/lists/`) is the band a
`Dismissible` reveals behind a row while it is dragged: a fill with the
action's glyph and name at the edge the row moves away from, so a swipe always
says what letting go will do. Callers pass fill and ink together, chosen once
per surface — the habit row drags over its completion colours with
high-emphasis text, a project next step over the AI card's accent wash with
the accent ink. The pattern it serves never removes the row: `confirmDismiss`
fires the action and returns `false`, and the row snaps back to show its
new state.

`DesignSystemSwipeActions` (same directory) is that pattern as one wrapper.
A row hands it a `DesignSystemSwipeAction` per direction — palette, glyph,
label, callback — and it owns everything else: the `Dismissible`, the
direction derived from which sides were wired, the shared threshold, the clip
to the row's radius, and the `confirmDismiss` that always returns `false`.
Give it neither direction and it returns the child untouched, which is how a
decided or disabled row opts out without swallowing drag gestures. It also
absorbs a `Dismissible` sharp edge: a secondary background is rejected without
a primary one, so a one-direction row hands the same band to both slots and
lets `direction` keep the unused one out of reach. The project AI card's next
steps and proposal rows are the adopters, which is what makes the same drag
mean the same thing there as on a task page.

`DesignSystemFloatingActionButton` is circular and icon-only by default and
takes its `semanticLabel` for assistive technology. Passing a `label` extends
it into a worded pill: same height, same token background and radius, growing
only sideways, with the visible word excluded from semantics so the action is
announced once. Word it where the surface creates one specific kind of thing
and the bare `+` would not say which — the tasks list is the adopter.

## The full-screen wait: `LottiLoader`

[`LottiLoader`](../../../lib/features/design_system/components/spinners/lotti_loader.dart)
is for the rare wait that takes the whole screen: the demo world's progress
page and the splash of a profile switch or a restore. Waits inside a surface
keep `DesignSystemSpinner`. It shows the app icon drawing itself or a melting
clock, picked at random per wait.

- **One wait, one drawing.** A loader mounted within `LottiLoader.handover` of
  another carries on with its drawing at the same moment. That state is static,
  because a profile switch replaces the tree and resets getIt.
- **Nothing to load.** Both are plain paths, without an asset or a fragment
  program. The clock melts by moving the points of its lines before they are
  drawn.
- **It needs no theme.** The splash has none, so it passes the tokens that
  `ProfileSwitchChrome` carried over.
- **A stalled UI thread holds the drawing** for that moment instead of making
  it jump: one frame never advances it by more than 50 ms.

## Beside the button tier: `DesignSystemIconAction`

A glyph-only control for card headers and panel corners — the sync statistics
and backfill refresh controls are the reference uses. It carries no label and
no variant, so it cannot read as a surface's primary action; where a
caption-tier *labelled* row is wanted, use `DesignSystemInlineAction` below
instead.

**Reduced motion is honoured at the component.** `DesignSystemSpinner` and
`DesignSystemSkeleton` read `MediaQuery.disableAnimationsOf` in
`didChangeDependencies` and stop their repeating controller under it, so
every call site inherits the setting rather than each host remembering to
guard its own `repeat()`. `LottiLoader` does the same and holds a still frame.

**Its busy state is the reason it is a component.** The spinner it swaps in is
the same dimension as the glyph it replaces, so the control does not resize
under the pointer that just pressed it. `isBusy` also makes it **inert**, the
way `DesignSystemButton` treats `isLoading`: the only action a busy refresh
button could re-trigger is the refresh already in flight, so a caller must not
have to remember to null `onPressed` as well to avoid a duplicate submit. It was promoted out of
`backfill_settings_page.dart`, where it sat as a private-by-convention
`IconActionButton` — a design-system control declared in a feature page. The
second surface that needed it, `matrix_stats/diagnostics_panel.dart`, had
reached for a Material `IconButton` instead, so the two refresh controls on
neighbouring sync screens had drifted to different ergonomics. That divergence
is what the promotion fixes, not an import graph: `backfill_settings_stats.dart`
still imports the page, for `SurfaceCard`.

**A glyph-only control cannot let its visual size be its target.** A labelled
button borrows hit area from its text; this one has none, so the pointer target
is pinned to `TapTargets.minimum` with the glyph centred inside it — the same
`ConstrainedBox`/`Center` pair `DesignSystemButton` uses for
`MaterialTapTargetSize.padded`, except here it is not optional. Its predecessor
in the diagnostics panel was a Material `IconButton`, which supplied that floor
for free; a compact replacement that did not would have been a silent
regression to a 16dp target.

That floor is a **layout** commitment, not just a hit-test one: the control
occupies 48×48, where the `IconActionButton` it replaces occupied 24×24
(`IconSizes.s` plus `spacing.step2` a side). On the sync statistics card the
header row has no other child that tall, so the row grows to 48 and the card
with it. This is the one deliberate exception to the guidance on
`TapTargets.minimum` in `sizing_tokens.dart`, which otherwise asks components to
take the floor only where the containing layout already owns a 48-high slot —
a glyph-only control has no label to borrow from, so for it there is no compact
option that is also reachable. Put it in card headers and panel corners, which
can absorb the height; do not put it in a dense list row.

**The tooltip is also the semantic label**, published on one explicit
`Semantics(button: true)` node with the visual subtree under `ExcludeSemantics`.
Both the tooltip and the spinner otherwise annotate themselves, so the control
would announce the same words two or three times over and never say `button` —
and while busy, when the glyph is gone, that node's label is the only remaining
statement of which action is running.

## The running clock: `DesignSystemTimerPill`

[`design_system_timer_pill.dart`](../../../lib/features/design_system/components/buttons/design_system_timer_pill.dart)
is the app's one control for a clock that runs: idle it is the accent pill
with a glyph and its action's name, running it turns the alert red with a
white stop square in an inset circle and the elapsed time beside it. A
task's *Track time* and the voice recorder's Stop are this one element — it
was promoted out of the task action bar when the recorder needed the same
control, so the two cannot drift into two looks for one meaning.

**One formatter, one width.** Its time is written by
[`formatElapsed`](../../../lib/utils/entry_tools.dart) — `mm:ss`, `hh:mm:ss`
past the hour — the formatter every elapsed time in the app uses (a saved
take's length in the journal card, the entry header and the check-in
composer; playback positions), so a take reads the same live and saved. It
is set in tabular figures, and the
pill's width is held to its idle layout around `widthLabel` — the idle
action's name, so it never shrinks when it starts, or
`elapsedWidthTemplate` (`00:00`), so it never grows as the minutes tick and
nothing beside it shifts.

**Running, the circle sits concentric in the round end**: its inset is
`(step9 - step7) / 2`, the same from the edge as from the top and bottom,
and the time is centred in the rest.

**Two taps or one.** The body and the stop circle are separate tap zones —
the task bar opens the running entry from the body and stops from the
circle, each its own button by name. A host where both stop (the recorder)
leaves `stopSemanticLabel` null, and the circle becomes part of the one
button rather than a second one.

## Below the button tier: `DesignSystemInlineAction`

A caption-tier tappable row for metadata contexts — "skip this one", "change
this setting" — where even a `dense` button would read as the surface's primary
action. It reads as a control through its glyph, its ink and the shared hover
fill; **it never decorates its label**, so a band cannot end up with three
different dialects for "this is tappable".

Three behaviours are the reason it exists as a component rather than as an
open-coded `Material`/`InkWell` per call site:

- **The ink hugs its content.** It wraps *itself* in an `Align`, because a
  stretching parent hands children a *tight* width under which
  `MainAxisSize.min` is silently a no-op — and the hover layer then runs the
  width of whatever column it happens to sit in. **Everything that describes
  the control lives on the shrink-wrapped side of that `Align`**: the `Align`
  itself still occupies the full offered width, so a `Tooltip` or `Semantics`
  wrapped *around* it fires over blank space and puts the focus rectangle
  where taps do nothing.
- **The tooltip never enters semantics.** `semanticsLabel` is the whole
  announcement; a tooltip publishes its message on the same node, so keeping
  both makes a screen reader read the action twice — literally so wherever a
  caller passes one string as both.
- **The inset lives inside the ink**, so the rounded corners cannot clip the
  leading glyph.
- **`ExcludeSemantics` sits *below* the `InkWell`, never above it.** Excluding
  above drops the ink's own node and with it the tap and focus actions, leaving
  a control that announces as a button but cannot be activated by assistive
  tech. Both open-coded predecessors had this bug.

Disabled means `onTap: null` and the row still renders: a control that vanishes
when unavailable is worse than one that explains itself.

Destructive **secondary and tertiary** button labels use the stronger error
*interaction* tokens rather than the filled-action default red, keeping small
danger labels at AA on light and dark hosts. Their pressed state uses the
high-emphasis content token, **because the dark pressed surface cannot retain
4.5:1 with the available error palette**. The filled danger button keeps the
default error token as its surface.

**`constructiveOutlined`** is the outlined grammar carrying the interactive
accent on both border and label — for a demoted-but-*positive* action beside
a danger primary, where the neutral outlined treatment reads as Cancel
("Verify" next to "Remove" must still look like a good idea).

**`quiet`** is text-only in the neutral medium-emphasis ink — an exit or a
dismissal beside a primary, which must never out-shout it, not even a held
one. `tertiary` carries the interactive accent and reads as a way forward;
Cancel is not one, and a teal Cancel beside a disabled Save was the brightest
thing in the check-in composer's bar until this variant existed.

## Quieter than any tier: `DsQuietInk`

Some targets must not look like buttons at all — breadcrumb crumbs, card-title
disclosure rows, text links, glyph buttons whose visible form is a small disc
inside a larger hit area, and enlarged pointer targets around a switch. On
those, Material's default `InkWell` overlay paints a rectangle around content
that never advertised a boundary: a **phantom button** that appears on hover
and vanishes on exit. `DsQuietInk` is the tap wrapper for that class of
target. It silences every Material overlay (hover, focus, splash, highlight —
the same silence `DesignSystemButton`'s InkWell applies) and instead hands its
`builder` a `highlighted` flag, true on hover, keyboard focus, or while
pressed, so the content answers with a **token-level shift of its own ink** —
a chevron or label stepping up one emphasis tier, a disc border firming a
step. Folding focus into the flag is load-bearing: with `focusColor`
transparent, the builder's ink shift is the only visible cue keyboard users
get. Folding the press in restores tap feedback on touch, where the removed
splash used to carry it. A builder that deliberately shows *nothing* on hover
— a whole-card doorway, a data cell whose hover answer is a tooltip — opts
into `focusRing: true` instead: an interactive-ink outline drawn only while
the target holds keyboard focus, never on hover or press, so Tab still lands
somewhere visible while the pointer experience stays exactly as quiet as the
builder made it. With no tap or long-press handler it renders the
builder's rest state with no `Material`/`InkWell` at all. It adds no
semantics beyond the ink's tap action — callers keep their own `Semantics`
wrappers, and the pointer-only enlarged-target flags
(`excludeFromSemantics`, `canRequestFocus: false`) pass through.

This is a different contract from `DesignSystemInlineAction`, which *is* a
control that reads as one and keeps the shared hover fill. Reach for
`DsQuietInk` only when a hover fill would manufacture a button shape the
resting design deliberately does not have.

`DesignSystemIconAction` takes an optional `tone` — the glyph's ink while
live, the error ink for a destructive delete — and always drops to the
low-emphasis step when disabled. `PlainCardHeader` heads a card that sits where
an agent's card will be but is not one yet: a neutral badge tile with a
medium-emphasis glyph, never the accent it would otherwise disclaim.
`DesignSystemModalActionBar`'s stacked layout (above `TextScales.large`)
leads with the primary and centres the secondaries beneath it: a stacked
bar must never put its exit above its one filled action.

`DesignSystemSpinner`'s stroke is keyed on its size when not given —
`BorderWidths.emphasis` for a glyph-sized spinner, the wide default for the
standalone one — so no call site reaches for a spacing step as a stroke;
`DesignSystemTextInput`'s rounded shell is `radii.l`, the narrative field's
own radius.

`DesignSystemInlineCallout` also takes an optional `title` (subtitle above
the message) and `actions` (buttons in a trailing-aligned wrap under the
text, quietest first so the filled one sits on the rail every primary
shares) and `announce`, which merges the title and message into one live
node so a callout that arrives to report a failure is read once, whole —
the shape the check-in composer's failure cards wear, so a failure reads as
one system's callout rather than a bespoke box.

## One line that sheds words, not letters: `DsTieredText`

`DsTieredText`
([captions/ds_tiered_text.dart](../../../lib/features/design_system/components/captions/ds_tiered_text.dart))
takes a ladder of wordings, widest first, and renders the widest that fits
its width on one line — `with Pip · last spoke Sat 1 Aug` → `with Pip`,
`Qwen 3.5 Plus · Alibaba · via Melious.ai` → `Qwen 3.5 Plus`. Structured
captions shed a whole segment and stay legible where an ellipsis would eat
the one fact the line exists for. Only the narrowest tier may take
`maxLines` (default one) before it ellipsizes, as the honest end of the
ladder; every other tier is one line or not chosen. The rendered `Text`
carries `semanticsLabel` — the full first tier unless given — so assistive
technology hears what the screen shortened. A wording shaped `state ·
detail` can wear two inks: with `tailStyle` set, everything from the first
`tailSeparator` (`· ` by default) on takes that style, so a status line
keeps its alert colour on the state word and its age in the meta ink; the
widget is then a `Text.rich`, and a test reads the chosen wording through
its span. Hosts: the check-in composer header, the briefing card's status
line, and the agent identity region's model route and attribution rows.

## Things through time: `DesignSystemTimelineRow`

`DesignSystemTimelineRow`
([timeline/design_system_timeline_row.dart](../../../lib/features/design_system/components/timeline/design_system_timeline_row.dart))
is one row of a timeline where rows of different kinds share one grammar:
calls, notes, voice notes, photos, tasks, meetings, agent suggestions. The
person page is the first host (ADR 0138); a goal's check-in rail is the
second, so a goal's check-ins and a person's read as one kind of history.

**Anatomy.**

- A leading `DesignSystemTimelineTile`: a `ControlSizes.iconChipCompact`
  circle carrying one glyph, compact because the tile marks the row rather
  than carries it.
- A hairline rail in `decorative.level01`, running from below the tile to
  the bottom of the row. The rail is what makes stacked rows read as one line
  through time.
- A meta line, centred on the tile, usually a `DsTieredText`.
- Optional body and footer slots, and a trailing slot aligned with the meta
  line.

**Layout and shells.**

- Rows carry no card and no divider of their own: the card is the run's.
- `last` ends the rail at the end of a section.
- A run of rows — a goal's day, a person's section — sits in a card of the
  task page's section material, headed by `DesignSystemTimelineCardHeader`
  (the title on one line, never wrapped, an optional count under it, a
  hairline, a semantics header). A lazy list that builds one row at a time
  draws that card a slice per row (`DesignSystemTimelineCardSlice`), the
  rounded top on the heading and the rounded bottom on the run's last row,
  with the hairline in front of a row's hover fill.

**One colour of its own.** A kind is told by its glyph, never by a colour.
Every tile wears the neutral `background.level03` fill with
`text.mediumEmphasis` ink. The single exception is the `agent` tone, which
wears the AI card's background, border and accent, so that what the agent
wrote or suggests is never mistaken for what the user did.

**Accessibility at construction.**

- `semanticsLabel` is asserted non-blank, and the row speaks as that one
  sentence: its tile and meta line — what the sentence already says — are
  excluded from semantics. The body and footer are not: the words in them,
  and the actions a row carries there (*Play audio*, *Retry*, *Show more*),
  stay reachable by a screen reader.
- With `onTap` the row is a button with tap and long-press actions, and
  hover and focus use `GroupedCardRowSurface`'s fill.
- The trailing slot keeps its own semantics, because a suggestion's ✓ and ✕
  are real controls.

## The floating readout: `DsTooltip`

The design system's tooltip surface
(`components/tooltips/ds_tooltip.dart`), replacing the stock Material grey
slab wherever a hover needs to *say* something. It wraps Flutter's `Tooltip`
— positioning, trigger gestures and semantics stay the framework's — and owns
only the surface and the type: the context menu's floating-surface language
(`background.level01` fill, `decorative.level01` hairline, the shared
`DsShadows.floatingSurface` elevation, `radii.s` corners) around caption type, plus a ~300 ms wait so a
cursor crossing a dense strip of targets does not strobe.

Two forms. A plain `message` renders one high-emphasis caption line. With
`title` set, the title names the subject (a date, an entity) in semibold
high-emphasis ink and the message describes it a step quieter underneath —
the shape a data readout wants. The goal page's day squares are the canonical
pairing with `DsQuietInk`: the cell paints **no** hover fill (its hit slot is
far larger than the square, so an overlay bulged a phantom button around the
data), and hover answers with `DsTooltip(title: day, message: outcome)`
instead — the pointer asks, the surface names the day and what happened on
it, and the data's own ink never changes.

## In a dense row instead: `DesignSystemContactRow`

The support footer both navigation surfaces close with — four equal,
glyph-only external destinations. Email comes first, followed by
the Manual, GitHub and Discord. The envelope is intentionally no longer a
labelled or otherwise privileged affordance: all four actions take the same
target, icon theme, hover treatment, tooltip and semantic construction. The
desktop sidebar pins the group beneath Settings, and the mobile drawer — the
same sidebar — carries it in the same `footerBand`. See [navigation](../../architecture/navigation.md) for why nothing in
it is an app destination.

**Its glyphs are deliberately not `DesignSystemIconAction`, and folding the two
together would break the row.** That control pins its target to
`TapTargets.minimum` and treats the resulting 48×48 as a layout commitment for
card headers and panel corners — it says in as many words not to put it in a
dense row. This *is* a dense row, in the narrowest column the app has. It takes
`TapTargets.compact` instead — the 44 px platform guidance for touch, four of
which still fit the rail.

**The four controls move as one trailing group.** One `Align.centerRight` owns
the placement, and one `Row(mainAxisSize: min)` owns the uninterrupted action
order. Four 44 px targets need 176 px; even the 200 px minimum sidebar leaves
184 px inside the band's `spacing.step3` inset, so the group stays on one line
without depending on label length or text scale. The component test pins that
budget and verifies every target has the same square geometry.

**There is no rule above the group, and that is why the band is full-bleed at
all.** A divider once ran edge to edge here; it gave the quietest controls
either surface has the weight of a section boundary, announcing a separation
between Settings and four external links that neither surface actually has.
What remains of the band's full width is the `step3` inset above: a
`step5`-gutter row cannot hold the group at the 200 px minimum, so the slot
hands the band the whole rail and lets it choose its own, narrower inset. The
vertical separation is now the band's own leading gap, not a line.

Two contracts beyond the sizing:

- **The glyph is a `Widget`, not an `IconData`.** Material Design Icons has no
  Discord mark and has deprecated its GitHub one, so two of the four travel as
  bundled monochrome vector assets. The row installs one `IconTheme` and all
  four actions read size and colour from it, which is what lets an `SvgPicture`
  tint itself to match the font icons beside it — and why a glyph must resolve
  the theme in its **own** `build`, below where the row installs it.
- **The footer band is always the desktop sidebar's final child.** Status stays
  in destination trailing slots rather than adding a second footer row, so the
  contact band never moves or leaves a conditional hole.

Its `ExcludeSemantics` sits **above** the `InkWell`, which is the shape
`DesignSystemInlineAction` above warns against — safe here for the same reason
it is safe in `DesignSystemIconAction`: the outer `Semantics` republishes
`onTap`, so the node it exposes is still activatable. That is the condition,
not an exception to the rule. A test drives each glyph through
`SemanticsAction.tap` rather than trusting it.

# Status without an alert: the neutral badge tone

`DesignSystemBadgeTone.neutral` is hueless — grey stroke, metadata ink, no
fill on the outlined shape. It exists so a quiet status ("Unverified, no keys
yet") cannot borrow the *identity* grammar of the secondary outlined chip or
an alert tone it has not earned; the sync device roster's "This device" and
keyless "Unverified" chips are the canonical pair that must not match.

**A queue depth is not a status, and no longer dresses as one.**
`SyncQueueCounts` once used this tone as two outlined neutral pills; it now
renders plain `typography.styles.others.caption` text at
`colors.text.lowEmphasis`, with no shell at all. `↓ count` identifies incoming
work from `inboundQueueDepthProvider`; `↑ count` identifies outgoing work from
`outboxPendingCountProvider`. Each direction disappears independently at zero,
and the whole trailing group disappears while sync is disabled.

The distinction the badge shape carries is *"there is a state here worth
naming"* — "Unverified", "This device". A sync queue names nothing: it is
ambient, self-resolving, and not actionable, so an outline gave it a boundary
and a claim on attention it had not earned beside the row's actual navigation.
What survived the shell is the part that was never decoration:

- **The counts are shaped as counts** — `numericBadgeFontFeatures` directly,
  rather than the badge's `numeric: true` opt-in — so a 9 → 10 → 99 transition
  does not re-width the row on every sync tick.
- **The arrow binds to its digits** with `syncQueueArrowGap`, a narrow no-break
  space. It is typographic rather than a spacing token deliberately: it scales
  with the glyphs, where a fixed gap tuned at 1.0× reads proportionally tighter
  as the user raises the text scale.
- **The two directions are separated by `spacing.step3`**, wider than the gap
  inside either. With the outlines gone that space is the only thing keeping
  the pair from reading as one run of glyphs.

See [the sidebar's Settings row](../../architecture/navigation.md#the-settings-row-and-its-counts)
for why the width these two occupy is a property of the row rather than of the
counts.

# Inline callouts

`DesignSystemInlineCallout` is the message grammar: a `background.level02`
surface with an alert-toned hairline border and leading glyph — something to
*read*, deliberately distinct from the hairline card sections use, so a band
cannot carry two dialects of "this is a surface". The tone rides border and
glyph (non-text, ≥ 3:1); the body text stays `text.highEmphasis`, because a
callout's message must never depend on an alert hue for its legibility.
Promoted from the sync feature, whose paused banner and add-device security
warning are the canonical uses.

**Actions sit straight under the message, with no spacer.** A callout's
buttons answer the words above them, and the buttons' own inset is the only
gap; any spacer on top reads as a second section and the callout as two
boxes in one frame. No call site adds a gap of its own, and buttons inside a
callout keep the default `shrinkWrap` tap target: a padded 48-high target
would put its invisible inset back above the row.
`design_system_inline_callout_test.dart` pins it.

# One field surface

`DesignSystemSearch` and `DesignSystemDropdown` are separate components that
routinely appear **stacked** — the link modal puts a relationship dropdown above a
task picker's search field; the AI settings header puts a dropdown under its
search bar — so their field shells are held to one treatment:

- **Fill:** `colors.surface.enabled`, an **elevation-aware translucent overlay**
  rather than an absolute background level. This is the load-bearing part: the
  overlay is theme-relative — white at 6% in dark, black at 6% in light — so the
  field lifts off a dark host and insets slightly into a light one. An opaque
  `background.level01` field on an elevated surface (every modal these appear in)
  is instead **a dark sunken hole in dark theme**. Two fields side by side must
  not react to the same sheet in opposite directions.
- **Border:** `colors.decorative.level01`, hairline.
- **Radius:** whichever the paired search size uses — `radii.l` for small,
  `radii.m` for medium. `DesignSystemDropdownSize` selects that, and **controls
  radius only**.

The dropdown keeps two deliberate differences: expanded, its border switches to
`colors.interactive.enabled`, because the search field has no focus treatment to
match and **dropping an open-state signal to win a cosmetic match would be a bad
trade**; and its *height* is content-driven, since it stacks a label above its
value where a search field holds one line.

That treatment is for a field **on a surface**. A search field that floats over
scrolling content — the task list's, at the foot of its pane — passes
`glass: true` instead: `DsGlassChipSurface` blurs the page behind it, the fill
is `dsGlassCardFill` and the outline `dsGlassChipBorder`, the same glass the
floating chips and cards wear. Radius and metrics are unchanged.

**The two drifted apart precisely because nothing enforced the match.** The
pairing is now pinned in `design_system_dropdown_test.dart`, which renders both in
one tree and asserts fill, border and radius agree — against each other *and*
against the tokens, so a change moving both in the same wrong direction still
fails.

# A field's box is its tap target, not its text

A bordered field surface reads as one control, so **every point inside the
border has to focus the input it frames** — the padding ring included, and
whatever space the input itself does not fill.

`DesignSystemTextInput` lays its `TextField` across the row, so only its padding
ring is inert. The measurement capture sheet's hero value input does not. It is
a centred `IntrinsicWidth` sized to the digits it holds, with the unit as an
adjacent suffix so "750 ml" reads as one measurement — which on a 402pt phone
left a 370pt-wide box whose middle **40pt** were the only part that answered a
tap. A pointer finds that strip and a physical keyboard makes the initial
autofocus enough, so desktop never showed the defect; a thumb finds the other
330pt, and the field looked focusable while being inert.

`_FieldShell` in `create_measurement_dialog.dart` therefore wraps its box in an
opaque `GestureDetector` that hands the tap to its focus node. Three details
carry the design, and the last two are the ones that bite:

- **The input keeps its own taps.** The box's recognizer loses the gesture arena
  to the input's, which is entered first as the deeper hit-test entry, so caret
  placement inside the text is untouched and needs no special case.
- **The box is inside the field's `TextFieldTapRegion`.** Without that
  declaration, the box is *outside* the text field as far as `TapRegion` is
  concerned, and on desktop and web a tap outside a text field drops its focus:
  the pointer-down would unfocus and the box would take focus straight back,
  churning the input connection on every tap this widget exists to answer.
- **Focus is asked for through `EditableTextState.requestKeyboard`, never
  `FocusNode.requestFocus`.** `requestKeyboard` covers both states — it focuses
  an unfocused field and re-opens the keyboard on a focused one, which matters
  because focus outlives the soft keyboard and a swipe-down leaves a field that
  is focused and unusable — and it marks the focus change as *internal*. That
  flag is load-bearing: on an external focus gain a single-line field selects
  all its text wherever `selectAllOnFocus` defaults to true (desktop and web),
  so the plain `requestFocus` would select the value that a tap two pixels
  further right merely puts a caret in.

The detector is `excludeFromSemantics: true`: the input already publishes its
label and its focus action, and a second, unlabelled tappable node is noise to a
screen reader. `create_measurement_dialog_test.dart` pins the lot — a sweep of
tap points across the box, caret placement on a direct tap, the keyboard
returning to a focused field, the desktop pair above under a macOS platform
override, and the semantics node enclosing each box.

# Shell-aware overlay spacing

The mobile navigation launcher is an **app-level overlay floating over the
bottom edge**, not a normal `Scaffold.bottomNavigationBar`. Any screen-level
FAB or status overlay hugging the bottom edge therefore needs explicit
clearance.

The launcher and its clearance contract live **outside this feature**, in
`lib/widgets/nav_bar/`. The DS widgetbook demonstrates the launcher;
[`design_system_bottom_navigation_bar_test.dart`](../../../test/widgets/nav_bar/design_system_bottom_navigation_bar_test.dart)
tests the clearance contract and its wrapper directly, and
[`beamer_app_test.dart`](../../../test/beamer/beamer_app_test.dart) exercises
their integration with the app shell, docked and slid away. The contract:

- `DesignSystemBottomNavigationBar.occupiedHeight(context)` defines how much
  vertical space the bottom stack consumes — the launcher including the
  bottom safe-area inset it absorbs, plus whatever of the activity island
  rises above it, published by the app shell (nothing for one capsule in the
  row). Zero in the desktop layout, and zero while the launcher has slid
  away — the island leaves with it.
- `DesignSystemBottomNavigationFabPadding` is the default wrapper for
  screen-level FABs that need to stay above that shell. **Feature pages should use
  the wrapper rather than inventing local bottom offsets.**
- Scroll surfaces that can reach the bottom edge leave the outer `SafeArea`'s
  bottom disabled and add `occupiedHeight(context)` to their tokenized footer
  padding; that height already includes the system inset, so the page must not
  consume it twice. Terminal routes with their own pinned bottom action instead
  ask the app shell to slide the bar away; project, goal, habit, people and
  settings route helpers keep that decision tied to router state rather than
  widget timing.
- `DesignSystemBottomNavigationOverlayHeight` is the shell's scope for the
  island's height and the launcher's docked state. Changing either notifies
  existing page/FAB consumers without rebuilding their navigation stacks.
- `MobileNavigationLauncher.barHeight(context)` owns launcher clearance, and is
  `chipHeight` plus one `spacing.step2` and the bottom inset (never less than
  `spacing.step6`). `chipHeight` is one `subtitle1` line — the larger of its
  font size scaled by the current text scaler times its line height, and the
  `lineHeight.subtitle1` token — inside symmetric `spacing.step4` padding, and
  never falls below `TapTargets.minimum`; it is the menu button's diameter.
  **Docking a page action does not change it** — both controls share that one
  height, and so does the round button the action
  collapses to — so a page's clearance never moves as it gains or loses its
  action. The chips are `DsGlassPill` / `DsGlassRoundButton`
  ([glass_action_bar.dart](../../../lib/features/design_system/components/glass_action_bar.dart)):
  no launcher-local fill, radius or alpha exists. Each chip wraps itself in
  `DsGlassChipSurface`
  ([glass_chip_surface.dart](../../../lib/features/design_system/components/glass_chip_surface.dart))
  — the floating-surface shadow, the clip, and for a translucent chip the
  `BackdropFilter` *inside* that clip, never around the row, so the
  transparent gap between chips stays unblurred. An opaque chip passes
  `blurred: false` and skips the filter it could not show through. The
  blur is the glass bars' `DesignSystemGlassStrip.blurSigma` unless a
  caller passes `blurSigma`: the companion's floating card takes the
  lighter `DsGlassChipSurface.cardBlurSigma` and `dsGlassCardFill`, so the
  conversation under it reads as frosted text rather than a flat panel.
- `MobileActivityIsland`
  ([mobile_activity_island.dart](../../../lib/beamer/chrome/mobile_activity_island.dart))
  sits in the launcher row's `centerBand` while a timer or a recording runs.
  Both at once share one capsule, a hairline between the halves; only when
  `MobileIslandLayout.resolve` finds no room for that does it pass
  `stacked`, and the two become capsules of their own, timer above
  recording at one shared width, `stackGap` (`spacing.step2`) apart. Every
  capsule wears the same `DsGlassChipSurface`, `dsGlassChipFill` and
  `dsGlassChipBorder` as the launcher chips — one glass dialect, not a
  third. `capsuleHeight` is `spacing.step8` at the default text size and,
  like `MobileNavigationLauncher.chipHeight`, grows with
  `MediaQuery.textScalerOf` (the scaled subtitle2 line inside `spacing.step2`
  of air, rounded up to the logical pixel) so large-text digits are never
  clipped. `dockedBottom` centres the lowest capsule on the row, so a stack
  grows upward; `heightAboveBar` is what of it rises above the bar, which
  the shell's overlay scope publishes. `width` measures the shared capsule,
  or the widest stacked one, on a fixed `00:00:00` — the elapsed digits sit
  in `subtitle2` with the tabular numeric features, so a ticking clock never
  changes it — and the shell hands it to the launcher as
  `reservedCenterWidth`. When the launcher's `centerFits` rejects even the
  stack, the island floats `floatGap` above the bar at full width instead.
  It shows only while the launcher is docked: a route with a sticky action
  bar, which slides the launcher away or unmounts it, never shows it.
  The ladder and the contract for *when* it shows are in
  [navigation](../../architecture/navigation.md#the-activity-island).
- `MobileNavigationLauncher.labelsFit(context, action)` decides whether a
  worded action keeps its word, budgeting the menu button's one `chipHeight`
  (the disc), `chipGap` and `DsGlassPill.intrinsicWidth` against
  `availableRowWidth` — the window less its safe-area insets, the
  `leadingGutter` (`spacing.step5`) before the menu button and the
  `trailingGutter` (`spacing.step3`) after the action. The pill
  measures itself — padding, glyph, gap and label at the current text scale —
  because a caller that restated that arithmetic would drift silently the day
  the pill's own padding changed. The page
  action is the half that gives: the menu button is already a disc, while a
  `+` beside a list still reads as "add". It is consulted
  only for a `MobileNavDockAction.worded` action — the two constructors carry
  the page's own decision about wording, the same one its floating button
  made, and a `.glyph` action is a `DsGlassRoundButton` at every width. A
  non-zero `reservedCenterWidth` (the activity island) and one more
  `chipGap` join the budget, so the word gives way before the island is
  squeezed; `centerBand(context)` is the stretch between the leading chips
  and the action, one `chipGap` clear of each, where the shell centres it.

`DsGlassRoundButton` has two further rules. **`DsGlassRoundButton.glyph` takes
a widget where the icon font has no matching mark** — the mobile launcher's
menu button, around the two-stroke
[`DsMenuGlyph`](../../../lib/features/design_system/components/navigation/ds_menu_glyph.dart),
is the case — and inks it through an `IconTheme` carrying `iconColor` and
`iconSize`, so a painted mark tints and sizes exactly as an `Icon` would and
the button's chrome is never restated for the sake of one glyph. **A solid
fill draws no edge at all.** A solid `backgroundColor` brings its own contrast
(the recording mic's alert fill), so neither the glass hairline nor an
`outlineColor` ring is drawn on it; the ring is a translucent button's way of
reading as a peer of the bar's primary, as the idle mic does — and as the
launcher's menu button does, wearing the accent as both ring and glyph ink.

# Accessibility is enforced at construction

Several components refuse to be built without accessible naming:

- `DesignSystemButton` asserts either `label` or `semanticsLabel`, merges its
  visible content into one button node, and puts the tap action on that node.
- `DesignSystemSplitButton` resolves explicit labels for primary and dropdown
  actions.
- `DesignSystemCheckbox` requires a visible label or a semantics label.
- `DesignSystemTooltipIcon` maps tooltip text into semantics by default.
- `DesignSystemContextMenuButton` always exposes a localized trigger name, using
  its tooltip when supplied and Material's "show menu" label otherwise.
- `DesignSystemTextInput` gives the editable node its persistent label plus helper
  or error text, **announces validation errors as live feedback**, requires a
  tooltip or semantic label for every actionable trailing icon, and **excludes
  decorative trailing icons** rather than announcing them as unavailable buttons.
- `DesignSystemSearch` names the editable node and exposes its clear affordance as
  a localized button rather than an unlabeled glyph.
- `DesignSystemTimeWheel` exposes hour, minute and AM/PM columns as **separate
  adjustable semantic controls**, including next/previous values.

Interactive cards that contain a checkbox plus repeated visible metadata expose
one explicit parent semantic node with the checked, enabled and tap states. Their
visual descendants are excluded from semantics, preventing the checkbox label,
visible title and capability badges from being announced as duplicate controls.

Navigation components publish disabled state explicitly: a destination with no
callback **remains discoverable**, but assistive technology announces it as
unavailable and it exposes no tap action. `SidebarMonthCalendar` exposes the month
as a heading and each day as one button labelled with its full localized date,
keeping selected, today and plan states distinct **so today is never falsely
announced as the selected date**.

**This is not universal policy machinery hidden somewhere central.** It is encoded
directly in component constructors and `Semantics` wrappers, which is better
because the rule stays close to the widget that can violate it.

`utils/disabled_overlay.dart` provides `withDisabledOpacity()`, a narrow utility
that keeps disabled treatment consistent without each widget re-implementing the
same opacity wrapper.

# One action modal, two sheets

The task detail page opens two menus: the `•••` header modal (entry actions)
and the sticky bar's "Add" sheet (create actions). They were built separately
and drifted — a centred title over a hairline bar and full-width dividers on
one, teal glyphs and two-line rows with no dividers on the other. Both now
compose the same three parts from
`components/action_modal/`:

| Part | What it fixes |
| --- | --- |
| `DsActionModal` | Presentation, header and body inset. Wolt's top-bar *layer* is off; the header rides the toolbar's **leading** slot, full width, carrying its own close (and an optional back). The close is `maybePop`, so a body that must not be left mid-write — a `PopScope` that cannot pop — holds the sheet against it as against the scrim and Esc. A centred toolbar title can never reach the sheet gutter — its leading width mirrors the trailing button — and a header placed in the page content instead would sit under the bottom sheet's opaque 48pt drag strip and never receive a tap. |
| `DsActionRow` | The row: a washed `ControlSizes.iconChip` tile, title, optional description, optional trailing value, and a trailing glyph. `DsActionRowTone` picks the tile's wash — `neutral` for acting on what exists, `accent` for bringing something new into being, `destructive` for the one irreversible row. |
| `DsActionToggleChip` | A boolean the sheet owns — starred, private, flagged — as a two-state pill instead of a menu row that promises an action, never changes its title, and dismisses the sheet after each toggle. |

Two rules carry the pattern:

- **No dividers between rows.** The rounded hover wash *is* the separator, so
  each row rounds to `radii.m` and carries its own 4pt bottom gap. The gap
  rides the row rather than the list because half these rows decide at build
  time that they do not apply to this entry and render nothing; a gap owned by
  the list would still be spent on them. The single surviving divider sits
  above the destructive row.
- **The trailing glyph is a promise.** `+` creates the thing in place, `›`
  hands off to a surface the user continues in, and nothing at all means the
  row acts where it stands — a copy, a toggle, a confirm-then-act. Delete and
  unlink take no glyph for that reason: a confirmation is a question, not a
  destination.

# A modal dismisses itself, never its caller

`ModalUtils.showSinglePageModal` chooses the hosting navigator by width:
`shouldUseRootNavigatorForBottomSheet` is true below
`WoltModalConfig.pageBreakpoint` (560), so a phone puts the sheet on the
**root** navigator while a desktop pane keeps it on the nearest one.

The mobile shell mounts each tab as its own `Beamer` — a nested `Navigator` —
and the settings tab builds a real page stack (`SettingsLocation.buildPages`).
So on a phone the sheet and the widget that opened it live on **different
navigators**, and `Navigator.of(callerContext).pop()` resolves to the page
stack behind the sheet, not the sheet. It pops the editor the user is standing
on, `autoDispose` tears its controller down, and every unsaved edit goes with
it — while the sheet stays on screen. Desktop hides the defect completely:
there the two navigators are the same object.

The contract, therefore:

- **Build a dismissing action bar from the modal's own context.** Pass
  `stickyActionBarBuilder`, not a pre-built `stickyActionBar` whose closures
  captured the caller's `context`. A bar written as its own widget is already
  safe — its `build` context is inside the modal subtree.
- **Return the result through the route.** `Navigator.of(modalContext).pop(value)`
  and let the caller apply it after the sheet closes, rather than mutating
  caller state from inside a closure that is about to pop something. See
  `pickDateTimeModal` in `widgets/date_time/datetime_field.dart` for the shape.

This is the pop-time companion to `bottomNavSafeNavigatorOf`, which solves the
same split at push time.

# Time drums are one clock

Every time-of-day drum — `DesignSystemTimeWheel` (the journal entry date/time
modal, the measurement dialog, relationship check-in chips, and the time-only
`pickDateTimeModal` sheet the habit editor opens) and `DesignSystemTimePicker` —
rolls the hour with the minutes: dragging the minute drum back past `:00`
animates the hour down one (14:00 → 13:59), forward past `:59` animates it up,
and on a 12-hour drum the AM/PM column follows. The date is never touched; the
hour wraps at midnight.

`DesignSystemDurationWheel` — the wheel under `showDurationPicker`, so a task's
estimate and a check-in's length — rolls the same way (1:05 → 0:59) through the
same driver. A duration has no midnight: its hour drum runs 0–23 without
looping, and a minute wrap at 0:00 or 23:59 leaves the hour where it is rather
than jumping to the other end. Anything past 23:59 opens on 23:59.

Date and date-and-time sheets still use `CupertinoDatePicker`, which has no
such hook; a date-only sheet has no minute drum to roll.

The logic lives once, in `time_pickers/time_wheel_rollover.dart`:

- `ListWheelScrollView` only ever reports **normalized** rows, so a wrap is
  read from the step between two reports (`wheelWrapBetween`: 0 → 59 is one
  row backwards, hence a backward wrap), never from raw controller items.
- Each column is a `TimeWheelColumnDriver`. The parent records the rolled hour
  **before** asking the hour column to animate, so the reported time is right
  at once and a second wrap builds on the first one's destination.
- A wrapping row change arrives as **one** `onWrapped(index, direction)`
  call, not a row report plus a wrap report. Either order of two callbacks
  announces a half-updated time: `DesignSystemTimePicker` reports on every row
  change (row first → 14:59 on the way from 14:00 to 13:59), and moving
  `DesignSystemTimeWheel`'s hour column can emit a scroll-end — and so a
  whole-time report — synchronously (wrap first → the stale minute). The owner
  records minute and hour, then moves the hour column.

![Time drums are one clock](diagrams/component-contracts-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Animating"]}
    [*] --> Idle
    Idle --> Animating: neighbour wrapped (animateToIndex)
    Animating --> Animating: another wrap (chains from the pending target)
    Animating --> Idle: animation settles (reports the landed row)
    Animating --> Idle: user grabs the drum (reports where it stopped)
    Animating --> Idle: keyboard or screen-reader step (reports the step)
    Idle --> Idle: reduced motion (jumps, reports at once)
```

</details>

While `Animating`, rows the drum passes are shown but not reported; a
generation counter keeps an interrupted animation's completion from clearing a
newer one that happens to aim at the same row.

# Animate only what is on screen

A page that builds its content whole and keeps it resident — so scrolling
never builds, disposes or reloads anything — still must not pay for the
animation of what it is not showing. `OnScreenTickerMode` wraps such a child
in a `TickerMode` that is on only while three things hold: the app is
`resumed`, the host tab is on screen (the app shell mutes inactive tabs with
`TickerMode`, and TickerMode composes by AND, so the gate never overrides
it), and the child intersects its enclosing scroll viewport. Outside any
scroll view, mounted on a visible tab counts as on screen.

- **Off until proven on.** The first layout-safe sample is after the first
  frame, so a below-the-fold child never animates even once.
- **Rechecked on every drawn frame, scroll event, lifecycle change and
  rebuild.** A post-frame callback re-arms itself; it schedules no frames of
  its own, so a still page runs nothing.
- **`onVisibilityChanged`** reports each hidden↔visible transition (never on
  disposal) for callers that measure exposure on top of the gate — the nudge
  banners' `NudgeBannerExposureTracker` is built this way.

Its users: the Goals list's goal cards (the companion's per-frame idle
animation) and the nudge banners. The pattern is pinned in
`on_screen_ticker_mode_test.dart`.

# One chat input for typing and talking

`DesignSystemChatInput` is the one input every conversation is asked through —
every agent chat (through `AgentChatView`) and the Daily OS composer — so a
user meets one set of rules wherever they type or talk. It is one card in every
state, on the field surface above (`surface.enabled`, the shared
`designSystemFieldBorderColor` hairline, `radii.l`), and only its contents
change:

- **The words take the whole width.** The field is multi-line, grows a line at
  a time to `maxLines` (6) and then scrolls inside, over one bottom row of the
  host's helper and the controls. A long dictation is never one clipped line
  running under a button — the bug this replaced, where the composer was a
  single-line `DesignSystemTextInput` with the mic or send as its trailing
  icon.
- **Voice is never taken away.** The mic is always in the row: the teal
  control while the field is empty, a quiet one beside the teal send once
  there are words. One teal control at a time.
- **Done, then read, then Send.** Recording changes only the bottom row —
  cancel, the live dot and the time, the voice across all the width left
  (`DesignSystemVoiceWaveform`), and Done (✓). Done hands the take back to the
  host, which puts its words in the field after anything already written;
  nothing is sent until Send. Escape cancels a take, while transcribing too:
  the transcript line holds focus once the field gives way to it.
- **Words may arrive before Done.** With a `partialTranscript` the spoken words
  take the field's place, after the draft and in quieter ink, while recording
  as while transcribing, so stopping moves nothing. Past `maxLines` the oldest
  leave at the top and the newest stay in view.
- **The helper says only what is true.** The host's `helperText` (the
  companion: "Type @ to name a category") and, on a desktop platform, how
  Enter (send) and Shift+Enter (new line) work. `@` offers the host's
  `mentionOptions` above the card (`DesignSystemChatInputMentionAnchor`, an
  `OverlayPortal`), filtered as the word goes on, those starting with it
  first; arrows and Enter or Tab pick, Escape closes and keeps the text — and
  keeps the list closed for that word through host rebuilds. A host with no
  options offers none. The hint is one line, so it never grows the card at
  large text. Enter while an IME is composing commits the candidate, not the
  message.
- **A host's next step joins the row, not the page.** `leading` takes the
  helper's place at the start of the bottom row while composing — the front
  chat's own controls beside the mic — instead of a second row
  next to or under the card.
- **States are props, not swapped widgets.** `phase` (compose, recording,
  transcribing), `busyText` (her answer on its way: the field says so and
  nothing can be sent or said) and `errorText` (above the card, the words
  kept, Try again when `onRetry` is given). The host owns the recorder; the
  input owns none.

`DesignSystemVoiceWaveform` is the app's one voice waveform — this row's, the
recorder's level line, Daily OS Capture's and Refine's — so a voice looks the
same wherever it is recorded: `spacing.step1` accent bars on a
`spacing.step1` + `spacing.step2` pitch, centred on a hairline in the
decorative tone that is what silence looks like, newest at the right, fading
out at the oldest end, `spacing.step6` tall. Each bar stands for
`barDuration` (40 ms) of the take whatever the host's `sampleInterval`, so
the bars travel at one pace everywhere and a wider row simply reaches further
back: a slow recorder (the chat's 100 ms) is read between its samples, a fast
one (the entry recorder's 20 ms) gives each bar the loudest of the samples it
stands for. Nothing is drawn for time before the take — the hairline grows in
from the right with it. Under reduced motion no bar is drawn and the hairline
lies still across the whole width. Levels are `0..1` on the one loudness
scale, `normaliseDbfs` (`lib/utils/recording_levels.dart`).
`design_system_chat_input_test.dart` and
`design_system_voice_waveform_test.dart` pin both; the widgetbook's *Chat
input* overview shows every state.

# Boundaries

This feature is both a library and a **policy seam**. The intended discipline:
prefer DS tokens over hard-coded literals, prefer DS components when a matching
abstraction exists, and **improve the token source or component when the
abstraction is missing**.

What it should not become: a polite wrapper around arbitrary old widgets, a
dumping ground for one-off visual exceptions, or a fake public API claiming more
stability than the exports provide.

## Extending it safely

1. Check whether the needed token already exists in `tokens.json`.
2. Update the generator only if the token *shape* needs to expand.
3. Build the widget against `context.designTokens`.
4. Add or update Widgetbook coverage.
5. Verify semantics and disabled behaviour.
6. **Only then** adopt it in production code.

When a value is missing, the preferred fix is upstream or at the DS seam. Sneaking
in a one-off literal because it looked close enough is exactly how design systems
turn into decorative fiction.

`DesignSystemChipSize.compactPillTouch` retains caption typography and pill
radii while using the touch chip's minimum interaction height (`spacing.step9`).
Its painted pill stays at content height and is centered inside the full target;
tapping the transparent outer target still activates it. Hover and
press colour the pill alone, and keyboard focus puts a ring around it: ink over
the target would be a blob more than twice as high as the pill. Scoped query filters
use this variant. Hover/selection retain the shared palette, and ordinary
`compactPill` metrics remain unchanged.

`DesignSystemChipSize.pillTouch` is the same chip — caption type, pill radius,
the `spacing.step9` target — with a taller painted pill inside it
(`spacing.step3` above and below the label instead of `step1`). It exists for
chips that **wrap onto several rows**: a `compactPillTouch` pill fills less
than half its target, so two rows laid by a `Wrap` stand a whole target's
slack apart, several times the gap between neighbours, and the second row
reads as a group of its own. With the taller pill, rows laid edge to edge
(`runSpacing` zero) sit about as far apart as chips side by side, and what
can be tapped is close to what is drawn. The companion chat's task setup and,
on touch, the tags of the time tunnel's opened card use it; a single row of filters keeps `compactPillTouch`.

`DesignSystemChip.mutedLabel` draws the label in `text.mediumEmphasis`, the
ink the chip's glyph and chevron accessories already wear. It is for a chip
that says nothing is set ("No due date") among chips that carry a value: the
set ones are what the eye lands on, and the unset one stays as tappable. It
changes the label's ink only — never the outline, the target or the
semantics.
