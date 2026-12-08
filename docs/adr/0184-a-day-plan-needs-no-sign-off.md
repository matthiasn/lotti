# ADR 0184: A Day Plan Needs No Sign-off

- Status: Proposed
- Date: 2026-12-08
- Concepts: [planning chat](../../knowledge/features/daily_os_next/planning-chat.md), [UI surfaces](../../knowledge/features/daily_os_next/ui-surfaces.md), [wake prompt](../../knowledge/features/daily_os_next/wake-prompt.md)

## Context

After [ADR 0181](0181-each-days-plan-is-a-chat-with-its-planner.md) made each
day's plan a chat, two steps from the old ritual were still there:

- **"Looks good"** committed a drafted day (`commitDay`, with a toast Undo
  calling `uncommitDay`). Committing changed the outline of the blocks and
  switched the planner from redrafting to proposing changes. Nothing else read
  it. Users either never pressed it, so the planner kept redrafting a day
  already under way, or pressed it and gained nothing they could see.
- **"Wrap up"** opened Shutdown, a page of its own: what was done, carryover
  decisions, metrics, a one-line reflection, learned knowledge to confirm, and a
  note for the next day (`TomorrowNoteEntity`). It repeated what the chat,
  the briefing and the knowledge nudge already show. Its one distinct output,
  the user's account of the day, belongs in the day's conversation.

The owner, testing it, called the commit step useless, asked what Wrap up was
for, and asked to delete it and make feedback part of the unified chat.

On a phone the Day page also spent its height on chrome. "Plan in chat" was a
footer row of its own above the shell's navigation. The Day summary stayed
pinned above the timeline. And the chat opened under the global navigation.

## Decision

1. **No sign-off.** "Looks good", `commitDay`, `uncommitDay` and their toast
   are deleted. The planner no longer reads whether the user committed the day.
   It reads whether the day has begun: in the day chat a plan is **live**
   (`DayChatContext.planLive`) once its day is today or past, or if a legacy
   plan was committed before this change. Draft and committed blocks share the
   dashed planned outline.
2. **A live plan changes only by proposal.** On a live plan `draft_day_plan` is
   refused and points at `propose_plan_diff`. Each change waits in the chat
   for the user's Accept or Reject. A day still ahead is redrafted freely.
3. **No Shutdown.** The page, its controller, its service, its fact models and
   the route `/calendar/shutdown/:date` are deleted, together with
   `TomorrowNoteEntity`. Old tomorrow-note rows still decode, as
   `AgentUnknownEntity`, through the union's `fallbackUnion`.
4. **Feedback lives in the day chat.** Chat wakes are offered
   `write_day_summary`. What the user says about how the day went is kept as the
   day's summary, and later days read it back through the week context. Open
   work from the day before reaches the chat as `leftovers`, computed by
   `dayLeftovers()`. Learned knowledge stays under the briefing's
   "things I noticed" nudge.
5. **One bottom row on a phone.** On the Day route of Daily OS, the shell's
   launcher row carries the page action, `dailyOsDockAction`: "Plan in chat",
   or "Set up Daily OS" while no inference route exists. The Day footer exists
   only on desktop. The phone chat is pushed on the root navigator, so it covers
   the shell's navigation. The Day summary scrolls with the timeline instead of
   staying pinned. Desktop keeps the docked chat and the pinned summary.

## Consequences

- A plan drafted for today is immediately live: a later "redo the afternoon"
  becomes proposals, not a silent redraft. A plan for tomorrow stays a draft
  until tomorrow begins.
- Stored `committed` plans and blocks keep their status. They count as live and
  draw like any planned block. No migration is needed.
- The structured carryover decision (tomorrow, a date, drop) is gone. The user
  says it in the next day's chat, where the leftovers are offered.
- The evening metrics card is gone. The briefing still shows the day's
  planned and recorded time.
