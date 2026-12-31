import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_task_provider.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/entity_factories.dart';
import '../../../mocks/mocks.dart';

void main() {
  test(
    'reads the task, and again when it changes; null once it is gone',
    () async {
      final db = MockJournalDb();
      final notifications = MockUpdateNotifications();
      final updates = StreamController<Set<String>>.broadcast();
      addTearDown(updates.close);
      when(() => notifications.updateStream).thenAnswer((_) => updates.stream);
      JournalEntity? stored = TestTaskFactory.create(
        id: 'feeder',
        title: 'Fix it',
      );
      when(
        () => db.journalEntityById('feeder'),
      ).thenAnswer((_) async => stored);
      final container = ProviderContainer(
        overrides: [
          journalDbProvider.overrideWithValue(db),
          updateNotificationsProvider.overrideWithValue(notifications),
        ],
      );
      addTearDown(container.dispose);
      final provider = dayBriefingTaskProvider('feeder');
      final shown = container.listen(provider, (_, _) {});
      expect(await container.read(provider.future), stored);

      updates.add({'other'});
      await pumpEventQueue();
      verify(() => db.journalEntityById('feeder')).called(1);

      stored = null;
      updates.add({'feeder'});
      await pumpEventQueue();
      expect(shown.read().hasValue, isTrue);
      expect(shown.read().value, isNull);
    },
  );
}
