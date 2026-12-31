import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/service/task_agent_service.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_config.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_block_actions.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_drafts.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_editor.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_reads.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_tool_dispatcher.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_writer.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_task_proposals.dart';
import 'package:lotti/services/domain_logging.dart';

/// Newest planner day-plan rows inspected when syncing a renamed task title.
const _taskTitleSyncPlanLimit = 120;

/// Backend implementation for Daily OS day-plan drafting tools.
///
/// A thin facade over the collaborators that own the actual work:
///   * [DayAgentPlanReads] — shared soft-delete-aware plan/identity reads.
///   * [DayAgentPlanWriter] — persisting drafts, resolving diffs, summaries.
///   * [DayAgentPlanEditor] — in-place edits (propose/accept/commit/rename).
///   * [DayAgentPlanDrafts] — a drafted day until the user saves it.
///   * [DayAgentPlanToolDispatcher] — the foundation tool-call switch.
///
/// The facade keeps every public method as a one-line delegator so the
/// mocked surface (`MockDayAgentPlanService`) stays stable.
class DayAgentPlanService {
  /// Creates a day-plan service and wires its collaborators.
  new({
    required this.agentRepository,
    required this.syncService,
    required this.journalDb,
    required this.domainLogger,
    this.taskAgentService,
    this.eventFactory,
    this.onPersistedStateChanged,
  }) : _reads = DayAgentPlanReads(agentRepository: agentRepository) {
    _writer = DayAgentPlanWriter(
      agentRepository: agentRepository,
      syncService: syncService,
      journalDb: journalDb,
      reads: _reads,
      onPersistedStateChanged: onPersistedStateChanged,
    );
    _editor = DayAgentPlanEditor(
      agentRepository: agentRepository,
      syncService: syncService,
      journalDb: journalDb,
      reads: _reads,
      writer: _writer,
      onPersistedStateChanged: onPersistedStateChanged,
    );
    _drafts = DayAgentPlanDrafts(
      agentRepository: agentRepository,
      syncService: syncService,
      journalDb: journalDb,
      reads: _reads,
      pendingPlanDiffs: _editor.pendingPlanDiffsForDay,
      onPersistedStateChanged: onPersistedStateChanged,
    );
    _blockActions = DayAgentBlockActions(
      syncService: syncService,
      journalDb: journalDb,
      reads: _reads,
      taskAgentService: taskAgentService,
      eventFactory: eventFactory,
      domainLogger: domainLogger,
      onPersistedStateChanged: onPersistedStateChanged,
    );
    _taskProposals = DayAgentTaskProposals(
      agentRepository: agentRepository,
      syncService: syncService,
      journalDb: journalDb,
      reads: _reads,
      blockActions: _blockActions,
      domainLogger: domainLogger,
      pendingPlanDiffs: _editor.pendingPlanDiffsForDay,
      onPersistedStateChanged: onPersistedStateChanged,
    );
    _dispatcher = DayAgentPlanToolDispatcher(
      writer: _writer,
      editor: _editor,
      drafts: _drafts,
      taskProposals: _taskProposals,
      domainLogger: domainLogger,
    );
  }

  /// Agent entity/link repository.
  final AgentRepository agentRepository;

  /// Sync-aware agent writer.
  final AgentSyncService syncService;

  /// Journal DB used for task/category reads while drafting.
  final JournalDb journalDb;

  /// Structured logger.
  final DomainLogger domainLogger;

  /// Callback fired when persisted state changes.
  final void Function(String id)? onPersistedStateChanged;

  /// Starts the category default agent of a task the day plan creates.
  final TaskAgentService? taskAgentService;

  /// Creates the event a planned block is turned into.
  final DayAgentEventFactory? eventFactory;

  final DayAgentPlanReads _reads;
  late final DayAgentPlanWriter _writer;
  late final DayAgentPlanEditor _editor;
  late final DayAgentPlanDrafts _drafts;
  late final DayAgentBlockActions _blockActions;
  late final DayAgentTaskProposals _taskProposals;
  late final DayAgentPlanToolDispatcher _dispatcher;

  /// Executes a foundation day-plan tool.
  Future<DayAgentDirectToolResult> executeTool({
    required String agentId,
    required String threadId,
    required String runKey,
    required String toolName,
    required Map<String, dynamic> args,
    DayAgentConfig planningConfig = const DayAgentConfig(),
    DateTime? planningSnapshotAt,
    DayPlanEntity? planningBaselinePlan,
    bool draftWaits = false,
  }) => _dispatcher.executeTool(
    agentId: agentId,
    threadId: threadId,
    runKey: runKey,
    toolName: toolName,
    args: args,
    planningConfig: planningConfig,
    planningSnapshotAt: planningSnapshotAt,
    planningBaselinePlan: planningBaselinePlan,
    draftWaits: draftWaits,
  );

  /// Fetch the persisted draft plan for one day.
  Future<DayPlanEntity?> draftPlanForDay({
    required String agentId,
    required String dayId,
  }) => _reads.draftPlanForDay(agentId: agentId, dayId: dayId);

  /// Pending plan-diff change sets for [agentId]'s plan on [dayId].
  Future<List<ChangeSetEntity>> pendingPlanDiffsForDay({
    required String agentId,
    required String dayId,
  }) => _editor.pendingPlanDiffsForDay(agentId: agentId, dayId: dayId);

  /// Soft-deletes the persisted plan for [dayId] and its capture links.
  Future<bool> deletePlanForDay({
    required String agentId,
    required String dayId,
  }) => _editor.deletePlanForDay(agentId: agentId, dayId: dayId);

  /// Persist a structured plan diff against the current plan for [dayId].
  Future<ChangeSetEntity> proposePlanDiff({
    required String agentId,
    required String threadId,
    required String runKey,
    required String dayId,
    required List<Object?> rawChanges,
    String? baselinePlanId,
    String? captureId,
  }) => _editor.proposePlanDiff(
    agentId: agentId,
    threadId: threadId,
    runKey: runKey,
    dayId: dayId,
    rawChanges: rawChanges,
    baselinePlanId: baselinePlanId,
    captureId: captureId,
  );

  /// Apply some or all changes of [changeSetId] to the live plan.
  Future<ChangeSetEntity> acceptPlanDiff({
    required String agentId,
    required String changeSetId,
    List<int>? itemIndices,
    List<String> leaveOpenTaskIds = const [],
  }) => _editor.acceptPlanDiff(
    agentId: agentId,
    changeSetId: changeSetId,
    itemIndices: itemIndices,
    leaveOpenTaskIds: leaveOpenTaskIds,
  );

  /// Retract some or all changes of [changeSetId] without mutating the plan.
  Future<ChangeSetEntity> revertPlanDiff({
    required String agentId,
    required String changeSetId,
    List<int>? itemIndices,
  }) => _editor.revertPlanDiff(
    agentId: agentId,
    changeSetId: changeSetId,
    itemIndices: itemIndices,
  );

  /// Remembers that the user answered the day's offer for [goalId].
  Future<void> settleGoalOffer({
    required String agentId,
    required String dayId,
    required String goalId,
  }) => _editor.settleGoalOffer(
    agentId: agentId,
    dayId: dayId,
    goalId: goalId,
  );

  /// Rename a standalone planned block in place.
  Future<DayPlanEntity> renameBlock({
    required String agentId,
    required String dayId,
    required String blockId,
    required String title,
  }) => _editor.renameBlock(
    agentId: agentId,
    dayId: dayId,
    blockId: blockId,
    title: title,
  );

  /// Edits a planned block in place from the manual calendar UI.
  Future<DayPlanEntity> editBlock({
    required String agentId,
    required String dayId,
    required String blockId,
    required DateTime start,
    required DateTime end,
    String? title,
    String? categoryId,
    bool onlyIfFree = false,
  }) {
    Future<DayPlanEntity> edit() => _editor.editBlock(
      agentId: agentId,
      dayId: dayId,
      blockId: blockId,
      start: start,
      end: end,
      title: title,
      categoryId: categoryId,
      onlyIfFree: onlyIfFree,
    );
    // The slot is checked and taken in one step.
    return onlyIfFree ? syncService.runInTransaction(edit) : edit();
  }

  /// Takes a planned block off the plan; see [DayAgentBlockActions].
  Future<({DayPlanEntity plan, PlannedBlock removed})> removeBlock({
    required String agentId,
    required String dayId,
    required String blockId,
  }) => _blockActions.removeBlock(
    agentId: agentId,
    dayId: dayId,
    blockId: blockId,
  );

  /// Puts a removed block back on the plan.
  Future<DayPlanEntity> restoreBlock({
    required String agentId,
    required String dayId,
    required PlannedBlock block,
  }) => _blockActions.restoreBlock(
    agentId: agentId,
    dayId: dayId,
    block: block,
  );

  /// Puts a task on the plan; see [DayAgentBlockActions.addTask].
  Future<DayPlanEntity> addTaskToPlan({
    required String agentId,
    required String dayId,
    required String taskId,
    required DateTime start,
    required DateTime end,
  }) => _blockActions.addTask(
    agentId: agentId,
    dayId: dayId,
    taskId: taskId,
    start: start,
    end: end,
  );

  /// Ties a planned block to an existing task.
  Future<DayPlanEntity> linkBlockToTask({
    required String agentId,
    required String dayId,
    required String blockId,
    required String taskId,
  }) => _blockActions.linkTask(
    agentId: agentId,
    dayId: dayId,
    blockId: blockId,
    taskId: taskId,
  );

  /// Ties a planned block to an existing event.
  Future<DayPlanEntity> linkBlockToEvent({
    required String agentId,
    required String dayId,
    required String blockId,
    required String eventId,
  }) => _blockActions.linkEvent(
    agentId: agentId,
    dayId: dayId,
    blockId: blockId,
    eventId: eventId,
  );

  /// Unties a planned block from its task or event.
  Future<DayPlanEntity> unlinkBlock({
    required String agentId,
    required String dayId,
    required String blockId,
  }) => _blockActions.unlinkBlock(
    agentId: agentId,
    dayId: dayId,
    blockId: blockId,
  );

  /// Turns a standalone planned block into a new task and ties it to it.
  Future<({DayPlanEntity plan, Task task})> createTaskForBlock({
    required String agentId,
    required String dayId,
    required String blockId,
  }) => _blockActions.createTaskForBlock(
    agentId: agentId,
    dayId: dayId,
    blockId: blockId,
  );

  /// Turns a standalone planned block into a new event and ties it to it.
  Future<({DayPlanEntity plan, JournalEvent event})> createEventForBlock({
    required String agentId,
    required String dayId,
    required String blockId,
  }) => _blockActions.createEventForBlock(
    agentId: agentId,
    dayId: dayId,
    blockId: blockId,
  );

  /// The day drafted in the chat, and what the user does to it on its card
  /// ([DayAgentPlanDrafts]).
  DayAgentPlanDrafts get drafts => _drafts;

  /// The tasks the planner proposed in the day chat, which wait for the
  /// user's Create or Skip ([DayAgentTaskProposals]).
  DayAgentTaskProposals get taskProposals => _taskProposals;

  /// Updates denormalized planned-block titles for blocks linked to [taskId].
  ///
  /// Live Daily OS surfaces read through the task row, but persisted plan data
  /// still carries a fallback title for snapshots, sync peers, and unavailable
  /// task rows. This method keeps that fallback in step after task-detail title
  /// edits without touching historical/backfill data.
  Future<int> syncTaskTitle({
    required String taskId,
    required String title,
  }) async {
    final trimmedTaskId = taskId.trim();
    final trimmedTitle = title.trim();
    if (trimmedTaskId.isEmpty || trimmedTitle.isEmpty) {
      return 0;
    }

    final entities = await agentRepository.getEntitiesByAgentId(
      dailyOsPlannerAgentId,
      type: AgentEntityTypes.dayPlan,
      limit: _taskTitleSyncPlanLimit,
    );
    final plansToUpdate = <DayPlanEntity>[];
    for (final plan in entities.whereType<DayPlanEntity>()) {
      if (plan.deletedAt != null) {
        continue;
      }
      final updatedBlocks = [
        for (final block in plan.data.plannedBlocks)
          if (block.taskId?.trim() == trimmedTaskId &&
              block.title?.trim() != trimmedTitle)
            block.copyWith(title: trimmedTitle)
          else
            block,
      ];
      if (!_sameBlocks(plan.data.plannedBlocks, updatedBlocks)) {
        plansToUpdate.add(
          plan.copyWith(
            data: plan.data.copyWith(plannedBlocks: updatedBlocks),
            updatedAt: clock.now(),
          ),
        );
      }
    }

    if (plansToUpdate.isEmpty) {
      return 0;
    }

    await syncService.runInTransaction(() async {
      for (final plan in plansToUpdate) {
        await syncService.upsertEntity(plan);
      }
    });
    for (final plan in plansToUpdate) {
      onPersistedStateChanged
        ?..call(dailyOsPlannerAgentId)
        ..call(plan.dayId)
        ..call(plan.id);
    }
    return plansToUpdate.length;
  }

  /// Persist a model-emitted draft plan.
  Future<DayPlanEntity> persistDraftPlan({
    required String agentId,
    required String dayId,
    required DateTime planDate,
    required List<Object?> rawBlocks,
    String? captureId,
    List<Object?> rawEnergyBands = const [],
    List<String> decidedTaskIds = const [],
    int capacityMinutes = 480,
    String? dayLabel,
    String? runKey,
    DateTime? planningSnapshotAt,
    DayPlanEntity? planningBaselinePlan,
  }) => _writer.persistDraftPlan(
    agentId: agentId,
    dayId: dayId,
    planDate: planDate,
    rawBlocks: rawBlocks,
    captureId: captureId,
    rawEnergyBands: rawEnergyBands,
    decidedTaskIds: decidedTaskIds,
    capacityMinutes: capacityMinutes,
    dayLabel: dayLabel,
    runKey: runKey,
    planningSnapshotAt: planningSnapshotAt,
    planningBaselinePlan: planningBaselinePlan,
  );
}

bool _sameBlocks(List<Object> a, List<Object> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
