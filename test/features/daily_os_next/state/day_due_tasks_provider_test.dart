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
}
