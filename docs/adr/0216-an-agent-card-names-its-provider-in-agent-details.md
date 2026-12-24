# ADR 0216: An Agent Card Is Its Summary, and Agent Details Names the Provider

- Status: Accepted — implemented. `AgentCardShell` draws the task, goal,
  person, day, project and event card.
- Date: 2026-12-24
- Supersedes in part: ADR 0037 Decision 3, ADR 0059 Decision 7, ADR 0061
  Decision 1 — each only where it asks for the provider on the card itself

## Context

Six cards show what an agent wrote. Each led with a badge, a title and the
agent's name, and closed with a row for freshness, *Update now* and, on two of
them, the model and its provider. On a phone that chrome took as much height as
the summary, and it said the same thing on every card.

ADR 0061 replaced a confirmation sheet with the model row and gave that row a
privacy duty: stay visible on every enrolled face of the person card. ADR 0193
put the same row on the day briefing. The task, goal, project and event cards
never had one; their provider has always been named in **Agent details**. So
two cards of the same kind disclosed the route in two places, and the row was
the only part of the person card that a reader could not act on while reading.

## Decision

1. **The summary is the card.** The companion, Listen, the agent's verdict and
   the freshness pill stand on the card's top border; everything else waits in
   one overflow menu. A card shows no title, no agent name and no model.
2. **Agent details names the provider, for every kind of agent.** Its profile
   section shows the full route, model and provider, and changes it. The menu
   on every card opens it, before, during and after a run, and also when there
   is no report yet. The day briefing gains that menu entry with this decision.
3. **Freshness is said only when it asks for something.** *Out of date ·
   Update* while the report is behind, the running state while the agent works,
   and nothing while the report is current. Its age heads the menu. A card
   whose agent cannot tell when its report is behind, or whose last run
   failed, keeps a plain *Update*.
4. **A card never sends a person's briefing to a cloud voice.** The person card
   gains Listen with the on-device voice only, because the text is about
   somebody else and no route on the card would say where it goes.

The rest of the three older decisions stands: no confirmation sheet, no
Lotti-side retention, local-first defaults, and the user choosing any cloud
provider explicitly in the profile.

## Consequences

- The provider is one menu entry away from the trigger rather than beside it.
  It is a standing choice the user made in the profile, not something that
  changes between taps.
- Agent details carries the privacy duty the model row had: its profile
  section must name the provider, not only the model, for every agent kind.
- One widget owns the chrome, so a card can no longer drift from the others.
- The person card's fold is gone. The card is short enough without it.

## Related

- [ADR 0037](0037-relationship-on-device-storage-and-privacy.md),
  [ADR 0059](0059-relationship-agent-runtime-and-nudge-generalization.md),
  [ADR 0061](0061-relationship-briefings-disclose-provider-without-confirmation.md),
  [ADR 0193](0193-the-day-briefing-sends-only-typed-facts.md)
- [Agent UI surfaces](../../knowledge/features/agents/ui-surfaces.md#the-shared-card)
