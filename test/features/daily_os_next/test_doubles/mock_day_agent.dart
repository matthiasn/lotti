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

  @override
  Future<DraftPlan> acceptDiff(
    PlanDiff diff, {
    List<int>? itemIndices,
  }) => _planning.acceptDiff(diff, itemIndices: itemIndices);

  @override
  Future<DraftPlan> revertDiff({
    required PlanDiff diff,
    required DraftPlan originalPlan,
    List<int>? itemIndices,
  }) => _planning.revertDiff(
    diff: diff,
    originalPlan: originalPlan,
    itemIndices: itemIndices,
  );

  @override
  Future<DraftPlan> commitDay(DraftPlan plan) => _planning.commitDay(plan);

  @override
  Future<DraftPlan> uncommitDay(DraftPlan plan) => _planning.uncommitDay(plan);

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
  }) => _planning.editBlock(
    plan: plan,
    blockId: blockId,
    start: start,
    end: end,
    title: title,
    category: category,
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
  Future<DraftPlan> unlinkBlockFromTask({
    required DraftPlan plan,
    required String blockId,
  }) async => plan;

  @override
  Future<({DraftPlan plan, String taskId})> createTaskForBlock({
    required DraftPlan plan,
    required String blockId,
  }) async => (plan: plan, taskId: 'task-for-$blockId');

  @override
  Future<
    ({
      List<CompletedItem> completed,
      List<CarryoverItem> carryover,
      ShutdownMetrics metrics,
    })
  >
  surfaceShutdownData({required DateTime forDate}) =>
      _planning.surfaceShutdownData(forDate: forDate);

  @override
  Future<void> recordReflection({
    required DateTime forDate,
    required String text,
  }) => _planning.recordReflection(forDate: forDate, text: text);

  @override
  Future<String> ensureReflectionEntry({required DateTime forDate}) =>
      _planning.ensureReflectionEntry(forDate: forDate);

  @override
  Future<void> recordCarryoverDecision({
    required DateTime forDate,
    required String taskId,
    required CarryoverAction action,
    DateTime? when,
  }) => _planning.recordCarryoverDecision(
    forDate: forDate,
    taskId: taskId,
    action: action,
    when: when,
  );

  @override
  Future<TomorrowNote> generateTomorrowNote({required DateTime forDate}) =>
      _planning.generateTomorrowNote(forDate: forDate);
}
