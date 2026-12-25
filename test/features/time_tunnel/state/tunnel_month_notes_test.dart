import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_month_notes.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../widget_test_utils.dart';
import '../test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);
  final november = DateTime(2026, 11);
  final id = tunnelMonthNotesId(november);

  JournalEntity typed(String id, DateTime at) => testTextEntry.copyWith(
    meta: testTextEntry.meta.copyWith(id: id, dateFrom: at),
  );

  test('are the entries that hang on the month, the first one first, and are '
      'read again when one of them changes', () async {
    final updates = StreamController<Set<String>>.broadcast();
    addTearDown(updates.close);
    final notifications = MockUpdateNotifications();
    when(() => notifications.updateStream).thenAnswer((_) => updates.stream);
    final db = MockJournalDb();
    var linked = <JournalEntity>[
      typed('later', DateTime(2026, 12, 5)),
      testTask,
      penguinRecording('spoken', DateTime(2026, 12, 2), 'It was cold.'),
    ];
    when(() => db.getLinkedEntities(id)).thenAnswer((_) async => linked);
    final container = ProviderContainer(
      overrides: [
        journalDbProvider.overrideWithValue(db),
        updateNotificationsProvider.overrideWithValue(notifications),
      ],
    )..listen(tunnelMonthNotesProvider(november), (_, _) {});
    addTearDown(container.dispose);
    Future<List<String>> read() async => [
      for (final it in await container.read(
        tunnelMonthNotesProvider(november).future,
      ))
        it.meta.id,
    ];

    expect(await read(), ['spoken', 'later']);
    updates.add({'another'});
    await pumpEventQueue();
    verify(() => db.getLinkedEntities(id)).called(1);

    // Private entries may be shown or hidden from here on.
    updates.add({privateToggleNotification});
    await pumpEventQueue();
    verify(() => db.getLinkedEntities(id)).called(1);

    // An entry that comes from another device after its link.
    linked = [...linked, typed('late', DateTime(2026, 12, 7))];
    updates.add({'late', textEntryNotification});
    await pumpEventQueue();
    expect(await read(), ['spoken', 'later', 'late']);
    updates.add({'heard', audioNotification});
    await pumpEventQueue();
    verify(() => db.getLinkedEntities(id)).called(2);
    linked.removeLast();

    // One of its own, and then a new one on the month.
    linked = [...linked, typed('new', DateTime(2026, 12, 9))];
    updates.add({'spoken'});
    await pumpEventQueue();
    expect(await read(), ['spoken', 'later', 'new']);
    linked = const [];
    updates.add({id});
    await pumpEventQueue();
    expect(await read(), isEmpty);
  });

  group('a typed one', () {
    late MockPersistenceLogic persistence;
    setUp(() async {
      persistence = MockPersistenceLogic();
      await setUpTestGetIt(
        additionalSetup: () => getIt
          ..allowReassignment = true
          ..registerSingleton<PersistenceLogic>(persistence),
      );
      when(
        () => persistence.createMetadata(dateFrom: any(named: 'dateFrom')),
      ).thenAnswer((_) async => testTextEntry.meta);
    });
    tearDown(tearDownTestGetIt);

    for (final stored in [true, false, null]) {
      test('says whether it was saved: $stored', () async {
        when(
          () => persistence.createDbEntity(
            any(),
            linkedId: any(named: 'linkedId'),
          ),
        ).thenAnswer((_) async => stored);
        final now = DateTime(2026, 12, 21, 12);
        final isSaved = await withClock(
          Clock.fixed(now),
          () => addTunnelMonthNote(november, '  Cold, and worth it.\n'),
        );
        expect(isSaved, stored ?? false);
        // It is about November and was written today.
        verify(() => persistence.createMetadata(dateFrom: now)).called(1);
        final entry =
            verify(
                  () => persistence.createDbEntity(captureAny(), linkedId: id),
                ).captured.single
                as JournalEntry;
        expect(entry.entryText!.plainText.trim(), 'Cold, and worth it.');
      });
    }
  });
}
