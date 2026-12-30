import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_task_provider.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  test('reads the task with its items, and again when the task, its list or '
      'one of the items changes; null once it is gone', () async {
    final db = MockJournalDb();
    final checklists = MockChecklistRepository();
    final notifications = MockUpdateNotifications();
    final updates = StreamController<Set<String>>.broadcast();
    addTearDown(updates.close);
    when(() => notifications.updateStream).thenAnswer((_) => updates.stream);
    final created = TestTaskFactory.create(id: 'feeder', title: 'Fix it');
    JournalEntity? stored = created.copyWith(
      data: created.data.copyWith(checklistIds: ['list']),
    );
    when(
      () => db.journalEntityById('feeder'),
    ).thenAnswer((_) async => stored);
    final item = JournalEntity.checklistItem(
      meta: TestMetadataFactory.create(id: 'item'),
      data: const ChecklistItemData(
        title: 'Oil the hinge',
        isChecked: false,
        linkedChecklists: [],
      ),
    ) as ChecklistItem;
    when(
      () => checklists.getChecklistItemsForTask(task: any(named: 'task')),
    ).thenAnswer((_) async => [item]);
    final container = ProviderContainer(
      overrides: [
        journalDbProvider.overrideWithValue(db),
        checklistRepositoryProvider.overrideWithValue(checklists),
        updateNotificationsProvider.overrideWithValue(notifications),
      ],
    );
    addTearDown(container.dispose);
    final provider = dayBriefingTaskProvider('feeder');
    final shown = container.listen(provider, (_, _) {});

    final read = await container.read(provider.future);
    expect(read?.task, stored);
    expect(read?.items, [item]);

    updates.add({'other'});
    await pumpEventQueue();
    verify(() => db.journalEntityById('feeder')).called(1);

    for (final id in ['feeder', 'list', 'item']) {
      updates.add({id});
      await pumpEventQueue();
      verify(() => db.journalEntityById('feeder')).called(1);
      expect(shown.read().value?.items, [item]);
    }

    stored = null;
    updates.add({'feeder'});
    await pumpEventQueue();
    expect(shown.read().hasValue, isTrue);
    expect(shown.read().value, isNull);
  });
}
