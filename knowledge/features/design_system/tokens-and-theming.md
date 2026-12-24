---
type: Feature Module
title: Design tokens and theming
description: The four-group token pipeline from Figma export to a ThemeExtension, the two runtime theme paths, and the alert ramp's contrast contract.
resource: ../../../lib/features/design_system/theme
tags: [design-system, tokens, theming, accessibility, contrast]
status: stable
generated: { by: codex/gpt-6, at: 2026-09-05T20:20:22Z }
stale_after: 2027-02-08
sources:
  - id: generator
    resource: ../../../tool/design_system/generate_tokens.dart
    title: Token generator
    last_modified: 2026-05-12
  - id: tokens-json
    resource: ../../../assets/design_system/tokens.json
    title: Exported token source
    last_modified: 2026-12-04
  - id: theme
    resource: ../../../lib/features/design_system/theme
    title: Generated tokens, theme, access API
    last_modified: 2026-08-01
  - id: alpha-tokens
    resource: ../../../lib/features/design_system/theme/alpha_tokens.dart
    title: Hand-authored opacity tokens
    last_modified: 2026-07-29
  - id: photo-chrome-tokens
    resource: ../../../lib/features/design_system/theme/photo_chrome_tokens.dart
    title: Hand-authored chrome-over-a-photograph tokens
    last_modified: 2026-09-08
  - id: overrides
    resource: ../../../lib/themes/theme_overrides.dart
    title: App theme integration
    last_modified: 2026-07-15
  - id: legacy-bridge
    resource: ../../../lib/themes/legacy_material_bridge.dart
    title: Legacy Material package compatibility
    last_modified: 2026-09-05
  - id: settings-header
    resource: ../../../lib/widgets/app_bar/settings_page_header.dart
    title: The sliver settings header — tokens read below the delegate
    last_modified: 2026-09-01
---

# The pipeline

![The pipeline](diagrams/tokens-and-theming-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Generator"]}
  Figma["Figma / token export"] --> TokensJson["assets/design_system/tokens.json"]
  TokensJson --> Generator["tool/design_system/generate_tokens.dart"]
  Generator --> Generated["theme/generated/design_tokens.g.dart"]
  Generated --> TokensApi["design_tokens.dart"]
  TokensApi --> DsTheme["DesignSystemTheme"]
  TokensApi --> AppTheme["lib/themes/theme_overrides.dart"]
  DsTheme --> Widgetbook["lib/widgetbook.dart"]
  AppTheme --> Features["production UI"]
  TokensApi --> Components["design-system components"]
```

</details>

`make design_system_import` runs the generator and formats its output. The
generator reads `tokens.json`, converts it into nested typed classes, emits
`DsTokens` as a `ThemeExtension`, and **writes the generated file into source
control**.

**The generator reads exactly four top-level groups**: `color`, `typography`,
`spacing`, `borderRadius` — producing `dsTokensLight` and `dsTokensDark`, and a
typed surface of colors, typography, spacing and radii.

**There is no sizing, motion or opacity group in the export.** If the export
grows, the seam to update is the generator, not every component downstream.
Four token sets are hand-authored outside this pipeline for the same reason —
their values are brightness-invariant, so nothing lerps, and none exists as a
Figma variable to import:

| Set | File | Contents |
|-----|------|----------|
| **motion** | `motion_tokens.dart` | `Duration` and `Curve` are not lerp-able — see [agent UI surfaces](../agents/ui-surfaces.md) |
| **sizing** | `sizing_tokens.dart` | `ControlSizes` for visible controls and container tiles, `TapTargets` for interaction shells, `IconSizes` for glyph dimensions, `BorderWidths` for strokes, `TextScales.large` (1.3) as the one text-scale bar above which a component re-flows — an avatar steps aside, an action bar stacks, a meta row takes two lines |
| **opacity** | `alpha_tokens.dart` | `SurfaceAlphas` — fades applied to a surface or accent colour that must stay the same hue while receding |
| **photo chrome** | `photo_chrome_tokens.dart` | `PhotoScrim` (`scrim.photoTop`) and `PhotoNeutralGlass` (`glass.photoNeutral`) — chrome over a *photograph*, which is the same picture in both themes, so black-at-strength and white glyphs rather than a themed surface. Named by the 2026-09-08 People design; used only by the person hero's banner |

Before the sizing set existed, call sites borrowed `tokens.spacing.stepN` as
control, icon, and stroke dimensions, which retuned them whenever the gap scale
moved. `ControlSizes.iconChip`/`iconChipCompact` exist for the same reason: a
filled tile behind a glyph is a container, not a gap, even where the two happen
to share a number today.

**`SurfaceAlphas` is deliberately small, and an alpha is rarely the answer.**
Two categories look like they need one and do not:

- **Text.** `colors.text.{high,medium,low}Emphasis` *is* the fade ramp for
  type, and each step already carries its own alpha. Fading one further just
  re-derives a step that exists.
- **An error-toned fill.** `colorScheme.errorContainer` is the design system's
  own error wash, derived from `alert.error.defaultColor`. Tinting that colour
  by hand forks the decision.

The exception that earns `SurfaceAlphas.tint` is a **tone-tinted card fill**,
where the tint carries a categorisation. `colorScheme.*Container` cannot
express it: only `errorContainer` keeps its accent, while `primaryContainer`
and `tertiaryContainer` resolve to neutral `background.level02`/`level03`.
Binding those would collapse a three-tone scale into one red and two greys —
which is exactly what `matrix_stats/metrics_grid.dart` uses the tint to avoid.

## One token, three names

The generator renames as it goes, so the same token reads differently in each
tool. They are one token with normalised naming, not three concepts:

| Where | Form |
|-------|------|
| Figma (node inspect panel, under Colors) | `background/02` |
| `assets/design_system/tokens.json` | `color.background.02` |
| Dart | `tokens.colors.background.level02` |

**Tracing a token backwards through that table is how to resolve a visual value**
— not hard-coding a substitute at the call site because the name looks absent.

Two rules produce the Dart form, and they are easy to conflate:

- A **purely numeric key** becomes `levelNN`, zero-padded to two digits, **only
  when its parent group is `background` or `decorative`**.
- Any other name that would start with a digit gets a `value` prefix instead, so
  a numeric leaf elsewhere in the tree is `value02`, not `level02`.

Everything else is lower-camel-cased with `/` and `-` treated as word breaks.

## Raw values are ratcheted

AGENTS.md makes the tokens mandatory, but for a long time nothing checked, and
hundreds of numeric `EdgeInsets`, `SizedBox` gaps, `TextStyle`s and colour
literals accumulated beside them. `tool/design_tokens/validate.dart` now counts
three categories per file, everywhere in `lib/` except the token definitions
(`lib/features/design_system/theme/`) and generated code. Colour alone is
also not counted in the guard's `illustrationSources` — the companion's look
and rig, whose colours are a drawing's, not the interface's:

| Category | Counts |
|----------|--------|
| spacing | `EdgeInsets` / `EdgeInsetsDirectional` calls with a numeric argument; `SizedBox` with a numeric `width` or `height`; `SizedBox.square` with a numeric `dimension` |
| typography | `TextStyle(...)`, and `fontSize:` outside one (a `copyWith`) |
| color | `Color(<literal>)`, `Color.fromARGB` / `fromRGBO` with literals, `Colors.*` except `Colors.transparent` |

Each file is held to `tool/design_tokens/baseline.json`: a category may fall or
vanish but never rise, and a file absent from the baseline may introduce none.
CI runs it in the analyze workflow and `make token_check` runs it locally;
`--update-baseline` tightens it and refuses while any file is above its count.
It works on the parsed source, so comments and strings never count; a
constructor behind an import prefix (`ui.Color(…)`, even `UI.Color(…)`) counts
like the bare one, told apart from a named constructor such as
`EdgeInsets.all(…)` by which side of the dot names a counted type. It mirrors
the [icon guard](icons.md).

# Two runtime theme paths

| Path | Purpose |
|------|---------|
| `DesignSystemTheme.light()` / `.dark()` | A standalone `ThemeData` built from the tokens — maps colors into a `ColorScheme`, typography into a `TextTheme`, and attaches the active `DsTokens` as a `ThemeExtension`. **The design-system-native theme used by Widgetbook.** |
| `theme_overrides.dart` `withOverrides` | Injects `dsTokensLight`/`dsTokensDark` into the **app** theme's `extensions`, so production widgets get the same token tree without swapping wholesale. |

That split matters: one is the clean standalone sandbox, the other is the
integration path.

## Standalone Material and legacy dependencies

App widgets, theme extensions, the token generator and test hosts import
`package:material_ui/material_ui.dart`; Cupertino widgets use
`package:cupertino_ui/cupertino_ui.dart`. These are distinct types from the
in-framework design libraries. The shared Flutter widgets layer remains common.
Use `GlobalMaterialLocalizations.delegates` from Material UI alongside
`AppLocalizations.delegate`; the SDK-generated app localization class still
lists the in-framework delegates, so its aggregate is not the app's delegate
list.

`LegacyMaterialBridge` runs inside the MaterialApp builders, including test
hosts. It maps the active theme and installs the old localization delegates
for dependencies that have not migrated. Wolt and GPT Markdown have moved to
Material UI, so their theme extensions are registered directly on the modern
theme (`withOverrides`) and need no carry-over. The bridge is an adapter for
the component themes that legacy widgets still read, not a second source of
visual tokens.

![Standalone Material and legacy dependencies](diagrams/tokens-and-theming-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Bridge"]}
  App["Material UI MaterialApp and DsTokens"] --> Bridge["LegacyMaterialBridge"]
  Bridge --> Modern["App widgets read the Material UI theme"]
  Bridge --> Old["Unmigrated packages read the mapped Flutter theme"]
  Nested["Survey's local Material UI theme"] --> SurveyBridge["Scoped LegacyMaterialBridge"]
  SurveyBridge --> Survey["research_package"]
```

</details>

Wolt routes use `LegacyMaterialBridge.modalSurface` as their modal decorator
(or `wrapModalDecorator` to retain a caller-provided decorator). Its transparent
modern Scaffold hosts modern controls and toasts above the legacy route. Wolt
owns keyboard avoidance; the outer scaffold disables it to avoid double insets.

Nested overrides need their own boundary: the survey bridge propagates its
transparent background and compact type to research_package. AgentMarkdownView
sets the legacy Markdown/checkbox theme around its renderer and supplies a
legacy transparent Material for its checkboxes. Quill's toolbar button style
and text-selection parameters must likewise use the types its API expects.
Widgetbook uses the generic `ThemeAddon<ThemeData>` with the modern theme.

The cached image, color picker and form builder packages use Material UI
directly. Do not pass old ThemeData, ButtonStyle or other design-library types
into their public APIs. Conversely, the ambient bridge cannot convert an
argument passed to an unmigrated dependency: adapt it at that call site.

## The access API

```dart
final tokens = context.designTokens;
```

`designTokens` throws a `StateError` when the extension is missing. **The explicit
null check is deliberate** — missing token injection is a wiring bug, not
something a widget should quietly improvise around.

### Read tokens in a widget, never in a sliver delegate's `build`

`context.designTokens` is `Theme.of(context)` underneath, so it registers a
theme dependency on whichever element the `context` is. Inside a widget's
`build` that is the widget's own element and the read follows every theme
change. Inside `SliverPersistentHeaderDelegate.build` it is the sliver's
render-object element, and there the dependency can be silently lost:

![Read tokens in a widget, never in a sliver delegate's build](diagrams/tokens-and-theming-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant Theme as _InheritedTheme
  participant Page as Host page (reads tokens for its scaffold)
  participant Sliver as _SliverPersistentHeaderElement
  Theme->>Page: didChangeDependencies → dirty
  Theme->>Sliver: didChangeDependencies → dirty
  Note over Page,Sliver: build phase, shallowest first
  Page->>Sliver: update(new delegate)
  Note over Sliver: RenderObjectElement.update clears the dirty flag
  Sliver->>Sliver: shouldRebuild(old)? geometry and content only → false
  Note over Sliver: rebuild() later: not dirty → no-op, delegate never rebuilt
```

</details>

The settings header hit exactly this: its surface colour was read in the
delegate, the page above it reads tokens for its scaffold colour, and after a
light/dark switch the bar kept the old theme until the route was rebuilt from
scratch. The fix is structural, not a `shouldRebuild` tweak —
`SettingsPageHeader` keeps every theme read in widgets *below* the sliver, so
each owns an element whose dirty flag nothing else clears. Any new delegate
follows the same rule: the delegate carries geometry and content, the widgets
it builds resolve the tokens.

# The agent's own hue: `aiCard.accent`

`colors.aiCard` is the palette of everything an agent wrote or suggests — its
cards, its sparkle, its tile on a timeline. Its `accent`, `accentSoft`,
`border` and `borderSoft` are a saturated **violet** (`#A99BFF` dark,
`#5A4BD1` light), deliberately not `interactive.enabled` (product owner,
2026-10-15). The two used to be the same teal, so "this is the agent" and
"you can press this" looked identical on every surface that showed both.

- Teal (`interactive.enabled`) means an action or a selection, and nothing
  else.
- Violet (`aiCard.accent`) means agent content, and nothing else. A control
  *on* an agent surface that the user presses is still an action, so it stays
  teal.
- The violet is saturated where the persona-avatar ramp
  (`PersonaAccentHues`) is muted, so a person with a violet face is never
  read as the agent.

**The violet is ink and outline, and only a trace of fill.**
`aiCard.background` is `background.level02` with 5 % of the accent over it
(`#29282D` dark, `#E9ECF1` light), and `aiCard.backgroundRaised` and
`aiCard.row` are `background.level01` (the row at its own alpha) — an agent's
card stands on very nearly the surface every other card wears and is told
apart by its `aiCard.border` outline and its sparkle. The fills used to be a
violet ramp of their own (`#15132A` dark, `#ECE9FB` light) under a wash of
the accent, which made the agent's panel the loudest block on every page that
had one; fully neutral with a 14–32 % hairline it no longer read as the
agent's (product owner, both 2026-12-04). So the `border` carries the hue: 60 %
of the accent in dark and 50 % in light, up from 14 % and 22 %.
An agent's **card** goes one step further
([the shared card](../agents/ui-surfaces.md#the-shared-card)): it takes the
page's own `dsCardSurface` fill and carries the hue in `aiCard.edge` (`#8F75FF`
dark, `#5A4BD1` light, both opaque) with a flat `aiCard.edgeHalo` ring around
it. `ControlSizes.companionEdge` (72) is the height of the bust on it.
`ai_card_chrome_test.dart` pins the fill's 5 %, the outline's strength and
the two neutral inner fills in both themes; retune them there and here
together.

# The alert ramp: `default` fills, `ink` writes

`colors.alert.{error,success,warning,info}` carries four steps, and which one a
call site binds is **a contrast decision, not a taste one**:

| Step | Role | Obligation |
|------|------|------------|
| `defaultColor` | Fills, dots, borders, glyphs, chart series | ≥ 3:1 on `background.level01`/`level02` (WCAG SC 1.4.11) |
| `hover` / `pressed` | Interaction states of a control already using the tone | Inherits the control's |
| `ink` | **Any alert-toned text**, and the glyph paired with it | ≥ 4.5:1 (SC 1.4.3) |
| `glyphOnLevel03` | A static alert-toned glyph on the `background.level03` fill — the mid-grey chip and square fill none of the above is tuned for | ≥ 3:1 on `background.level03` (SC 1.4.11) |

**`ink` is not a fifth hue.** It resolves per brightness to the least-extreme step
of the same ramp that clears AA — `pressed` in light for success/warning/info,
`hover` in light and dark for error, `defaultColor` in dark for the rest. Widgets
used to make that pick by hand with `brightness` branches; **that is now the
token's job.** `glyphOnLevel03` is the same idea for the one surface `ink` does
not cover: `level03` is the mid grey on which no error step reaches AA in dark
and even the surface ink stops at 2.9:1, so a glyph there (the missed-day
cross on a habit square) binds this step rather than borrowing `pressed` for
its contrast — an interaction-state token can be retuned for button feedback
without anyone thinking of a static indicator.

Two consequences worth stating plainly:

- **A component painting the tone as both a fill and a label needs both
  bindings.** `DesignSystemBadge` is the reference: fill and outline take
  `defaultColor`, label and glyph take `ink`.
- **The light ramp's `defaultColor` and `hover` currently coincide** for warning,
  success and info. The exported light `default` sat at 2.15–2.96:1 against
  level02 — below the non-text floor — so it was moved onto the `hover` value, the
  nearest step that clears it. A future Figma pass should re-derive a distinct
  light `hover`; nothing binds those three today.

`design_tokens_test.dart` pins both floors across all four families and both
brightnesses. **Nothing else in the build checks the palette**, which is how the
light ramp shipped below the floor and stayed there.
