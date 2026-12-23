import 'dart:ui';

import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_health_data_types.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/knowledge/agent_knowledge.dart';
import 'package:lotti/features/agents/knowledge/agent_knowledge_service.dart';
import 'package:lotti/features/agents/service/agent_service.dart';
import 'package:lotti/features/goals/logic/goal_setup_words.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/repository/goal_repository.dart';
import 'package:lotti/features/goals/repository/goal_task_repository.dart';
import 'package:lotti/features/goals/service/goal_agent_service.dart';
import 'package:lotti/features/goals/service/goal_habit_proposal_service.dart';
import 'package:lotti/features/goals/service/goal_mirror_service.dart';
import 'package:lotti/features/goals/service/goal_next_step_service.dart';
import 'package:lotti/features/goals/service/goal_promise_service.dart';
import 'package:lotti/features/goals/service/goal_revision_apply.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/l10n/app_localizations.dart';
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
    required this._habits,
    required this._knowledge,
  });

  final AgentService _agents;
  final GoalAgentService _goalAgents;
  final GoalRepository _goals;
  final GoalMirrorService? _mirror;
  final GoalTaskRepository _goalTasks;
  final GoalNextStepService _nextSteps;
  final GoalPromiseService _promises;
  final GoalHabitProposalService _habits;
  final AgentKnowledgeService _knowledge;

  static const _uuid = Uuid();

  /// The id of the goal a session makes: one session, one goal.
  static String goalIdOf(String sessionId) => _id(sessionId, 'goal');

  static String _id(String sessionId, String role) =>
      _uuid.v5(Namespace.url.value, 'lotti:goal-setup:$sessionId:$role');

  /// Writes [proposal] and answers the new goal's agent id.
  ///
  /// In order: the habits, made or taken from those the user has, the goal
  /// (counted by them and by each measurement with a target, else by a short
  /// check-in a week), the days the habits were already done on, why the goal
  /// matters as the first words of what it is for, the promise, the next step
  /// as a task, and what the proposal left out as words the coach keeps.
  /// Every id comes from [sessionId] and each part is written only where it is
  /// missing, so calling this again after a failure finishes the same goal
  /// instead of starting a second one.
  ///
  /// Throws a [StateError] when a part was refused without an error of its
  /// own, so the caller never reports a goal whose words or next step are
  /// missing.
  Future<String> accept({
    required String sessionId,
    required GoalSetupProposal proposal,
    required String languageCode,
  }) async {
    final agentId = goalIdOf(sessionId);
    final habits = <String, GoalHabitProposal>{};
    for (final (index, habit) in proposal.habits.indexed) {
      final id = await _ensureHabit(habit, _id(sessionId, 'habit-$index'));
      // Two of them linked to one habit are that habit, counted once.
      habits.putIfAbsent(id, () => habit);
    }
    if (await _agents.getAgent(agentId) == null) {
      final counted = <GoalCriterion>[
        for (final MapEntry(key: id, value: habit) in habits.entries)
          goalWeeklyHabit(id, habit.perWeek),
        ...proposal.measurements.expand(_metrics),
      ];
      final criterion = switch (counted) {
        [] => const GoalCriterion.checkInTime(
          criterionId: 'check-in-time',
          window: GoalWindow.calendarWeek(),
          aggregation: GoalAggregation.sum,
          targetMinutes: goalSetupCheckInMinutes,
        ),
        [final only] => only,
        _ => GoalCriterion.allOf(
          criterionId: 'routine-group',
          criteria: counted,
        ),
      };
      await _goalAgents.createGoalAgent(
        agentId: agentId,
        title: proposal.title,
        statement: proposal.about.trim().isEmpty
            ? proposal.title
            : proposal.about.trim(),
        criteria: criterion,
        checkInsAreSubstance: habits.isEmpty,
      );
    }
    // The agent is written before its journal row, and that row can fail
    // on its own. Everything below attaches to the row, so one that is
    // missing is made now, on the first try and on every later one.
    if (await _goals.getGoalForAgent(agentId) == null) {
      await _mirror?.mirrorHead(agentId);
    }
    for (final MapEntry(key: id, value: habit) in habits.entries) {
      await _habits.backfill(agentId: agentId, habitId: id, days: habit.days);
    }
    if (proposal.why.trim().isNotEmpty &&
        (await _goals.charterEntries(agentId)).isEmpty) {
      _landed(
        await _goals.createCharterEntry(
          agentId: agentId,
          text: proposal.why,
        ),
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
    final messages = lookupAppLocalizations(Locale(languageCode));
    final notCounted = [
      // Not after a change of medicine: the user was sent to a doctor with
      // it, and a coach that reads it as settled would plan around it.
      if (!proposal.changesMedicine) ...proposal.notIncluded,
      // Without a number there is no criterion, so this is all that is left
      // of what they asked to watch.
      for (final measurement in proposal.measurements)
        if (measurement.target == null)
          goalSetupMeasurementText(messages, measurement),
    ];
    if (notCounted.isNotEmpty) {
      final kept = {
        for (final entry in await _knowledge.allFor(agentId)) entry.key,
      };
      for (final (index, words) in notCounted.indexed) {
        final key = 'said-at-setup-not-counted-${index + 1}';
        if (kept.contains(key)) continue;
        await _knowledge.propose(
          agentId: agentId,
          key: key,
          hook: words.length <= knowledgeHookMaxLength
              ? words
              : words.substring(0, knowledgeHookMaxLength),
          statement: words,
          source: proposal.reworded.contains(words)
              ? KnowledgeSource.agentInferred
              : KnowledgeSource.userStated,
          // They read it on the proposal before they said yes.
          userConfirmed: true,
        );
      }
    }
    return agentId;
  }

  /// The habit [proposal] means. One the user picked that is gone since is
  /// made anew: the goal they said yes to asks for it.
  Future<String> _ensureHabit(GoalHabitProposal proposal, String id) async =>
      await _habits.ensureHabit(proposal, newHabitId: id) ??
      _landed(
        await _habits.ensureHabit(proposal.unlinked(), newHabitId: id),
        'a habit',
      );

  /// The criteria of [measurement]: none without a target, two for a blood
  /// pressure with both numbers. Shaped as the goal form shapes them, so a
  /// guided goal stays editable there.
  static Iterable<GoalCriterion> _metrics(GoalSetupMeasurement measurement) {
    GoalCriterion metric(String dataType, String criterionId, num target) =>
        GoalCriterion.metric(
          criterionId: criterionId,
          dataType: dataType,
          window: const GoalWindow.rollingDays(count: 7),
          aggregation: GoalAggregation.dailySumThenAverage,
          target: target,
          direction: measurement.direction,
        );
    final target = measurement.target;
    if (target == null) return const [];
    return switch (measurement.measure) {
      GoalSetupMeasure.steps => [
        metric(GoalHealthDataTypes.steps, 'steps', target),
      ],
      GoalSetupMeasure.weight => [
        metric(
          GoalHealthDataTypes.weight,
          GoalHealthDataTypes.criterionId(GoalHealthDataTypes.weight),
          target,
        ),
      ],
      GoalSetupMeasure.bloodPressure => [
        for (final (dataType, value) in [
          (GoalHealthDataTypes.bloodPressureSystolic, target),
          (GoalHealthDataTypes.bloodPressureDiastolic, measurement.lowerTarget),
        ])
          if (value != null)
            metric(dataType, GoalHealthDataTypes.criterionId(dataType), value),
      ],
    };
  }

  static T _landed<T extends Object>(T? written, String part) =>
      written ?? (throw StateError('Goal setup: $part was not saved'));
}
