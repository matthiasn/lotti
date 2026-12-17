import 'package:clock/clock.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/service/agent_service.dart';
import 'package:lotti/features/goals/repository/goal_repository.dart';
import 'package:lotti/features/goals/repository/goal_task_repository.dart';
import 'package:lotti/features/goals/service/goal_agent_service.dart';
import 'package:lotti/features/goals/service/goal_mirror_service.dart';
import 'package:lotti/features/goals/service/goal_next_step_service.dart';
import 'package:lotti/features/goals/service/goal_promise_service.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:uuid/uuid.dart';

/// Minutes of check-in a week that keep a goal without a routine alive:
/// one short talk.
const goalSetupCheckInMinutes = 3;

/// Turns an accepted setup proposal into the goal and what serves it.
class GoalSetupService {
  new({
    required this._agents,
    required this._goalAgents,
    required this._goals,
    required this._mirror,
    required this._goalTasks,
    required this._nextSteps,
    required this._promises,
    required this._persistence,
  });

  final AgentService _agents;
  final GoalAgentService _goalAgents;
  final GoalRepository _goals;
  final GoalMirrorService? _mirror;
  final GoalTaskRepository _goalTasks;
  final GoalNextStepService _nextSteps;
  final GoalPromiseService _promises;
  final PersistenceLogic _persistence;

  static const _uuid = Uuid();

  /// The id of the goal a session makes: one session, one goal.
  static String goalIdOf(String sessionId) => _id(sessionId, 'goal');

  static String _id(String sessionId, String role) =>
      _uuid.v5(Namespace.url.value, 'lotti:goal-setup:$sessionId:$role');

  /// Writes [proposal] and answers the new goal's agent id.
  ///
  /// In order: the routine's habit, the goal (counted by the routine, else
  /// by a short check-in a week), [why] as the first words of what the goal
  /// is for, the promise, the next step as a task. Every id comes from
  /// [sessionId] and each part is written only where it is missing, so
  /// calling this again after a failure finishes the same goal instead of
  /// starting a second one. [statement] is what the user said they want.
  ///
  /// Throws a [StateError] when a part was refused without an error of its
  /// own, so the caller never reports a goal whose words or next step are
  /// missing.
  Future<String> accept({
    required String sessionId,
    required GoalSetupProposal proposal,
    required String statement,
    required String why,
  }) async {
    final agentId = goalIdOf(sessionId);
    if (await _agents.getAgent(agentId) == null) {
      final GoalCriterion criterion;
      if (proposal.hasRoutine) {
        final habitId = _id(sessionId, 'routine');
        final now = clock.now();
        await _persistence.upsertEntityDefinition(
          HabitDefinition(
            id: habitId,
            name: proposal.routine,
            description: '',
            createdAt: now,
            updatedAt: now,
            vectorClock: null,
            habitSchedule: const HabitSchedule.daily(requiredCompletions: 1),
            active: true,
            private: false,
          ),
        );
        criterion = GoalCriterion.habit(
          criterionId: 'routine',
          habitId: habitId,
          window: const GoalWindow.calendarWeek(),
          targetCount: proposal.routinePerWeek,
        );
      } else {
        criterion = const GoalCriterion.checkInTime(
          criterionId: 'check-in-time',
          window: GoalWindow.calendarWeek(),
          aggregation: GoalAggregation.sum,
          targetMinutes: goalSetupCheckInMinutes,
        );
      }
      await _goalAgents.createGoalAgent(
        agentId: agentId,
        title: proposal.title,
        statement: statement.trim().isEmpty ? proposal.title : statement.trim(),
        criteria: criterion,
        checkInsAreSubstance: !proposal.hasRoutine,
      );
    }
    // The agent is written before its journal row, and that row can fail
    // on its own. Everything below attaches to the row, so one that is
    // missing is made now, on the first try and on every later one.
    if (await _goals.getGoalForAgent(agentId) == null) {
      await _mirror?.mirrorHead(agentId);
    }
    if (why.trim().isNotEmpty &&
        (await _goals.charterEntries(agentId)).isEmpty) {
      _landed(
        await _goals.createCharterEntry(agentId: agentId, text: why),
        'what the goal is for',
      );
    }
    if (proposal.hasPromise && await _promises.promiseOf(agentId) == null) {
      _landed(
        await _promises.save(
          agentId: agentId,
          when: proposal.promiseWhen,
          then: proposal.promiseThen,
          id: _id(sessionId, 'promise'),
        ),
        'the promise',
      );
    }
    final goalId = _goals.goalIdForAgent(agentId);
    if (proposal.nextStep.isNotEmpty &&
        (await _goalTasks.tasksOf(goalId)).isEmpty) {
      final task = _landed(
        await _nextSteps.add(
          agentId: agentId,
          title: proposal.nextStep,
          due: proposal.nextStepDue,
          uuidV5Input: _id(sessionId, 'step'),
        ),
        'the next step',
      );
      // `add` does not answer for the link, and a task without it is not
      // the goal's next step. Writing a link that stands changes nothing.
      if (!await _goalTasks.link(goalId: goalId, taskId: task.meta.id)) {
        throw StateError('Goal setup: the next step was not linked');
      }
    }
    return agentId;
  }

  static T _landed<T extends Object>(T? written, String part) =>
      written ?? (throw StateError('Goal setup: $part was not saved'));
}
