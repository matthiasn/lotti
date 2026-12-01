# ADR 0177: Change-Set Items Merge by Proposal, Not by Position

- Status: Accepted
- Date: 2026-12-01
- Concepts: [vector clocks and conflicts](../../knowledge/features/sync/vector-clocks-and-conflicts.md),
  [task agents](../../knowledge/features/agents/task-agents.md)
- Amends: [ADR 0067](./0067-model-checked-change-set-lifecycle.md) (item-wise merge)
  and [ADR 0075](./0075-idempotent-change-set-tools.md) (positional effect keys)
- Fixes: [#5237](https://github.com/matthiasn/lotti/issues/5237)

## Context

A change set is one synced row. Concurrent versions merge item by item
(ADR 0067), with items matched by index, and two versions that disagreed on
which proposal an index held fell back to a whole-row winner. Change sets all
share one last-writer-wins time (`createdAt`), so the canonical clock order
picked that winner, and the stored row's clock may already have been a join.

Two devices that edited a task while apart both run its agent
(`AgentWakeCoordination.tla`: a device holding an edit the peer lacks "runs
regardless"), and each wake appends its proposals to the newest open set. At
the first appended index the versions disagreed, and the whole row went to
one side. If a user on the other device had confirmed an item, that decision
and the device's proposals were lost everywhere: the applied item read
pending again, inviting a second confirmation. With a third version, the order
of arrival decided the winner, because the merged row's joined clock outranked
a version that one of its sides did not.

Effect keys were positional too (`<setId>:<index>`, ADR 0075). Two different
proposals appended at one index shared a key, so confirming both derived one
entity.

`ChangeSetLifecycle.tla` could not see either: its rows hold a fixed set of
items, so concurrent appends never happen there.

## Decision

1. **Items are matched by the proposal they are.** An item's identity is the
   position it was written at, its tool, its summary and, for a proposal
   appended to an existing set, a digest of its content taken when it was
   appended (`ChangeItem.proposalId`) — not its current arguments, which a
   placeholder resolution rewrites (`ChangeItemIdentity.identityKey`). Two
   appended proposals with one tool and summary that edit different entities
   are two items.
   The merge keeps every item of either version, merges each matched pair as
   before (revision, then status rank, then content), and orders the result
   by position written at, then tool and summary. The order and every item are
   functions of the versions' items alone, so the merge is commutative and
   associative, and every device reaches one row in any order of arrival.
2. **A moved item keeps its effect.** Where two items share a position, one of
   them, and every item after it, moves. A moved item records the position it
   was written at (`ChangeItem.origin`) and pins that position's effect key,
   so a confirmation made before the move and one made after it apply one
   effect. An item at its own position records neither, so two devices hold
   it the same way.
3. **Appended proposals get keys of their own.** A proposal a wake appends to
   a set that exists confirms under a key of its position and its
   `proposalId` digest of tool, summary and arguments
   (`ChangeItemAppend.appendedAt`): the same proposal appended on two devices
   shares one key, and different proposals, down to the entity they edit, no
   longer do.
4. **Decisions find the proposal the user saw.** `confirmItem`, `rejectItem`
   and `reopenItem` resolve the index the caller saw against the set they read
   again (`currentIndexOf`): the same index while it holds that proposal,
   otherwise where it moved, or a refusal when it is gone. By index alone, a
   tap on a card shown before a merge would decide whatever sits there now.
   The transaction checks it again (`transitionChangeSetItem`). A claim
   writes only while the item at that index is still the proposal the caller
   read, so a merge landing between the read and the claim cannot get another
   proposal marked confirmed. A writer acting on a decision already made — a
   failed dispatch's revert or retraction, an Undo — follows the proposal to
   where the merge moved it instead, or a moved item would stay confirmed
   after its tool failed.
5. **A decision records the position its item was written at.** A
   `ChangeDecisionEntity.itemIndex` is the item's origin (`originAt`), not its
   index at the time, and readers match a decision to an item by that
   position, tool and summary (`ChangeItemIdentity.isDecidedBy`):
   the proposal ledger and an Undo's lookup of the standing decision. Keyed by
   the current index, a rejection of a moved item would close the proposal
   that took its place. The tool is matched too: two proposals written at
   one position can share a summary.

The whole-row fallback remains only against a tombstone.

## Consequences

- No decision or proposal is lost when wakes on two devices append at once,
  and the confirmed item stays confirmed.
- Items can move. The UI shows the merged order; a decision follows the
  proposal, not the position.
- Items move only in sets a wake appends to (`ChangeSetBuilder`). The
  relationship, event and day-plan proposal sets are written whole, so their
  own index-keyed reads are unaffected.
- A decision an older build records after a move carries the item's index at
  the time, not its origin, and the ledger does not match it to the item.
- An interrupted dispatch is resumed by index (`ChangeDispatchIntents`). If a
  merge moves its item in between, the resume finds another item there and,
  as for any item, re-dispatches it only while it is confirmed (tools are
  idempotent per effect key), so the moved item's interrupted dispatch is not
  resumed. This needs a crash mid-dispatch and a concurrent append at once.
- Items confirmed before this change under a shared positional key keep it;
  only new appends get keys of their own.
- A decision records position, tool and summary, not `proposalId`. Two
  appended proposals that share all three and differ only in the entity they
  edit both match the other's decision in the proposal ledger, the agent's
  view; the items' own statuses stay right. Recording the digest on the
  decision would close it.
- An older build drops `origin` and `proposalId` when it rewrites a set, and would read a moved
  item as written where it sits. The order is then still the same on every
  device of that build, but a newer build may merge it differently until the
  next write.
- The set status merge is unchanged (#5236).
