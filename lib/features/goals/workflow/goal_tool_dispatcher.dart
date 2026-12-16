import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/goals/service/goal_next_step_service.dart';
import 'package:lotti/features/goals/service/goal_spec_revision_service.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/features/goals/workflow/goal_next_step_proposal.dart';

/// Applies ACCEPTED goal change-set items (the `EventToolDispatcher`
/// shape): the confirmation service persists the decision, then hands the
/// item here: `propose_goal_revision_v2`, whose acceptance mints a new spec
/// version and moves the head, and `propose_goal_next_step`, whose
/// acceptance creates the task and ties it to the goal (ADR 0194).
///
/// Definitive refusals return `success: false` and `nonRetryable: true`,
/// allowing the confirmation service to retract a proposal whose immutable
/// arguments can never apply instead of leaving a dead retry action. Missing
/// synced dependencies remain retryable until their head/version rows arrive.
class GoalToolDispatcher {
  new({required this._revisionService, this._nextStepService});

  final GoalSpecRevisionService _revisionService;

  /// Null without a journal stack; accepting a next step then stays
  /// retryable until one is there.
  final GoalNextStepService? _nextStepService;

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
