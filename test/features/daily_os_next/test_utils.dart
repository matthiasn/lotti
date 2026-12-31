import 'dart:async';

import 'package:lotti/features/daily_os_next/logic/day_agent_interface.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';

/// Canonical recording fake for [DayAgentInterface], shared by the
/// daily_os_next page tests (capture / day / refine).
///
/// Records the arguments of the mutating calls — [deletePlanForDate] and
/// what the plan card does — and returns configurable results. Every other
/// interface member is a benign default stub.
class RecordingDayAgent implements DayAgentInterface {
  new({
    this.diff,
    this.diffGate,
    this.renameError,
    this.editError,
    this.editErrorOnCall,
    this.blockActionError,
    this.createdTaskNotLinked = false,
    Map<String, DayTaskProposal>? taskProposals,
    this.taskProposalError,
  }) : taskProposals = taskProposals ?? {};

  /// The task proposals [taskProposalForId] serves, by id; a verdict or a
  /// new category replaces the entry as the real agent would.
  final Map<String, DayTaskProposal> taskProposals;

  /// When set, [resolveTaskProposal] and [recategorizeTaskProposal] throw it.
  final Error? taskProposalError;

  /// When set, [resolveTaskProposal] waits for it before it decides, so a
  /// test can look at the card while the verdict is being saved.
  Completer<void>? taskProposalGate;

  /// `(id, create)` for every verdict on a task proposal, in order.
  final List<({String id, bool create})> taskProposalVerdicts = [];

  /// `(id, categoryId)` for every proposal filed under another category.
  final List<({String id, String categoryId})> taskProposalCategories = [];

  /// When true, [createTaskForBlock] and [createEventForBlock] report an entry
  /// they created but could not link (`CreatedNotLinkedException`).
  final bool createdTaskNotLinked;

  /// When set, the block actions (remove, restore, link, unlink, create a
  /// task) throw this error.
  final Error? blockActionError;

  /// `(action, blockId, taskId)` for every block action received, in order;
  /// `taskId` is the event's id for one that links an event.
  final List<({String action, String blockId, String? taskId})> blockActions =
      [];

  /// The slot of every task put on the plan, in order.
  final List<({String taskId, DateTime start, DateTime end})> addedTasks = [];

  Future<DraftPlan> _blockAction(
    String action,
    DraftPlan plan,
    String blockId, {
    String? taskId,
  }) async {
    blockActions.add((action: action, blockId: blockId, taskId: taskId));
    final error = blockActionError;
    if (error != null) throw error;
    return plan;
  }

  @override
  Future<DraftPlan> removeBlock({
    required DraftPlan plan,
    required String blockId,
  }) => _blockAction('remove', plan, blockId);

  @override
  Future<DraftPlan> restoreBlock({
    required DraftPlan plan,
    required String blockId,
  }) => _blockAction('restore', plan, blockId);

  @override
  Future<DraftPlan> addTaskToPlan({
    required DraftPlan plan,
    required String taskId,
    required DateTime start,
    required DateTime end,
  }) {
    addedTasks.add((taskId: taskId, start: start, end: end));
    return _blockAction('add', plan, '', taskId: taskId);
  }

  @override
  Future<DraftPlan> linkBlockToTask({
    required DraftPlan plan,
    required String blockId,
    required String taskId,
  }) => _blockAction('link', plan, blockId, taskId: taskId);

  @override
  Future<DraftPlan> linkBlockToEvent({
    required DraftPlan plan,
    required String blockId,
    required String eventId,
  }) => _blockAction('linkEvent', plan, blockId, taskId: eventId);

  @override
  Future<({DraftPlan plan, String eventId})> createEventForBlock({
    required DraftPlan plan,
    required String blockId,
  }) async {
    final created = await _blockAction('createEvent', plan, blockId);
    if (createdTaskNotLinked) {
      throw CreatedNotLinkedException('event-for-$blockId');
    }
    return (plan: created, eventId: 'event-for-$blockId');
  }

  @override
  Future<DraftPlan> unlinkBlock({
    required DraftPlan plan,
    required String blockId,
  }) => _blockAction('unlink', plan, blockId);

  @override
  Future<({DraftPlan plan, String taskId})> createTaskForBlock({
    required DraftPlan plan,
    required String blockId,
  }) async {
    final created = await _blockAction('create', plan, blockId);
    if (createdTaskNotLinked) {
      throw CreatedNotLinkedException('task-for-$blockId');
    }
    return (plan: created, taskId: 'task-for-$blockId');
  }

  /// The pending change [pendingDiffsForDate] reports, when set.
  final PlanDiff? diff;

  /// When set, [renameBlock] throws this error.
  final Error? renameError;

  /// When set, [editBlock] throws this error.
  final Error? editError;

  /// Restricts [editError] to this one-based [editBlock] call.
  ///
  /// When omitted, [editError] keeps its original behavior and fails every
  /// edit call.
  final int? editErrorOnCall;

  /// `(blockId, title)` pairs received by [renameBlock].
  final List<(String, String)> renamedBlocks = [];

  /// Arguments received by [editBlock].
  final List<
    ({
      String blockId,
      DateTime start,
      DateTime end,
      String? title,
      DayAgentCategory? category,
    })
  >
  editedBlocks = [];

  /// The blocks [editBlock] was to move only into a free slot.
  final List<String> guardedEdits = [];

  /// Number of calls received by [editBlock].
  int get editCalls => editedBlocks.length;

  /// Most recent plan returned by [editBlock].
  DraftPlan? lastEditedPlan;

  /// When set, every write from a plan card waits for this future, keeping
  /// the tap in flight; one that fails fails the write.
  final Future<void>? diffGate;

  // ---- Recorded state ----

  DateTime? deletedFor;
  int deleteCount = 0;

  /// Every write from a plan card, in order: its name, the diff, and what it
  /// was about — the tasks left open, the change taken off or put back, or
  /// the task and its slot.
  final List<({String action, String diffId, Object? about})> diffWrites = [];

  DraftPlan? capturedPlan;

  // ---- Recorded members ----

  @override
  Future<bool> deletePlanForDate(DateTime date) async {
    deletedFor = date;
    deleteCount++;
    return true;
  }

  Future<void> _diffWrite(String action, PlanDiff diff, [Object? about]) async {
    diffWrites.add((action: action, diffId: diff.id, about: about));
    await diffGate;
  }

  @override
  Future<void> saveDiff(
    PlanDiff diff, {
    List<String> leaveOpenTaskIds = const [],
  }) => _diffWrite('save', diff, leaveOpenTaskIds);

  @override
  Future<void> discardDiff(PlanDiff diff) => _diffWrite('discard', diff);

  @override
  Future<void> undoDiff(PlanDiff diff) => _diffWrite('undo', diff);

  @override
  Future<void> setChangeRemoved(
    PlanDiff diff,
    PlanDiffChange change, {
    required bool removed,
  }) => _diffWrite(removed ? 'remove' : 'put back', diff, change.id);

  @override
  Future<void> addTaskToDiff(
    PlanDiff diff, {
    required String taskId,
    required DateTime start,
    required DateTime end,
  }) => _diffWrite('add', diff, (taskId: taskId, start: start, end: end));

  /// The goals whose offer was answered, by [settleGoalOffer].
  final List<String> settledGoals = [];

  /// When set, [settleGoalOffer] throws it.
  Error? settleError;

  @override
  Future<void> settleGoalOffer(DateTime day, String goalId) async {
    if (settleError case final error?) throw error;
    settledGoals.add(goalId);
  }

  @override
  Future<DraftPlan> renameBlock({
    required DraftPlan plan,
    required String blockId,
    required String title,
  }) async {
    renamedBlocks.add((blockId, title));
    final error = renameError;
    if (error != null) throw error;
    return plan.copyWith(
      blocks: [
        for (final block in plan.blocks)
          if (block.id == blockId) block.copyWith(title: title) else block,
      ],
    );
  }

  @override
  Future<DraftPlan> editBlock({
    required DraftPlan plan,
    required String blockId,
    required DateTime start,
    required DateTime end,
    String? title,
    DayAgentCategory? category,
    bool onlyIfFree = false,
  }) async {
    if (onlyIfFree) guardedEdits.add(blockId);
    editedBlocks.add((
      blockId: blockId,
      start: start,
      end: end,
      title: title,
      category: category,
    ));
    final error = editError;
    if (error != null &&
        (editErrorOnCall == null || editCalls == editErrorOnCall)) {
      throw error;
    }
    final blocks = [
      for (final block in plan.blocks)
        if (block.id == blockId)
          block.copyWith(
            start: start,
            end: end,
            title: title,
            category: category,
          )
        else
          block,
    ];
    final editedPlan = plan.copyWith(
      blocks: blocks,
      scheduledMinutes: blocks
          .where((block) => block.state != TimeBlockState.dropped)
          .fold<int>(0, (sum, block) => sum + block.duration.inMinutes),
    );
    lastEditedPlan = editedPlan;
    return editedPlan;
  }

  // ---- Benign default stubs ----

  @override
  Future<DraftPlan?> currentPlanForDate(DateTime date) async => null;

  @override
  Future<List<PlanDiff>> pendingDiffsForDate(DateTime date) async => [?diff];

  @override
  Future<PlanDiff?> diffForId(DateTime date, String changeSetId) async =>
      diff?.id == changeSetId ? diff : null;

  @override
  Future<DayTaskProposal?> taskProposalForId(
    DateTime date,
    String id,
  ) async => taskProposals[id];

  @override
  Future<String?> resolveTaskProposal(
    DateTime date,
    String id, {
    required bool create,
  }) async {
    taskProposalVerdicts.add((id: id, create: create));
    if (taskProposalError case final error?) throw error;
    if (taskProposalGate case final gate?) await gate.future;
    final proposal = taskProposals[id]!;
    final createdTaskId = create ? 'created-$id' : null;
    taskProposals[id] = DayTaskProposal(
      id: id,
      title: proposal.title,
      category: proposal.category,
      decision: create
          ? PlanDiffChangeDecision.accepted
          : PlanDiffChangeDecision.rejected,
      estimateMinutes: proposal.estimateMinutes,
      due: proposal.due,
      reason: proposal.reason,
      createdTaskId: createdTaskId,
    );
    return createdTaskId;
  }

  @override
  Future<void> recategorizeTaskProposal(
    DateTime date,
    String id,
    String categoryId,
  ) async {
    taskProposalCategories.add((id: id, categoryId: categoryId));
    if (taskProposalError case final error?) throw error;
    // Filed under the picked category, named by its id: the fake knows no
    // category names.
    final proposal = taskProposals[id]!;
    taskProposals[id] = DayTaskProposal(
      id: id,
      title: proposal.title,
      category: DayAgentCategory(
        id: categoryId,
        name: categoryId,
        colorHex: proposal.category.colorHex,
      ),
      decision: proposal.decision,
      estimateMinutes: proposal.estimateMinutes,
      due: proposal.due,
      reason: proposal.reason,
      createdTaskId: proposal.createdTaskId,
    );
  }
}
