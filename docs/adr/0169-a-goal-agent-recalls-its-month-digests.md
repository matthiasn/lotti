# ADR 0169: A Goal Agent Recalls Its Month Digests

- Status: Accepted
- Date: 2026-11-29
- Concepts: [goal agents](../../knowledge/features/goals.md#recall)
- Amends: [ADR 0156](./0156-goal-agents-digest-their-older-observations.md)
  decision 5

## Context

ADR 0156 condenses each finished month of a goal agent's observations into a
digest of up to 120 words, and lets the retention sweep prune a note after 180
days once a digest lists it. A wake reads the digests newest month first
within 600 tokens.

Three full-length digests fill that budget. Run against eleven stored months,
`GoalObservationDigestService.digests` shows the newest three. The other
eight are stored and never read: a wake does not show them, and
`search_goal_memory` searched the agent's observations, not their digests.
Once a month's notes are pruned, nothing reaches what the agent noted then.
ADR 0156 says a measured goal's injury noted in March matters as much in
October; in October the wake showed July to September and March was out of
reach. Critical observations are never pruned, so the loss falls on routine
notes — most of what the agent knows about how the person works.

The check-ins' own digests avoid this with quarter, year and "earlier" layers
(ADR 0143). The same layering for observations costs more inference and more
of every wake.

## Decision

1. **Recall searches the month digests.** `search_goal_memory` reads every
   stored digest beside the check-ins, the chat and the observations
   (`goalMemoryEvents`), as an entry of kind `observationDigest` whose text
   names its month and note count.
2. **A digest stands on the last day of its month.** A recall of that
   month's period finds it, and the next month's does not.
3. **The wake is unchanged.** FACTS still carries the newest digests within
   600 tokens. The tool's description says that FACTS shows only the newest
   few months, so the agent knows to search for older ones.
4. **No further layers for now.** Quarter and year digests of observations
   wait for a measured miss that recall does not answer.

## Consequences

- No extra tokens on a wake and no extra inference: a digest is read only
  when the agent recalls.
- An older month is reached only if the agent searches. A wake that does not
  think to look does not see it; decision 4 is where that would be fixed.
- A digest is recalled even when FACTS already shows it. The duplicate costs
  part of one recall's budget and no correctness.
