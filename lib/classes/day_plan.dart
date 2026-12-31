import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_plan.freezed.dart';
part 'day_plan.g.dart';

/// Generates deterministic ID for a day's plan.
/// Format: dayplan-YYYY-MM-DD
String dayPlanId(DateTime date) =>
    'dayplan-${date.toIso8601String().substring(0, 10)}';

/// Normalizes [date] to the local calendar day used by DayPlan IDs.
///
/// Converts to local time first so a UTC-typed [date] (e.g. a timestamp
/// deserialized as UTC) is bucketed to the user's actual local calendar day
/// rather than the UTC day, which would shift near midnight. A no-op for the
/// already-local timestamps the app produces via `clock.now()`.
DateTime localDay(DateTime date) {
  final local = date.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Stable day-agent subject ID for a local calendar [date].
///
/// Lives here rather than with the Daily OS slot helpers because the agent
/// persistence layer derives a capture's day workspace when writing its
/// indexed subtype, and must not depend on a feature package.
String dayAgentIdForDate(DateTime date) => dayPlanId(localDay(date));

/// Deterministic agent-entity ID for the contemporaneous day summary keyed by
/// [dayId].
///
/// One register per day: within-window rewrites upsert the same id. Like
/// `day_agent_plan:<dayId>`, the id deliberately carries no agentId (the same
/// latent identity-recreation hazard, precedented and accepted).
String dayAgentSummaryEntityId(String dayId) => 'day_agent_summary:$dayId';

/// Reasons why a day plan needs review after being agreed.
enum DayPlanReviewReason {
  /// A task with due date was added for this day
  newDueTask,

  /// A planned block was changed
  blockModified,

  /// A task was moved to this day
  taskRescheduled,

  /// User explicitly requested review
  manualReset,
}

/// Origin of a planned block.
enum PlannedBlockType {
  /// Agent-drafted block.
  ai,

  /// Imported calendar event.
  cal,

  /// Buffer between focus blocks.
  buffer,

  /// User-placed manual block.
  manual,
}

/// Lifecycle state of one planned block.
enum PlannedBlockState {
  /// Drafted but not committed by the user.
  drafted,

  /// Committed as part of the accepted day plan.
  committed,

  /// Currently active.
  inProgress,

  /// Completed.
  completed,

  /// Dropped from the plan.
  dropped,
}

/// State machine for day plan status.
///
/// Transitions:
/// - Draft -> Agreed (legacy: user agrees to plan)
/// - Agreed -> NeedsReview (legacy: trigger event occurs)
/// - NeedsReview -> Agreed (legacy: user re-agrees)
/// - Draft -> Committed (day-agent: user commits to plan; agent shifts to
///   shepherding mode, one-way)
@freezed
sealed class DayPlanStatus with _$DayPlanStatus {
  /// Initial state - plan exists but not yet committed to.
  const factory draft() = DayPlanStatusDraft;

  /// User has agreed to this plan.
  const factory agreed({required DateTime agreedAt}) = DayPlanStatusAgreed;

  /// Plan needs review due to changes after agreement.
  const factory needsReview({
    required DateTime triggeredAt,
    required DayPlanReviewReason reason,

    /// When the plan was last agreed (before this review trigger)
    DateTime? previouslyAgreedAt,
  }) = DayPlanStatusNeedsReview;

  /// Day-agent terminal state: user committed to the plan and the agent
  /// has shifted from drafting to shepherding mode. One-way from
  /// [DayPlanStatus.draft]; further changes require an explicit refine.
  const factory committed({required DateTime committedAt}) =
      DayPlanStatusCommitted;

  factory fromJson(Map<String, dynamic> json) => _$DayPlanStatusFromJson(json);
}

/// A planned time block on the timeline.
///
/// Represents intended structure of the day. Embedded within [DayPlanData].
/// Time budgets are derived by summing block durations per category.
@freezed
abstract class PlannedBlock with _$PlannedBlock {
  const factory({
    /// UUID for internal reference within the plan
    required String id,

    /// Which category this block is for
    required String categoryId,

    /// When block starts
    required DateTime startTime,

    /// When block ends
    required DateTime endTime,

    /// Optional note on the block
    String? note,

    /// Optional task this block schedules.
    String? taskId,

    /// Optional event this block holds time for. A block carries a task or an
    /// event, never both.
    String? eventId,

    /// Human-readable title used when no backing task row is available.
    /// Nullable at the model layer for backwards compatibility with legacy
    /// Daily OS blocks; the day-agent tool handler rejects null/blank titles
    /// when parsing model-emitted blocks.
    String? title,

    /// What created this block.
    @Default(PlannedBlockType.ai) PlannedBlockType type,

    /// Current block lifecycle state.
    @Default(PlannedBlockState.drafted) PlannedBlockState state,

    /// Why this block belongs at this time. Required for AI blocks at the
    /// day-agent tool-handler layer.
    String? reason,

    /// Minutes of [taskId]'s estimate this plan deliberately leaves
    /// unscheduled, when the block covers less than the whole task.
    ///
    /// Null means the block is not a partial placement. It is the structured
    /// form of "60 of 180 minutes, 120 left for later": the planner states the
    /// remainder rather than describing it in [reason], so the day can show
    /// what is left and a checker can verify the arithmetic.
    int? remainingMinutes,
  }) = _PlannedBlock;

  factory fromJson(Map<String, dynamic> json) => _$PlannedBlockFromJson(json);
}

/// Extension for duration calculation on PlannedBlock.
extension PlannedBlockX on PlannedBlock {
  Duration get duration => endTime.difference(startTime);

  /// The task or event this block takes its title and category from, or null
  /// for a block that names itself.
  String? get linkedId => linkedEntryId(taskId, eventId);

  /// Whether this block says when the user leaves: a `buffer` from then until
  /// the day ends ([runsToDayEnd]). It is no work, so it takes no capacity.
  bool get isLeaving =>
      type == PlannedBlockType.buffer &&
      state != PlannedBlockState.dropped &&
      runsToDayEnd(startTime, endTime);
}

/// The one of [taskId] and [eventId] that is set. Blank counts as unset.
String? linkedEntryId(String? taskId, String? eventId) {
  for (final id in [taskId?.trim(), eventId?.trim()]) {
    if (id != null && id.isNotEmpty) return id;
  }
  return null;
}

/// Whether [start]..[end] lasts until the end of [start]'s local day, give or
/// take the minute a "23:59" leaves over.
bool runsToDayEnd(DateTime start, DateTime end) {
  final day = start.toLocal();
  return !end.isBefore(DateTime(day.year, day.month, day.day, 23, 59));
}

/// When the user leaves on the day of [blocks], in local time, or null when none says so
/// ([PlannedBlockX.isLeaving]).
DateTime? leaveTimeOf(Iterable<PlannedBlock> blocks) {
  DateTime? leaves;
  for (final block in blocks) {
    if (!block.isLeaving) continue;
    if (leaves == null || block.startTime.isBefore(leaves)) {
      leaves = block.startTime;
    }
  }
  return leaves?.toLocal();
}

/// A reference to a task pinned to a specific category for the day.
///
/// Embedded within [DayPlanData]. The actual Task entity is stored
/// separately in the journal table.
@freezed
abstract class PinnedTaskRef with _$PinnedTaskRef {
  const factory({
    /// References Task entity by ID
    required String taskId,

    /// Which category this task is pinned to
    required String categoryId,

    /// Display order within the category's task list
    @Default(0) int sortOrder,
  }) = _PinnedTaskRef;

  factory fromJson(Map<String, dynamic> json) => _$PinnedTaskRefFromJson(json);
}

/// Data payload for a day plan entity.
///
/// Contains all plan information including planned blocks and pinned task
/// references.
@freezed
abstract class DayPlanData with _$DayPlanData {
  const factory({
    /// The day this plan is for (at midnight local time)
    required DateTime planDate,

    /// Current status of the plan (draft/agreed/needsReview)
    required DayPlanStatus status,

    /// Optional label for the day (e.g., "Focused Workday", "Recovery Day")
    String? dayLabel,

    /// When the plan was last agreed (convenience field, also in status)
    DateTime? agreedAt,

    /// When the day was marked complete
    DateTime? completedAt,

    /// Planned time blocks on the timeline
    @Default([]) List<PlannedBlock> plannedBlocks,

    /// References to tasks pinned to categories
    @Default([]) List<PinnedTaskRef> pinnedTasks,

    /// The tasks due on this day the user chose to leave without a slot when
    /// they saved the plan. The planner reads it as their decision: such a
    /// task is not asked about, or planned in, again.
    @Default([]) List<String> leftOpenTaskIds,

    /// The goal the planner chat offered a place on this day, once the user
    /// answered, whichever way: no goal is offered again that day.
    String? askedGoalId,
  }) = _DayPlanData;

  factory fromJson(Map<String, dynamic> json) => _$DayPlanDataFromJson(json);
}
