import 'package:lotti/features/daily_os_next/logic/day_agent_interface.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';

import 'mock_day_agent_planning.dart';

/// Scripted [DayAgentInterface] for widget tests: no plan, no pending
/// changes, and a scripted planning/shutdown half ([MockDayAgentPlanning])
/// with an artificial latency so loading states render.
class MockDayAgent implements DayAgentInterface {
  /// Creates a scripted day agent and wires its planning collaborator.
  new({
    Duration pendingLatency = const Duration(milliseconds: 180),
    Duration triageLatency = const Duration(milliseconds: 120),
    Duration draftLatency = const Duration(milliseconds: 400),
    Duration summarizeLatency = const Duration(milliseconds: 120),
  }) : _planning = MockDayAgentPlanning(
         draftLatency: draftLatency,
         triageLatency: triageLatency,
         summarizeLatency: summarizeLatency,
         pendingLatency: pendingLatency,
       );

  final MockDayAgentPlanning _planning;

  @override
  Future<DraftPlan?> currentPlanForDate(DateTime date) async => null;

  @override
  Future<List<PlanDiff>> pendingDiffsForDate(DateTime date) async => const [];

  @override
  Future<PlanDiff?> diffForId(DateTime date, String changeSetId) async {
    for (final diff in await pendingDiffsForDate(date)) {
      if (diff.id == changeSetId) return diff;
    }
    return null;
  }

  @override
  Future<DayTaskProposal?> taskProposalForId(
    DateTime date,
    String id,
  ) async => null;

  @override
  Future<String?> resolveTaskProposal(
    DateTime date,
    String id, {
    required bool create,
  }) async => null;

  @override
  Future<void> recategorizeTaskProposal(
    DateTime date,
    String id,
    String categoryId,
  ) async {}

  @override
  Future<bool> deletePlanForDate(DateTime date) async => true;

  // The scripted plans do not change: a demo card is looked at, not decided.
  @override
  Future<void> saveDiff(
    PlanDiff diff, {
    List<String> leaveOpenTaskIds = const [],
  }) async {}

  @override
  Future<void> discardDiff(PlanDiff diff) async {}

  @override
  Future<void> undoDiff(PlanDiff diff) async {}

  @override
  Future<void> setChangeRemoved(
    PlanDiff diff,
    PlanDiffChange change, {
    required bool removed,
  }) async {}

  @override
  Future<void> addTaskToDiff(
    PlanDiff diff, {
    required String taskId,
    required DateTime start,
    required DateTime end,
  }) async {}

  @override
  Future<void> settleGoalOffer(DateTime day, String goalId) async {}

  @override
  Future<DraftPlan> renameBlock({
    required DraftPlan plan,
    required String blockId,
    required String title,
  }) => _planning.renameBlock(plan: plan, blockId: blockId, title: title);

  @override
  Future<DraftPlan> editBlock({
    required DraftPlan plan,
    required String blockId,
    required DateTime start,
    required DateTime end,
    String? title,
    DayAgentCategory? category,
    bool onlyIfFree = false,
  }) => _planning.editBlock(
    plan: plan,
    blockId: blockId,
    start: start,
    end: end,
    title: title,
    category: category,
    onlyIfFree: onlyIfFree,
  );

  @override
  Future<DraftPlan> removeBlock({
    required DraftPlan plan,
    required String blockId,
  }) async => plan.copyWith(
    blocks: [
      for (final block in plan.blocks)
        if (block.id != blockId) block,
    ],
  );

  @override
  Future<DraftPlan> restoreBlock({
    required DraftPlan plan,
    required String blockId,
  }) async => plan;

  @override
  Future<DraftPlan> addTaskToPlan({
    required DraftPlan plan,
    required String taskId,
    required DateTime start,
    required DateTime end,
  }) async => plan;

  @override
  Future<DraftPlan> linkBlockToTask({
    required DraftPlan plan,
    required String blockId,
    required String taskId,
  }) async => plan.copyWith(
    blocks: [
      for (final block in plan.blocks)
        if (block.id == blockId) block.copyWith(taskId: taskId) else block,
    ],
  );

  @override
  Future<DraftPlan> linkBlockToEvent({
    required DraftPlan plan,
    required String blockId,
    required String eventId,
  }) async => plan.copyWith(
    blocks: [
      for (final block in plan.blocks)
        if (block.id == blockId) block.copyWith(eventId: eventId) else block,
    ],
  );

  @override
  Future<({DraftPlan plan, String eventId})> createEventForBlock({
    required DraftPlan plan,
    required String blockId,
  }) async => (plan: plan, eventId: 'event-for-$blockId');

  @override
  Future<DraftPlan> unlinkBlock({
    required DraftPlan plan,
    required String blockId,
  }) async => plan;

  @override
  Future<({DraftPlan plan, String taskId})> createTaskForBlock({
    required DraftPlan plan,
    required String blockId,
  }) async => (plan: plan, taskId: 'task-for-$blockId');
}
