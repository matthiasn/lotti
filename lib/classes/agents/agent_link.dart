import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lotti/classes/vector_clock.dart';

part 'agent_link.freezed.dart';
part 'agent_link.g.dart';

@Freezed(fallbackUnion: 'basic')
abstract class AgentLink with _$AgentLink {
  const factory basic({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = BasicAgentLink;

  const factory agentState({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = AgentStateLink;

  const factory messagePrev({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = MessagePrevLink;

  /// Reference from a consuming message ([fromId]) to a content-addressed
  /// payload ([toId] = the payload's `contentDigest`), per ADR 0020.
  ///
  /// Provenance and canonical-ordering metadata live **on the reference, not
  /// the payload**, so one shared payload can be pointed at by many references
  /// with distinct provenance:
  /// - [contentEntryId] — the originating journal entity (provenance);
  /// - [sourceCreatedAt] — the source's chronological position, snapshotted at
  ///   capture time so the canonical assembly order is a pure function of the
  ///   log and never a live read of the (mutable) journal.
  ///
  /// Both are nullable: links written before ADR 0020 — and non-input payload
  /// references — simply carry neither.
  const factory messagePayload({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    String? contentEntryId,
    DateTime? sourceCreatedAt,
    DateTime? deletedAt,
  }) = MessagePayloadLink;

  const factory toolEffect({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = ToolEffectLink;

  const factory agentTask({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = AgentTaskLink;

  /// Links a submitted Daily OS capture to one parsed item.
  /// [fromId] = capture ID, [toId] = parsed item ID.
  const factory captureToParsedItem({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = CaptureToParsedItemLink;

  /// Links one parsed Daily OS capture item to its matched task.
  /// [fromId] = parsed item ID, [toId] = task ID.
  const factory parsedItemToTask({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = ParsedItemToTaskLink;

  /// Links a submitted Daily OS capture to its drafted plan.
  /// [fromId] = capture ID, [toId] = day-plan entity ID.
  const factory captureToPlan({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = CaptureToPlanLink;

  /// Links an attention request to an evidence source.
  /// [fromId] = attention request ID, [toId] = evidence entity ID.
  const factory attentionRequestEvidence({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = AttentionRequestEvidenceLink;

  /// Links a planner award to the request it selected.
  /// [fromId] = attention award ID, [toId] = attention request ID.
  const factory attentionAwardRequest({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = AttentionAwardRequestLink;

  /// Links a planner award to the day plan it proposes to modify.
  /// [fromId] = attention award ID, [toId] = day-plan entity ID.
  const factory attentionAwardPlan({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = AttentionAwardPlanLink;

  const factory templateAssignment({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = TemplateAssignmentLink;

  const factory improverTarget({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = ImproverTargetLink;

  const factory agentProject({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = AgentProjectLink;

  /// Links an event agent to the event it narrates.
  /// [fromId] = agent ID, [toId] = event ID. Lets `slots.activeEventId` be
  /// derived from the synced log like the other active-slot links
  /// (State-as-Projection).
  const factory agentEvent({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = AgentEventLink;

  /// Links a goal agent to the goal it coaches.
  /// [fromId] = agent ID, [toId] = goal entry ID.
  ///
  /// The goal itself is a `JournalEntity.goal` in the journal database — the
  /// store the backup catalog marks required — so this link points from the
  /// disposable side at durable, user-authored content. Losing the agent
  /// database costs the user their coach, never their goal or its check-ins.
  const factory agentGoal({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = AgentGoalLink;

  /// Links a day agent to the day it plans.
  /// [fromId] = agent ID, [toId] = day ID. Lets `slots.activeDayId` be derived
  /// from the synced log like the other active-slot links (State-as-Projection).
  const factory agentDay({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = AgentDayLink;

  /// Links a relationship agent to the relationship it watches (ADR 0059
  /// Decision 2; the `agentTask`/`agentProject` precedent).
  const factory agentRelationship({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = AgentRelationshipLink;

  /// One goal follows another: the day the followed goal's part is done is
  /// a wake for the follower's agent.
  /// [fromId] = the follower's agent ID, [toId] = the followed goal's agent
  /// ID.
  const factory goalFollows({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = GoalFollowsLink;

  /// Links a template to its assigned soul document.
  /// [fromId] = template ID, [toId] = soul document ID.
  const factory soulAssignment({
    required String id,
    required String fromId,
    required String toId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required VectorClock? vectorClock,
    DateTime? deletedAt,
  }) = SoulAssignmentLink;

  factory fromJson(Map<String, dynamic> json) => _$AgentLinkFromJson(json);
}

/// Shared selection helper for resolving the "primary" link when multiple
/// links of the same type point at the same target.
///
/// Sorts by `createdAt` descending, then `id` descending, and returns the
/// first element. This is the canonical tie-breaking strategy used by task
/// agent services, project agent services, and the activity monitor.
extension AgentLinkSelection on List<AgentLink> {
  /// Returns a new list ordered by selection priority.
  ///
  /// Links are sorted by `createdAt` descending, then `id` descending.
  List<AgentLink> orderedPrimaryFirst() {
    final sorted = toList()
      ..sort((a, b) {
        final byCreatedAt = b.createdAt.compareTo(a.createdAt);
        if (byCreatedAt != 0) return byCreatedAt;
        return b.id.compareTo(a.id);
      });
    return sorted;
  }

  /// Returns the most recently created link, breaking ties by ID.
  ///
  /// Throws [StateError] if the list is empty.
  AgentLink selectPrimary() {
    if (isEmpty) {
      throw StateError('Cannot select a primary link from an empty list.');
    }
    final sorted = orderedPrimaryFirst();
    return sorted.first;
  }
}

/// Soft-delete helper for [AgentLink] union variants.
///
/// Freezed unions require exhaustive `.map()` calls even when every case does
/// the same thing. This extension centralizes the boilerplate.
extension AgentLinkSoftDelete on AgentLink {
  /// Returns a copy with [deletedAt] and [updatedAt] set to [at].
  AgentLink softDeleted(DateTime at) => map(
    basic: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    agentState: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    messagePrev: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    messagePayload: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    toolEffect: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    agentTask: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    captureToParsedItem: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    parsedItemToTask: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    captureToPlan: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    attentionRequestEvidence: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    attentionAwardRequest: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    attentionAwardPlan: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    templateAssignment: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    improverTarget: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    agentProject: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    agentEvent: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    agentGoal: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    agentDay: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    agentRelationship: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    goalFollows: (l) => l.copyWith(deletedAt: at, updatedAt: at),
    soulAssignment: (l) => l.copyWith(deletedAt: at, updatedAt: at),
  );
}
