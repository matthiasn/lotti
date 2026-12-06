import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/services/evening_plan_prompts.dart';
import 'package:lotti/features/nudges/logic/nudge_private_copy.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/agent_test_device.dart';
import '../../agents/test_data/entity_factories.dart';

final _planDay = DateTime(2024, 3, 16);
final _evening = DateTime(2024, 3, 15, 21);
final String _dayId = dayAgentIdForDate(_planDay);

const EveningPlanPromptCopy _copy = (
  startHeadline: 'Plan tomorrow, 3 minutes',
  startCta: 'Plan now',
  resumeHeadline: 'Your plan is still a draft',
  resumeCta: 'Finish it',
  morningHeadline: 'Your first step today',
  morningCta: 'Open plan',
  goalTitle: 'Tomorrow is planned',
  goalStatement: 'Every evening, the next day gets a plan.',
);

EveningPlanData _plan({
  DateTime? confirmedAt,
  EveningPlanItemOutcome outcome = EveningPlanItemOutcome.open,
  bool withMustDo = true,
}) => EveningPlanData(
  planDate: _planDay,
  confirmedAt: confirmedAt,
  items: [
    if (withMustDo)
      EveningPlanItem(
        id: 'must',
        title: 'Tax return',
        estimateMinutes: 60,
        startCue: 'After coffee',
        firstStep: 'Open the folder',
        outcome: outcome,
      ),
  ],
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

  Future<EveningPlanEntity> storePlan(EveningPlanData data) async {
    final entity = AgentDomainEntity.eveningPlan(
      id: eveningPlanEntityId(_dayId),
      agentId: dailyOsPlannerAgentId,
      dayId: _dayId,
      data: data,
      createdAt: _evening,
      updatedAt: _evening,
      vectorClock: null,
    ) as EveningPlanEntity;
    await device.sync.upsertEntity(entity);
    return entity;
  }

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

    test('is not raised over a plan that exists, draft or confirmed', () async {
      await storePlan(_plan());

      expect(await at(_evening, () => prompts.raiseStart(_evening)), isFalse);
      expect(await nudge(EveningPlanPromptKind.start), isNull);
    });
  });

  test('a must-do checked off and opened again brings its first step back '
      'as the same row', () async {
    final plan = await storePlan(_plan(confirmedAt: _evening));
    await at(_evening, () => prompts.onConfirmed(plan));
    final first = (await nudge(EveningPlanPromptKind.morning))!;
    final checkedOff = DateTime(2024, 3, 16, 9);
    await at(
      checkedOff,
      () => prompts.onConfirmed(
        plan.copyWith(
          data: _plan(
            confirmedAt: checkedOff,
            outcome: EveningPlanItemOutcome.done,
          ),
        ),
      ),
    );
    expect(
      (await nudge(EveningPlanPromptKind.morning))!.status,
      NudgeStatus.retired,
    );
    final reopened = DateTime(2024, 3, 16, 9, 5);

    await at(
      reopened,
      () => prompts.onConfirmed(
        plan.copyWith(data: _plan(confirmedAt: reopened)),
      ),
    );

    final back = (await nudge(EveningPlanPromptKind.morning))!;
    expect(back.id, first.id);
    expect(back.status, NudgeStatus.active);
    expect(back.retiredAt, isNull);
    expect(back.createdAt, first.createdAt);
    expect(back.updatedAt.toLocal(), reopened);
    expect(back.staleAt, first.staleAt);
  });

  group('a draft left open', () {
    test('turns the offer to plan into the offer to finish, through the plan '
        'day', () async {
      await at(_evening, () => prompts.raiseStart(_evening));

      await at(_evening, () => prompts.onDraftLeft(_plan()));

      expect(
        (await nudge(EveningPlanPromptKind.start))!.status,
        NudgeStatus.retired,
      );
      final resume = (await nudge(EveningPlanPromptKind.resume))!;
      expect(resume.status, NudgeStatus.active);
      expect(resume.brief.headline, 'Your plan is still a draft');
      expect(resume.staleAt!.toLocal(), DateTime(2024, 3, 17));
    });

    test('is offered once: leaving it again does not bring back a dismissed '
        'offer', () async {
      await at(_evening, () => prompts.onDraftLeft(_plan()));
      final first = (await nudge(EveningPlanPromptKind.resume))!;
      await device.sync.upsertEntity(
        first.copyWith(status: NudgeStatus.dismissed),
      );

      await at(_evening, () => prompts.onDraftLeft(_plan()));

      expect(
        (await nudge(EveningPlanPromptKind.resume))!.status,
        NudgeStatus.dismissed,
      );
    });

    test('a confirmed plan is no draft', () async {
      await at(
        _evening,
        () => prompts.onDraftLeft(_plan(confirmedAt: _evening)),
      );

      expect(await nudge(EveningPlanPromptKind.resume), isNull);
    });
  });

  group('a confirmed plan', () {
    test('checks the planning goal off for its evening, takes the offers '
        'down and puts up the first step for the plan day', () async {
      await storePlanningGoal();
      await at(_evening, () => prompts.raiseStart(_evening));
      await at(_evening, () => prompts.onDraftLeft(_plan()));
      final plan = await storePlan(_plan(confirmedAt: _evening));

      await at(_evening, () => prompts.onConfirmed(plan));

      verify(
        () => habitCompletions.record(
          agentId: eveningPlanningGoalAgentId,
          habitId: eveningPlanningHabitId,
          day: DateTime(2024, 3, 15),
          outcome: HabitCompletionType.success,
        ),
      ).called(1);
      expect(
        (await nudge(EveningPlanPromptKind.resume))!.status,
        NudgeStatus.retired,
      );
      final morning = (await nudge(EveningPlanPromptKind.morning))!;
      expect(morning.status, NudgeStatus.active);
      expect(morning.brief.headline, 'Your first step today');
      expect(morning.brief.cta, 'Open plan');
      // The user's own words ride as the private copy.
      expect(morning.provenance[nudgePrivateHeadlineKey], 'Tax return');
      expect(
        morning.provenance[nudgePrivateTaglineKey],
        'After coffee · Open the folder',
      );
      expect(morning.staleAt!.toLocal(), DateTime(2024, 3, 17));
    });

    test('a later change is no second completion, and a must-do that is no '
        'longer open takes the first step down', () async {
      await storePlanningGoal();
      final plan = await storePlan(_plan(confirmedAt: _evening));
      await at(_evening, () => prompts.onConfirmed(plan));
      final morningOfPlanDay = DateTime(2024, 3, 16, 9);

      await at(
        morningOfPlanDay,
        () => prompts.onConfirmed(
          plan.copyWith(
            data: _plan(
              confirmedAt: morningOfPlanDay,
              outcome: EveningPlanItemOutcome.done,
            ),
          ),
        ),
      );

      verify(
        () => habitCompletions.record(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
          outcome: any(named: 'outcome'),
        ),
      ).called(1);
      expect(
        (await nudge(EveningPlanPromptKind.morning))!.status,
        NudgeStatus.retired,
      );
    });

    test('without the planning goal nothing is checked off, and the first '
        'step still goes up', () async {
      final plan = await storePlan(_plan(confirmedAt: _evening));

      await at(_evening, () => prompts.onConfirmed(plan));

      verifyNever(
        () => habitCompletions.record(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
          outcome: any(named: 'outcome'),
        ),
      );
      expect(
        (await nudge(EveningPlanPromptKind.morning))!.status,
        NudgeStatus.active,
      );
    });

    test(
      'a plan finished on its own morning counts for the evening before',
      () async {
        await storePlanningGoal();
        final morning = DateTime(2024, 3, 16, 8);
        final plan = await storePlan(_plan(confirmedAt: morning));

        await at(morning, () => prompts.onConfirmed(plan));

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

    test(
      'the same plan confirmed again leaves a snoozed first step alone',
      () async {
        final plan = await storePlan(_plan(confirmedAt: _evening));
        await at(_evening, () => prompts.onConfirmed(plan));
        final before = changes;

        await at(_evening, () => prompts.onConfirmed(plan));

        expect(changes, before);
      },
    );
  });

  test(
    'eveningPlanNudges lists the plan banners and no other planner row',
    () async {
      await at(_evening, () => prompts.raiseStart(_evening));
      await storePlan(_plan());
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
