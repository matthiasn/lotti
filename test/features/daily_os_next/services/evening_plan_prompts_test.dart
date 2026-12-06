import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/features/daily_os_next/services/evening_plan_prompts.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../agents/agent_test_device.dart';
import '../../agents/test_data/entity_factories.dart';

final _planDay = DateTime(2024, 3, 16);
final _evening = DateTime(2024, 3, 15, 21);
final String _dayId = dayAgentIdForDate(_planDay);

const EveningPlanPromptCopy _copy = (
  startHeadline: 'Plan tomorrow, 3 minutes',
  startCta: 'Plan now',
  goalTitle: 'Tomorrow is planned',
  goalStatement: 'Every evening, the next day gets a plan.',
);

void main() {
  setUpAll(registerAllFallbackValues);

  late AgentTestDevice device;
  late MockJournalDb journalDb;
  late MockPersistenceLogic persistenceLogic;
  late MockGoalAgentService goalAgentService;
  late MockGoalHabitCompletionService habitCompletions;
  late int changes;
  late EveningPlanPrompts prompts;

  setUp(() {
    device = AgentTestDevice('local');
    addTearDown(device.close);
    journalDb = MockJournalDb();
    persistenceLogic = MockPersistenceLogic();
    goalAgentService = MockGoalAgentService();
    habitCompletions = MockGoalHabitCompletionService();
    changes = 0;
    when(() => journalDb.getHabitById(any())).thenAnswer((_) async => null);
    when(
      () => persistenceLogic.upsertEntityDefinition(any()),
    ).thenAnswer((_) async => 1);
    when(
      () => goalAgentService.createGoalAgent(
        agentId: any(named: 'agentId'),
        title: any(named: 'title'),
        statement: any(named: 'statement'),
        criteria: any(named: 'criteria'),
        automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
      ),
    ).thenAnswer(
      (_) async => makeTestIdentity(
        id: eveningPlanningGoalAgentId,
        agentId: eveningPlanningGoalAgentId,
        kind: AgentKinds.goalAgent,
      ),
    );
    when(
      () => habitCompletions.record(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
        outcome: any(named: 'outcome'),
      ),
    ).thenAnswer((_) async => true);
    when(
      () => journalDb.getHabitCompletionsByHabitIdIncludingPrivate(
        habitId: any(named: 'habitId'),
        rangeStart: any(named: 'rangeStart'),
        rangeEnd: any(named: 'rangeEnd'),
      ),
    ).thenAnswer((_) async => []);
    prompts = EveningPlanPrompts(
      agentRepository: device.repository,
      syncService: device.sync,
      journalDb: journalDb,
      persistenceLogic: persistenceLogic,
      goalAgentService: goalAgentService,
      habitCompletions: habitCompletions,
      copy: () => _copy,
      onChanged: () => changes++,
    );
  });

  Future<T> at<T>(DateTime now, Future<T> Function() body) =>
      withClock(Clock.fixed(now), body);

  Future<GoalNudgeEntity?> nudge(EveningPlanPromptKind kind) async =>
      await device.repository.getEntity(eveningPlanNudgeId(_dayId, kind))
          as GoalNudgeEntity?;

  /// The planning goal as a device that set it up holds it.
  Future<void> storePlanningGoal() => device.sync.upsertEntity(
    makeTestIdentity(
      id: eveningPlanningGoalAgentId,
      agentId: eveningPlanningGoalAgentId,
      kind: AgentKinds.goalAgent,
    ),
  );

  /// The plan day's day plan, as the planner stores it.
  Future<void> storeDayPlan() => device.sync.upsertEntity(
    makeTestDayPlan(
      agentId: dailyOsPlannerAgentId,
      dayId: _dayId,
      planDate: _planDay,
    ),
  );

  void verifyNoCompletion() => verifyNever(
    () => habitCompletions.record(
      agentId: any(named: 'agentId'),
      habitId: any(named: 'habitId'),
      day: any(named: 'day'),
      outcome: any(named: 'outcome'),
    ),
  );

  group('the planning goal', () {
    test('setting up creates a daily habit and a goal that counts it, with '
        'no model updates of its own', () async {
      expect(await prompts.isSetUp(), isFalse);

      await at(_evening, prompts.setUp);

      final habit =
          verify(
                () => persistenceLogic.upsertEntityDefinition(captureAny()),
              ).captured.single
              as HabitDefinition;
      expect(habit.id, eveningPlanningHabitId);
      expect(habit.name, 'Tomorrow is planned');
      expect(habit.active, isTrue);
      verify(
        () => goalAgentService.createGoalAgent(
          agentId: eveningPlanningGoalAgentId,
          title: 'Tomorrow is planned',
          statement: 'Every evening, the next day gets a plan.',
          criteria: const GoalCriterion.habit(
            criterionId: 'planned',
            habitId: eveningPlanningHabitId,
            window: GoalWindow.day(),
            targetCount: 1,
          ),
          // In the one write that creates it: the goal reports nothing.
          automaticUpdatesEnabled: false,
        ),
      ).called(1);
    });

    test('setting up again creates nothing', () async {
      await storePlanningGoal();
      when(() => journalDb.getHabitById(eveningPlanningHabitId)).thenAnswer(
        (_) async => HabitDefinition(
          id: eveningPlanningHabitId,
          name: 'Tomorrow is planned',
          description: '',
          createdAt: _evening,
          updatedAt: _evening,
          vectorClock: null,
          habitSchedule: const HabitSchedule.daily(requiredCompletions: 1),
          active: true,
          private: false,
        ),
      );
      expect(await prompts.isSetUp(), isTrue);

      await at(_evening, prompts.setUp);

      verifyNever(() => persistenceLogic.upsertEntityDefinition(any()));
      verifyNever(
        () => goalAgentService.createGoalAgent(
          agentId: any(named: 'agentId'),
          title: any(named: 'title'),
          statement: any(named: 'statement'),
          criteria: any(named: 'criteria'),
          automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
        ),
      );
      // Whether the goal reports is the user's to change afterwards.
      verifyNoMoreInteractions(goalAgentService);
    });
  });

  group('the offer to plan', () {
    test(
      'is raised once an evening, for tomorrow, and ends at midnight',
      () async {
        expect(await at(_evening, () => prompts.raiseStart(_evening)), isTrue);

        final start = (await nudge(EveningPlanPromptKind.start))!;
        expect(start.agentId, dailyOsPlannerAgentId);
        expect(start.status, NudgeStatus.active);
        expect(start.brief.headline, 'Plan tomorrow, 3 minutes');
        expect(start.brief.cta, 'Plan now');
        // "Not today" hides a banner until midnight; ending there makes it
        // one prompt per evening.
        expect(start.staleAt!.toLocal(), _planDay);
        expect(eveningPlanPromptDay(start.provenance), _planDay);
        expect(
          start.provenance[eveningPlanPromptKindKey],
          EveningPlanPromptKind.start.name,
        );
        expect(changes, 1);

        final later = DateTime(2024, 3, 15, 22, 30);
        expect(await at(later, () => prompts.raiseStart(later)), isFalse);
        expect(changes, 1);
      },
    );

    test(
      'raised after midnight it is for today and ends with the evening',
      () async {
        final late = DateTime(2024, 3, 16, 1, 15);

        expect(await at(late, () => prompts.raiseStart(late)), isTrue);

        final start = (await nudge(EveningPlanPromptKind.start))!;
        expect(eveningPlanPromptDay(start.provenance), _planDay);
        expect(start.staleAt!.toLocal(), DateTime(2024, 3, 16, 4));
      },
    );

    test('is not raised over a day plan that exists', () async {
      await storeDayPlan();

      expect(await at(_evening, () => prompts.raiseStart(_evening)), isFalse);
      expect(await nudge(EveningPlanPromptKind.start), isNull);
    });
  });

  group('a planned day', () {
    test('takes the offer to plan down and checks the planning goal off for '
        'its evening', () async {
      await storePlanningGoal();
      await at(_evening, () => prompts.raiseStart(_evening));
      await storeDayPlan();

      await at(_evening, () => prompts.onDayPlanned(_planDay));

      expect(
        (await nudge(EveningPlanPromptKind.start))!.status,
        NudgeStatus.retired,
      );
      verify(
        () => habitCompletions.record(
          agentId: eveningPlanningGoalAgentId,
          habitId: eveningPlanningHabitId,
          day: DateTime(2024, 3, 15),
          outcome: HabitCompletionType.success,
        ),
      ).called(1);
    });

    test('an evening already checked off is not checked off again', () async {
      await storePlanningGoal();
      await storeDayPlan();
      when(
        () => journalDb.getHabitCompletionsByHabitIdIncludingPrivate(
          habitId: eveningPlanningHabitId,
          rangeStart: DateTime(2024, 3, 15),
          rangeEnd: _planDay,
        ),
      ).thenAnswer((_) async => [testHabitCompletionEntry]);

      await at(_evening, () => prompts.onDayPlanned(_planDay));

      verifyNoCompletion();
    });

    test(
      'a plan made on its own morning counts for the evening before',
      () async {
        await storePlanningGoal();
        await storeDayPlan();

        await at(
          DateTime(2024, 3, 16, 8),
          () => prompts.onDayPlanned(_planDay),
        );

        verify(
          () => habitCompletions.record(
            agentId: eveningPlanningGoalAgentId,
            habitId: eveningPlanningHabitId,
            day: DateTime(2024, 3, 15),
            outcome: HabitCompletionType.success,
          ),
        ).called(1);
      },
    );

    test('without the planning goal the offer still comes down and nothing '
        'is checked off', () async {
      await at(_evening, () => prompts.raiseStart(_evening));
      await storeDayPlan();

      await at(_evening, () => prompts.onDayPlanned(_planDay));

      expect(
        (await nudge(EveningPlanPromptKind.start))!.status,
        NudgeStatus.retired,
      );
      verifyNoCompletion();
    });

    test('a day without a plan yet changes nothing', () async {
      await storePlanningGoal();
      await at(_evening, () => prompts.raiseStart(_evening));
      final before = changes;

      await at(_evening, () => prompts.onDayPlanned(_planDay));

      expect(
        (await nudge(EveningPlanPromptKind.start))!.status,
        NudgeStatus.active,
      );
      expect(changes, before);
      verifyNoCompletion();
    });
  });

  test(
    'eveningPlanNudges lists the plan banners and no other planner row',
    () async {
      await at(_evening, () => prompts.raiseStart(_evening));
      await device.sync.upsertEntity(
        AgentDomainEntity.goalNudge(
          id: 'other-nudge',
          agentId: dailyOsPlannerAgentId,
          status: NudgeStatus.active,
          brief: const NudgeBrief(
            headline: 'Something else',
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.steady,
          ),
          briefDigest: 'other',
          createdAt: _evening,
          updatedAt: _evening,
          vectorClock: null,
        ),
      );

      final nudges = await eveningPlanNudges(device.repository);

      expect(nudges.map((nudge) => nudge.id), [
        eveningPlanNudgeId(_dayId, EveningPlanPromptKind.start),
      ]);
    },
  );

  test('eveningPlanPromptDay reads the plan day and nothing else', () {
    expect(
      eveningPlanPromptDay(const {eveningPlanPromptDayKey: '2024-03-16'}),
      _planDay,
    );
    expect(eveningPlanPromptDay(const {}), isNull);
    expect(
      eveningPlanPromptDay(const {eveningPlanPromptDayKey: 'tomorrow'}),
      isNull,
    );
  });
}
