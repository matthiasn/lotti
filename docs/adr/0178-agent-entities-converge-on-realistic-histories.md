# ADR 0178: Agent Entities Converge on Realistic Histories

- Status: Accepted
- Date: 2026-12-01
- Concepts: [vector clocks and conflicts](../../knowledge/features/sync/vector-clocks-and-conflicts.md)
- Amends: [ADR 0068](./0068-model-checked-agent-convergence.md) (local
  writes succeed their row), [ADR 0055](./0055-banner-nudge-attention-channel.md)
  (nudge merge), [ADR 0111](./0111-a-tracked-person-keeps-their-agent.md)
  (identity decisions)
- Follows: [#5239](https://github.com/matthiasn/lotti/issues/5239),
  [#5240](https://github.com/matthiasn/lotti/issues/5240) (item 8a)

## Context

The bugs fixed in #5230 and #5243 were found by generating histories that can
happen: hosts with host-global counters and clocks that disagree, writing on
the row they hold and syncing in any order. Hand-picked clocks are easy to get
wrong in a way no history produces. #5239 turned that into a permanent
property for agent entities, through the real write path
(`resolveLocalAgentWrite`, stamped as `AgentSyncService` stamps) and the real
receive (`resolveAgentEntityVersions`): every device, and one that saw only
the first version, must end with one row, and the row must keep every G-counter
increment, proposal and decision any version carried.

Change sets and agent state held. Nudges and identities did not, in five ways,
all instances of one rule: a merge must order versions by fields that a
successor never ranks below its predecessor in, and that the merge itself does
not change.

## Decision

1. **A local write is stamped strictly after the row it replaces.**
   `withUpdatedAtNotBefore` lifts `updatedAt` to just past the floor, not to
   it. At the floor, a write on a device whose clock was behind tied its own
   predecessor, and a tie broken by content could keep the predecessor's
   fields. `AgentReplication.tla` models the clamp the same way.
2. **A nudge's quiet state is derived from its events.** A snooze clears a day
   dismissal and a dismissal clears a snooze; taking the later value of each
   field brought back what a later event cleared. Each `NudgeSnooze` and
   `NudgeDayDismissal` carries a Lamport `order` (`nextNudgeQuietOrder`, one
   past the highest the writer saw). The events of the activation with the
   highest order are in force, and among those, chosen concurrently, the later
   deadline — the documented intent. `snoozedUntil`, `dismissedForDayAt` and
   `lastSnoozeDuration` follow from them. Events recorded before the order
   do not compete: a legacy history mixes choices made one after another with
   concurrent ones, and read as concurrent it would bring back a deadline the
   user had already shortened. Without an ordered event the fields keep their
   later values, as before; a new event is ordered past every legacy one. When
   an older client rewrote an event without its order, the merge keeps the
   ordered copy, on every path: a concurrent merge, a dominating write, and a
   local row that dominates the copy it receives. A quiet choice an older
   client made after the ordered event in force, without an order, also
   leaves the fields as that client wrote them.
3. **Activation-scoped nudge fields follow the merged activation.** A dismissal
   of an older activation outranks a rerun, and the merge keeps the higher
   activation count; the quiet state and `staleAt` were taken from the winner,
   so the row held one activation's count and another's state, and the next
   merge read them as one. They now come from the newer activation.
4. **Ties go by content, never by a clock the merge joins or keeps apart.**
   - Two dismissals, or two supersessions, skip the activation step of the
     nudge lifecycle rule: the winner's activation count is not its own.
   - A nudge `updatedAt` tie goes to the winner's fields with every joined
     field cleared (`_withoutJoinedNudgeFields`, through `copyWith` so a new
     accumulator cannot slip into the key). The joined clock decided it before.
   - An identity's lifecycle tie goes to the greater decision (lifecycle, then
     destruction time) on both the concurrent and the dominance path. The
     merged identity keeps the winner's clock, so a successor of one side
     looked like a successor of the row, and its join kept its own lifecycle.
5. **Writers never move a merged "latest" back.** `NudgeInteractions` records
   `lastShownAt` as the later of the stored value and now.

## Consequences

- The property runs 120 generated histories per entity type in the glados
  shard; a one-off run of 3,000 each passed.
- The property found three generator mistakes for each real bug: mutations no
  real writer makes (retiring a dismissed nudge, lowering `staleAt`,
  reactivating without clearing the snooze). A mutation in the test must
  mirror a real writer, or call it.
- An older build drops `order` when it rewrites a nudge; the merge keeps the
  ordered copy where one exists. A history of only unordered events keeps the
  old field rule, and with it the old residual (a snooze and a dismissal
  clearing each other) until the next quiet event is written.
- A local write's `updatedAt` can sit a microsecond after the row it replaces
  rather than at the writer's clock.
- Two concurrent quiet choices on one activation now leave one quiet state,
  the later deadline's, rather than both fields set.
