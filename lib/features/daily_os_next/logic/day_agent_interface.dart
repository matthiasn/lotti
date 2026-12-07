import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';

/// Surface the UI calls into to interact with the day-level agent.
///
/// One-to-one with the §E tool inventory in
/// `docs/implementation_plans/2026-05-25_day_agent_layer.md`. The capture,
/// reconcile, plan draft/refine, knowledge, and week-context tools are backed
/// by the real `DayAgentWorkflow` (`RealDayAgent`); the Shutdown surface by
/// `DayAgentShutdownService`. Tests use a scripted implementation that lives
/// under `test/`.
abstract class DayAgentInterface {
  /// Returns the currently persisted [DraftPlan] for [date], if any.
  /// Used to route directly to the Day view on app open when a plan
  /// already exists, instead of forcing the user back through Capture.
  Future<DraftPlan?> currentPlanForDate(DateTime date);

  /// Soft-deletes the persisted day plan for [date]. Captures and
  /// their audio entries remain — only the plan and its inbound
  /// `captureToPlan` links go.
  ///
  /// Returns `true` when a plan was found and removed, `false` when
  /// no plan existed or the agent did not exist for this date.
  Future<bool> deletePlanForDate(DateTime date);

  /// The changes the planner proposed to [date]'s committed plan that still
  /// wait for the user's verdict, oldest first.
  Future<List<PlanDiff>> pendingDiffsForDate(DateTime date);

  /// The change set [changeSetId] the planner proposed to [date]'s plan,
  /// decided or not — what a chat reply that proposed it shows. Null once it
  /// is gone or belongs to another day's plan.
  Future<PlanDiff?> diffForId(DateTime date, String changeSetId);

  /// The task [id] the planner proposed in [date]'s chat, decided or not;
  /// null once it is gone or belongs to another day.
  Future<DayTaskProposal?> taskProposalForId(DateTime date, String id);

  /// User verdict (UI-only, not an agent tool): [create] makes the proposed
  /// task — with its category's default agent — ties the day's untasked
  /// blocks of its title to it, and returns its id; otherwise the proposal
  /// is skipped and null returned.
  Future<String?> resolveTaskProposal(
    DateTime date,
    String id, {
    required bool create,
  });

  /// Files the still-pending task proposal [id] under [categoryId], before
  /// the user creates it.
  Future<void> recategorizeTaskProposal(
    DateTime date,
    String id,
    String categoryId,
  );

  /// User verdict (UI-only, not an agent tool): apply the proposed
  /// [PlanDiff] — the
  /// returned plan becomes the user's current draft. When [itemIndices]
  /// is supplied, only those zero-based change rows are accepted.
  Future<DraftPlan> acceptDiff(
    PlanDiff diff, {
    List<int>? itemIndices,
  });

  /// User verdict (UI-only, not an agent tool): discard the proposed
  /// [PlanDiff] — the
  /// caller-provided plan is the one to keep.
  Future<DraftPlan> revertDiff({
    required PlanDiff diff,
    required DraftPlan originalPlan,
    List<int>? itemIndices,
  });

  /// User verdict (UI-only, not an agent tool): toggles the day's
  /// state from drafted to
  /// committed. Blocks render solid (no dashed outline) once this
  /// completes; the agent's role shifts to shepherding (no more
  /// re-proposals unless the user invokes Refine).
  Future<DraftPlan> commitDay(DraftPlan plan);

  /// User verdict (UI-only, not an agent tool): takes a committed day back
  /// to a draft — the Undo on the "Looks good" toast. Committed blocks
  /// return to drafted; blocks already in progress, done or dropped keep
  /// their state.
  Future<DraftPlan> uncommitDay(DraftPlan plan);

  /// Renames a **standalone** block (no backing task) in place —
  /// the inline title-edit affordance on Agenda cards and Day blocks.
  /// Task-linked titles are edited on the task itself, never here;
  /// implementations reject task-linked [blockId]s.
  Future<DraftPlan> renameBlock({
    required DraftPlan plan,
    required String blockId,
    required String title,
  });

  /// Edits one planned block in place from the manual calendar UI.
  ///
  /// [start] and [end] always carry the modal/drag draft. [title] and
  /// [category] are optional because task-linked blocks keep those fields
  /// owned by their backing task. Imported calendar blocks are rejected by
  /// implementations; they must be edited in their source calendar.
  Future<DraftPlan> editBlock({
    required DraftPlan plan,
    required String blockId,
    required DateTime start,
    required DateTime end,
    String? title,
    DayAgentCategory? category,
  });

  /// Takes a planned block off the plan — the manual counterpart of an
  /// accepted "drop" change. Imported calendar blocks are rejected.
  Future<DraftPlan> removeBlock({
    required DraftPlan plan,
    required String blockId,
  });

  /// Puts a block removed by [removeBlock] back on the plan — the Undo on
  /// its toast.
  Future<DraftPlan> restoreBlock({
    required DraftPlan plan,
    required String blockId,
  });

  /// Ties a planned block to an existing task, which then owns the block's
  /// title (and its category, when that category may be planned with).
  /// Calendar blocks and buffers are rejected.
  Future<DraftPlan> linkBlockToTask({
    required DraftPlan plan,
    required String blockId,
    required String taskId,
  });

  /// Unties a task-linked block; it keeps the task's title as its own.
  Future<DraftPlan> unlinkBlockFromTask({
    required DraftPlan plan,
    required String blockId,
  });

  /// Turns a standalone planned block into a new open task — named after
  /// the block, in its category, estimated at its length — and ties the
  /// block to it. Returns the plan and the new task's id.
  ///
  /// Throws [CreatedTaskNotLinkedException] when the task was created but
  /// the block could not be linked to it.
  Future<({DraftPlan plan, String taskId})> createTaskForBlock({
    required DraftPlan plan,
    required String blockId,
  });

  /// Tool: `surface_shutdown_data`. Returns the three lists the
  /// Shutdown screen needs: what the day's recorded time went to, the tasks
  /// meant for it that are still open, and the metrics card payload.
  Future<
    ({
      List<CompletedItem> completed,
      List<CarryoverItem> carryover,
      ShutdownMetrics metrics,
    })
  >
  surfaceShutdownData({required DateTime forDate});

  /// Tool: `record_reflection`. Appends the user's typed end-of-day
  /// reflection to [forDate]'s reflection entry in the journal.
  Future<void> recordReflection({
    required DateTime forDate,
    required String text,
  });

  /// The id of [forDate]'s reflection entry, created empty if the day has
  /// none yet — the parent a spoken reflection's recording is linked to.
  Future<String> ensureReflectionEntry({required DateTime forDate});

  /// Tool: `record_carryover_decision`. Applies what the user chose for a
  /// task left over from [forDate]: re-place it on the next day, on [when],
  /// or drop it.
  Future<void> recordCarryoverDecision({
    required DateTime forDate,
    required String taskId,
    required CarryoverAction action,
    DateTime? when,
  });

  /// Tool: `generate_tomorrow_note`. Returns the "For tomorrow" paragraph
  /// for [forDate], written from the day's facts and reused while they do
  /// not change.
  Future<TomorrowNote> generateTomorrowNote({required DateTime forDate});
}

/// [DayAgentInterface.createTaskForBlock] created the task but could not link
/// the block to it. The task exists ([taskId]); the block stays as it was.
class CreatedTaskNotLinkedException implements Exception {
  const new(this.taskId);

  final String taskId;

  @override
  String toString() => 'CreatedTaskNotLinkedException: task $taskId';
}
