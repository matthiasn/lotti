/// Workspace keys of the goal-agent wake records (ADR 0054).
///
/// Lives in `lib/classes` (the `day_agent_trigger_tokens.dart` precedent)
/// because the shared agent runtime's lease predicate must recognize these
/// without `features/agents` importing the goals feature.
library;

/// The recurring deterministic tick — one per goal agent, re-armed on
/// every run (recurrence by re-arm; no schema change).
const goalCadenceWorkspaceKey = 'goal-cadence';

/// Whether a wake is the daily cadence tick. The cadence record carries its
/// workspace key as a trigger token (the escalation precedent below), since
/// the wake runner sees tokens, not workspaces.
bool goalCadenceTickRequested(Set<String> triggerTokens) =>
    triggerTokens.contains(goalCadenceWorkspaceKey);

/// User-initiated report refresh after an exact-day habit edit.
///
/// This routes the wake through the fact-grounded LLM tier so the standing
/// report visibly acknowledges the edit. Background and synced habit writes
/// carry no such token and remain on the deterministic €0 path.
const goalReportRefreshTriggerToken = 'goal-report-refresh';

bool goalReportRefreshRequested(Set<String> triggerTokens) =>
    triggerTokens.contains(goalReportRefreshTriggerToken);

/// Local coalescing wake that turns accumulated goal evidence into one synced,
/// lease-elected report refresh. It never enters inference directly: Phase A
/// consumes this token and arms the period-scoped scheduled wake below.
const goalDeferredReportRefreshTriggerToken = 'goal-report-refresh-deferred';

bool goalDeferredReportRefreshRequested(Set<String> triggerTokens) =>
    triggerTokens.contains(goalDeferredReportRefreshTriggerToken);

/// Prefix of the token a wake carries when a goal the woken goal follows is
/// done for the day (`AgentLink.goalFollows`).
const goalFollowedDoneTokenPrefix = 'goal-followed-done';

/// The token of the wake a follower gets when [followedAgentId]'s part of
/// today is done.
String goalFollowedDoneTriggerToken(String followedAgentId) =>
    '$goalFollowedDoneTokenPrefix:$followedAgentId';

/// The agent of the followed goal a wake's trigger tokens name as done, or
/// null when the wake is not about a followed goal.
String? goalFollowedDoneFromTriggerTokens(Set<String> triggerTokens) {
  for (final token in triggerTokens) {
    if (token.startsWith('$goalFollowedDoneTokenPrefix:')) {
      return token.substring(goalFollowedDoneTokenPrefix.length + 1);
    }
  }
  return null;
}

/// Prefix of the per-period escalation workspaces. Escalation records are
/// lease-elected: exactly one device runs the LLM tier for a given
/// period's transition.
const goalEscalationWorkspacePrefix = 'goal-escalation';

/// Workspace key of the escalation wake for one evaluation period.
///
/// Scoped per period (ADR 0054's `goal-escalation:<periodKey>`) so an
/// overdue prior period's escalation is never superseded away by the next
/// period's — each period's transition keeps its own record identity.
String goalEscalationWorkspaceKey(String periodKey) =>
    '$goalEscalationWorkspacePrefix:$periodKey';

/// Whether a scheduled-wake workspace is a goal escalation (the lease
/// predicate's test).
bool isGoalEscalationWorkspace(String? workspaceKey) =>
    workspaceKey != null &&
    workspaceKey.startsWith('$goalEscalationWorkspacePrefix:');

/// The escalation period encoded in a wake's trigger tokens, or null when
/// the tokens carry no escalation marker.
///
/// The wake runner signature deliberately has no workspaceKey parameter
/// (the day agent's `digest:` prefix precedent): an escalation wake
/// carries its workspace key as a trigger token, and Phase B is entered
/// exactly when this returns non-null. A cadence or signal wake returns
/// null and stays on the €0 tier.
String? goalEscalationPeriodFromTriggerTokens(Set<String> triggerTokens) {
  for (final token in triggerTokens) {
    if (isGoalEscalationWorkspace(token)) {
      return token.substring(goalEscalationWorkspacePrefix.length + 1);
    }
  }
  return null;
}

/// Prefix of the per-message chat-recovery workspaces.
const goalChatRecoveryWorkspacePrefix = 'goal-chat';

/// Workspace key of the recovery wake for one user message (ADR 0069).
///
/// The author's device answers its own message; this lease-elected record
/// lets exactly one device answer it instead when that never succeeds.
String goalChatRecoveryWorkspaceKey(String messageId) =>
    '$goalChatRecoveryWorkspacePrefix:$messageId';

/// Whether a scheduled-wake workspace is a chat recovery (the lease
/// predicate's test).
bool isGoalChatRecoveryWorkspace(String? workspaceKey) =>
    workspaceKey != null &&
    workspaceKey.startsWith('$goalChatRecoveryWorkspacePrefix:');

/// Prefix of the baseline token an escalation wake carries: the status
/// that was PERSISTED BEFORE the transition that armed the wake.
///
/// Phase A writes the day's register (new status) and the escalation in
/// one transaction, so Phase B cannot reconstruct the pre-write status
/// from storage — a same-day second transition would read its own first
/// write as the baseline and the change would vanish. Encoding it on the
/// wake record preserves the exact transition that justified the spend.
const goalEscalationBaselinePrefix = 'goal-baseline';

/// The baseline token for a pre-transition status name.
String goalEscalationBaselineToken(String statusName) =>
    '$goalEscalationBaselinePrefix:$statusName';

/// The pre-transition status name encoded in an escalation wake's trigger
/// tokens, or null when none was recorded (first-ever evaluation).
String? goalEscalationBaselineFromTriggerTokens(Set<String> triggerTokens) {
  for (final token in triggerTokens) {
    if (token.startsWith('$goalEscalationBaselinePrefix:')) {
      return token.substring(goalEscalationBaselinePrefix.length + 1);
    }
  }
  return null;
}
