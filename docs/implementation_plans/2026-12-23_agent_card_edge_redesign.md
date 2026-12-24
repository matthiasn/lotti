# Agent Cards, Slimmed Down: Implementation Plan

**Date:** 2026-12-23
**Status:** Design chosen and decisions taken 2026-12-24. Not implemented.
**Code read at:** `1cfffe1`

## Goal

All six agent cards (task, goal, person, day, project, event) get one shared,
slimmer design. The TLDR stays visible in full. Everything around it moves to
the card's edge, into the overflow menu, or into Agent details.

Measured from the breadcrumb to the end of the card, without suggestions, the
task page mockup goes from 375 to 265 px on desktop and from 480 to 390 px on
a 393 px phone.

## Design decisions

| Element | Now | New |
|---|---|---|
| Title, agent name | "AI summary", "Task Laura" | Not shown. Kept as the card's screen-reader label |
| Companion | 168 px full figure, or 48 px bust in a tile | One 72 px bust at every width, sunk into the top edge as deep as the pills |
| Listen | Own row in the body | Pill on the edge, beside her. Expands into the transport while playing |
| Freshness and update | Footer: age, countdown, Skip once, Update now | One edge pill, trailing side: "Out of date · Update". Hidden while current |
| Read more | Row under the text | Inline, after the last word of the TLDR |
| Chat, Agent details, Skip | Header disc, link row, footer | Overflow menu |
| Suggestions | Below the opened report | Directly under the TLDR in every state. The report opens below them |
| Surface | Violet-tinted grey, border at 60% | Neutral card fill, vivid violet border, flat 3 px ring |
| Model row (person, day) | On the card | In Agent details |

The page headers above the cards do not change.

### Geometry

| Part | Value |
|---|---|
| Visible bust | 72 px high. The bust framing is square with air at the sides, so its box is about 78 px |
| Sink depth | `DsPill.height / 2` (14), so her lower edge and the pills' lower edge align |
| Space above the edge | 58 px, inside the card's own layout box |
| Edge pills | 28 px visible, 44 px tap target, centred on the border |
| Transport on the edge | 38 px high |
| Text inset | Top: half a pill plus `step3` (22). Sides: `cardPadding` |
| Overflow button | Top trailing corner, first text line |

The mockups use 14 px in a few places where the scale has 12 or 16. The build
uses the tokens, so expect differences of 2 px or less.

### Per card

| Card | Leading pill | Trailing pill | Stays inside the card |
|---|---|---|---|
| Task | Listen | Out of date · Update | Unmet-request callout |
| Goal | Listen | Goal status, then freshness | Failed-update message |
| Person | Listen (new) | Out of date · Update | States below |
| Day | Listen | Update | Failure message |
| Project | Listen (new) | Health band, then freshness | "Blocked" chip |
| Event | Listen | Out of date · Update | Recap hint |

- The goal's coloured leading band goes away. The status pill says the same in
  words.
- The day card always shows a plain Update pill, because it has no out-of-date
  state today. The person card has one, so it follows the task card. The
  mockup shows it with a plain Update pill.
- The day card loses its fold: the TLDR is always visible, and Read more opens
  the rest.

### Card states

| State | Behaviour |
|---|---|
| Current | No freshness pill. The age is the menu's heading |
| Out of date | Warning glyph, "Out of date", teal "Update". One control, one label |
| Updating | "Thinking…" replaces the pill. The text stays |
| Reading aloud | Transport on the edge. On a phone the speed control and freshness pill step aside |
| No report yet | Existing hint text in place of the TLDR, Update pill visible |
| Person: failed, no briefing, model missing | Existing body text and actions, inside the new shell |
| Person: not enrolled | Unchanged. It is not an agent card |
| Companion off | A sparkle disc on the edge in her place |
| Read aloud off | No Listen pill |
| Large text (above `TextScales.large`) | Edge pills move to a wrapping row inside the card |
| Pills don't fit (long translations) | Measure, then drop "Out of date" and keep the glyph and "Update". The full wording stays in the semantics label |

### Overflow menu

Heading: the summary's age. Then:

1. Ask about this task / project (only where chat exists today)
2. Update now
3. Skip next update, with the time left (only while one is scheduled)
4. Agent details

## Constraints found in the code

1. **Taps outside a widget's box are lost.** Flutter does not hit-test children
   painted outside their parent. Her head and the pills must sit inside the
   card's own box, with the bordered surface inset below them.
2. **Two places clip the card:** `AgentSummaryCardSurface` and the goal card.
   The clip moves to the inner content, so suggestion rows still follow the
   corners and the edge row stays whole.
3. **The moved controls already have a home.** Agent details shows the model
   and provider for every agent kind (`_ProfileSection` in
   `agent_internals_body.dart`), and the goal page's own menu holds its
   automatic-updates switch. Only the day card has no way into Agent details,
   and its new overflow menu adds one.
4. **Inline Read more is feasible.** `AgentMarkdownView` already accepts
   `inlineDirectives`, used by `review_block_cell.dart`. If a TLDR ends in a
   list or code block, Read more falls back to its own line.
5. **Three ADRs require the provider on the card:** 0037 (decision 3), 0059
   (decision 7) and 0061. Removing the model row needs a new ADR that
   supersedes those parts.
6. **`companionCard` (168) is also used elsewhere:** the goal setup page, the
   goal session page and companion settings. The token stays.

## Work, in one pull request

This plan and the whole change land together, so no release shows a mix of old
and new cards. Two steps, in this order, keep the diff reviewable commit by
commit.

### Step 1: Build the shared shell

Nothing visible changes on the cards yet.

New, in `lib/features/agents/ui/widgets/`:

| Widget | Job |
|---|---|
| `AgentCardShell` | Layout box, bordered surface, inner clip, edge row, menu, body, suggestions and report slots |
| `AgentCardEdgeRow` | Measures and places the pills, handles narrow and large-text layouts |
| `AgentCardStatusPill` | Out of date, updating, or plain update |
| `AgentCardMenu` | Builds the overflow menu from the card's capabilities |

Changed:

- `TtsTransport` gets an `edge` layout beside `rail` and `dock`.
- `TldrBody` gets the inline Read more and a slot between TLDR and report.
- `DesignSystemContextMenuItem` gets an optional trailing text for the time.
- Widgetbook entries for every state above, at desktop, 393 and 320 px.

### Step 2: Switch all six cards

- Add the tokens in Figma and `tokens.json`, then regenerate.
- Move each card to `AgentCardShell` and delete the code it replaces.
- Add the companion and Listen to the person and project cards. On the person
  card Listen uses the on-device voice only.
- Remove `CompanionReportScaffold`, `CompanionBesideReport`, `TldrHeader` and
  the compact `AgentAutomationRow` once nothing uses them. `TldrHeader` also
  serves the plain event summary and the unenrolled person card, so those two
  need a small header of their own first.
- Write the ADR on where the provider is named (decision 3 below).
- Update `DESIGN.md` (AI Summary Card), the affected `knowledge/` concepts and
  the changelog fragment.

## Tokens

`AGENTS.md` asks for approval before tokens are added. Approved for this plan:

| Token | Dark | Light | Kind |
|---|---|---|---|
| `aiCard.edge` | `#8F75FF` | `#5A4BD1` | New: the cards' border |
| `aiCard.edgeHalo` | `#8F75FF` at 16% | `#5A4BD1` at 12% | New: the flat ring |
| `ControlSizes.companionEdge` | 72 | 72 | New |

The card fill needs no new token: `dsCardSurface` already gives `#222222` in dark
and `#FFFFFF` in light.

`aiCard.border` stays as it is. It is also used by chat, documents, the timeline,
pull-request details and the front agent, so changing it would recolour those.
`aiCardDecoration` has one more user, the goal page's question bubble (see
"Still open").

Border contrast against the page rises from 3.8:1 to 5.2:1 in dark and from
2.3:1 to 5.6:1 in light.

## Copy

- New: "Skip next update", and the menu's age heading.
- Reused: "Out of date", "Update now", "Thinking…", "Read more", "Show less",
  "Agent details", "Ask about this task".
- The short "Update" and "3 min" labels need their own ARB entries in every
  locale. German at 320 px is the tightest case.

## Accessibility

- The card keeps its name ("AI summary", "Briefing", "Your coach") as a semantics
  label, since the visible title is gone.
- Reading order: card name, TLDR, Read more, suggestions, report, Listen,
  status, menu.
- "Out of date" and "Thinking…" stay live-region announcements.
- The bust keeps its "View companion full screen" action.

## Tests

- **Shell:** taps land on the bust and pills above the border; no overflow at
  320 px in German and Romanian, at text scale 1.0, 1.3 and 2.0.
- **Every card, every state:** suggestions are present while current, out of
  date, updating, playing and expanded. Opening the report does not move them.
- **Skip:** a skip that fails leaves the scheduled update in place and says so.
- **Stay while reload:** the TLDR and suggestions survive a background update.
- **Read more:** inline after prose, own line after a list or code block.
- **Person card voice:** Listen never passes a cloud route, even when the agent's
  profile names a cloud voice.
- **Contrast:** border and pill text against page and card, both themes.
- **Screenshots:** `before/` from the base commit, `after/` for all six cards,
  using the existing capture matrix in `ai_summary_card/screenshots_test.dart`.

## Risks

- **Listen on the person card must not reach a cloud voice.** The other cards take
  the voice from the agent's profile, which can be a cloud one. The person card
  passes no cloud route, and a test holds it to that. Where there is no
  on-device voice, the card shows no Listen pill.
- **Paid updates get quieter.** The countdown is what announces a scheduled run
  today. After this change it is only visible in the menu.
- **Chat is harder to find.** It moves from a visible button into the menu.
- **The pull request is large.** That is the cost of switching all six together.

## Decisions taken (2026-12-24)

1. The three new tokens above are approved.
2. Listen on the person card uses the on-device voice only.
3. The person and day cards no longer show the model row. A new ADR supersedes the
   parts of ADR 0037, 0059 and 0061 that require the provider on the card.
4. The day card loses its fold.
5. Chat moves into the overflow menu.

## Still open

- Whether the goal page's question bubble follows the new surface.
