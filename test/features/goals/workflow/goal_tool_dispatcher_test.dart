import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_data.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/service/goal_habit_proposal_service.dart';
import 'package:lotti/features/goals/service/goal_spec_revision_service.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/features/goals/workflow/goal_next_step_proposal.dart';
import 'package:lotti/features/goals/workflow/goal_tool_dispatcher.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

void main() {
  setUpAll(() {
    registerAllFallbackValues();
    const GoalNextStepProposal proposal = (title: '', due: null);
    registerFallbackValue(proposal);
  });

  const agentId = 'goal-1';
  late MockAgentRepository repository;
  late MockAgentSyncService syncService;
  late List<AgentDomainEntity> upserts;
  late GoalToolDispatcher dispatcher;

  setUp(() {
    repository = MockAgentRepository();
    syncService = MockAgentSyncService();
    upserts = [];
    when(() => repository.getEntity(any())).thenAnswer((_) async => null);
    when(
      () => repository.getEntitiesByAgentId(
        any(),
        type: any(named: 'type'),
      ),
    ).thenAnswer((_) async => []);
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      upserts.add(invocation.positionalArguments.first as AgentDomainEntity);
    });
    dispatcher = GoalToolDispatcher(
      revisionService: GoalSpecRevisionService(
        repository: repository,
        syncService: syncService,
      ),
    );
  });

  void stubSpec() {
    when(() => repository.getEntity(agentId)).thenAnswer(
      (_) async => AgentDomainEntity.agent(
        id: agentId,
        agentId: agentId,
        kind: AgentKinds.goalAgent,
        displayName: 'Steps',
        lifecycle: AgentLifecycle.active,
        mode: AgentInteractionMode.autonomous,
        allowedCategoryIds: const {},
        currentStateId: '$agentId:state',
        config: const AgentConfig(),
        createdAt: DateTime(2026, 8),
        updatedAt: DateTime(2026, 8),
        vectorClock: null,
      ),
    );
    when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer(
      (_) async => AgentDomainEntity.goalSpecHead(
        id: goalSpecHeadId(agentId),
        agentId: agentId,
        versionId: '$agentId:spec-v1',
        updatedAt: DateTime(2026, 8),
        vectorClock: null,
      ),
    );
    when(() => repository.getEntity('$agentId:spec-v1')).thenAnswer(
      (_) async => AgentDomainEntity.goalSpecVersion(
        id: '$agentId:spec-v1',
        agentId: agentId,
        version: 1,
        status: GoalSpecVersionStatus.active,
        authoredBy: 'user',
        title: 'Steps',
        statement: 'Average 10,000 steps per day.',
        criteria: const GoalCriterion.metric(
          criterionId: 'steps',
          dataType: 'cumulative_step_count',
          window: GoalWindow.rollingDays(count: 7),
          aggregation: GoalAggregation.dailySumThenAverage,
          target: 10000,
        ),
        createdAt: DateTime(2026, 8),
        vectorClock: null,
      ),
    );
  }

  test(
    'an accepted revision mints the version and reports what changed',
    () async {
      stubSpec();
      final result = await dispatcher.dispatch(
        GoalAgentToolNames.proposeGoalRevision,
        {
          'changes': {'targetValue': 8000},
          'rationale': 'ease off',
          'sourceThreadId': 'thread-42',
          'baseVersionId': '$agentId:spec-v1',
        },
        agentId,
      );
      expect(result.success, isTrue);
      expect(result.mutatedEntityId, startsWith('$agentId:spec-v2-'));
      final mintedVersion = upserts
          .whereType<GoalSpecVersionEntity>()
          .singleWhere((v) => v.version == 2);
      expect(
        mintedVersion.sourceSessionId,
        'thread-42',
        reason: 'the proposing conversation stays auditable on the version',
      );
      expect(result.output, contains('Goal revised to v2'));
      expect(result.output, contains('target: 10000 → 8000'));
      expect(
        upserts.whereType<GoalSpecHeadEntity>().single.versionId,
        mintedVersion.id,
      );
    },
  );

  test('a refusal keeps the proposal unresolved — success false, nothing '
      'written', () async {
    stubSpec();
    final result = await dispatcher.dispatch(
      GoalAgentToolNames.proposeGoalRevision,
      {
        'changes': {'period': 'fortnight'},
        'rationale': 'r',
        'baseVersionId': '$agentId:spec-v1',
      },
      agentId,
    );
    expect(result.success, isFalse);
    expect(result.errorMessage, contains('unrecognized period'));
    expect(result.nonRetryable, isTrue);
    expect(upserts, isEmpty);
  });

  group('propose_goal_next_step (ADR 0194)', () {
    late MockGoalNextStepService nextSteps;

    setUp(() {
      nextSteps = MockGoalNextStepService();
      dispatcher = GoalToolDispatcher(
        revisionService: GoalSpecRevisionService(
          repository: repository,
          syncService: syncService,
        ),
        nextStepService: nextSteps,
      );
      when(
        () => nextSteps.accept(
          agentId: any(named: 'agentId'),
          proposal: any(named: 'proposal'),
          effect: any(named: 'effect'),
        ),
      ).thenAnswer((_) async => 'task-1');
    });

    test(
      "accepting creates the task under the change item's effect",
      () async {
        final result = await dispatcher.dispatch(
          GoalAgentToolNames.proposeGoalNextStep,
          const ChangeEffect(key: 'set-1:0').addTo({
            'title': ' Buy running shoes ',
            'due': '2027-01-09',
          }),
          agentId,
        );

        expect(result.success, isTrue);
        expect(result.mutatedEntityId, 'task-1');
        expect(result.output, 'Next step added as a task: Buy running shoes');
        final call = verify(
          () => nextSteps.accept(
            agentId: agentId,
            proposal: captureAny(named: 'proposal'),
            effect: captureAny(named: 'effect'),
          ),
        )..called(1);
        expect(call.captured.first, (
          title: 'Buy running shoes',
          due: DateTime(2027, 1, 9),
        ));
        expect((call.captured.last as ChangeEffect).key, 'set-1:0');
      },
    );

    test('a malformed item is refused for good, and nothing is made', () async {
      final result = await dispatcher.dispatch(
        GoalAgentToolNames.proposeGoalNextStep,
        {'title': '  '},
        agentId,
      );

      expect(result.success, isFalse);
      expect(result.nonRetryable, isTrue);
      expect(result.errorMessage, 'Invalid next step');
      verifyZeroInteractions(nextSteps);
    });

    test(
      'a task that could not be made leaves the proposal retryable',
      () async {
        when(
          () => nextSteps.accept(
            agentId: any(named: 'agentId'),
            proposal: any(named: 'proposal'),
            effect: any(named: 'effect'),
          ),
        ).thenAnswer((_) async => null);

        final result = await dispatcher.dispatch(
          GoalAgentToolNames.proposeGoalNextStep,
          {'title': 'Buy running shoes'},
          agentId,
        );

        expect(result.success, isFalse);
        expect(result.nonRetryable, isFalse);
        expect(result.errorMessage, 'Next step task creation failed');
      },
    );

    test('without a journal stack accepting stays retryable', () async {
      final bare = GoalToolDispatcher(
        revisionService: GoalSpecRevisionService(
          repository: repository,
          syncService: syncService,
        ),
      );

      final result = await bare.dispatch(
        GoalAgentToolNames.proposeGoalNextStep,
        {'title': 'Buy running shoes'},
        agentId,
      );

      expect(result.success, isFalse);
      expect(result.nonRetryable, isFalse);
    });
  });

  group('propose_goal_habit (ADR 0215)', () {
    late MockGoalHabitProposalService habits;
    late MockGoalRepository goals;
    const effect = ChangeEffect(key: 'set-1:0');
    final args = {
      'title': 'Open a PR',
      'perWeek': 7,
      'days': ['2027-03-02'],
    };
    late GoalHabitProposal written;

    setUpAll(
      () => registerFallbackValue(const GoalHabitProposal(title: 'x')),
    );

    setUp(() {
      habits = MockGoalHabitProposalService();
      goals = MockGoalRepository();
      final at = DateTime(2027);
      when(() => goals.getGoalForAgent(agentId)).thenAnswer(
        (_) async => GoalEntry(
          meta: Metadata(
            id: 'goal-row',
            createdAt: at,
            updatedAt: at,
            dateFrom: at,
            dateTo: at,
            categoryId: 'work',
            private: true,
          ),
          data: const GoalData(
            title: 'Ship it',
            statement: 'Ship it',
            criteria: GoalCriterion.checkInTime(
              criterionId: 'time',
              window: GoalWindow.calendarWeek(),
              aggregation: GoalAggregation.sum,
              targetMinutes: 10,
            ),
            specVersion: 1,
            specVersionId: 'v1',
          ),
        ),
      );
      when(() => habits.resolved(any())).thenAnswer(
        (invocation) async =>
            (invocation.positionalArguments.single as GoalHabitProposal)
                .linkedTo('mine'),
      );
      dispatcher = GoalToolDispatcher(
        revisionService: GoalSpecRevisionService(
          repository: repository,
          syncService: syncService,
        ),
        habitProposalService: habits,
        goalRepository: goals,
      );
    });

    void stubApply(GoalHabitApplied applied) =>
        when(
          () => habits.apply(
            agentId: agentId,
            proposal: any(named: 'proposal'),
            newHabitId: effect.entityId('habit'),
            categoryId: 'work',
            private: true,
          ),
        ).thenAnswer((invocation) async {
          written = invocation.namedArguments[#proposal] as GoalHabitProposal;
          return applied;
        });

    Future<ToolExecutionResult> accept([
      Map<String, Object?> more = const {},
    ]) => dispatcher.dispatch(
      GoalAgentToolNames.proposeGoalHabit,
      effect.addTo({...args, ...more}),
      agentId,
    );

    test("accepting writes it where its goal is, under the item's own id, "
        'and takes a habit of the same name the user has by now', () async {
      stubApply(const GoalHabitApplied(habitId: 'mine', daysAdded: 1));

      final result = await accept();

      expect(result.success, isTrue);
      expect(result.mutatedEntityId, 'mine');
      expect(written.habitId, 'mine');
      expect(written.days, [DateTime(2027, 3, 2)]);
    });

    test('a new one the user asked for stays new', () async {
      stubApply(const GoalHabitApplied(habitId: 'new', daysAdded: 1));

      await accept({'asNew': true});

      expect(written.habitId, isNull);
      verifyNever(() => habits.resolved(any()));
    });

    test('one that can never apply is settled, any other waits for another '
        'try', () async {
      stubApply(const GoalHabitApplied(refusal: 'busy'));
      expect((await accept()).nonRetryable, isFalse);
      stubApply(const GoalHabitApplied(refusal: 'full', retryable: false));
      expect((await accept()).nonRetryable, isTrue);

      final nameless = await accept({'title': ' '});
      expect((nameless.success, nameless.nonRetryable), (false, true));

      when(
        () => goals.getGoalForAgent(agentId),
      ).thenAnswer((_) async => null);
      final noGoal = await accept();
      expect((noGoal.success, noGoal.nonRetryable), (false, false));
    });
  });

  group('propose_goal_habit_done (ADR 0201)', () {
    late MockGoalHabitCompletionService habits;
    const args = {
      'habitId': 'habit-walk',
      'day': '2027-03-03',
      'title': 'Evening walk',
    };

    setUp(() {
      habits = MockGoalHabitCompletionService();
      dispatcher = GoalToolDispatcher(
        revisionService: GoalSpecRevisionService(
          repository: repository,
          syncService: syncService,
        ),
        habitCompletionService: habits,
      );
      when(
        () => habits.canRecord(
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
        ),
      ).thenAnswer((_) async => true);
      when(() => habits.knowsHabit(any())).thenAnswer((_) async => true);
    });

    void refuseDay() => when(
      () => habits.canRecord(
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
      ),
    ).thenAnswer((_) async => false);

    // The evening of the day after the proposed one.
    Future<ToolExecutionResult> acceptOn(DateTime now) => withClock(
      Clock.fixed(now),
      () => dispatcher.dispatch(
        GoalAgentToolNames.proposeGoalHabitDone,
        {...args},
        agentId,
      ),
    );

    void stubWrite(GoalHabitWriteResult result) => when(
      () => habits.markDoneIfOpen(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
      ),
    ).thenAnswer((_) async => result);

    test('accepting marks the habit done for the proposed day through the '
        "page's own write, never for the day it is accepted on", () async {
      stubWrite(GoalHabitWriteResult.saved);

      final result = await dispatcher.dispatch(
        GoalAgentToolNames.proposeGoalHabitDone,
        const ChangeEffect(key: 'set-1:0').addTo({...args}),
        agentId,
      );

      expect(result.success, isTrue);
      expect(result.output, 'Marked done for 2027-03-03');
      expect(result.mutatedEntityId, 'habit-walk');
      verify(
        () => habits.markDoneIfOpen(
          agentId: agentId,
          habitId: 'habit-walk',
          day: DateTime(2027, 3, 3),
        ),
      ).called(1);
    });

    test('a day that got an outcome meanwhile keeps it, and the proposal is '
        'settled', () async {
      stubWrite(GoalHabitWriteResult.alreadyRecorded);

      final result = await dispatcher.dispatch(
        GoalAgentToolNames.proposeGoalHabitDone,
        {...args},
        agentId,
      );

      expect(result.success, isTrue);
      expect(result.output, 'Already recorded for 2027-03-03');
      expect(result.mutatedEntityId, isNull);
    });

    test('a write that failed leaves the proposal for another try', () async {
      stubWrite(GoalHabitWriteResult.failed);

      final result = await dispatcher.dispatch(
        GoalAgentToolNames.proposeGoalHabitDone,
        {...args},
        agentId,
      );

      expect(result.success, isFalse);
      expect(result.nonRetryable, isFalse);
      expect(result.errorMessage, 'Habit completion failed');
    });

    test('a day that is still tomorrow on this device stays for another '
        'try: the proposal was made where it was already today', () async {
      refuseDay();

      final result = await acceptOn(DateTime(2027, 3, 2, 23, 30));

      expect(result.success, isFalse);
      expect(result.nonRetryable, isFalse);
      expect(result.errorMessage, 'Habit not recordable on that day');
    });

    test('a habit that has not synced to this device yet stays for another '
        'try', () async {
      refuseDay();
      when(() => habits.knowsHabit('habit-walk'))
          .thenAnswer((_) async => false);

      final result = await acceptOn(DateTime(2027, 3, 4, 21));

      expect(result.success, isFalse);
      expect(result.nonRetryable, isFalse);
    });

    test('a habit that can never take that day is refused for good, and '
        'nothing is written', () async {
      refuseDay();

      final result = await acceptOn(DateTime(2027, 3, 4, 21));

      expect(result.success, isFalse);
      expect(result.nonRetryable, isTrue);
      expect(result.errorMessage, 'Habit not recordable on that day');
      verifyNever(
        () => habits.markDoneIfOpen(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
        ),
      );
    });

    test('an item without a habit or a real day is refused for good', () async {
      for (final malformed in <Map<String, dynamic>>[
        {'day': '2027-03-03'},
        {'habitId': '', 'day': '2027-03-03'},
        {'habitId': 'habit-walk'},
        {'habitId': 'habit-walk', 'day': 'yesterday'},
        {'habitId': 'habit-walk', 'day': '2027-02-31'},
      ]) {
        final result = await dispatcher.dispatch(
          GoalAgentToolNames.proposeGoalHabitDone,
          malformed,
          agentId,
        );

        expect(result.success, isFalse, reason: '$malformed');
        expect(result.nonRetryable, isTrue, reason: '$malformed');
        expect(result.errorMessage, 'Invalid habit check-off');
      }
      verifyZeroInteractions(habits);
    });

    test('without a journal stack accepting stays retryable', () async {
      final bare = GoalToolDispatcher(
        revisionService: GoalSpecRevisionService(
          repository: repository,
          syncService: syncService,
        ),
      );

      final result = await bare.dispatch(
        GoalAgentToolNames.proposeGoalHabitDone,
        {...args},
        agentId,
      );

      expect(result.success, isFalse);
      expect(result.nonRetryable, isFalse);
    });
  });

  test(
    'missing changes, base version, and unknown tools are rejected',
    () async {
      final noChanges = await dispatcher.dispatch(
        GoalAgentToolNames.proposeGoalRevision,
        {'rationale': 'r'},
        agentId,
      );
      expect(noChanges.success, isFalse);
      expect(noChanges.errorMessage, 'Missing changes');
      expect(noChanges.nonRetryable, isTrue);

      final noBaseVersion = await dispatcher.dispatch(
        GoalAgentToolNames.proposeGoalRevision,
        {
          'changes': {'targetValue': 8000},
          'rationale': 'r',
        },
        agentId,
      );
      expect(noBaseVersion.success, isFalse);
      expect(noBaseVersion.errorMessage, 'Missing originating goal version');
      expect(noBaseVersion.nonRetryable, isTrue);

      final legacy = await dispatcher.dispatch(
        GoalAgentToolNames.legacyProposeGoalRevision,
        {
          'changes': {'targetValue': 8000},
          'rationale': 'r',
        },
        agentId,
      );
      expect(legacy.success, isFalse);
      expect(legacy.errorMessage, 'Obsolete goal revision proposal');
      expect(legacy.nonRetryable, isTrue);

      final unknown = await dispatcher.dispatch('made_up_tool', {}, agentId);
      expect(unknown.success, isFalse);
      expect(unknown.errorMessage, contains('not registered'));
      expect(unknown.nonRetryable, isFalse);
    },
  );

  test(
    'a proposal created for an old spec cannot overwrite the head',
    () async {
      stubSpec();

      final result = await dispatcher.dispatch(
        GoalAgentToolNames.proposeGoalRevision,
        {
          'changes': {'targetValue': 8000},
          'rationale': 'ease off',
          'baseVersionId': '$agentId:spec-v0',
        },
        agentId,
      );

      expect(result.success, isFalse);
      expect(
        result.errorMessage,
        GoalSpecRevisionService.proposalStaleVersionReason,
      );
      expect(result.nonRetryable, isTrue);
      expect(upserts, isEmpty);
    },
  );

  test('missing synced spec dependencies remain retryable', () async {
    when(() => repository.getEntity(agentId)).thenAnswer(
      (_) async => AgentDomainEntity.agent(
        id: agentId,
        agentId: agentId,
        kind: AgentKinds.goalAgent,
        displayName: 'Steps',
        lifecycle: AgentLifecycle.active,
        mode: AgentInteractionMode.autonomous,
        allowedCategoryIds: const {},
        currentStateId: '$agentId:state',
        config: const AgentConfig(),
        createdAt: DateTime(2026, 8),
        updatedAt: DateTime(2026, 8),
        vectorClock: null,
      ),
    );

    final missingHead = await dispatcher.dispatch(
      GoalAgentToolNames.proposeGoalRevision,
      {
        'changes': {'targetValue': 8000},
        'rationale': 'ease off',
        'baseVersionId': '$agentId:spec-v1',
      },
      agentId,
    );
    expect(missingHead.success, isFalse);
    expect(missingHead.errorMessage, contains('no spec head'));
    expect(missingHead.nonRetryable, isFalse);

    when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer(
      (_) async => AgentDomainEntity.goalSpecHead(
        id: goalSpecHeadId(agentId),
        agentId: agentId,
        versionId: '$agentId:spec-v1',
        updatedAt: DateTime(2026, 8),
        vectorClock: null,
      ),
    );
    final danglingHead = await dispatcher.dispatch(
      GoalAgentToolNames.proposeGoalRevision,
      {
        'changes': {'targetValue': 8000},
        'rationale': 'ease off',
        'baseVersionId': '$agentId:spec-v1',
      },
      agentId,
    );
    expect(danglingHead.success, isFalse);
    expect(danglingHead.errorMessage, contains('points at nothing'));
    expect(danglingHead.nonRetryable, isFalse);
  });
}
