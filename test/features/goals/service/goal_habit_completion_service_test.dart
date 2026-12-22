import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/goal_trigger_tokens.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  late MockJournalDb journalDb;
  late MockAgentRepository agentRepository;
  late MockPersistenceLogic persistenceLogic;
  late MockWakeOrchestrator orchestrator;
  late GoalHabitCompletionService service;

  final habit = HabitDefinition(
    id: 'walk',
    name: 'Walk',
    description: '',
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
    habitSchedule: const HabitSchedule.daily(requiredCompletions: 1),
    vectorClock: null,
    active: true,
    private: false,
    version: '1',
  );
  final activeGoal = AgentDomainEntity.agent(
    id: 'goal-1',
    agentId: 'goal-1',
    kind: 'goal',
    displayName: 'Walk goal',
    lifecycle: AgentLifecycle.active,
    mode: AgentInteractionMode.autonomous,
    allowedCategoryIds: const {},
    currentStateId: '',
    config: const AgentConfig(),
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
    vectorClock: null,
  ) as AgentIdentityEntity;

  setUp(() {
    agentRepository = MockAgentRepository();
    journalDb = MockJournalDb();
    persistenceLogic = MockPersistenceLogic();
    orchestrator = MockWakeOrchestrator();
    service = GoalHabitCompletionService(
      agentRepository: agentRepository,
      journalDb: journalDb,
      persistenceLogic: persistenceLogic,
      orchestrator: orchestrator,
    );
    when(
      () => agentRepository.getEntity('goal-1'),
    ).thenAnswer((_) async => activeGoal);
    when(
      () => orchestrator.enqueueManualWake(
        agentId: any(named: 'agentId'),
        reason: any(named: 'reason'),
        triggerTokens: any(named: 'triggerTokens'),
        workspaceKey: any(named: 'workspaceKey'),
      ),
    ).thenReturn('refresh-run');
    when(() => journalDb.getHabitById('walk')).thenAnswer((_) async => habit);
    when(
      () => persistenceLogic.createHabitCompletionEntry(
        precondition: any(named: 'precondition'),
        data: any(named: 'data'),
        habitDefinition: any(named: 'habitDefinition'),
        comment: any(named: 'comment'),
      ),
    ).thenAnswer(
      (invocation) async {
        final guard =
            invocation.namedArguments[#precondition]
                as Future<bool> Function()?;
        if (guard != null && !await guard()) return null;
        final data = invocation.namedArguments[#data]! as HabitCompletionData;
        return HabitCompletionEntry(
          meta: Metadata(
            id: 'saved',
            createdAt: data.dateFrom,
            updatedAt: data.dateFrom,
            dateFrom: data.dateFrom,
            dateTo: data.dateTo,
          ),
          data: data,
          entryText: const EntryText(plainText: ''),
        );
      },
    );
  });

  // Both quick writes fill an open day only: a skip never replaces a
  // success recorded first, nor a completion a skip.
  for (final (quick, outcome) in [
    for (final quick in [HabitCompletionType.success, HabitCompletionType.skip])
      for (final outcome in [
        HabitCompletionType.skip,
        HabitCompletionType.fail,
        HabitCompletionType.success,
        null,
      ])
        (quick, outcome),
  ]) {
    test(
      'a quick $quick rechecks the winning outcome ($outcome) before writing',
      () async {
        final now = DateTime(2026, 8, 11, 14);
        when(
          () => journalDb.getHabitCompletionsByHabitIdIncludingPrivate(
            habitId: 'walk',
            rangeStart: any(named: 'rangeStart'),
            rangeEnd: any(named: 'rangeEnd'),
          ),
        ).thenAnswer(
          (_) async => [
            HabitCompletionEntry(
              meta: Metadata(
                id: 'synced',
                dateFrom: now,
                dateTo: now,
                createdAt: now,
                updatedAt: now,
              ),
              data: HabitCompletionData(
                habitId: 'walk',
                dateFrom: now,
                dateTo: now,
                completionType: outcome,
              ),
              entryText: const EntryText(plainText: ''),
            ),
          ],
        );
        final result = await withClock(
          Clock.fixed(now),
          () =>
              (quick == HabitCompletionType.success
              ? service.markDoneIfOpen
              : service.skipIfOpen)(
                agentId: 'goal-1',
                habitId: 'walk',
                day: DateTime.utc(2026, 8, 11),
              ),
        );
        expect(
          result,
          outcome == null
              ? GoalHabitWriteResult.saved
              : GoalHabitWriteResult.alreadyRecorded,
        );
        final written =
            verify(
                  () => persistenceLogic.createHabitCompletionEntry(
                    data: captureAny(named: 'data'),
                    habitDefinition: habit,
                    comment: '',
                    precondition: any(named: 'precondition', that: isNotNull),
                  ),
                ).captured.single
                as HabitCompletionData;
        expect(written.completionType, quick);
      },
    );
  }

  test('records today at the current time with the selected outcome', () async {
    final now = DateTime(2026, 8, 11, 14, 30);

    final saved = await withClock(
      Clock.fixed(now),
      () => service.record(
        agentId: 'goal-1',
        habitId: 'walk',
        day: DateTime.utc(2026, 8, 11),
        outcome: HabitCompletionType.success,
      ),
    );

    expect(saved, isTrue);
    final captured =
        verify(
              () => persistenceLogic.createHabitCompletionEntry(
                data: captureAny(named: 'data'),
                habitDefinition: habit,
                comment: '',
              ),
            ).captured.single
            as HabitCompletionData;
    expect(captured.dateFrom, now);
    expect(captured.dateTo, now);
    expect(captured.completionType, HabitCompletionType.success);
    verifyNever(
      () => orchestrator.enqueueManualWake(
        agentId: any(named: 'agentId'),
        reason: any(named: 'reason'),
        triggerTokens: any(named: 'triggerTokens'),
        workspaceKey: any(named: 'workspaceKey'),
      ),
    );
  });

  test(
    'clears a day by appending a latest completion with no outcome',
    () async {
      final now = DateTime(2026, 8, 11, 15, 45);

      final saved = await withClock(
        Clock.fixed(now),
        () => service.record(
          agentId: 'goal-1',
          habitId: 'walk',
          day: DateTime.utc(2026, 8, 11),
          outcome: HabitCompletionType.open,
        ),
      );

      expect(saved, isTrue);
      final captured =
          verify(
                () => persistenceLogic.createHabitCompletionEntry(
                  data: captureAny(named: 'data'),
                  habitDefinition: habit,
                  comment: '',
                ),
              ).captured.single
              as HabitCompletionData;
      expect(captured.dateFrom, now);
      expect(captured.completionType, isNull);
    },
  );

  test('the explicit refresh action still wakes Phase B immediately', () {
    service.requestReportRefresh('goal-1');

    verify(
      () => orchestrator.enqueueManualWake(
        agentId: 'goal-1',
        reason: WakeReason.reanalysis.name,
        triggerTokens: const {goalReportRefreshTriggerToken},
        workspaceKey: goalReportRefreshTriggerToken,
      ),
    ).called(1);
  });

  test(
    'records a historical miss on that date with the current wall-clock time',
    () async {
      final saved = await withClock(
        Clock.fixed(DateTime(2026, 8, 11, 14, 30)),
        () => service.record(
          agentId: 'goal-1',
          habitId: 'walk',
          day: DateTime.utc(2026, 8, 9),
          outcome: HabitCompletionType.fail,
        ),
      );

      expect(saved, isTrue);
      final captured =
          verify(
                () => persistenceLogic.createHabitCompletionEntry(
                  data: captureAny(named: 'data'),
                  habitDefinition: habit,
                  comment: '',
                ),
              ).captured.single
              as HabitCompletionData;
      expect(captured.dateFrom, DateTime(2026, 8, 9, 14, 30));
      expect(captured.completionType, HabitCompletionType.fail);
    },
  );

  test('marking an earlier day done writes that day, checked against that '
      "day's own entries: the write an accepted proposal and the top card "
      'share', () async {
    final now = DateTime(2026, 8, 11, 9, 15);
    final ranges = <(DateTime, DateTime)>[];
    when(
      () => journalDb.getHabitCompletionsByHabitIdIncludingPrivate(
        habitId: 'walk',
        rangeStart: any(named: 'rangeStart'),
        rangeEnd: any(named: 'rangeEnd'),
      ),
    ).thenAnswer((invocation) async {
      ranges.add((
        invocation.namedArguments[#rangeStart] as DateTime,
        invocation.namedArguments[#rangeEnd] as DateTime,
      ));
      return [];
    });

    // A local calendar day, as a proposal's `YYYY-MM-DD` parses to.
    final result = await withClock(
      Clock.fixed(now),
      () => service.markDoneIfOpen(
        agentId: 'goal-1',
        habitId: 'walk',
        day: DateTime(2026, 8, 8),
      ),
    );

    expect(result, GoalHabitWriteResult.saved);
    final written =
        verify(
              () => persistenceLogic.createHabitCompletionEntry(
                data: captureAny(named: 'data'),
                habitDefinition: habit,
                comment: '',
                precondition: any(named: 'precondition', that: isNotNull),
              ),
            ).captured.single
            as HabitCompletionData;
    expect(written.completionType, HabitCompletionType.success);
    expect(
      (written.dateFrom.year, written.dateFrom.month, written.dateFrom.day),
      (2026, 8, 8),
    );
    expect(ranges.single, (
      DateTime.utc(2026, 8, 7),
      DateTime.utc(2026, 8, 10),
    ));
  });

  group('canRecord', () {
    final now = DateTime(2026, 8, 11, 9);
    Future<bool> can(String habitId, DateTime day) => withClock(
      Clock.fixed(now),
      () => service.canRecord(habitId: habitId, day: day),
    );

    test('says yes for an active habit on a day up to today', () async {
      expect(await can('walk', DateTime(2026, 8, 8)), isTrue);
      expect(await can('walk', DateTime(2026, 8, 11)), isTrue);
    });

    test('says no for a day ahead, a day before the habit began, and a '
        'habit that is paused or gone', () async {
      expect(await can('walk', DateTime(2026, 8, 12)), isFalse);

      when(() => journalDb.getHabitById('late')).thenAnswer(
        (_) async => habit.copyWith(
          id: 'late',
          activeFrom: DateTime(2026, 8, 10),
        ),
      );
      expect(await can('late', DateTime(2026, 8, 9)), isFalse);
      expect(await can('late', DateTime(2026, 8, 10)), isTrue);

      when(
        () => journalDb.getHabitById('paused'),
      ).thenAnswer((_) async => habit.copyWith(id: 'paused', active: false));
      expect(await can('paused', DateTime(2026, 8, 8)), isFalse);

      when(() => journalDb.getHabitById('gone')).thenAnswer((_) async => null);
      expect(await can('gone', DateTime(2026, 8, 8)), isFalse);
    });
  });

  test('knowsHabit tells a habit this device holds from one it does not, so '
      'a proposal for one still syncing is not retracted', () async {
    when(() => journalDb.getHabitById('gone')).thenAnswer((_) async => null);

    expect(await service.knowsHabit('walk'), isTrue);
    expect(await service.knowsHabit('gone'), isFalse);
  });

  test('historical corrections get distinct data timestamps so switching '
      'back to an earlier outcome can persist', () async {
    for (final now in [
      DateTime(2026, 8, 11, 14, 30),
      DateTime(2026, 8, 11, 14, 31),
    ]) {
      await withClock(
        Clock.fixed(now),
        () => service.record(
          agentId: 'goal-1',
          habitId: 'walk',
          day: DateTime.utc(2026, 8, 9),
          outcome: HabitCompletionType.success,
        ),
      );
    }

    final captured = verify(
      () => persistenceLogic.createHabitCompletionEntry(
        data: captureAny(named: 'data'),
        habitDefinition: habit,
        comment: '',
      ),
    ).captured.cast<HabitCompletionData>();
    expect(captured.map((data) => data.dateFrom), [
      DateTime(2026, 8, 9, 14, 30),
      DateTime(2026, 8, 9, 14, 31),
    ]);
    expect(captured.map((data) => data.dateFrom.toLocal().day).toSet(), {9});
  });

  test('does not write when the watched habit no longer exists', () async {
    when(() => journalDb.getHabitById('walk')).thenAnswer((_) async => null);

    final saved = await service.record(
      agentId: 'goal-1',
      habitId: 'walk',
      day: DateTime.utc(2026, 8, 11),
      outcome: HabitCompletionType.success,
    );

    expect(saved, isFalse);
    verifyNever(
      () => persistenceLogic.createHabitCompletionEntry(
        data: any(named: 'data'),
        habitDefinition: any(named: 'habitDefinition'),
        comment: any(named: 'comment'),
      ),
    );
    verifyNever(
      () => orchestrator.enqueueManualWake(
        agentId: any(named: 'agentId'),
        reason: any(named: 'reason'),
        triggerTokens: any(named: 'triggerTokens'),
        workspaceKey: any(named: 'workspaceKey'),
      ),
    );
  });

  test('does not write when the goal agent is no longer active', () async {
    when(() => agentRepository.getEntity('goal-1')).thenAnswer(
      (_) async => activeGoal.copyWith(lifecycle: AgentLifecycle.dormant),
    );

    final saved = await service.record(
      agentId: 'goal-1',
      habitId: 'walk',
      day: DateTime.utc(2026, 8, 11),
      outcome: HabitCompletionType.success,
    );

    expect(saved, isFalse);
    verifyNever(() => journalDb.getHabitById(any()));
    verifyNever(
      () => persistenceLogic.createHabitCompletionEntry(
        data: any(named: 'data'),
        habitDefinition: any(named: 'habitDefinition'),
        comment: any(named: 'comment'),
      ),
    );
  });

  for (final (description, definition, selectedDay) in [
    (
      'habit is inactive',
      habit.copyWith(active: false),
      DateTime(2026, 8, 11),
    ),
    (
      'day is before the habit starts',
      habit.copyWith(activeFrom: DateTime(2026, 8, 10)),
      DateTime(2026, 8, 9),
    ),
    (
      'day is the exclusive habit end date',
      habit.copyWith(activeUntil: DateTime(2026, 8, 10)),
      DateTime(2026, 8, 10),
    ),
    (
      'day is after the habit end date',
      habit.copyWith(activeUntil: DateTime(2026, 8, 10)),
      DateTime(2026, 8, 11),
    ),
    ('day is in the future', habit, DateTime(2026, 8, 12)),
  ]) {
    test('does not write when $description', () async {
      when(
        () => journalDb.getHabitById('walk'),
      ).thenAnswer((_) async => definition);

      final saved = await withClock(
        Clock.fixed(DateTime(2026, 8, 11, 14, 30)),
        () => service.record(
          agentId: 'goal-1',
          habitId: 'walk',
          day: selectedDay,
          outcome: HabitCompletionType.success,
        ),
      );

      expect(saved, isFalse);
      verifyNever(
        () => persistenceLogic.createHabitCompletionEntry(
          data: any(named: 'data'),
          habitDefinition: any(named: 'habitDefinition'),
          comment: any(named: 'comment'),
        ),
      );
      verifyNever(
        () => orchestrator.enqueueManualWake(
          agentId: any(named: 'agentId'),
          reason: any(named: 'reason'),
          triggerTokens: any(named: 'triggerTokens'),
          workspaceKey: any(named: 'workspaceKey'),
        ),
      );
    });
  }

  group('isRecordableDay', () {
    final windowed = habit.copyWith(
      activeFrom: DateTime(2026, 8),
      activeUntil: DateTime(2026, 8, 20),
    );
    final now = DateTime(2026, 8, 15, 14);

    test('accepts a day inside the active window, up to today', () {
      expect(
        GoalHabitCompletionService.isRecordableDay(
          windowed,
          day: DateTime(2026, 8, 15),
          now: now,
        ),
        isTrue,
      );
      expect(
        GoalHabitCompletionService.isRecordableDay(
          windowed,
          day: DateTime(2026, 8),
          now: now,
        ),
        isTrue,
      );
    });

    test('rejects future days, days outside the window, and inactive '
        'definitions — the same gate the unified Goals page uses for row '
        'actionability', () {
      expect(
        GoalHabitCompletionService.isRecordableDay(
          windowed,
          day: DateTime(2026, 8, 16),
          now: now,
        ),
        isFalse,
        reason: 'future day',
      );
      expect(
        GoalHabitCompletionService.isRecordableDay(
          windowed,
          day: DateTime(2026, 7, 31),
          now: now,
        ),
        isFalse,
        reason: 'before activeFrom',
      );
      expect(
        GoalHabitCompletionService.isRecordableDay(
          windowed.copyWith(activeUntil: DateTime(2026, 8, 15)),
          day: DateTime(2026, 8, 15),
          now: now,
        ),
        isFalse,
        reason: 'activeUntil is exclusive',
      );
      expect(
        GoalHabitCompletionService.isRecordableDay(
          windowed.copyWith(active: false),
          day: DateTime(2026, 8, 15),
          now: now,
        ),
        isFalse,
        reason: 'inactive definition',
      );
    });
  });

  test(
    'goalHabitCompletionServiceProvider wires the watched agent repository, '
    'journal database and orchestrator plus the registered persistence logic',
    () async {
      await setUpTestGetIt(
        additionalSetup: () =>
            getIt.registerSingleton<PersistenceLogic>(persistenceLogic),
      );
      addTearDown(tearDownTestGetIt);
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          agentRepositoryProvider.overrideWithValue(agentRepository),
          journalDbProvider.overrideWithValue(journalDb),
          wakeOrchestratorProvider.overrideWithValue(orchestrator),
        ]),
      );
      addTearDown(container.dispose);

      final built = container.read(goalHabitCompletionServiceProvider);

      expect(built.agentRepository, same(agentRepository));
      expect(built.journalDb, same(journalDb));
      expect(built.persistenceLogic, same(persistenceLogic));
      expect(built.orchestrator, same(orchestrator));
    },
  );
}
