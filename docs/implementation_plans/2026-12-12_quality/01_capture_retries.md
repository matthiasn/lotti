# 1. Make direct task creation safe to retry

**Contract.** Within a profile, retrying one authorized capture decision must
return the same task and converge on one live link. Two separate captures with
identical text remain separate. Calls without a capture ID keep their current
independent-create behavior.

## Implementation

1. In the [direct tool handler](../../../lib/features/daily_os_next/agents/service/day_agent_capture_service_tools.dart),
   validate the supplied item before any write. Require a live parsed item
   belonging to the caller. Keep the existing identity and category checks.
   If a live match already exists, confirm it is accessible. Return a
   compatible match and refuse conflicting requests without rewriting it.
2. Follow the [proposal ID pattern](../../../lib/features/daily_os_next/agents/service/day_agent_task_proposals.dart)
   with a distinct namespace for capture decisions. Use a stable key derived
   from the agent, capture item and decision identity. Explicit unlink followed
   by a fresh decision must have a new identity. Define and persist that
   boundary before enabling replay. Never infer identity from title or time.
3. Pass the stable ID through the existing task factory. Reuse the deleted-task
   protection in [block actions](../../../lib/features/daily_os_next/agents/service/day_agent_block_actions.dart).
   Check the journal's write semantics for concurrent inserts. Use an atomic
   claim or insert-if-absent and reread the winner. A preliminary read alone
   leaves a race. If the task survived but its default agent did not, let
   a retry complete the missing assignment. Respect existing and deliberately
   removed assignments. Use the [agent service](../../../lib/features/agents/service/task_agent_service.dart)
   to check uniqueness in the transaction that creates the agent.
4. Recover runtime setup even when the assignment exists. The
   [sync service](../../../lib/features/agents/sync/agent_sync_service.dart)
   can throw during outbox enqueue after committing the agent. At that
   boundary, reread the committed assignment and finish setup for the same
   agent before reporting the delivery error. Share the normal setup path
   with recovery. Notify observers, register subscriptions and mirror the
   persisted settings for eligible agents. Deduplicate the creation wake by
   agent ID and respect disabled inference. Retry delivery independently.
5. Recheck the item in the agent transaction before linking. If the journal
   write survived a failed transaction, resume the missing association.
   Preserve a newer manual match and report the conflict. Keep chat's
   approval requirement unchanged.

## Acceptance

Extend the [capture tests](../../../test/features/daily_os_next/agents/service/day_agent_capture_service_test.dart)
with a real journal for persistence assertions. Hold both requests at the
write boundary, release them together and count rows, live links and agent
starts. Repeat after throwing on link save and recreating the service.

- [ ] A retry returns the original ID, one persisted task and one live link.
- [ ] Interrupt between task persistence and default agent assignment. Race
      two retries and verify one agent start and one active capture link.
- [ ] Fail outbox enqueue immediately after the agent transaction commits.
      Keep the same service alive and verify the assignment notification,
      subscription, wake settings and one creation wake for the existing
      agent. Replay and check that no second agent or wake appears. Repeat
      with inference disabled and expect no subscription or wake.
- [ ] Missing, foreign or deleted items cause zero task writes. Retrying a
      deleted task never resurrects it.
- [ ] Explicit unlink, a competing manual match, distinct captures with the
      same phrase and calls without an item each follow the contract above.
- [ ] A generated replay history preserves user edits across retries. Record
      any failing seed as a minimal deterministic regression.

[Back to the quality review](../../research/2026-12-12_quality_review.md)
