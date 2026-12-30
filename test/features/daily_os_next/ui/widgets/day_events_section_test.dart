import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_agenda_filter_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_events_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_events_section.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamedOverride;
import 'package:lotti/themes/event_status_colors.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';

final _day = DateTime(2026, 6, 8);

JournalEvent _event(
  String title,
  DateTime from,
  EventStatus status,
) => testRehearsalEvent.copyWith(
  meta: testRehearsalEvent.meta.copyWith(
    id: title,
    dateFrom: from,
    dateTo: from,
  ),
  data: testRehearsalEvent.data.copyWith(title: title, status: status),
);

/// What the section shows; a test changes it and reads the provider again.
typedef _Load = Future<List<JournalEvent>> Function();

Future<void> _pump(
  WidgetTester tester,
  _Load load, {
  Stream<bool>? showsPrivate,
  Set<String> plannedEventIds = const {},
  bool leftOnly = false,
}) async {
  await tester.pumpWidget(
    makeTestableWidgetNoScroll(
      SingleChildScrollView(
        child: DayEventsSection(date: _day, plannedEventIds: plannedEventIds),
      ),
      overrides: [
        dayEventsProvider.overrideWith((ref, date) => load()),
        dayAgendaLeftOnlyProvider.overrideWithBuild((_, _) => leftOnly),
        configFlagProvider(
          privateFlag,
        ).overrideWith((ref) => showsPrivate ?? Stream.value(true)),
      ],
      mediaQueryData: const MediaQueryData(
        size: Size(1280, 900),
        alwaysUse24HourFormat: true,
      ),
    ),
  );
  await tester.pump();
}

/// A row as it reads: its time, its title and what is under it.
List<List<String?>> _rows(WidgetTester tester) => [
  for (final row in tester.widgetList<DayRowScaffold>(
    find.byType(DayRowScaffold),
  ))
    [row.time, (row.child as Text).data, (row.below! as Text).data],
];

void main() {
  tearDown(() => beamToNamedOverride = null);

  testWidgets('says of every event when it is and its status, and which day '
      'one of another day was', (tester) async {
    await _pump(
      tester,
      () async => [
        _event('Fish market', DateTime(2026, 6, 8, 9), EventStatus.completed),
        _event('Ice walk', DateTime(2026, 6, 8, 14), EventStatus.cancelled),
        _event('  ', DateTime(2026, 6, 8, 19, 30), EventStatus.planned),
        _event('Rehearsal', DateTime(2026, 6, 6, 18), EventStatus.tentative),
      ],
    );

    expect(_rows(tester), [
      ['09:00', 'Fish market', 'Completed'],
      ['14:00', 'Ice walk', 'Cancelled'],
      ['19:30', 'Event', 'Planned'],
      ['18:00', 'Rehearsal', 'Saturday · Tentative'],
    ]);
    expect(find.text('Events'), findsOneWidget);
    // The one that was called off does not count.
    expect(find.text('1 of 3 done'), findsOneWidget);
    final brightness = Theme.of(
      tester.element(find.byType(DayEventsSection)),
    ).brightness;
    final icon = tester.widget<Icon>(find.byIcon(EventStatus.completed.icon));
    expect(icon.color, EventStatus.completed.colorForBrightness(brightness));
  });

  testWidgets('has nothing to count when all were called off', (tester) async {
    await _pump(
      tester,
      () async => [
        _event('Ice walk', DateTime(2026, 6, 8, 14), EventStatus.missed),
      ],
    );
    expect(find.text('Ice walk'), findsOneWidget);
    expect(find.textContaining('done'), findsNothing);
  });

  testWidgets("under What's left only the events still to be completed are "
      'listed', (tester) async {
    final done = [
      _event('Fish market', DateTime(2026, 6, 8, 9), EventStatus.completed),
      _event('Ice walk', DateTime(2026, 6, 8, 14), EventStatus.cancelled),
    ];
    await _pump(
      tester,
      () async => [
        ...done,
        _event('Rehearsal', DateTime(2026, 6, 8, 18), EventStatus.planned),
      ],
      leftOnly: true,
    );
    expect(_rows(tester).map((row) => row[1]), ['Rehearsal']);
    expect(find.text('1 of 2 left'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pump(tester, () async => done, leftOnly: true);
    expect(find.text('Events'), findsNothing);
  });

  testWidgets('leaves out the events the plan holds time for', (tester) async {
    final events = [
      _event('Fish market', DateTime(2026, 6, 8, 9), EventStatus.completed),
      _event('Ice walk', DateTime(2026, 6, 8, 14), EventStatus.planned),
    ];
    await _pump(tester, () async => events, plannedEventIds: {'Ice walk'});
    expect(find.text('Ice walk'), findsNothing);
    expect(find.text('1 of 1 done'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pump(
      tester,
      () async => events,
      plannedEventIds: {'Fish market', 'Ice walk'},
    );
    expect(find.text('Events'), findsNothing);
  });

  testWidgets('opens an event', (tester) async {
    final routes = <String>[];
    beamToNamedOverride = routes.add;
    await _pump(
      tester,
      () async => [
        _event('gala', DateTime(2026, 6, 8, 14), EventStatus.planned),
      ],
    );
    await tester.tap(find.text('gala'));
    expect(routes, ['/events/gala']);
  });

  testWidgets('is not there without events', (tester) async {
    await _pump(tester, () async => const []);
    expect(tester.getSize(find.byType(DayEventsSection)).height, 0);
  });

  testWidgets('hides private ones as soon as they are not to be shown', (
    tester,
  ) async {
    final showsPrivate = StreamController<bool>();
    addTearDown(showsPrivate.close);
    final gala = _event('gala', DateTime(2026, 6, 8, 14), EventStatus.planned);
    final secret = _event('secret', DateTime(2026, 6, 8, 15), .planned);
    await _pump(
      tester,
      () async => [
        gala,
        secret.copyWith(meta: secret.meta.copyWith(private: true)),
      ],
      showsPrivate: showsPrivate.stream,
    );
    expect(find.text('secret'), findsOneWidget);

    showsPrivate.add(false);
    await tester.pump();
    await tester.pump();
    expect(find.text('secret'), findsNothing);
    expect(find.text('gala'), findsOneWidget);
  });

  testWidgets('keeps its rows through a reload, also one that fails', (
    tester,
  ) async {
    var next = Future.syncValue([
      _event('gala', DateTime(2026, 6, 8, 14), EventStatus.planned),
    ]);
    await _pump(tester, () => next);
    final row = tester.element(find.byKey(const ValueKey('gala')));
    final container = ProviderScope.containerOf(row);

    final pending = Completer<List<JournalEvent>>();
    next = pending.future;
    container.invalidate(dayEventsProvider(_day));
    await tester.pump();
    expect(tester.element(find.byKey(const ValueKey('gala'))), same(row));

    pending.completeError(StateError('gone'));
    await tester.pump();
    expect(tester.element(find.byKey(const ValueKey('gala'))), same(row));

    next = Future.syncValue([
      _event('gala', DateTime(2026, 6, 8, 14), EventStatus.completed),
    ]);
    container.invalidate(dayEventsProvider(_day));
    await tester.pump();
    await tester.pump();
    expect(tester.element(find.byKey(const ValueKey('gala'))), same(row));
    expect(find.text('Completed'), findsOneWidget);
  });
}
