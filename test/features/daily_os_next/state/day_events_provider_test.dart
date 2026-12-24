import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_events_provider.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/utils/consts.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../test_data/test_data.dart';
import '../../../widget_test_utils.dart';

final _day = DateTime(2026, 6, 8);
final _now = DateTime(2026, 6, 8, 21);

JournalEvent _event(
  String id,
  DateTime from, {
  DateTime? to,
  EventStatus status = EventStatus.planned,
}) => testRehearsalEvent.copyWith(
  meta: testRehearsalEvent.meta.copyWith(
    id: id,
    dateFrom: from,
    dateTo: to ?? from,
  ),
  data: testRehearsalEvent.data.copyWith(status: status),
);

void main() {
  late StreamController<Set<String>> updates;
  late TestGetItMocks mocks;
  late ProviderContainer container;
  late List<JournalEvent> stored;
  var enabled = true;

  setUp(() async {
    enabled = true;
    updates = StreamController<Set<String>>.broadcast();
    mocks = await setUpTestGetIt();
    when(
      () => mocks.updateNotifications.updateStream,
    ).thenAnswer((_) => updates.stream);
    stored = [];
    when(
      () => mocks.journalDb.getEventsBetween(any(), any()),
    ).thenAnswer((_) async => stored);
    container = ProviderContainer(
      overrides: [
        ...getItServiceOverrides(),
        configFlagProvider(
          enableEventsFlag,
        ).overrideWith((ref) => Stream.value(enabled)),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await updates.close();
    await tearDownTestGetIt();
  });

  Future<List<String>> read(DateTime day) =>
      withClock(Clock.fixed(_now), () async {
        final provider = dayEventsProvider(day);
        final subscription = container.listen(provider, (_, _) {});
        addTearDown(subscription.close);
        return [
          for (final event in await container.read(provider.future))
            event.meta.id,
        ];
      });

  test('today has its events, then what two days before left open', () async {
    stored = [
      _event('two days ago', DateTime(2026, 6, 6, 9)),
      _event('called off', DateTime(2026, 6, 7, 8), status: .cancelled),
      _event('completed', DateTime(2026, 6, 7, 9), status: .completed),
      _event('yesterday', DateTime(2026, 6, 7, 19), to: _day),
      _event('trip', DateTime(2026, 6, 7, 20), to: DateTime(2026, 6, 9)),
      _event('midnight', _day),
      _event('missed', DateTime(2026, 6, 8, 9), status: .missed),
      _event('done', DateTime(2026, 6, 8, 12), status: .completed),
    ];

    expect(await read(_day), [
      'trip',
      'midnight',
      'missed',
      'done',
      'yesterday',
      'two days ago',
    ]);
    verify(
      () => mocks.journalDb.getEventsBetween(
        DateTime(2026, 6, 6),
        DateTime(2026, 6, 9),
      ),
    ).called(1);
  });

  test('tomorrow becomes today at midnight', () {
    fakeAsync((async) {
      final subscription = container.listen(
        dayEventsProvider(DateTime(2026, 6, 9)),
        (_, _) {},
      );
      async.flushMicrotasks();
      verify(
        () => mocks.journalDb.getEventsBetween(
          DateTime(2026, 6, 9),
          DateTime(2026, 6, 10),
        ),
      ).called(1);

      async
        ..elapse(const Duration(hours: 3))
        ..flushMicrotasks();
      verify(
        () => mocks.journalDb.getEventsBetween(
          DateTime(2026, 6, 7),
          DateTime(2026, 6, 10),
        ),
      ).called(1);
      subscription.close();
      async.flushMicrotasks();
    }, initialTime: _now);
  });

  test('another day has only its own', () async {
    stored = [_event('lunch', DateTime(2026, 6, 7, 12))];

    expect(await read(DateTime(2026, 6, 7)), ['lunch']);
    verify(
      () => mocks.journalDb.getEventsBetween(DateTime(2026, 6, 7), _day),
    ).called(1);
  });

  test('has none while the Events feature is off', () async {
    enabled = false;
    stored = [_event('lunch', _now)];

    expect(await read(_day), isEmpty);
    verifyNever(() => mocks.journalDb.getEventsBetween(any(), any()));
  });

  test('reloads on an event change or a private flip, not on others', () async {
    await read(_day);
    Future<void> notify(Set<String> ids) async {
      updates.add(ids);
      await Future<void>.value();
      await container.read(dayEventsProvider(_day).future);
    }

    await notify({'task-1', taskNotification});
    verify(() => mocks.journalDb.getEventsBetween(any(), any())).called(1);
    await notify({'event-1', eventNotification});
    await notify({privateToggleNotification});
    verify(() => mocks.journalDb.getEventsBetween(any(), any())).called(2);
  });
}
