import 'dart:async';

import 'package:lotti/features/daily_os_next/logic/day_agent_interface.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';

/// Canonical recording fake for [DayAgentInterface], shared by the
/// daily_os_next page tests (capture / day / refine).
///
/// Records the arguments of the mutating calls — [deletePlanForDate],
/// [acceptDiff], [revertDiff] — and returns configurable
/// results. Every other interface
/// member is a benign default stub.
class RecordingDayAgent implements DayAgentInterface {
  new({
    this.diff,
    this.acceptedPlan,
    this.acceptGate,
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

  /// When true, [createTaskForBlock] reports a task it created but could not
  /// link (`CreatedTaskNotLinkedException`).
  final bool createdTaskNotLinked;

  /// When set, the block actions (remove, restore, link, unlink, create a
  /// task) throw this error.
  final Error? blockActionError;

  /// `(action, blockId, taskId)` for every block action received, in order.
  final List<({String action, String blockId, String? taskId})> blockActions =
      [];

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
  Future<DraftPlan> linkBlockToTask({
    required DraftPlan plan,
    required String blockId,
    required String taskId,
  }) => _blockAction('link', plan, blockId, taskId: taskId);

  @override
  Future<DraftPlan> unlinkBlockFromTask({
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
      throw CreatedTaskNotLinkedException('task-for-$blockId');
    }
    return (plan: created, taskId: 'task-for-$blockId');
  }

  /// The pending change [pendingDiffsForDate] reports, when set.
  final PlanDiff? diff;

  /// Plan returned by [acceptDiff]; defaults to the accepted diff's
  /// `updatedPlan`.
  final DraftPlan? acceptedPlan;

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

  /// Number of calls received by [editBlock].
  int get editCalls => editedBlocks.length;

  /// Most recent plan returned by [editBlock].
  DraftPlan? lastEditedPlan;

  /// When set, [acceptDiff] blocks on this future before returning, keeping
  /// a whole-diff accept or a per-row resolve in flight.
  final Future<void>? acceptGate;

  // ---- Recorded state ----

  DateTime? deletedFor;
  int deleteCount = 0;

  PlanDiff? capturedDiff;
  List<int>? acceptIndices;
  List<int>? revertIndices;
  DraftPlan? revertOriginalPlan;

  DraftPlan? capturedPlan;

  // ---- Recorded members ----

  @override
  Future<bool> deletePlanForDate(DateTime date) async {
    deletedFor = date;
    deleteCount++;
    return true;
  }

  @override
  Future<DraftPlan> acceptDiff(PlanDiff diff, {List<int>? itemIndices}) async {
    capturedDiff = diff;
    acceptIndices = itemIndices;
    final gate = acceptGate;
    if (gate != null) await gate;
    return acceptedPlan ?? diff.updatedPlan;
  }

  @override
  Future<DraftPlan> revertDiff({
    required PlanDiff diff,
    required DraftPlan originalPlan,
    List<int>? itemIndices,
  }) async {
    capturedDiff = diff;
    revertIndices = itemIndices;
    revertOriginalPlan = originalPlan;
    return originalPlan;
  }

  /// The `itemIndices` of every [undoDiff] call, and what it throws, if set.
  final List<List<int>> undoIndices = [];
  Exception? undoError;

  @override
  Future<void> undoDiff(PlanDiff diff, {required List<int> itemIndices}) async {
    capturedDiff = diff;
    undoIndices.add(itemIndices);
    if (undoError case final error?) throw error;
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
  }) async {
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
