import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/utils/date_utils_extension.dart';

/// Scripted planning/refine/shutdown half of `MockDayAgent`.
///
/// Owns the plan-diff sequence counter and the pure corpus-filter
/// predicate so the facade can stay a thin delegator.
class MockDayAgentPlanning {
  /// Creates the planning collaborator.
  new({
    required this.draftLatency,
    required this.triageLatency,
    required this.summarizeLatency,
    required this.pendingLatency,
  });

  /// Latency applied to plan-drafting/refine calls.
  final Duration draftLatency;

  /// Latency applied to triage-shaped (accept/revert/commit/rename) calls.
  final Duration triageLatency;

  /// Latency applied to summarize/shutdown calls.
  final Duration summarizeLatency;

  /// Latency applied to corpus-browse calls.
  final Duration pendingLatency;

  // [itemIndices] is intentionally ignored here. The scripted mock has no
  // "diff baseline" to splice individual changes against (the real
  // adapter rebuilds plans from the persisted change set), so it returns
  // the post-accept plan in full regardless of selection. Tests that
  // need to assert partial-accept semantics override these methods on a
  // local subclass (see `_RecordingRefineAgent` in
  // refine_controller_test.dart).
  /// User verdict: apply the proposed [diff].
  Future<DraftPlan> acceptDiff(
    PlanDiff diff, {
    List<int>? itemIndices,
  }) async {
    await Future<void>.delayed(triageLatency);
    return diff.updatedPlan;
  }

  /// User verdict: discard the proposed [diff].
  Future<DraftPlan> revertDiff({
    required PlanDiff diff,
    required DraftPlan originalPlan,
    List<int>? itemIndices,
  }) async {
    await Future<void>.delayed(triageLatency);
    return originalPlan;
  }

  /// Renames a standalone block in place.
  Future<DraftPlan> renameBlock({
    required DraftPlan plan,
    required String blockId,
    required String title,
  }) async {
    await Future<void>.delayed(triageLatency);
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw StateError('Block title must not be blank.');
    }
    final block = plan.blocks.where((b) => b.id == blockId).firstOrNull;
    if (block == null) {
      throw StateError('No block $blockId on the plan for ${plan.dayDate}.');
    }
    if (block.taskId != null && block.taskId!.isNotEmpty) {
      throw StateError(
        'Block $blockId is task-linked — rename the task instead.',
      );
    }
    return plan.copyWith(
      blocks: [
        for (final b in plan.blocks)
          if (b.id == blockId) b.copyWith(title: trimmedTitle) else b,
      ],
      agendaItems: [
        for (final item in plan.agendaItems)
          if (item.taskId == null && item.linkedBlockIds.contains(blockId))
            item.copyWith(title: trimmedTitle)
          else
            item,
      ],
    );
  }

  /// Applies the same atomic block edit contract as the real adapter.
  Future<DraftPlan> editBlock({
    required DraftPlan plan,
    required String blockId,
    required DateTime start,
    required DateTime end,
    String? title,
    DayAgentCategory? category,
  }) async {
    await Future<void>.delayed(triageLatency);
    final block = plan.blocks
        .where((candidate) => candidate.id == blockId)
        .firstOrNull;
    if (block == null) {
      throw StateError('No block $blockId on the plan for ${plan.dayDate}.');
    }
    if (block.type == TimeBlockType.cal) {
      throw StateError('Block $blockId is calendar-owned.');
    }
    final dayStart = plan.dayDate.dateOnly;
    final dayEnd = dayStart.addCalendarDays(1);
    if (!start.isBefore(end) ||
        start.isBefore(dayStart) ||
        end.isAfter(dayEnd)) {
      throw StateError('Block range must stay inside the plan day.');
    }
    final trimmedTitle = title?.trim();
    if (title != null && (trimmedTitle == null || trimmedTitle.isEmpty)) {
      throw StateError('Block title must not be blank.');
    }
    final titleChanged = trimmedTitle != null && trimmedTitle != block.title;
    final categoryChanged = category != null && category != block.category;
    final taskLinked = block.taskId?.trim().isNotEmpty ?? false;
    if (taskLinked && (titleChanged || categoryChanged)) {
      throw StateError('Edit task-linked title/category on the task.');
    }
    if (block.type == TimeBlockType.buffer &&
        (titleChanged || categoryChanged)) {
      throw StateError('Only a buffer time range is editable.');
    }

    final blocks =
        [
          for (final candidate in plan.blocks)
            if (candidate.id == blockId)
              candidate.copyWith(
                start: start,
                end: end,
                title: trimmedTitle ?? candidate.title,
                category: category ?? candidate.category,
              )
            else
              candidate,
        ]..sort((a, b) {
          final byStart = a.start.compareTo(b.start);
          return byStart != 0 ? byStart : a.id.compareTo(b.id);
        });
    final edited = blocks.singleWhere((candidate) => candidate.id == blockId);
    return plan.copyWith(
      blocks: blocks,
      scheduledMinutes: blocks
          .where((candidate) => candidate.state != TimeBlockState.dropped)
          .fold<int>(
            0,
            (sum, candidate) => sum + candidate.duration.inMinutes,
          ),
      agendaItems: [
        for (final item in plan.agendaItems)
          if (item.taskId == null && item.linkedBlockIds.contains(blockId))
            item.copyWith(
              title: edited.title,
              category: edited.category,
            )
          else
            item,
      ],
    );
  }
}
