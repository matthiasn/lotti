import 'dart:async';

import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/day_agent_plan_models.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_block_actions.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_shutdown_service.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_interface.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';

part 'real_day_agent_projection.dart';

/// Bridges the UI's [DayAgentInterface] to the real agent layer.
///
/// **Graduated to real** — direct calls into `DayAgentCaptureService`
/// / `DayAgentPlanService` / `DayAgentService`. Failures throw a
/// [DayAgentInteractionException] (or propagate the underlying service
/// exception) so the UI can render a real error state instead of a
/// scripted fallback that pretends the call succeeded:
/// `submitCapture`, `parseCaptureToItems`, `surfacePendingDecisions`,
/// `applyTriage`, `breakCaptureLink`, `summarizeRecentPatterns`,
/// `draftDayPlan`, `proposePlanDiff`, `acceptDiff`, `revertDiff`, `commitDay`,
/// `currentPlanForDate`, `deletePlanForDate`.
///
/// **Shutdown** — `surfaceShutdownData`, `recordReflection`,
/// `ensureReflectionEntry`, `recordCarryoverDecision` and
/// `generateTomorrowNote` call [DayAgentShutdownService].
class RealDayAgent implements DayAgentInterface {
  new({
    required this.planService,
    required this.dayAgentService,
    required this.journalDb,
    required this.shutdownService,
  });

  final DayAgentPlanService planService;
  final DayAgentService dayAgentService;
  final JournalDb journalDb;
  final DayAgentShutdownService shutdownService;

  /// In-memory cache so the adapter does not hit the categories
  /// table once per parsed item / pending item. Cleared on adapter
  /// recreation (Riverpod provider invalidation).
  final Map<String, DayAgentCategory> _categoryCache = {};

  /// Default fallback when a `categoryId` is null or resolves to a
  /// deleted/missing row. Teal matches the brand interactive token
  /// so the UI still surfaces *something* sensible.
  static const _fallbackCategory = DayAgentCategory(
    id: 'unknown',
    name: 'Uncategorised',
    colorHex: '5ED4B7',
  );

  // ───────────────────────────── Graduated methods ──

  @override
  Future<DraftPlan?> currentPlanForDate(DateTime date) async {
    final identity = await dayAgentService.getDayAgentForDate(date);
    if (identity is! AgentIdentityEntity) return null;
    final dayId = dayAgentIdForDate(date);
    final plan = await planService.draftPlanForDay(
      agentId: identity.agentId,
      dayId: dayId,
    );
    if (plan == null) return null;
    return _projectDayPlan(plan, date);
  }

  @override
  Future<List<PlanDiff>> pendingDiffsForDate(DateTime date) async {
    final identity = await dayAgentService.getDayAgentForDate(date);
    if (identity is! AgentIdentityEntity) return const [];
    final dayId = dayAgentIdForDate(date);
    final plan = await planService.draftPlanForDay(
      agentId: identity.agentId,
      dayId: dayId,
    );
    if (plan == null) return const [];
    final current = await _projectDayPlan(plan, date);
    final changeSets = await planService.pendingPlanDiffsForDay(
      agentId: identity.agentId,
      dayId: dayId,
    );
    return [
      for (final changeSet in changeSets)
        await _projectPlanDiff(changeSet: changeSet, currentPlan: current),
    ];
  }

  @override
  Future<PlanDiff?> diffForId(DateTime date, String changeSetId) async {
    final identity = await dayAgentService.getDayAgentForDate(date);
    if (identity is! AgentIdentityEntity) return null;
    final plan = await planService.draftPlanForDay(
      agentId: identity.agentId,
      dayId: dayAgentIdForDate(date),
    );
    if (plan == null) return null;
    final changeSet = await planService.agentRepository.getEntity(changeSetId);
    if (changeSet is! ChangeSetEntity ||
        changeSet.deletedAt != null ||
        changeSet.taskId != plan.id) {
      return null;
    }
    return _projectPlanDiff(
      changeSet: changeSet,
      currentPlan: await _projectDayPlan(plan, date),
    );
  }

  @override
  Future<DayTaskProposal?> taskProposalForId(DateTime date, String id) async {
    final proposal = await planService.taskProposals.read(
      dayAgentIdForDate(date),
      id,
    );
    if (proposal == null) return null;
    final item = proposal.items.single;
    final args = item.args;
    return DayTaskProposal(
      id: proposal.id,
      title: args['title'] as String? ?? item.humanSummary,
      category: await _resolveCategory(args['categoryId'] as String?),
      decision: switch (item.status) {
        ChangeItemStatus.confirmed => PlanDiffChangeDecision.accepted,
        ChangeItemStatus.rejected ||
        ChangeItemStatus.retracted => PlanDiffChangeDecision.rejected,
        _ => PlanDiffChangeDecision.pending,
      },
      estimateMinutes: args['estimateMinutes'] as int?,
      due: switch (args['due']) {
        final String due => DateTime.tryParse(due),
        _ => null,
      },
      reason: args['reason'] as String?,
      createdTaskId: args['createdTaskId'] as String?,
    );
  }

  @override
  Future<String?> resolveTaskProposal(
    DateTime date,
    String id, {
    required bool create,
  }) => planService.taskProposals.resolve(
    dayId: dayAgentIdForDate(date),
    id: id,
    create: create,
  );

  @override
  Future<void> recategorizeTaskProposal(
    DateTime date,
    String id,
    String categoryId,
  ) => planService.taskProposals.recategorize(
    dayId: dayAgentIdForDate(date),
    id: id,
    categoryId: categoryId,
  );

  @override
  Future<bool> deletePlanForDate(DateTime date) async {
    final identity = await dayAgentService.getDayAgentForDate(date);
    if (identity is! AgentIdentityEntity) return false;
    return planService.deletePlanForDay(
      agentId: identity.agentId,
      dayId: dayAgentIdForDate(date),
    );
  }

  @override
  Future<DraftPlan> acceptDiff(
    PlanDiff diff, {
    List<int>? itemIndices,
  }) async {
    final identity = await dayAgentService.getDayAgentForDate(
      diff.updatedPlan.dayDate,
    );
    if (identity is! AgentIdentityEntity) {
      throw DayAgentInteractionException(
        'No day agent exists for '
        '${dayAgentIdForDate(diff.updatedPlan.dayDate)}.',
      );
    }
    await planService.acceptPlanDiff(
      agentId: identity.agentId,
      changeSetId: diff.id,
      itemIndices: itemIndices,
    );
    final dayId = dayAgentIdForDate(diff.updatedPlan.dayDate);
    final plan = await planService.draftPlanForDay(
      agentId: identity.agentId,
      dayId: dayId,
    );
    if (plan == null) {
      throw DayAgentInteractionException(
        'Plan disappeared after accepting the diff — '
        '${dayAgentIdForDate(diff.updatedPlan.dayDate)} no longer has a '
        'drafted plan.',
      );
    }
    return _projectDayPlan(plan, diff.updatedPlan.dayDate);
  }

  @override
  Future<DraftPlan> revertDiff({
    required PlanDiff diff,
    required DraftPlan originalPlan,
    List<int>? itemIndices,
  }) async {
    final identity = await dayAgentService.getDayAgentForDate(
      originalPlan.dayDate,
    );
    if (identity is! AgentIdentityEntity) {
      throw DayAgentInteractionException(
        'No day agent exists for ${dayAgentIdForDate(originalPlan.dayDate)}.',
      );
    }
    await planService.revertPlanDiff(
      agentId: identity.agentId,
      changeSetId: diff.id,
      itemIndices: itemIndices,
    );
    final dayId = dayAgentIdForDate(originalPlan.dayDate);
    final plan = await planService.draftPlanForDay(
      agentId: identity.agentId,
      dayId: dayId,
    );
    if (plan == null) {
      throw DayAgentInteractionException(
        'Plan disappeared after rejecting the diff — '
        '$dayId no longer has a drafted plan.',
      );
    }
    return _projectDayPlan(plan, originalPlan.dayDate);
  }

  @override
  Future<DraftPlan> commitDay(DraftPlan plan) async {
    final identity = await dayAgentService.getDayAgentForDate(plan.dayDate);
    if (identity is! AgentIdentityEntity) {
      throw DayAgentInteractionException(
        'No day agent exists for ${dayAgentIdForDate(plan.dayDate)}.',
      );
    }
    final committed = await planService.commitDay(
      agentId: identity.agentId,
      dayId: dayAgentIdForDate(plan.dayDate),
    );
    return _projectDayPlan(committed, plan.dayDate);
  }

  @override
  Future<DraftPlan> uncommitDay(DraftPlan plan) async {
    final identity = await dayAgentService.getDayAgentForDate(plan.dayDate);
    if (identity is! AgentIdentityEntity) {
      throw DayAgentInteractionException(
        'No day agent exists for ${dayAgentIdForDate(plan.dayDate)}.',
      );
    }
    final draft = await planService.uncommitDay(
      agentId: identity.agentId,
      dayId: dayAgentIdForDate(plan.dayDate),
    );
    return _projectDayPlan(draft, plan.dayDate);
  }

  @override
  Future<DraftPlan> renameBlock({
    required DraftPlan plan,
    required String blockId,
    required String title,
  }) async {
    final identity = await dayAgentService.getDayAgentForDate(plan.dayDate);
    if (identity is! AgentIdentityEntity) {
      throw DayAgentInteractionException(
        'No day agent exists for ${dayAgentIdForDate(plan.dayDate)}.',
      );
    }
    final renamed = await planService.renameBlock(
      agentId: identity.agentId,
      dayId: dayAgentIdForDate(plan.dayDate),
      blockId: blockId,
      title: title,
    );
    return _projectDayPlan(renamed, plan.dayDate);
  }

  @override
  Future<DraftPlan> editBlock({
    required DraftPlan plan,
    required String blockId,
    required DateTime start,
    required DateTime end,
    String? title,
    DayAgentCategory? category,
  }) async {
    final identity = await dayAgentService.getDayAgentForDate(plan.dayDate);
    if (identity is! AgentIdentityEntity) {
      throw DayAgentInteractionException(
        'No day agent exists for ${dayAgentIdForDate(plan.dayDate)}.',
      );
    }
    final edited = await planService.editBlock(
      agentId: identity.agentId,
      dayId: dayAgentIdForDate(plan.dayDate),
      blockId: blockId,
      start: start,
      end: end,
      title: title,
      categoryId: category?.id,
    );
    return _projectDayPlan(edited, plan.dayDate);
  }

  /// Blocks taken off a plan by [removeBlock] in this session, by id, so the
  /// Undo on their toast can put them back exactly as they were.
  final Map<String, PlannedBlock> _removedBlocks = {};

  Future<String> _agentIdFor(DateTime dayDate) async {
    final identity = await dayAgentService.getDayAgentForDate(dayDate);
    if (identity is! AgentIdentityEntity) {
      throw DayAgentInteractionException(
        'No day agent exists for ${dayAgentIdForDate(dayDate)}.',
      );
    }
    return identity.agentId;
  }

  @override
  Future<DraftPlan> removeBlock({
    required DraftPlan plan,
    required String blockId,
  }) async {
    final result = await planService.removeBlock(
      agentId: await _agentIdFor(plan.dayDate),
      dayId: dayAgentIdForDate(plan.dayDate),
      blockId: blockId,
    );
    _removedBlocks[blockId] = result.removed;
    return _projectDayPlan(result.plan, plan.dayDate);
  }

  @override
  Future<DraftPlan> restoreBlock({
    required DraftPlan plan,
    required String blockId,
  }) async {
    final block = _removedBlocks[blockId];
    if (block == null) {
      throw DayAgentInteractionException(
        'Block $blockId was not removed in this session.',
      );
    }
    final restored = await planService.restoreBlock(
      agentId: await _agentIdFor(plan.dayDate),
      dayId: dayAgentIdForDate(plan.dayDate),
      block: block,
    );
    _removedBlocks.remove(blockId);
    return _projectDayPlan(restored, plan.dayDate);
  }

  @override
  Future<DraftPlan> linkBlockToTask({
    required DraftPlan plan,
    required String blockId,
    required String taskId,
  }) async {
    final linked = await planService.linkBlockToTask(
      agentId: await _agentIdFor(plan.dayDate),
      dayId: dayAgentIdForDate(plan.dayDate),
      blockId: blockId,
      taskId: taskId,
    );
    return _projectDayPlan(linked, plan.dayDate);
  }

  @override
  Future<DraftPlan> unlinkBlockFromTask({
    required DraftPlan plan,
    required String blockId,
  }) async {
    final unlinked = await planService.unlinkBlockFromTask(
      agentId: await _agentIdFor(plan.dayDate),
      dayId: dayAgentIdForDate(plan.dayDate),
      blockId: blockId,
    );
    return _projectDayPlan(unlinked, plan.dayDate);
  }

  @override
  Future<({DraftPlan plan, String taskId})> createTaskForBlock({
    required DraftPlan plan,
    required String blockId,
  }) async {
    final agentId = await _agentIdFor(plan.dayDate);
    final ({DayPlanEntity plan, Task task}) created;
    try {
      created = await planService.createTaskForBlock(
        agentId: agentId,
        dayId: dayAgentIdForDate(plan.dayDate),
        blockId: blockId,
      );
    } on DayAgentTaskNotLinkedException catch (error) {
      throw CreatedTaskNotLinkedException(error.taskId);
    }
    return (
      plan: await _projectDayPlan(created.plan, plan.dayDate),
      taskId: created.task.meta.id,
    );
  }

  @override
  Future<
    ({
      List<CompletedItem> completed,
      List<CarryoverItem> carryover,
      ShutdownMetrics metrics,
    })
  >
  surfaceShutdownData({required DateTime forDate}) =>
      shutdownService.shutdownDay(forDate);

  @override
  Future<void> recordReflection({
    required DateTime forDate,
    required String text,
  }) => shutdownService.recordReflection(forDate: forDate, text: text);

  @override
  Future<String> ensureReflectionEntry({required DateTime forDate}) =>
      shutdownService.ensureReflectionEntry(forDate);

  @override
  Future<void> recordCarryoverDecision({
    required DateTime forDate,
    required String taskId,
    required CarryoverAction action,
    DateTime? when,
  }) => shutdownService.recordCarryoverDecision(
    forDate: forDate,
    taskId: taskId,
    action: action,
    when: when,
  );

  @override
  Future<TomorrowNote> generateTomorrowNote({required DateTime forDate}) =>
      shutdownService.tomorrowNote(forDate);
}

/// Thrown by [RealDayAgent] when a graduated path cannot complete —
/// no day-agent for the date, an enqueue refused by the backend, or
/// the wake timed out. Replaces the previous "silently fall back to
/// scripted mock data" behaviour so failures surface in the UI as
/// real error states instead of being papered over with placeholder
/// blocks.
class DayAgentInteractionException implements Exception {
  const new(this.message);

  final String message;

  @override
  String toString() => 'DayAgentInteractionException: $message';
}

/// Tiny helper so the adapter can override one field on the fallback
/// category constant without exposing a public copyWith on the model.
extension on DayAgentCategory {
  DayAgentCategory copyWith({
    required String id,
    String? name,
    String? colorHex,
  }) => DayAgentCategory(
    id: id,
    name: name ?? this.name,
    colorHex: colorHex ?? this.colorHex,
  );
}
