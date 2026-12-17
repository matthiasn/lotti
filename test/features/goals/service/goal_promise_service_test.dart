import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/goals/service/goal_promise_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../helpers/goal_task_fixtures.dart';

void main() {
  late MockGoalRepository goals;
  late MockJournalDb journalDb;
  late MockPersistenceLogic persistence;
  late GoalPromiseService service;

  // Wednesday; the calendar week began on Monday the 4th.
  final now = DateTime(2027, 1, 6, 15);
  final existing = habitFlossing.copyWith(
    id: 'promise-1',
    name: 'I walk for ten minutes',
    cue: 'When I want to skip a swim',
    goalAgentId: 'goal-1',
  );

  setUpAll(registerAllFallbackValues);

  setUp(() {
    goals = MockGoalRepository();
    journalDb = MockJournalDb();
    persistence = MockPersistenceLogic();
    service = GoalPromiseService(
      goals: goals,
      journalDb: journalDb,
      persistence: persistence,
    );
    when(journalDb.getAllHabitDefinitionsAllPrivate)
        .thenAnswer((_) async => []);
    when(
      () => persistence.upsertEntityDefinition(any()),
    ).thenAnswer((_) async => 1);
  });

  HabitDefinition written() =>
      verify(
            () => persistence.upsertEntityDefinition(captureAny()),
          ).captured.single
          as HabitDefinition;

  group('save', () {
    test('makes a promise for the goal: a habit with the cue, in the '
        "goal's category and as private as the goal", () async {
      final goal = goalTestEntry('goal-row', categoryId: 'health');
      when(() => goals.getGoalForAgent('goal-1')).thenAnswer(
        (_) async => goal.copyWith(meta: goal.meta.copyWith(private: true)),
      );

      final saved = await withClock(
        Clock.fixed(now),
        () => service.save(
          agentId: 'goal-1',
          when: '  When it rains ',
          then: ' I walk indoors  ',
          id: 'derived-id',
        ),
      );

      final promise = written();
      expect(saved, promise);
      expect(promise.id, 'derived-id');
      expect(promise.cue, 'When it rains');
      expect(promise.name, 'I walk indoors');
      expect(promise.goalAgentId, 'goal-1');
      expect(promise.categoryId, 'health');
      expect(promise.private, isTrue);
      expect(promise.active, isTrue);
      expect(promise.createdAt, now);
    });

    test('a promise made by hand gets an id of its own', () async {
      when(
        () => goals.getGoalForAgent('goal-1'),
      ).thenAnswer((_) async => goalTestEntry('goal-row'));

      final first = await service.save(
        agentId: 'goal-1',
        when: 'When it rains',
        then: 'I walk indoors',
      );
      final second = await service.save(
        agentId: 'goal-1',
        when: 'When it rains',
        then: 'I walk indoors',
      );

      expect(first!.id, isNotEmpty);
      expect(second!.id, isNot(first.id));
    });

    test('rewrites the promise the goal already has instead of making a '
        'second one', () async {
      when(
        journalDb.getAllHabitDefinitionsAllPrivate,
      ).thenAnswer((_) async => [habitFlossing, existing]);

      await withClock(
        Clock.fixed(now),
        () => service.save(
          agentId: 'goal-1',
          when: 'When it rains',
          then: 'I walk indoors',
          id: 'ignored',
        ),
      );

      final promise = written();
      expect(promise.id, 'promise-1');
      expect(promise.cue, 'When it rains');
      expect(promise.name, 'I walk indoors');
      expect(promise.updatedAt, now);
      verifyNever(() => goals.getGoalForAgent(any()));
    });

    test('writes nothing while either part is empty', () async {
      expect(
        await service.save(agentId: 'goal-1', when: ' ', then: 'I walk'),
        isNull,
      );
      expect(
        await service.save(agentId: 'goal-1', when: 'When it rains', then: ''),
        isNull,
      );
      verifyNever(() => persistence.upsertEntityDefinition(any()));
    });
  });

  test('a private promise is found while private entries are hidden: the '
      'read never goes through the filtered list', () async {
    final hidden = existing.copyWith(private: true);
    when(
      journalDb.getAllHabitDefinitionsAllPrivate,
    ).thenAnswer((_) async => [hidden]);

    expect(await service.promiseOf('goal-1'), hidden);
    verifyNever(journalDb.getAllHabitDefinitions);
  });

  test('remove takes every live promise of the goal with it, so one a '
      "second device made does not take its place, and leaves other goals' "
      'alone', () async {
    final second = existing.copyWith(id: 'promise-2');
    when(journalDb.getAllHabitDefinitionsAllPrivate).thenAnswer(
      (_) async => [
        existing,
        second,
        existing.copyWith(id: 'other-goal', goalAgentId: 'goal-2'),
        existing.copyWith(id: 'gone', deletedAt: DateTime(2027)),
        habitFlossing.copyWith(id: 'routine', goalAgentId: 'goal-1'),
      ],
    );

    await withClock(Clock.fixed(now), () => service.remove(existing));

    final removed = verify(
      () => persistence.upsertEntityDefinition(captureAny()),
    ).captured.cast<HabitDefinition>();
    expect(removed.map((habit) => habit.id), ['promise-1', 'promise-2']);
    expect(removed.every((habit) => habit.deletedAt == now), isTrue);
  });

  test('remove marks the promise deleted and keeps it a promise', () async {
    await withClock(Clock.fixed(now), () => service.remove(existing));

    final removed = written();
    expect(removed.id, 'promise-1');
    expect(removed.deletedAt, now);
    expect(removed.cue, existing.cue);
  });

  group('facts', () {
    test('are absent for a goal without a promise', () async {
      expect(await service.facts('goal-1'), isNull);
    });

    test("carry the promise's two parts and the days it was kept since "
        'Monday', () async {
      when(
        journalDb.getAllHabitDefinitionsAllPrivate,
      ).thenAnswer((_) async => [existing]);
      when(
        () => journalDb.getHabitCompletionsByHabitIdIncludingPrivate(
          habitId: any(named: 'habitId'),
          rangeStart: any(named: 'rangeStart'),
          rangeEnd: any(named: 'rangeEnd'),
        ),
      ).thenAnswer(
        (_) async => [
          testHabitCompletionEntry.copyWith(
            data: testHabitCompletionEntry.data.copyWith(
              dateFrom: DateTime(2027, 1, 5, 9),
              dateTo: DateTime(2027, 1, 5, 9),
              completionType: HabitCompletionType.success,
            ),
          ),
        ],
      );

      final facts = await withClock(
        Clock.fixed(now),
        () => service.facts('goal-1'),
      );

      expect(facts, {
        'when': 'When I want to skip a swim',
        'then': 'I walk for ten minutes',
        'keptDaysThisWeek': 1,
      });
      // The read starts on the week's Monday, local midnight, and ends now.
      verify(
        () => journalDb.getHabitCompletionsByHabitIdIncludingPrivate(
          habitId: 'promise-1',
          rangeStart: DateTime(2027, 1, 4),
          rangeEnd: now,
        ),
      ).called(1);
    });
  });
}
