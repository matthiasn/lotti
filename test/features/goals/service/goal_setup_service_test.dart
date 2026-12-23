import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/service/goal_revision_apply.dart';
import 'package:lotti/features/goals/service/goal_setup_service.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/features/goals/ui/pages/goal_form_mapping.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../agents/test_data/entity_factories.dart';
import '../helpers/goal_task_fixtures.dart';

const _proposal = GoalSetupProposal(
  title: 'Teach the chicks to dive',
  nextStep: 'Take them to the shallow pool',
  about: 'I want the chicks to dive before the ice breaks up',
  why: 'Seeing them catch their own krill',
  habits: [GoalHabitProposal(title: 'Diving lesson', perWeek: 3)],
  promiseWhen: 'When the water is rough',
  promiseThen: 'I take them to the sheltered bay',
);

void main() {
  late MockAgentService agents;
  late MockGoalAgentService goalAgents;
  late MockGoalRepository goals;
  late MockGoalTaskRepository goalTasks;
  late MockGoalMirrorService mirror;
  late MockGoalNextStepService nextSteps;
  late MockGoalPromiseService promises;
  late MockGoalHabitProposalService habits;
  late MockAgentKnowledgeService knowledge;
  late GoalSetupService service;

  final now = DateTime(2027, 1, 6, 15);
  final agentId = GoalSetupService.goalIdOf('session-1');

  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(KnowledgeSource.userStated);
    registerFallbackValue(const GoalHabitProposal(title: 'Dive'));
  });

  setUp(() {
    agents = MockAgentService();
    goalAgents = MockGoalAgentService();
    goals = MockGoalRepository();
    goalTasks = MockGoalTaskRepository();
    mirror = MockGoalMirrorService();
    nextSteps = MockGoalNextStepService();
    promises = MockGoalPromiseService();
    habits = MockGoalHabitProposalService();
    knowledge = MockAgentKnowledgeService();
    service = GoalSetupService(
      agents: agents,
      goalAgents: goalAgents,
      goals: goals,
      mirror: mirror,
      goalTasks: goalTasks,
      nextSteps: nextSteps,
      promises: promises,
      habits: habits,
      knowledge: knowledge,
    );
    when(() => agents.getAgent(any())).thenAnswer((_) async => null);
    when(
      () => habits.ensureHabit(
        any(),
        newHabitId: any(named: 'newHabitId'),
      ),
    ).thenAnswer((call) async {
      final habit = call.positionalArguments.first as GoalHabitProposal;
      return habit.habitId ?? call.namedArguments[#newHabitId] as String;
    });
    when(
      () => habits.backfill(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        days: any(named: 'days'),
      ),
    ).thenAnswer((_) async => 0);
    when(
      () => goalAgents.createGoalAgent(
        title: any(named: 'title'),
        statement: any(named: 'statement'),
        criteria: any(named: 'criteria'),
        agentId: any(named: 'agentId'),
        checkInsAreSubstance: any(named: 'checkInsAreSubstance'),
      ),
    ).thenAnswer((_) async => makeTestIdentity(agentId: agentId));
    when(() => goals.goalIdForAgent(agentId)).thenReturn('goal-row');
    when(
      () => goals.getGoalForAgent(agentId),
    ).thenAnswer((_) async => goalTestEntry('goal-row'));
    when(() => goals.charterEntries(agentId)).thenAnswer((_) async => []);
    when(
      () => goals.createCharterEntry(
        agentId: any(named: 'agentId'),
        text: any(named: 'text'),
      ),
    ).thenAnswer((_) async => testTextEntry);
    when(() => promises.promiseOf(agentId)).thenAnswer((_) async => null);
    when(
      () => promises.save(
        agentId: any(named: 'agentId'),
        when: any(named: 'when'),
        then: any(named: 'then'),
        id: any(named: 'id'),
      ),
    ).thenAnswer((_) async => habitFlossing);
    when(() => goalTasks.tasksOf('goal-row')).thenAnswer((_) async => []);
    when(
      () => goalTasks.link(goalId: 'goal-row', taskId: 'step'),
    ).thenAnswer((_) async => true);
    when(
      () => nextSteps.add(
        agentId: any(named: 'agentId'),
        title: any(named: 'title'),
        due: any(named: 'due'),
        uuidV5Input: any(named: 'uuidV5Input'),
      ),
    ).thenAnswer((_) async => goalTestTask('step'));
  });

  Future<String> accept(
    GoalSetupProposal proposal, {
    String languageCode = 'en',
  }) => withClock(
    Clock.fixed(now),
    () => service.accept(
      sessionId: 'session-1',
      proposal: proposal,
      languageCode: languageCode,
    ),
  );

  /// The criterion and the check-in weight the goal was made with.
  (GoalCriterion, bool?) created() {
    final captured = verify(
      () => goalAgents.createGoalAgent(
        title: 'Teach the chicks to dive',
        statement: 'I want the chicks to dive before the ice breaks up',
        criteria: captureAny(named: 'criteria'),
        agentId: agentId,
        checkInsAreSubstance: captureAny(named: 'checkInsAreSubstance'),
      ),
    ).captured;
    return (captured[0] as GoalCriterion, captured[1] as bool?);
  }

  test('a session names its goal: the same id every time, another for '
      'another session', () {
    expect(GoalSetupService.goalIdOf('session-1'), agentId);
    expect(GoalSetupService.goalIdOf('session-2'), isNot(agentId));
  });

  test('writes the habit, the goal counted by it, the days it was already '
      'done on, why it matters, the promise and the next step, in that '
      'order', () async {
    final days = [DateTime(2027, 1, 4), DateTime(2027, 1, 5)];
    final habit = GoalHabitProposal(
      title: 'Diving lesson',
      perWeek: 3,
      days: days,
    );
    expect(await accept(_proposal.copyWith(habits: [habit])), agentId);

    final calls = verifyInOrder([
      () => habits.ensureHabit(
        habit,
        newHabitId: captureAny(named: 'newHabitId'),
      ),
      () => goalAgents.createGoalAgent(
        title: 'Teach the chicks to dive',
        statement: 'I want the chicks to dive before the ice breaks up',
        criteria: captureAny(named: 'criteria'),
        agentId: agentId,
        checkInsAreSubstance: false,
      ),
      () => habits.backfill(
        agentId: agentId,
        habitId: any(named: 'habitId'),
        days: days,
      ),
      () => goals.createCharterEntry(
        agentId: agentId,
        text: 'Seeing them catch their own krill',
      ),
      () => promises.save(
        agentId: agentId,
        when: 'When the water is rough',
        then: 'I take them to the sheltered bay',
        id: any(named: 'id'),
      ),
      () => nextSteps.add(
        agentId: agentId,
        title: 'Take them to the shallow pool',
        uuidV5Input: any(named: 'uuidV5Input'),
      ),
    ]);
    expect(
      calls[1].captured.single,
      goalWeeklyHabit(calls[0].captured.single as String, 3),
    );
  });

  test('every habit is counted, one the user has by its own id, and two '
      'that turn out to be one are counted once', () async {
    await accept(
      _proposal.copyWith(
        habits: const [
          GoalHabitProposal(title: 'Diving lesson', perWeek: 3),
          GoalHabitProposal(title: 'PR a day', perWeek: 7, habitId: 'mine'),
          GoalHabitProposal(title: 'Pull request', perWeek: 5, habitId: 'mine'),
        ],
      ),
    );

    final criteria = (created().$1 as GoalCriterionAllOf).criteria
        .cast<GoalCriterionHabit>();
    expect(criteria.map((c) => c.targetCount), [3, 7]);
    expect(criteria.last, goalWeeklyHabit('mine', 7));
    verify(
      () => habits.backfill(
        agentId: agentId,
        habitId: 'mine',
        days: any(named: 'days'),
      ),
    ).called(1);
  });

  test('a habit the user picked that is gone since is made anew', () async {
    when(
      () => habits.ensureHabit(
        any(
          that: isA<GoalHabitProposal>().having((h) => h.habitId, 'id', 'gone'),
        ),
        newHabitId: any(named: 'newHabitId'),
      ),
    ).thenAnswer((_) async => null);

    await accept(
      _proposal.copyWith(
        habits: const [
          GoalHabitProposal(title: 'PR a day', perWeek: 7, habitId: 'gone'),
        ],
      ),
    );

    final only = created().$1 as GoalCriterionHabit;
    expect(only.targetCount, 7);
    expect(only.habitId, isNot('gone'));
  });

  PlannerKnowledgeEntity kept(String key) => AgentDomainEntity.plannerKnowledge(
    id: key,
    agentId: agentId,
    key: key,
    hook: 'hook',
    statementText: 'statement',
    source: KnowledgeSource.userStated,
    status: KnowledgeStatus.confirmed,
    createdAt: now,
    updatedAt: now,
    vectorClock: null,
  ) as PlannerKnowledgeEntity;

  void stubKnowledge(List<String> keptKeys) {
    when(() => knowledge.allFor(agentId)).thenAnswer(
      (_) async => [
        for (final key in keptKeys) kept(key),
      ],
    );
    when(
      () => knowledge.propose(
        agentId: any(named: 'agentId'),
        key: any(named: 'key'),
        hook: any(named: 'hook'),
        statement: any(named: 'statement'),
        source: any(named: 'source'),
        userConfirmed: any(named: 'userConfirmed'),
      ),
    ).thenAnswer((_) async => kept('written'));
  }

  GoalCriterion metric(
    String id,
    String dataType,
    num target, {
    GoalDirection direction = GoalDirection.atMost,
  }) => GoalCriterion.metric(
    criterionId: id,
    dataType: dataType,
    window: const GoalWindow.rollingDays(count: 7),
    aggregation: GoalAggregation.dailySumThenAverage,
    target: target,
    direction: direction,
  );

  test('a target is counted beside the habit, in a shape the goal form '
      'can edit', () async {
    await accept(
      _proposal.copyWith(
        measurements: const [
          GoalSetupMeasurement(
            measure: GoalSetupMeasure.bloodPressure,
            target: 135,
            lowerTarget: 85,
          ),
          GoalSetupMeasurement(
            measure: GoalSetupMeasure.weight,
            target: 74.8,
          ),
          GoalSetupMeasurement(
            measure: GoalSetupMeasure.steps,
            target: 8000,
            direction: GoalDirection.atLeast,
          ),
        ],
      ),
    );

    final (criterion, substance) = created();
    expect(substance, isFalse);
    expect(criterion, isA<GoalCriterionAllOf>());
    final group = criterion as GoalCriterionAllOf;
    expect(group.criteria.first, isA<GoalCriterionHabit>());
    expect(group.criteria.skip(1), [
      metric(
        'health-blood-pressure-systolic',
        GoalHealthDataTypes.bloodPressureSystolic,
        135,
      ),
      metric(
        'health-blood-pressure-diastolic',
        GoalHealthDataTypes.bloodPressureDiastolic,
        85,
      ),
      metric('health-weight', GoalHealthDataTypes.weight, 74.8),
      metric(
        'steps',
        GoalHealthDataTypes.steps,
        8000,
        direction: GoalDirection.atLeast,
      ),
    ]);
    // Ids address stored results, so no two criteria may share one.
    expect(
      {group.criterionId, for (final c in group.criteria) c.criterionId},
      hasLength(6),
    );
    final form = GoalFormMapping.fromCriteria(criterion);
    expect(form.isEditable, isTrue);
  });

  test('a single target is the goal; one without a number counts '
      'nothing', () async {
    stubKnowledge([]);
    final bare = _proposal.copyWith(habits: []);
    await accept(
      bare.copyWith(
        measurements: const [
          GoalSetupMeasurement(
            measure: GoalSetupMeasure.bloodPressure,
            target: 135,
          ),
          GoalSetupMeasurement(measure: GoalSetupMeasure.weight),
        ],
      ),
    );
    expect(created(), (
      metric(
        'health-blood-pressure-systolic',
        GoalHealthDataTypes.bloodPressureSystolic,
        135,
      ),
      true,
    ));

    await accept(
      bare.copyWith(
        measurements: const [
          GoalSetupMeasurement(measure: GoalSetupMeasure.weight),
        ],
      ),
    );
    expect(created().$1, isA<GoalCriterionCheckInTime>());
  });

  group('what the proposal left out', () {
    test('is kept for the coach in their words, and a second try writes '
        'only what is missing', () async {
      stubKnowledge(['said-at-setup-not-counted-1']);
      final long = 'Sleep better ${'z' * 140}';

      await accept(
        GoalSetupProposal(
          title: 'Teach the chicks to dive',
          notIncluded: ['Walk more', long],
        ),
      );

      verify(
        () => knowledge.propose(
          agentId: agentId,
          key: 'said-at-setup-not-counted-2',
          hook: long.substring(0, 120),
          statement: long,
          source: KnowledgeSource.userStated,
          userConfirmed: true,
        ),
      ).called(1);
      verifyNever(
        () => knowledge.propose(
          agentId: any(named: 'agentId'),
          key: 'said-at-setup-not-counted-1',
          hook: any(named: 'hook'),
          statement: any(named: 'statement'),
          source: any(named: 'source'),
          userConfirmed: any(named: 'userConfirmed'),
        ),
      );
    });

    test('keeps whose words it is', () async {
      stubKnowledge([]);

      await accept(
        const GoalSetupProposal(
          title: 'Teach the chicks to dive',
          notIncluded: ['Walk more', 'Walk a marathon'],
          reworded: {'Walk a marathon'},
        ),
      );

      for (final (statement, source) in [
        ('Walk more', KnowledgeSource.userStated),
        ('Walk a marathon', KnowledgeSource.agentInferred),
      ]) {
        verify(
          () => knowledge.propose(
            agentId: agentId,
            key: any(named: 'key'),
            hook: statement,
            statement: statement,
            source: source,
            // Both were on the proposal they said yes to.
            userConfirmed: true,
          ),
        ).called(1);
      }
    });

    test('includes a reading without a number, also after a change of '
        'medicine', () async {
      stubKnowledge([]);

      await accept(
        const GoalSetupProposal(
          title: 'Teach the chicks to dive',
          notIncluded: ['Halve the dose from tomorrow'],
          changesMedicine: true,
          measurements: [
            GoalSetupMeasurement(measure: GoalSetupMeasure.weight),
            GoalSetupMeasurement(
              measure: GoalSetupMeasure.bloodPressure,
              target: 135,
            ),
          ],
        ),
        languageCode: 'de',
      );

      final written = verify(
        () => knowledge.propose(
          agentId: agentId,
          key: any(named: 'key'),
          hook: any(named: 'hook'),
          statement: captureAny(named: 'statement'),
          source: any(named: 'source'),
          userConfirmed: any(named: 'userConfirmed'),
        ),
      ).captured;
      expect(written, ['Gewicht: noch kein Zielwert']);
    });

    test('is not kept when it is a change of medicine', () async {
      await accept(
        const GoalSetupProposal(
          title: 'Teach the chicks to dive',
          notIncluded: ['Halve the dose from tomorrow'],
          changesMedicine: true,
        ),
      );
      verifyZeroInteractions(knowledge);
    });
  });

  test('a goal without a habit is kept alive by a short check-in a week, '
      'and writes no habit', () async {
    await accept(_proposal.copyWith(habits: []));

    verifyZeroInteractions(habits);
    expect(created(), (
      const GoalCriterion.checkInTime(
        criterionId: 'check-in-time',
        window: GoalWindow.calendarWeek(),
        aggregation: GoalAggregation.sum,
        targetMinutes: goalSetupCheckInMinutes,
      ),
      true,
    ));
  });

  test('the goal alone writes nothing else, and an empty statement falls '
      'back to the title', () async {
    await accept(
      const GoalSetupProposal(
        title: 'Reach the far colony',
        about: '  ',
        why: ' ',
      ),
    );

    verify(
      () => goalAgents.createGoalAgent(
        title: 'Reach the far colony',
        statement: 'Reach the far colony',
        criteria: any(named: 'criteria'),
        agentId: agentId,
        checkInsAreSubstance: true,
      ),
    ).called(1);
    verifyNever(
      () => goals.createCharterEntry(
        agentId: any(named: 'agentId'),
        text: any(named: 'text'),
      ),
    );
    verifyNever(
      () => promises.save(
        agentId: any(named: 'agentId'),
        when: any(named: 'when'),
        then: any(named: 'then'),
        id: any(named: 'id'),
      ),
    );
    verifyNever(
      () => nextSteps.add(
        agentId: any(named: 'agentId'),
        title: any(named: 'title'),
        due: any(named: 'due'),
        uuidV5Input: any(named: 'uuidV5Input'),
      ),
    );
  });

  test('a second try after a failure finishes the same goal: what is there '
      'is not written again', () async {
    // The first try made the goal and its promise, then failed on the step.
    when(
      () => agents.getAgent(agentId),
    ).thenAnswer((_) async => makeTestIdentity(agentId: agentId));
    when(
      () => goals.charterEntries(agentId),
    ).thenAnswer((_) async => [testTextEntry]);
    when(() => promises.promiseOf(agentId)).thenAnswer(
      (_) async => habitFlossing.copyWith(cue: 'When', goalAgentId: agentId),
    );

    expect(await accept(_proposal), agentId);

    // The same habit is asked for under the same id, so none is doubled, and
    // days a first try did not reach are still written.
    verify(
      () => habits.backfill(
        agentId: agentId,
        habitId: any(named: 'habitId'),
        days: any(named: 'days'),
      ),
    ).called(1);
    verifyNever(
      () => goalAgents.createGoalAgent(
        title: any(named: 'title'),
        statement: any(named: 'statement'),
        criteria: any(named: 'criteria'),
        agentId: any(named: 'agentId'),
        checkInsAreSubstance: any(named: 'checkInsAreSubstance'),
      ),
    );
    verifyNever(
      () => goals.createCharterEntry(
        agentId: any(named: 'agentId'),
        text: any(named: 'text'),
      ),
    );
    verifyNever(
      () => promises.save(
        agentId: any(named: 'agentId'),
        when: any(named: 'when'),
        then: any(named: 'then'),
        id: any(named: 'id'),
      ),
    );
    verify(
      () => nextSteps.add(
        agentId: agentId,
        title: 'Take them to the shallow pool',
        uuidV5Input: any(named: 'uuidV5Input'),
      ),
    ).called(1);
  });

  test('a second try asks for each habit under the id the first one '
      'used', () async {
    await accept(_proposal);
    await accept(_proposal);

    final ids = verify(
      () => habits.ensureHabit(
        any(),
        newHabitId: captureAny(named: 'newHabitId'),
      ),
    ).captured;
    expect(ids, hasLength(2));
    expect(ids.first, ids.last);
  });

  test('days that could not be written fail the accept, so it can be tried '
      'again', () async {
    when(
      () => habits.backfill(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        days: any(named: 'days'),
      ),
    ).thenThrow(StateError('A day of the habit was not saved'));

    await expectLater(accept(_proposal), throwsStateError);
    verifyNever(() => promises.promiseOf(any()));
  });

  test('a goal that already has its first task gets no second one', () async {
    when(
      () => goalTasks.tasksOf('goal-row'),
    ).thenAnswer((_) async => [goalTestTask('step')]);

    await accept(_proposal);

    verifyNever(
      () => nextSteps.add(
        agentId: any(named: 'agentId'),
        title: any(named: 'title'),
        due: any(named: 'due'),
        uuidV5Input: any(named: 'uuidV5Input'),
      ),
    );
  });

  test('a goal whose journal row did not land is given one before anything '
      'is attached to it, on a later try as well', () async {
    // An earlier try made the agent; its journal row failed.
    when(
      () => agents.getAgent(agentId),
    ).thenAnswer((_) async => makeTestIdentity(agentId: agentId));
    when(() => goals.getGoalForAgent(agentId)).thenAnswer((_) async => null);
    when(
      () => mirror.mirrorHead(agentId),
    ).thenAnswer((_) async => goalTestEntry('goal-row'));

    expect(await accept(_proposal), agentId);

    verifyInOrder([
      () => mirror.mirrorHead(agentId),
      () => goals.createCharterEntry(
        agentId: agentId,
        text: 'Seeing them catch their own krill',
      ),
    ]);
  });

  test('a goal that has its journal row is not mirrored again', () async {
    await accept(_proposal);

    verifyZeroInteractions(mirror);
  });

  test('words about the goal that were refused fail the accept, so it can '
      'be tried again', () async {
    when(
      () => goals.createCharterEntry(
        agentId: any(named: 'agentId'),
        text: any(named: 'text'),
      ),
    ).thenAnswer((_) async => null);

    await expectLater(
      accept(_proposal),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('what the goal is for'),
        ),
      ),
    );
    verifyNever(() => promises.promiseOf(any()));
  });

  test('a promise that was refused fails the accept', () async {
    when(
      () => promises.save(
        agentId: any(named: 'agentId'),
        when: any(named: 'when'),
        then: any(named: 'then'),
        id: any(named: 'id'),
      ),
    ).thenAnswer((_) async => null);

    await expectLater(
      accept(_proposal),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('the promise'),
        ),
      ),
    );
    verifyNever(() => goalTasks.tasksOf(any()));
  });

  test('a next step that could not be made fails the accept', () async {
    when(
      () => nextSteps.add(
        agentId: any(named: 'agentId'),
        title: any(named: 'title'),
        due: any(named: 'due'),
        uuidV5Input: any(named: 'uuidV5Input'),
      ),
    ).thenAnswer((_) async => null);

    await expectLater(
      accept(_proposal),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('the next step was not saved'),
        ),
      ),
    );
    verifyNever(
      () => goalTasks.link(
        goalId: any(named: 'goalId'),
        taskId: any(named: 'taskId'),
      ),
    );
  });

  test('a next step whose tie to the goal did not land fails the accept: '
      'a task outside the goal is not its next step', () async {
    when(
      () => goalTasks.link(goalId: 'goal-row', taskId: 'step'),
    ).thenAnswer((_) async => false);

    await expectLater(
      accept(_proposal),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('not linked'),
        ),
      ),
    );
  });

  test('a goal that cannot be made fails the accept before anything is '
      'attached to it', () async {
    when(
      () => goalAgents.createGoalAgent(
        title: any(named: 'title'),
        statement: any(named: 'statement'),
        criteria: any(named: 'criteria'),
        agentId: any(named: 'agentId'),
        checkInsAreSubstance: any(named: 'checkInsAreSubstance'),
      ),
    ).thenThrow(StateError('no database'));

    await expectLater(accept(_proposal), throwsStateError);

    verifyNever(() => promises.promiseOf(any()));
    verifyNever(() => goalTasks.tasksOf(any()));
  });
}
