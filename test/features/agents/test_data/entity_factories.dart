import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_report_section.dart';
import 'package:lotti/classes/agents/attention_negotiation.dart';
import 'package:lotti/classes/day_agent_plan_models.dart';
import 'package:lotti/classes/day_briefing_data.dart';
import 'package:lotti/classes/day_directive_models.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/g_counter.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';

import 'constants.dart';

// ── Entity factories ──────────────────────────────────────────────────────────

AgentIdentityEntity makeTestIdentity({
  String id = kTestAgentId,
  String agentId = kTestAgentId,
  String kind = 'task_agent',
  String displayName = 'Test Agent',
  AgentLifecycle lifecycle = AgentLifecycle.active,
  AgentInteractionMode mode = AgentInteractionMode.autonomous,
  Set<String> allowedCategoryIds = const {},
  String currentStateId = 'state-001',
  AgentConfig config = const AgentConfig(),
  DateTime? createdAt,
  DateTime? updatedAt,
  VectorClock? vectorClock,
}) {
  return AgentDomainEntity.agent(
    id: id,
    agentId: agentId,
    kind: kind,
    displayName: displayName,
    lifecycle: lifecycle,
    mode: mode,
    allowedCategoryIds: allowedCategoryIds,
    currentStateId: currentStateId,
    config: config,
    createdAt: createdAt ?? kAgentTestDate,
    updatedAt: updatedAt ?? kAgentTestDate,
    vectorClock: vectorClock,
  ) as AgentIdentityEntity;
}

/// A goal's spec version. [criteria] defaults to an empty composite, which no
/// signal reads — pass the leaves a test is about.
GoalSpecVersionEntity makeTestGoalSpecVersion({
  String id = 'goal-spec-001',
  String agentId = kTestAgentId,
  int version = 1,
  GoalSpecVersionStatus status = GoalSpecVersionStatus.active,
  String authoredBy = 'user',
  String title = 'Test goal',
  String statement = 'Test goal statement',
  GoalCriterion criteria = const GoalCriterion.allOf(
    criterionId: 'goal',
    criteria: [],
  ),
  bool? checkInsAreSubstance,
  DateTime? createdAt,
}) {
  return AgentDomainEntity.goalSpecVersion(
    id: id,
    agentId: agentId,
    version: version,
    status: status,
    authoredBy: authoredBy,
    title: title,
    statement: statement,
    criteria: criteria,
    createdAt: createdAt ?? kAgentTestDate,
    vectorClock: null,
    checkInsAreSubstance: checkInsAreSubstance,
  ) as GoalSpecVersionEntity;
}

AgentStateEntity makeTestState({
  String id = 'state-001',
  String agentId = kTestAgentId,
  int revision = 1,
  AgentSlots slots = const AgentSlots(),
  DateTime? updatedAt,
  VectorClock? vectorClock,
  // Convenience: a plain int wraps into a single-host G-counter whose value is
  // that int, so existing call sites keep passing an int.
  int wakeCounter = 0,
  bool awaitingContent = false,
  int consecutiveFailureCount = 0,
  Map<String, int> toolCounterByKey = const {},
  DateTime? lastWakeAt,
  DateTime? lastWakeFailedAt,
  DateTime? nextWakeAt,
  DateTime? sleepUntil,
  DateTime? scheduledWakeAt,
  DateTime? unmetRequestAt,
  String? unmetRequestReason,
  DateTime? unmetRequestClearedAt,
}) {
  return AgentDomainEntity.agentState(
    id: id,
    agentId: agentId,
    revision: revision,
    // The unmet-request watermarks live in the slots; the named
    // parameters are a convenience over `slots.copyWith`.
    slots:
        unmetRequestAt == null &&
            unmetRequestReason == null &&
            unmetRequestClearedAt == null
        ? slots
        : slots.copyWith(
            unmetRequestAt: unmetRequestAt,
            unmetRequestReason: unmetRequestReason,
            unmetRequestClearedAt: unmetRequestClearedAt,
          ),
    updatedAt: updatedAt ?? kAgentTestDate,
    vectorClock: vectorClock,
    wakeCounter: wakeCounter == 0
        ? const GCounter.empty()
        : GCounter({'test-host': wakeCounter}),
    awaitingContent: awaitingContent,
    consecutiveFailureCount: consecutiveFailureCount,
    toolCounterByKey: toolCounterByKey,
    lastWakeAt: lastWakeAt,
    lastWakeFailedAt: lastWakeFailedAt,
    nextWakeAt: nextWakeAt,
    sleepUntil: sleepUntil,
    scheduledWakeAt: scheduledWakeAt,
  ) as AgentStateEntity;
}

AgentMessageEntity makeTestMessage({
  String id = 'msg-001',
  String agentId = kTestAgentId,
  String threadId = 'thread-001',
  AgentMessageKind kind = AgentMessageKind.thought,
  DateTime? createdAt,
  VectorClock? vectorClock,
  AgentMessageMetadata? metadata,
  String? contentEntryId,
  String? prevMessageId,
  // Convenience shortcuts — used when [metadata] is not provided.
  String? toolName,
  String? errorMessage,
  String? runKey,
}) {
  return AgentDomainEntity.agentMessage(
    id: id,
    agentId: agentId,
    threadId: threadId,
    kind: kind,
    createdAt: createdAt ?? kAgentTestDate,
    vectorClock: vectorClock,
    metadata:
        metadata ??
        AgentMessageMetadata(
          toolName: toolName,
          errorMessage: errorMessage,
          runKey: runKey,
        ),
    contentEntryId: contentEntryId,
    prevMessageId: prevMessageId,
  ) as AgentMessageEntity;
}

AgentMessagePayloadEntity makeTestMessagePayload({
  String id = 'payload-001',
  String agentId = kTestAgentId,
  DateTime? createdAt,
  VectorClock? vectorClock,
  Map<String, Object?> content = const {'text': 'Payload content'},
}) {
  return AgentDomainEntity.agentMessagePayload(
    id: id,
    agentId: agentId,
    createdAt: createdAt ?? kAgentTestDate,
    vectorClock: vectorClock,
    content: content,
  ) as AgentMessagePayloadEntity;
}

/// One recalled observation, as `recallAgentObservations` returns it.
RecalledObservation makeTestRecalledObservation(
  String text, {
  String id = 'observation-001',
  DateTime? at,
  ObservationPriority priority = ObservationPriority.routine,
  ObservationCategory category = ObservationCategory.operational,
}) => (
  id: id,
  at: at ?? kAgentTestDate,
  text: text,
  priority: priority,
  category: category,
);

AgentReportEntity makeTestReport({
  String id = 'report-001',
  String agentId = kTestAgentId,
  String scope = 'current',
  DateTime? createdAt,
  VectorClock? vectorClock,
  String content = '# Test Report\n\nEverything is fine.',
  String? tldr,
  String? oneLiner,
  double? confidence,
  Map<String, Object?> provenance = const {},
  List<AgentReportSection> sections = const [],
}) {
  return AgentDomainEntity.agentReport(
    id: id,
    agentId: agentId,
    scope: scope,
    createdAt: createdAt ?? kAgentTestDate,
    vectorClock: vectorClock,
    content: content,
    tldr: tldr,
    oneLiner: oneLiner,
    sections: sections,
    confidence: confidence,
    provenance: provenance,
  ) as AgentReportEntity;
}

AgentReportHeadEntity makeTestReportHead({
  String id = 'head-001',
  String agentId = kTestAgentId,
  String scope = 'current',
  String reportId = 'report-001',
  DateTime? updatedAt,
  VectorClock? vectorClock,
}) {
  return AgentDomainEntity.agentReportHead(
    id: id,
    agentId: agentId,
    scope: scope,
    reportId: reportId,
    updatedAt: updatedAt ?? kAgentTestDate,
    vectorClock: vectorClock,
  ) as AgentReportHeadEntity;
}

CaptureEntity makeTestCapture({
  String id = 'capture-001',
  String agentId = kTestAgentId,
  String transcript = 'Captured transcript',
  DateTime? capturedAt,
  DateTime? createdAt,
  VectorClock? vectorClock,
  String dayId = '',
  String? audioRef,
}) {
  return AgentDomainEntity.capture(
    id: id,
    agentId: agentId,
    transcript: transcript,
    capturedAt: capturedAt ?? kAgentTestDate,
    createdAt: createdAt ?? kAgentTestDate,
    vectorClock: vectorClock,
    dayId: dayId,
    audioRef: audioRef,
  ) as CaptureEntity;
}

ParsedItemEntity makeTestParsedItem({
  String id = 'parsed-001',
  String agentId = kTestAgentId,
  String captureId = 'capture-001',
  ParsedItemKind kind = ParsedItemKind.newTask,
  String title = 'Parsed item',
  String categoryId = 'category-001',
  ParsedItemConfidence confidence = ParsedItemConfidence.high,
  double confidenceScore = 0.9,
  DateTime? createdAt,
  VectorClock? vectorClock,
  bool lowConfidence = false,
  String? spokenPhrase,
  String? matchedTaskId,
  int? estimateMinutes,
}) {
  return AgentDomainEntity.parsedItem(
    id: id,
    agentId: agentId,
    captureId: captureId,
    kind: kind,
    title: title,
    categoryId: categoryId,
    confidence: confidence,
    confidenceScore: confidenceScore,
    createdAt: createdAt ?? kAgentTestDate,
    vectorClock: vectorClock,
    lowConfidence: lowConfidence,
    spokenPhrase: spokenPhrase,
    matchedTaskId: matchedTaskId,
    estimateMinutes: estimateMinutes,
  ) as ParsedItemEntity;
}

DayPlanEntity makeTestDayPlan({
  String? id,
  String agentId = kTestAgentId,
  String dayId = 'dayplan-2026-05-25',
  DateTime? planDate,
  DayPlanData? data,
  List<DayAgentEnergyBand> energyBands = const [],
  int capacityMinutes = 480,
  int scheduledMinutes = 0,
  DateTime? createdAt,
  DateTime? updatedAt,
  VectorClock? vectorClock,
}) {
  final resolvedPlanDate = planDate ?? kAgentTestDate;
  return AgentDomainEntity.dayPlan(
    id: id ?? 'day_agent_plan:$dayId',
    agentId: agentId,
    dayId: dayId,
    planDate: resolvedPlanDate,
    data:
        data ??
        DayPlanData(
          planDate: resolvedPlanDate,
          status: const DayPlanStatus.draft(),
        ),
    energyBands: energyBands,
    capacityMinutes: capacityMinutes,
    scheduledMinutes: scheduledMinutes,
    createdAt: createdAt ?? kAgentTestDate,
    updatedAt: updatedAt ?? kAgentTestDate,
    vectorClock: vectorClock,
  ) as DayPlanEntity;
}

DaySummaryEntity makeTestDaySummary({
  String? id,
  String agentId = kTestAgentId,
  String dayId = 'dayplan-2026-05-25',
  String text = 'Client emergency ate the evening; gym dropped.',
  DateTime? createdAt,
  DateTime? updatedAt,
  DateTime? deletedAt,
}) {
  return AgentDomainEntity.daySummary(
    id: id ?? 'day_agent_summary:$dayId',
    agentId: agentId,
    dayId: dayId,
    text: text,
    createdAt: createdAt ?? kAgentTestDate,
    updatedAt: updatedAt ?? kAgentTestDate,
    vectorClock: null,
    deletedAt: deletedAt,
  ) as DaySummaryEntity;
}

EveningPlanEntity makeTestEveningPlan({
  String? id,
  String agentId = 'daily_os_planner',
  String dayId = 'dayplan-2026-05-25',
  EveningPlanData? data,
  DateTime? createdAt,
  DateTime? updatedAt,
  DateTime? deletedAt,
}) {
  return AgentDomainEntity.eveningPlan(
    id: id ?? 'evening_plan:$dayId',
    agentId: agentId,
    dayId: dayId,
    data: data ?? EveningPlanData(planDate: DateTime(2026, 5, 25)),
    createdAt: createdAt ?? kAgentTestDate,
    updatedAt: updatedAt ?? kAgentTestDate,
    vectorClock: null,
    deletedAt: deletedAt,
  ) as EveningPlanEntity;
}

DayTaskNotesEntity makeTestDayTaskNotes({
  String dayId = 'dayplan-2026-05-25',
  Map<String, String> lines = const {'task-1': 'Patched the feeder.'},
  DateTime? createdAt,
  DateTime? updatedAt,
  DateTime? deletedAt,
}) {
  return AgentDomainEntity.dayTaskNotes(
    id: 'day_task_notes:$dayId',
    agentId: 'daily_os_planner',
    dayId: dayId,
    lines: lines,
    createdAt: createdAt ?? kAgentTestDate,
    updatedAt: updatedAt ?? kAgentTestDate,
    vectorClock: null,
    deletedAt: deletedAt,
  ) as DayTaskNotesEntity;
}

DayBriefingEntity makeTestDayBriefing({
  String dayId = 'dayplan-2026-05-25',
  DayBriefingData data = const DayBriefingData(
    lead: 'The feeder comes first.',
    mayNamePrivate: false,
  ),
  DateTime? createdAt,
  DateTime? updatedAt,
  DateTime? deletedAt,
}) {
  return AgentDomainEntity.dayBriefing(
    id: 'day_briefing:$dayId',
    agentId: 'daily_os_planner',
    dayId: dayId,
    data: data,
    createdAt: createdAt ?? kAgentTestDate,
    updatedAt: updatedAt ?? kAgentTestDate,
    vectorClock: null,
    deletedAt: deletedAt,
  ) as DayBriefingEntity;
}

DayDirectiveEntity makeTestDayDirective({
  String? id,
  String agentId = 'daily_os_planner',
  String dayId = 'dayplan-2026-05-25',
  DateTime? planDate,
  String directiveRevisionId = 'rev-1',
  DateTime? issuedAt,
  List<DayDirectiveCommitment> commitments = const [],
  DayCapacityBudget? capacityBudget,
  List<DayCarryOverItem> carryOver = const [],
  List<String> constraints = const [],
  List<String> attentionNotes = const [],
  DateTime? createdAt,
  DateTime? updatedAt,
  VectorClock? vectorClock,
  DateTime? deletedAt,
}) {
  return AgentDomainEntity.dayDirective(
    id: id ?? 'day_directive:$dayId',
    agentId: agentId,
    dayId: dayId,
    planDate: planDate ?? DateTime(2026, 5, 25),
    directiveRevisionId: directiveRevisionId,
    issuedAt: issuedAt ?? kAgentTestDate,
    commitments: commitments,
    capacityBudget: capacityBudget,
    carryOver: carryOver,
    constraints: constraints,
    attentionNotes: attentionNotes,
    createdAt: createdAt ?? kAgentTestDate,
    updatedAt: updatedAt ?? kAgentTestDate,
    vectorClock: vectorClock,
    deletedAt: deletedAt,
  ) as DayDirectiveEntity;
}

DayStatusEventEntity makeTestDayStatusEvent({
  String? id,
  String agentId = 'day_agent:dayplan-2026-05-25',
  String dayId = 'dayplan-2026-05-25',
  DayStatusKind status = DayStatusKind.attentionNeeded,
  List<DayStatusReason> reasons = const [DayStatusReason.overCommitted],
  String note = 'Requested work exceeds the remaining capacity.',
  DateTime? raisedAt,
  DateTime? createdAt,
  VectorClock? vectorClock,
  DateTime? deletedAt,
}) {
  return AgentDomainEntity.dayStatusEvent(
    id: id ?? 'day_status:$dayId:event-1',
    agentId: agentId,
    dayId: dayId,
    status: status,
    reasons: reasons,
    note: note,
    raisedAt: raisedAt ?? kAgentTestDate,
    createdAt: createdAt ?? kAgentTestDate,
    vectorClock: vectorClock,
    deletedAt: deletedAt,
  ) as DayStatusEventEntity;
}

WeekRollupEntity makeTestWeekRollup({
  String? id,
  String agentId = 'daily_os_planner',
  DateTime? weekStart,
  Map<String, int> plannedMinutesByCategory = const {'cat-work': 480},
  Map<String, int> recordedMinutesByCategory = const {'cat-work': 300},
  int daysWithPlans = 5,
  DateTime? createdAt,
  DateTime? updatedAt,
  VectorClock? vectorClock,
  DateTime? deletedAt,
  String? bucketingRule = recordedLocalBucketingRule,
}) {
  final start = weekStart ?? DateTime.utc(2026, 5, 18);
  return AgentDomainEntity.weekRollup(
    id: id ?? 'week_rollup_v2:2026-05-18',
    agentId: agentId,
    weekStart: start,
    plannedMinutesByCategory: plannedMinutesByCategory,
    recordedMinutesByCategory: recordedMinutesByCategory,
    daysWithPlans: daysWithPlans,
    createdAt: createdAt ?? kAgentTestDate,
    updatedAt: updatedAt ?? kAgentTestDate,
    vectorClock: vectorClock,
    deletedAt: deletedAt,
    bucketingRule: bucketingRule,
  ) as WeekRollupEntity;
}

AttentionRequestEntity makeTestAttentionRequest({
  String id = 'attention-request-001',
  String agentId = kTestAgentId,
  String? targetId = 'task-001',
  String? targetKind = 'task',
  VectorClock? vectorClock,
}) {
  return AgentDomainEntity.attentionRequest(
    id: id,
    agentId: agentId,
    kind: AttentionRequestKind.task,
    title: 'Focus block',
    categoryId: 'work',
    requestedMinutes: 45,
    impact: 4,
    urgency: 3,
    energyFit: AttentionEnergyFit.high,
    evidenceRefs: const [],
    scopeKind: AttentionClaimScopeKind.dateRange,
    targetId: targetId,
    targetKind: targetKind,
    createdAt: kAgentTestDate,
    vectorClock: vectorClock,
  ) as AttentionRequestEntity;
}
