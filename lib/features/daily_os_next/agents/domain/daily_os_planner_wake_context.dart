import 'package:lotti/classes/day_agent_trigger_tokens.dart';

/// Explicit day-workspace context for one Daily OS planner wake (ADR 0022).
///
/// A long-lived planner cannot read its target day from mutable agent state;
/// the wake itself must carry the workspace. This object is the workflow's
/// single source of truth for "what day am I operating on" plus the payload
/// IDs extracted deterministically from the trigger tokens.
class DailyOsPlannerWakeContext {
  /// Creates a wake context for an already-resolved [dayId] workspace.
  new({
    required this.dayId,
    required this.triggerTokens,
    this.chatMessageIds = const [],
  });

  /// Builds a context from [triggerTokens] for a [dayId] the caller has
  /// already resolved (via [resolvePlannerWakeDay] plus any fallback).
  ///
  /// Payload IDs are extracted with the deterministic helpers from
  /// `day_agent_trigger_tokens.dart`.
  factory fromTokens({
    required String dayId,
    required Set<String> triggerTokens,
  }) {
    return DailyOsPlannerWakeContext(
      dayId: dayId,
      triggerTokens: Set.unmodifiable(triggerTokens),
      chatMessageIds: chatMessageIdsFromTriggerTokens(triggerTokens),
    );
  }

  /// Day workspace this wake operates on (`dayplan-YYYY-MM-DD`).
  final String dayId;

  /// Raw trigger tokens the wake was enqueued with.
  final Set<String> triggerTokens;

  /// Messages the user wrote in the day's planning chat that this wake
  /// answers, sorted.
  final List<String> chatMessageIds;

  /// Whether the wake answers the user in the day's planning chat.
  bool get isChatWake => chatMessageIds.isNotEmpty;

  /// Whether this is a coordinator digest wake anchored to this context's
  /// day (ADR 0032 phase 3).
  bool get isDigestWake => triggerTokens.contains(dayAgentDigestToken(dayId));
}
