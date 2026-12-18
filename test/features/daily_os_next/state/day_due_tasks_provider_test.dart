import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/entity_factories.dart';
import '../../../helpers/service_overrides.dart';
import '../../../widget_test_utils.dart';

final _day = DateTime(2026, 6, 8);

void main() {
  group('dayDueTasksProvider', () {
    late StreamController<Set<String>> updates;
    late TestGetItMocks mocks;
    late ProviderContainer container;
    late List<Task> due;

    setUp(() async {
      updates = StreamController<Set<String>>.broadcast();
      mocks = await setUpTestGetIt();
      when(
        () => mocks.updateNotifications.updateStream,
      ).thenAnswer((_) => updates.stream);
      due = [TestTaskFactory.create(id: 'open', title: 'Open')];
      when(
        () => mocks.journalDb.getTasksDueOnAnyStatus(_day),
      ).thenAnswer((_) async => due);
      container = ProviderContainer(overrides: getItServiceOverrides());
    });

    tearDown(() async {
      container.dispose();
      await updates.close();
      await tearDownTestGetIt();
    });

    test("groups the day's due tasks", () async {
      final at = DateTime(2026, 6, 8, 9);
      due = [
        TestTaskFactory.create(id: 'open', title: 'Open'),
        TestTaskFactory.create(
          id: 'done',
          title: 'Done',
          status: TaskStatus.done(id: 's', createdAt: at, utcOffset: 0),
        ),
      ];

      final grouped = await container.read(dayDueTasksProvider(_day).future);

      expect(grouped.notDone.map((t) => t.meta.id), ['open']);
      expect(grouped.done.map((t) => t.meta.id), ['done']);
    });

    test('reloads on a task change or a private flip, not on others', () async {
      final provider = dayDueTasksProvider(_day);
      final subscription = container.listen(provider, (_, _) {});
      addTearDown(subscription.close);
      await container.read(provider.future);

      updates.add({'some-image', imageNotification});
      await Future<void>.value();
      await container.read(provider.future);
      verify(() => mocks.journalDb.getTasksDueOnAnyStatus(_day)).called(1);

      updates.add({'task-1', taskNotification});
      await Future<void>.value();
      await container.read(provider.future);
      updates.add({privateToggleNotification});
      await Future<void>.value();
      await container.read(provider.future);
      verify(() => mocks.journalDb.getTasksDueOnAnyStatus(_day)).called(2);
    });
  });

  group('dayOpenDueTasksProvider', () {
    late StreamController<Set<String>> updates;
    late TestGetItMocks mocks;
    late ProviderContainer container;

    Task task(String id, String title, DateTime due) {
      final task = TestTaskFactory.create(id: id, title: title);
      return task.copyWith(data: task.data.copyWith(due: due));
    }

    setUp(() async {
      updates = StreamController<Set<String>>.broadcast();
      mocks = await setUpTestGetIt();
      when(
        () => mocks.updateNotifications.updateStream,
      ).thenAnswer((_) => updates.stream);
      when(() => mocks.journalDb.getTasksDueOn(_day)).thenAnswer(
        (_) async => [
          task('b', 'Water plants', _day),
          task('a', 'File taxes', _day),
          task('noon', 'Call the bank', DateTime(2026, 6, 8, 12)),
          task('early', 'Renew permit', DateTime(2026, 6, 8, 7)),
        ],
      );
      container = ProviderContainer(overrides: getItServiceOverrides());
    });

    tearDown(() async {
      container.dispose();
      await updates.close();
      await tearDownTestGetIt();
    });

    test('lists what is due on the day, earliest first, then by title, and '
        'never reads the overdue backlog', () async {
      final due = await container.read(dayOpenDueTasksProvider(_day).future);

      expect(due.map((t) => t.meta.id), ['a', 'b', 'early', 'noon']);
      verifyNever(() => mocks.journalDb.getTasksDueOnOrBefore(any()));
    });

    test('reloads on a task change', () async {
      final provider = dayOpenDueTasksProvider(_day);
      final subscription = container.listen(provider, (_, _) {});
      addTearDown(subscription.close);
      await container.read(provider.future);

      updates.add({'some-image', imageNotification});
      await Future<void>.value();
      await container.read(provider.future);
      verify(() => mocks.journalDb.getTasksDueOn(_day)).called(1);

      updates.add({'task-1', taskNotification});
      await Future<void>.value();
      await container.read(provider.future);
      verify(() => mocks.journalDb.getTasksDueOn(_day)).called(1);
    });
  });
}
