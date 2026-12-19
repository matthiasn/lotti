/// Wake trigger-token vocabulary for the Daily OS planner (ADR 0022).
///
/// Tokens are the wire contract between enqueue sites and the planner
/// workflow. Every day-scoped wake carries an explicit day workspace token
/// (`planning_day:<dayId>`); chat-message and digest tokens ride alongside it.
///
/// All extractors in this file are deterministic under merged token sets:
/// once one planner identity owns many day workspaces, a queued job may
/// carry tokens for more than one day, and "first match from a `Set`" is
/// not a stable answer. Extraction is therefore exhaustive and ordered
/// ([chatMessageIdsFromTriggerTokens], [resolvePlannerWakeDay]).
library;

/// Wake-queue workspace-key prefix for a Daily OS day workspace.
///
/// The wake queue partitions superseding, dedupe, and token-merge by
/// `(agentId, workspaceKey)` (ADR 0022). The planner tags every day-scoped
/// wake with `day:<dayId>` so jobs for different days under one identity never
/// collide. This is the queue partition key, distinct from the trigger tokens
/// rendered into the prompt.
const dayAgentWorkspacePrefix = 'day:';

/// Builds the wake-queue workspace key for the [dayId] day workspace.
String dayAgentWorkspaceKey(String dayId) => '$dayAgentWorkspacePrefix$dayId';

/// The `dayplan-…` id embedded in a `day:<dayId>` workspace key, or `null` when
/// [workspaceKey] is not a day workspace (e.g. the coordinator digest lane
/// `coordinator:digest`, which is deliberately not a `day:` partition).
String? dayIdFromWorkspaceKey(String workspaceKey) =>
    workspaceKey.startsWith(dayAgentWorkspacePrefix) &&
        workspaceKey.length > dayAgentWorkspacePrefix.length
    ? workspaceKey.substring(dayAgentWorkspacePrefix.length)
    : null;

/// Wake trigger token prefix that scopes a wake to a day workspace.
///
/// `planning_day:<dayId>` is the authoritative day-workspace claim on a
/// wake (ADR 0022 Decision 4). Mode tokens may corroborate it but the
/// workspace token is what enqueue sites must include on every day-scoped
/// wake.
const dayAgentPlanningDayPrefix = 'planning_day:';

/// Wake trigger token prefix that marks a coordinator digest wake
/// (ADR 0032 phase 3). Carries the digest's target day (today) so day
/// resolution and week context anchor to the current day.
const dayAgentDigestPrefix = 'digest:';

/// Wake scheduling reason used for coordinator digest wakes.
const dayAgentDigestReason = 'digest';

/// Wake-queue workspace key for coordinator digest wakes: a single
/// coordinator-scoped lane, deliberately NOT a `day:<dayId>` workspace so a
/// digest never coalesces with (or supersedes) a day's plan work.
const coordinatorDigestWorkspaceKey = 'coordinator:digest';

/// Wake trigger token prefix an older build put on the wakes its durable
/// outbox drove (capture parse, draft, refine; removed per ADR 0181).
///
/// No longer issued. The orchestrator still leaves a wake carrying one to the
/// outbox that owned it, so a leftover from before an upgrade is not re-run.
const dayAgentProcessingJobPrefix = 'processing_job:';

/// Prefix of the token that wakes a day's planner to answer a message the
/// user wrote in that day's planning chat.
const dayAgentChatMessagePrefix = 'day_chat_message:';

/// Trigger token for the day-chat message [messageId].
String dayAgentChatMessageToken(String messageId) =>
    '$dayAgentChatMessagePrefix$messageId';

/// Every day-chat message id advertised on a trigger-token set, sorted.
List<String> chatMessageIdsFromTriggerTokens(Set<String> triggerTokens) =>
    _idsForPrefix(triggerTokens, dayAgentChatMessagePrefix)..sort();

/// Creates the planning-day workspace trigger token for [dayId].
String dayAgentPlanningDayToken(String dayId) {
  return '$dayAgentPlanningDayPrefix$dayId';
}

/// Creates the digest wake trigger token anchored to [dayId] (today).
String dayAgentDigestToken(String dayId) {
  return '$dayAgentDigestPrefix$dayId';
}

List<String> _idsForPrefix(Set<String> tokens, String prefix) {
  final out = <String>[];
  for (final token in tokens) {
    if (token.startsWith(prefix)) {
      final id = token.substring(prefix.length).trim();
      if (id.isNotEmpty) out.add(id);
    }
  }
  return out;
}

/// Day workspace claimed by a trigger-token set.
///
/// Produced by [resolvePlannerWakeDay]. A wake resolves to a day only when
/// every day-scoped token on the set agrees on a single workspace;
/// disagreement is surfaced as ambiguity instead of an arbitrary pick so the
/// workflow can fail fast (ADR 0022 Decision 3).
class PlannerWakeDayResolution {
  /// Creates a resolution over the distinct day [candidates] found.
  const new({required this.candidates});

  /// All distinct day IDs advertised by day-scoped tokens.
  final Set<String> candidates;

  /// Whether the token set claims more than one day workspace.
  bool get isAmbiguous => candidates.length > 1;

  /// The single claimed day workspace, or `null` when none or ambiguous.
  String? get dayId => candidates.length == 1 ? candidates.first : null;
}

/// Resolves the day workspace claimed by [triggerTokens].
///
/// Considers the day-carrying token families: `planning_day:` and `digest:`.
PlannerWakeDayResolution resolvePlannerWakeDay(Set<String> triggerTokens) {
  const dayPrefixes = [
    dayAgentPlanningDayPrefix,
    dayAgentDigestPrefix,
  ];
  final candidates = <String>{};
  for (final token in triggerTokens) {
    for (final prefix in dayPrefixes) {
      if (token.startsWith(prefix)) {
        final dayId = token.substring(prefix.length).trim();
        if (dayId.isNotEmpty) candidates.add(dayId);
      }
    }
  }
  return PlannerWakeDayResolution(candidates: candidates);
}
