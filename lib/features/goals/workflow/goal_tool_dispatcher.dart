import 'package:clock/clock.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/repository/goal_repository.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/service/goal_habit_proposal_service.dart';
import 'package:lotti/features/goals/service/goal_next_step_service.dart';
import 'package:lotti/features/goals/service/goal_spec_revision_service.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/features/goals/workflow/goal_next_step_proposal.dart';

/// Applies ACCEPTED goal change-set items (the `EventToolDispatcher`
/// shape): the confirmation service persists the decision, then hands the
/// item here: `propose_goal_revision_v2`, whose acceptance mints a new spec
/// version and moves the head, and `propose_goal_next_step`, whose
/// acceptance creates the task and ties it to the goal (ADR 0194), and
/// `propose_goal_habit_done`, whose acceptance marks the habit done for the
/// day it names (ADR 0201), and `propose_goal_habit`, whose acceptance makes
/// or links the habit and marks its past days (ADR 0215).
///
/// Definitive refusals return `success: false` and `nonRetryable: true`,
/// allowing the confirmation service to retract a proposal whose immutable
/// arguments can never apply instead of leaving a dead retry action. Missing
/// synced dependencies remain retryable until their head/version rows arrive.
class GoalToolDispatcher {
  new({
    required this._revisionService,
    this._nextStepService,
    this._habitCompletionService,
    this._habitProposalService,
    this._goalRepository,
  });

  final GoalSpecRevisionService _revisionService;

  /// Null without a journal stack; accepting a next step then stays
  /// retryable until one is there.
  final GoalNextStepService? _nextStepService;

  /// Null without a journal stack; accepting a habit check-off then stays
  /// retryable until one is there.
  final GoalHabitCompletionService? _habitCompletionService;

  /// Null without a journal stack, as above.
  final GoalHabitProposalService? _habitProposalService;

  /// Answers where a new habit belongs: with its goal.
  final GoalRepository? _goalRepository;

  Future<ToolExecutionResult> dispatch(
    String toolName,
    Map<String, dynamic> args,
    String agentId,
  ) async {
    switch (toolName) {
      case GoalAgentToolNames.proposeGoalRevision:
        return _handleProposeGoalRevision(args, agentId);
      case GoalAgentToolNames.proposeGoalNextStep:
        return _handleProposeNextStep(args, agentId);
      case GoalAgentToolNames.proposeGoalHabitDone:
        return _handleProposeHabitDone(args, agentId);
      case GoalAgentToolNames.proposeGoalHabit:
        return _handleProposeHabit(args, agentId);
      case GoalAgentToolNames.legacyProposeGoalRevision:
        return const ToolExecutionResult(
          success: false,
          output: 'Error: this goal revision proposal uses an obsolete format',
          errorMessage: 'Obsolete goal revision proposal',
          nonRetryable: true,
        );
      default:
        return ToolExecutionResult(
          success: false,
          output: 'Unknown tool: $toolName',
          errorMessage: 'Tool $toolName is not registered for the Goal Agent',
        );
    }
  }

  Future<ToolExecutionResult> _handleProposeNextStep(
    Map<String, dynamic> rawArgs,
    String agentId,
  ) async {
    final (:effect, :args) = ChangeEffect.takeFrom(rawArgs);
    final (:proposal, :error) = parseGoalNextStep(args);
    if (proposal == null) {
      return ToolExecutionResult(
        success: false,
        output: error!,
        errorMessage: 'Invalid next step',
        nonRetryable: true,
      );
    }
    final taskId = await _nextStepService?.accept(
      agentId: agentId,
      proposal: proposal,
      effect: effect,
    );
    if (taskId == null) {
      return const ToolExecutionResult(
        success: false,
        output: 'Error: the next step could not be added as a task',
        errorMessage: 'Next step task creation failed',
      );
    }
    return ToolExecutionResult(
      success: true,
      output: 'Next step added as a task: ${proposal.title}',
      mutatedEntityId: taskId,
    );
  }

  /// Makes or links the habit, counts it in the goal and marks its past days
  /// ([GoalHabitProposalService.apply]). A habit made under the same name
  /// since it was proposed is taken, unless the user asked for a new one.
  Future<ToolExecutionResult> _handleProposeHabit(
    Map<String, dynamic> rawArgs,
    String agentId,
  ) async {
    final (:effect, :args) = ChangeEffect.takeFrom(rawArgs);
    final habit = GoalHabitProposal.fromArgs(args);
    if (habit == null) {
      return const ToolExecutionResult(
        success: false,
        output: 'Error: the proposal names no habit',
        errorMessage: 'Invalid habit proposal',
        nonRetryable: true,
      );
    }
    final service = _habitProposalService;
    final goal = await _goalRepository?.getGoalForAgent(agentId);
    if (service == null || goal == null || effect == null) {
      return const ToolExecutionResult(
        success: false,
        output: 'Error: habits cannot be added here yet',
        errorMessage: 'Habits unavailable',
      );
    }
    // A day that could not be saved throws, which leaves the proposal open:
    // what was written stays, and accepting again writes the rest.
    final applied = await service.apply(
      agentId: agentId,
      proposal: args[goalHabitAsNewArg] == true
          ? habit
          : await service.resolved(habit),
      // The same on every device and every try, so accepting again finds the
      // habit it made.
      newHabitId: effect.entityId('habit'),
      categoryId: goal.meta.categoryId,
      private: goal.meta.private ?? false,
    );
    if (applied.habitId == null) {
      return ToolExecutionResult(
        success: false,
        output: 'Error: ${applied.refusal}',
        errorMessage: 'Habit not added',
        nonRetryable: !applied.retryable,
      );
    }
    return ToolExecutionResult(
      success: true,
      output:
          'Habit added to the goal; ${applied.daysAdded} past days marked done',
      mutatedEntityId: applied.habitId,
    );
  }

  /// Marks the habit done for the proposed day through the write the goal
  /// page's own buttons use ([GoalHabitCompletionService.markDoneIfOpen]),
  /// so a day that got an outcome meanwhile keeps it.
  Future<ToolExecutionResult> _handleProposeHabitDone(
    Map<String, dynamic> rawArgs,
    String agentId,
  ) async {
    final (effect: _, :args) = ChangeEffect.takeFrom(rawArgs);
    final habitId = args['habitId'];
    final day = parseGoalDay(args['day']);
    if (habitId is! String || habitId.isEmpty || day == null) {
      return const ToolExecutionResult(
        success: false,
        output: 'Error: the proposal names no habit or no valid day',
        errorMessage: 'Invalid habit check-off',
        nonRetryable: true,
      );
    }
    final service = _habitCompletionService;
    if (service == null) {
      return const ToolExecutionResult(
        success: false,
        output: 'Error: habits cannot be recorded here yet',
        errorMessage: 'Habit completion unavailable',
      );
    }
    if (!await service.canRecord(habitId: habitId, day: day)) {
      // A day that is still tomorrow on this device, or a habit that has
      // not synced here yet, can be accepted later: only a day the habit
      // will never take retracts the proposal.
      final later =
          day.isAfter(clock.now()) || !await service.knowsHabit(habitId);
      return ToolExecutionResult(
        success: false,
        output: 'Error: that habit cannot be recorded for that day',
        errorMessage: 'Habit not recordable on that day',
        nonRetryable: !later,
      );
    }
    final result = await service.markDoneIfOpen(
      agentId: agentId,
      habitId: habitId,
      day: day,
    );
    return switch (result) {
      GoalHabitWriteResult.saved => ToolExecutionResult(
        success: true,
        output: 'Marked done for ${goalDayKey(day)}',
        mutatedEntityId: habitId,
      ),
      // The day has an outcome already: nothing is left to do, and nothing
      // is replaced.
      GoalHabitWriteResult.alreadyRecorded => ToolExecutionResult(
        success: true,
        output: 'Already recorded for ${goalDayKey(day)}',
      ),
      GoalHabitWriteResult.failed => const ToolExecutionResult(
        success: false,
        output: 'Error: the habit could not be marked done',
        errorMessage: 'Habit completion failed',
      ),
    };
  }

  Future<ToolExecutionResult> _handleProposeGoalRevision(
    Map<String, dynamic> args,
    String agentId,
  ) async {
    final changes = args['changes'];
    if (changes is! Map<String, dynamic> || changes.isEmpty) {
      return const ToolExecutionResult(
        success: false,
        output: 'Error: the proposal carries no changes object',
        errorMessage: 'Missing changes',
        nonRetryable: true,
      );
    }
    final rationaleValue = args['rationale'];
    final rationale = rationaleValue is String ? rationaleValue.trim() : '';
    final sourceThreadId = args['sourceThreadId'];
    final baseVersionIdValue = args['baseVersionId'];
    final baseVersionId = baseVersionIdValue is String
        ? baseVersionIdValue.trim()
        : '';
    if (baseVersionId.isEmpty) {
      return const ToolExecutionResult(
        success: false,
        output: 'Error: the proposal carries no originating goal version',
        errorMessage: 'Missing originating goal version',
        nonRetryable: true,
      );
    }

    final outcome = await _revisionService.reviseFromProposal(
      agentId: agentId,
      baseVersionId: baseVersionId,
      changes: changes,
      rationale: rationale,
      sourceThreadId: sourceThreadId is String ? sourceThreadId : null,
    );
    return switch (outcome) {
      GoalSpecRevisionMinted(:final version, :final changeSummaries) =>
        ToolExecutionResult(
          success: true,
          output:
              'Goal revised to v${version.version}: '
              '${changeSummaries.join(', ')}',
          mutatedEntityId: version.id,
        ),
      GoalSpecRevisionRefused(:final reason, :final retryable) =>
        ToolExecutionResult(
          success: false,
          output: 'Error: $reason',
          errorMessage: reason,
          nonRetryable: !retryable,
        ),
    };
  }
}
