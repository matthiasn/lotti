# ADR 0204: A Reply Takes Back What the Wake Could Not Do

- Status: Proposed
- Date: 2026-12-22
- Concepts: [Goal agents](../../knowledge/features/goals.md)
- Amends: decision 3 of
  [ADR 0199](./0199-a-goal-wake-makes-the-calls-its-reply-announces.md) and
  when a next step may be proposed in
  [ADR 0194](./0194-a-goal-link-ties-a-task-to-the-goal-it-serves.md)
- Evidence: [the complex goal evaluation](../research/2026-12-22_complex_goal_coaching_evaluation.md)

## Context

Asked in chat to put a pill box on the list, the coach answered "That's on
your list now". Nothing had been added. The goal already had an open step, so
the wake did not offer the tool that proposes one. ADR 0199 names a missing
call only for tools the wake offered, so the claim stood.

## Decision

1. **A further step may be proposed when the user asks.** While a user
   message is being answered, `propose_goal_next_step` is offered beside an
   open step. A wake nobody asked for still proposes one only when the goal
   has none. A proposal that waits for a decision keeps the tool off in both
   cases, and a call made without the offer is declined. One the user asked
   for is stored even if another proposal synced in while the model ran,
   because the reply says it waits on the goal page.
2. **A claim about a withheld tool is corrected.** If `announcedActions`
   names a tool the wake did not offer, the wake takes its one extra turn to
   ask for the whole reply again without that claim. The first reply is
   dropped at once, with any text beside it, before anyone has seen it. If
   no new one comes, the wake forces a reply as it does for any silent wake.
3. **Banner tools stay as they were.** Naming one without being offered it is
   how a wake learns that the user wants a banner.

## Consequences

- Such a wake costs one more request, never two: a missing call and a
  correction share the turn.
- A model that does not name the tool in `announcedActions` is not caught.
  This narrows the failure and does not close it.
