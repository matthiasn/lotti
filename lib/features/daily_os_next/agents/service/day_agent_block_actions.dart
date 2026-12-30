import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/service/task_agent_assignment.dart';
import 'package:lotti/features/agents/service/task_agent_service.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_parser.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_reads.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// The user's own actions on one planned block, from the Day surface's block
/// editor: take it off the plan (and put it back, for Undo), tie it to a
/// task or an event, untie it, or turn it into a new task or event.
///
/// Each is one sync write of the day plan, like the editor's time, title and
/// category edits (`DayAgentPlanEditor.editBlock`), and each keeps the same
/// ownership rules: imported calendar blocks belong to their calendar and are
/// never changed here, buffers are spacing and carry nothing, and a linked
/// block takes its title from its task or event. A block holds one or the
/// other: linking one replaces what was there.
///
/// Every refusal throws [DayAgentCaptureException].
class DayAgentBlockActions {
  new({
    required this.syncService,
    required this.journalDb,
    required this.reads,
    DayAgentTaskFactory? taskFactory,
    this.eventFactory,
    this.taskAgentService,
    this.domainLogger,
    this.onPersistedStateChanged,
  }) : _taskFactory = taskFactory ?? defaultDayAgentTaskFactory;

  final AgentSyncService syncService;
  final JournalDb journalDb;
  final DayAgentPlanReads reads;
  final DayAgentTaskFactory _taskFactory;

  /// Creates the event of [createEventForBlock], which fails without it.
  final DayAgentEventFactory? eventFactory;

  /// Starts a new task's category default agent ([createTask]); none is
  /// started without it.
  final TaskAgentService? taskAgentService;

  /// Where a failed agent start is reported.
  final DomainLogger? domainLogger;

  /// Fired with the agent, day and plan ids after every write.
  final void Function(String id)? onPersistedStateChanged;

  /// Takes the block off the plan — the same removal an accepted "drop"
  /// change makes — and returns the plan with the block that left it, which
  /// is what [restoreBlock] needs to undo it.
  Future<({DayPlanEntity plan, PlannedBlock removed})> removeBlock({
    required String agentId,
    required String dayId,
    required String blockId,
  }) => syncService.runInTransaction(() async {
    final (:plan, :block, identity: _) = await _load(
      agentId: agentId,
      dayId: dayId,
      blockId: blockId,
    );
    if (block.type == PlannedBlockType.cal) {
      throw DayAgentCaptureException(
        'block $blockId is calendar-owned — remove it in the source calendar',
      );
    }
    final remaining = [
      for (final candidate in plan.data.plannedBlocks)
        if (candidate.id != blockId) candidate,
    ];
    final saved = await _save(
      agentId: agentId,
      dayId: dayId,
      plan: plan,
      blocks: remaining,
    );
    return (plan: saved, removed: block);
  });

  /// Puts [block] back on the plan, where its own times place it. A block
  /// already on the plan (a repeated Undo, or one restored elsewhere and
  /// synced) leaves the plan as it is.
  Future<DayPlanEntity> restoreBlock({
    required String agentId,
    required String dayId,
    required PlannedBlock block,
  }) => syncService.runInTransaction(() async {
    await reads.requireIdentity(agentId);
    final plan = await _requirePlan(agentId: agentId, dayId: dayId);
    if (plan.data.plannedBlocks.any((candidate) => candidate.id == block.id)) {
      return plan;
    }
    return _save(
      agentId: agentId,
      dayId: dayId,
      plan: plan,
      blocks: [...plan.data.plannedBlocks, block],
    );
  });

  /// Gives the task [taskId] a block of its own on the plan, placed by the
  /// user from [start] to [end], in the task's category.
  Future<DayPlanEntity> addTask({
    required String agentId,
    required String dayId,
    required String taskId,
    required DateTime start,
    required DateTime end,
  }) async {
    final task = await journalDb.journalEntityById(taskId);
    final categoryId = task?.meta.categoryId;
    if (task is! Task ||
        task.meta.deletedAt != null ||
        categoryId == null ||
        !end.isAfter(start)) {
      throw DayAgentCaptureException('cannot plan task $taskId in that slot');
    }
    return syncService.runInTransaction(() async {
      final identity = await reads.requireIdentity(agentId);
      if (!await _categoryPlannable(categoryId, identity)) {
        throw DayAgentCaptureException(
          'category $categoryId may not be planned with',
        );
      }
      final plan = await _requirePlan(agentId: agentId, dayId: dayId);
      // Free when it was offered; another block can have taken it since.
      if (plan.data.plannedBlocks.any(
        (block) =>
            block.state != PlannedBlockState.dropped &&
            block.startTime.isBefore(end) &&
            block.endTime.isAfter(start),
      )) {
        throw DayAgentCaptureException('$start to $end is no longer free');
      }
      return _save(
        agentId: agentId,
        dayId: dayId,
        plan: plan,
        blocks: [
          ...plan.data.plannedBlocks,
          PlannedBlock(
            id: 'block_${_uuid.v4()}',
            categoryId: categoryId,
            startTime: start,
            endTime: end,
            taskId: taskId,
            title: task.data.title,
            type: PlannedBlockType.manual,
            state: PlannedBlockState.committed,
          ),
        ],
      );
    });
  }

  /// Ties the block to the task [taskId]. The task becomes the source of the
  /// block's title, and of its category when that category may be planned
  /// with; otherwise the block keeps its own.
  Future<DayPlanEntity> linkTask({
    required String agentId,
    required String dayId,
    required String blockId,
    required String taskId,
    bool requireUnlinked = false,
  }) async {
    final (plan: _, :block, identity: _) = await _load(
      agentId: agentId,
      dayId: dayId,
      blockId: blockId,
    );
    _requireLinkable(block);
    final entity = await journalDb.journalEntityById(taskId);
    if (entity is! Task || entity.meta.deletedAt != null) {
      throw DayAgentCaptureException('no task $taskId');
    }
    return _link(
      agentId: agentId,
      dayId: dayId,
      blockId: blockId,
      entry: entity,
      requireUnlinked: requireUnlinked,
    );
  }

  /// Ties the block to the event [eventId], as [linkTask] does to a task.
  /// The block keeps its own time, whenever the event is.
  Future<DayPlanEntity> linkEvent({
    required String agentId,
    required String dayId,
    required String blockId,
    required String eventId,
  }) async {
    final entity = await journalDb.journalEntityById(eventId);
    if (entity is! JournalEvent || entity.meta.deletedAt != null) {
      throw DayAgentCaptureException('no event $eventId');
    }
    return _link(
      agentId: agentId,
      dayId: dayId,
      blockId: blockId,
      entry: entity,
    );
  }

  /// Unties a block from its task or event. It keeps that title as its own,
  /// so the timeline reads the same until it is renamed; the share of a task
  /// it left unscheduled (`remainingMinutes`) goes with the task.
  Future<DayPlanEntity> unlinkBlock({
    required String agentId,
    required String dayId,
    required String blockId,
  }) => syncService.runInTransaction(() async {
    final (:plan, :block, identity: _) = await _load(
      agentId: agentId,
      dayId: dayId,
      blockId: blockId,
    );
    if (block.linkedId == null) {
      throw DayAgentCaptureException('block $blockId is not linked');
    }
    return _save(
      agentId: agentId,
      dayId: dayId,
      plan: plan,
      blocks: _replace(
        plan,
        block.copyWith(taskId: null, eventId: null, remainingMinutes: null),
      ),
    );
  });

  /// Turns a standalone block into a new open task — named after the block,
  /// in its category, estimated at its length — and ties the block to it.
  ///
  /// The task is created first, outside the plan write; the block is then
  /// linked on the plan as it is by then. Should that link fail, the task
  /// already exists, so this throws [DayAgentCreatedNotLinkedException] with its
  /// id rather than leaving it unaccounted for — the caller can point to it,
  /// and a retry links it instead of creating another.
  Future<({DayPlanEntity plan, Task task})> createTaskForBlock({
    required String agentId,
    required String dayId,
    required String blockId,
  }) async {
    final (:plan, :created) = await _createForBlock(
      agentId: agentId,
      dayId: dayId,
      blockId: blockId,
      create: (block, title) => createTask(
        title: title,
        categoryId: block.categoryId,
        estimateMinutes: block.duration.inMinutes,
      ),
    );
    return (plan: plan, task: created);
  }

  /// Turns a standalone block into a new event — named after the block, in
  /// its category, at its time — and ties the block to it, with
  /// [createTaskForBlock]'s promise about a link that fails.
  Future<({DayPlanEntity plan, JournalEvent event})> createEventForBlock({
    required String agentId,
    required String dayId,
    required String blockId,
  }) async {
    final (:plan, :created) = await _createForBlock(
      agentId: agentId,
      dayId: dayId,
      blockId: blockId,
      create: (block, title) async => eventFactory?.call(
        title: title,
        categoryId: block.categoryId,
        start: block.startTime,
        end: block.endTime,
      ),
    );
    return (plan: plan, event: created);
  }

  Future<({DayPlanEntity plan, T created})>
  _createForBlock<T extends JournalEntity>({
    required String agentId,
    required String dayId,
    required String blockId,
    required Future<T?> Function(PlannedBlock block, String title) create,
  }) async {
    final (plan: _, :block, identity: _) = await _load(
      agentId: agentId,
      dayId: dayId,
      blockId: blockId,
    );
    _requireLinkable(block);
    if (block.linkedId != null) {
      throw DayAgentCaptureException('block $blockId is already linked');
    }
    final title = block.title?.trim() ?? '';
    if (title.isEmpty) {
      throw DayAgentCaptureException(
        'block $blockId has no title to name an entry after',
      );
    }
    final created = await create(block, title);
    if (created == null) {
      throw DayAgentCaptureException('could not create an entry for $blockId');
    }
    try {
      final saved = await _link(
        agentId: agentId,
        dayId: dayId,
        blockId: blockId,
        entry: created,
        requireUnlinked: true,
      );
      return (plan: saved, created: created);
    } on Object catch (error, stackTrace) {
      // The write can fail to queue for sync after the link is saved.
      // When that cannot be read back, the created entry is still named.
      DayPlanEntity? saved;
      try {
        saved = await reads.draftPlanForDay(agentId: agentId, dayId: dayId);
      } on Object catch (readError, readStackTrace) {
        domainLogger?.error(
          LogDomain.agentWorkflow,
          readError,
          stackTrace: readStackTrace,
          message: 'Could not check whether a day plan block was linked',
        );
      }
      if (saved != null &&
          saved.data.plannedBlocks.any(
            (b) => b.id == blockId && b.linkedId == created.meta.id,
          )) {
        domainLogger?.error(
          LogDomain.agentWorkflow,
          error,
          stackTrace: stackTrace,
          message: 'A linked day plan block was saved but not queued for sync',
        );
        return (plan: saved, created: created);
      }
      throw DayAgentCreatedNotLinkedException(
        entryId: created.meta.id,
        blockId: blockId,
        cause: error,
      );
    }
  }

  /// A new open task in [categoryId], with that category's default task agent
  /// started on it as a task created anywhere else would have — the user
  /// asked for this task, so nothing waits for more content. A failed agent
  /// start is logged: the task itself exists. Null when the task could not
  /// be created.
  ///
  /// With an [id], a task that already has it is returned as it is — no
  /// second task and no second agent — so a retried Create is safe; one the
  /// user deleted meanwhile is refused rather than brought back.
  Future<Task?> createTask({
    required String title,
    required String categoryId,
    int? estimateMinutes,
    DateTime? due,
    String? id,
  }) async {
    if (id != null && await journalDb.entityByIdIncludingDeleted(id) != null) {
      final existing = await journalDb.journalEntityById(id);
      if (existing is Task) return existing;
      throw DayAgentCaptureException('the task $id was deleted');
    }
    final category = await journalDb.getCategoryById(categoryId);
    final task = await _taskFactory(
      id: id,
      title: title,
      categoryId: categoryId,
      now: clock.now(),
      estimateMinutes: estimateMinutes,
      due: due,
      profileId: category?.defaultProfileId,
    );
    final service = taskAgentService;
    if (task == null || service == null) return task;
    final assignment = await assignCategoryDefaultTaskAgent(
      service: service,
      task: task,
      category: category,
      awaitContent: false,
    );
    if (assignment.status == TaskAgentAssignmentStatus.failed) {
      domainLogger?.error(
        LogDomain.agentWorkflow,
        assignment.error!,
        stackTrace: assignment.stackTrace,
        message: 'Failed to start the agent of a task made from the day plan',
      );
    }
    return task;
  }

  /// Links [entry], a task or an event, to the block on the plan as it is now,
  /// read and written in one transaction so a concurrent change to the plan is
  /// not overwritten.
  /// The unscheduled remainder survives only a re-link to the same task.
  Future<DayPlanEntity> _link({
    required String agentId,
    required String dayId,
    required String blockId,
    required JournalEntity entry,
    bool requireUnlinked = false,
  }) => syncService.runInTransaction(() async {
    final (:plan, :block, :identity) = await _load(
      agentId: agentId,
      dayId: dayId,
      blockId: blockId,
    );
    _requireLinkable(block);
    if (requireUnlinked && block.linkedId != null) {
      throw DayAgentCaptureException('block $blockId is already linked');
    }
    final entryCategoryId = entry.meta.categoryId;
    final categoryId =
        entryCategoryId != null &&
            await _categoryPlannable(entryCategoryId, identity)
        ? entryCategoryId
        : block.categoryId;
    final id = entry.meta.id;
    final title = switch (entry) {
      Task(:final data) => data.title.trim(),
      JournalEvent(:final data) => data.title.trim(),
      _ => '',
    };
    return _save(
      agentId: agentId,
      dayId: dayId,
      plan: plan,
      blocks: _replace(
        plan,
        block.copyWith(
          taskId: entry is Task ? id : null,
          eventId: entry is JournalEvent ? id : null,
          title: title.isEmpty ? block.title : title,
          categoryId: categoryId,
          remainingMinutes: block.taskId == id ? block.remainingMinutes : null,
        ),
      ),
    );
  });

  Future<bool> _categoryPlannable(
    String categoryId,
    AgentIdentityEntity identity,
  ) async {
    if (!categoryAllowed(categoryId, identity.allowedCategoryIds)) {
      return false;
    }
    final category = await journalDb.getCategoryById(categoryId);
    return category != null &&
        category.deletedAt == null &&
        category.active &&
        (category.isAvailableForDayPlan ?? false);
  }

  void _requireLinkable(PlannedBlock block) {
    switch (block.type) {
      case PlannedBlockType.cal:
        throw DayAgentCaptureException(
          'block ${block.id} is calendar-owned — it cannot be linked',
        );
      case PlannedBlockType.buffer:
        throw DayAgentCaptureException(
          'block ${block.id} is a buffer — it cannot be linked',
        );
      case PlannedBlockType.ai:
      case PlannedBlockType.manual:
        return;
    }
  }

  static List<PlannedBlock> _replace(DayPlanEntity plan, PlannedBlock block) =>
      [
        for (final candidate in plan.data.plannedBlocks)
          if (candidate.id == block.id) block else candidate,
      ];

  Future<
    ({DayPlanEntity plan, PlannedBlock block, AgentIdentityEntity identity})
  >
  _load({
    required String agentId,
    required String dayId,
    required String blockId,
  }) async {
    final identity = await reads.requireIdentity(agentId);
    final plan = await _requirePlan(agentId: agentId, dayId: dayId);
    final block = plan.data.plannedBlocks
        .where((candidate) => candidate.id == blockId)
        .firstOrNull;
    if (block == null) {
      throw DayAgentCaptureException(
        'no block $blockId on the plan for $dayId',
      );
    }
    return (plan: plan, block: block, identity: identity);
  }

  Future<DayPlanEntity> _requirePlan({
    required String agentId,
    required String dayId,
  }) async {
    final plan = await reads.draftPlanForDay(agentId: agentId, dayId: dayId);
    if (plan == null) {
      throw DayAgentCaptureException(
        'no plan for $dayId; call draft_day_plan first',
      );
    }
    return plan;
  }

  Future<DayPlanEntity> _save({
    required String agentId,
    required String dayId,
    required DayPlanEntity plan,
    required List<PlannedBlock> blocks,
  }) async {
    final sorted = [...blocks]
      ..sort((a, b) {
        final byStart = a.startTime.compareTo(b.startTime);
        return byStart != 0 ? byStart : a.id.compareTo(b.id);
      });
    final saved = plan.copyWith(
      data: plan.data.copyWith(plannedBlocks: sorted),
      scheduledMinutes: scheduledMinutesFor(sorted),
      updatedAt: clock.now(),
    );
    await syncService.upsertEntity(saved);
    onPersistedStateChanged
      ?..call(agentId)
      ..call(dayId)
      ..call(saved.id);
    return saved;
  }
}

/// A task or event was created for a planned block, but the block could not be
/// linked to it. The entry exists — [entryId] — so a caller can say so and
/// point to it instead of creating another on retry.
class DayAgentCreatedNotLinkedException implements Exception {
  const new({
    required this.entryId,
    required this.blockId,
    required this.cause,
  });

  final String entryId;
  final String blockId;

  /// Why the link failed.
  final Object cause;

  @override
  String toString() =>
      'entry $entryId was created but block $blockId could not be linked: '
      '$cause';
}

/// Creates the event a planned block is turned into and starts its category's
/// agent on it. Null when the event could not be created.
typedef DayAgentEventFactory = Future<JournalEvent?> Function({
  required String title,
  required String categoryId,
  required DateTime start,
  required DateTime end,
});
