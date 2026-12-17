import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/goals/logic/goal_promise.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_promise_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';

void main() {
  final promise = habitFlossing.copyWith(
    id: 'promise-1',
    name: 'I walk for ten minutes',
    cue: 'When I want to skip a swim',
    goalAgentId: 'goal-1',
  );

  test('the promise service needs the journal stack', () {
    final without = ProviderContainer(
      overrides: [goalRepositoryProvider.overrideWithValue(null)],
    );
    addTearDown(without.dispose);
    expect(without.read(goalPromiseServiceProvider), isNull);

    final withJournal = ProviderContainer(
      overrides: [
        goalRepositoryProvider.overrideWithValue(MockGoalRepository()),
        journalDbProvider.overrideWithValue(MockJournalDb()),
        persistenceLogicProvider.overrideWithValue(MockPersistenceLogic()),
      ],
    );
    addTearDown(withJournal.dispose);
    expect(withJournal.read(goalPromiseServiceProvider), isNotNull);
  });

  test("a goal's promise follows the habits: read again when one changes, "
      'and only then', () async {
    final updates = StreamController<Set<String>>.broadcast();
    addTearDown(updates.close);
    final notifications = MockUpdateNotifications();
    when(() => notifications.updateStream).thenAnswer((_) => updates.stream);
    final service = MockGoalPromiseService();
    HabitDefinition? stored;
    when(() => service.promiseOf('goal-1')).thenAnswer((_) async => stored);
    final container = ProviderContainer(
      overrides: [
        updateNotificationsProvider.overrideWithValue(notifications),
        goalPromiseServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(container.dispose);
    final seen = <HabitDefinition?>[];
    container.listen(goalPromiseProvider('goal-1'), (_, next) {
      if (next.hasValue) seen.add(next.value);
    });
    await pumpEventQueue();

    stored = promise;
    updates.add({'some-task-id'});
    await pumpEventQueue();
    expect(seen, [null]);

    updates.add({habitsNotification});
    await pumpEventQueue();
    stored = null;
    updates.add({habitsNotification});
    await pumpEventQueue();

    expect(seen, [null, promise, null]);
  });

  test('without a journal stack a goal has no promise', () async {
    final container = ProviderContainer(
      overrides: [goalPromiseServiceProvider.overrideWithValue(null)],
    );
    addTearDown(container.dispose);
    container.listen(goalPromiseProvider('goal-1'), (_, _) {});

    expect(await container.read(goalPromiseProvider('goal-1').future), isNull);
  });

  test('the kept count is read again when the day turns: today and the '
      'week both move at midnight', () {
    fakeAsync((async) {
      final notifications = MockUpdateNotifications();
      when(
        () => notifications.updateStream,
      ).thenAnswer((_) => const Stream.empty());
      final service = MockGoalPromiseService();
      when(
        () => service.keptOf('promise-1'),
      ).thenAnswer((_) async => (thisWeek: 1, today: true));
      final container = ProviderContainer(
        overrides: [
          updateNotificationsProvider.overrideWithValue(notifications),
          goalPromiseServiceProvider.overrideWithValue(service),
        ],
      )..listen(goalPromiseKeptProvider('promise-1'), (_, _) {});
      async.flushMicrotasks();
      verify(() => service.keptOf('promise-1')).called(1);

      // 23:58 on the sixth; nothing is read again before midnight.
      async.elapse(const Duration(minutes: 1));
      verifyNever(() => service.keptOf('promise-1'));
      async.elapse(const Duration(minutes: 2));
      verify(() => service.keptOf('promise-1')).called(1);

      container.dispose();
    }, initialTime: DateTime(2027, 1, 6, 23, 58));
  });

  test('the kept count is read again when a habit is checked off, and only '
      'then', () async {
    final updates = StreamController<Set<String>>.broadcast();
    addTearDown(updates.close);
    final notifications = MockUpdateNotifications();
    when(() => notifications.updateStream).thenAnswer((_) => updates.stream);
    final service = MockGoalPromiseService();
    var kept = (thisWeek: 1, today: false);
    when(() => service.keptOf('promise-1')).thenAnswer((_) async => kept);
    final container = ProviderContainer(
      overrides: [
        updateNotificationsProvider.overrideWithValue(notifications),
        goalPromiseServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(container.dispose);
    final seen = <GoalPromiseKept?>[];
    container.listen(
      goalPromiseKeptProvider('promise-1'),
      (_, next) {
        if (next.hasValue && !next.isLoading) seen.add(next.value);
      },
      fireImmediately: true,
    );
    await pumpEventQueue();

    kept = (thisWeek: 2, today: true);
    updates.add({'some-task-id'});
    await pumpEventQueue();
    expect(seen, [(thisWeek: 1, today: false)]);

    updates.add({habitCompletionNotification});
    await pumpEventQueue();
    expect(seen, [(thisWeek: 1, today: false), (thisWeek: 2, today: true)]);
  });

  test('without a journal stack nothing was kept', () async {
    final updates = StreamController<Set<String>>.broadcast();
    addTearDown(updates.close);
    final notifications = MockUpdateNotifications();
    when(() => notifications.updateStream).thenAnswer((_) => updates.stream);
    final container = ProviderContainer(
      overrides: [
        updateNotificationsProvider.overrideWithValue(notifications),
        goalPromiseServiceProvider.overrideWithValue(null),
      ],
    );
    addTearDown(container.dispose);
    expect(
      await container.read(goalPromiseKeptProvider('promise-1').future),
      (thisWeek: 0, today: false),
    );
  });
}
