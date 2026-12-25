import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/day_log_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_activity_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/speech/state/audio_waveform_provider.dart';
import 'package:lotti/features/speech/ui/widgets/audio_player.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' as nav_service;
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../day_log_fixtures.dart';

void main() {
  final menu = JournalEntity.task(
    meta: logMeta('menu', logDay),
    data: TestTaskFactory.create(
      id: 'menu',
      title: 'Plan the menu',
    ).data,
  ) as Task;
  final busy = [
    DayLogEntry(
      logTime('cook', logAt(8), minutes: 95, place: brandenburgGate),
      task: menu,
    ),
    DayLogEntry(
      logAudio(
        'song',
        logAt(9),
        place: brandenburgGate,
        words: 'The slow one first.',
      ),
    ),
    DayLogEntry(logNote('ramp', logAt(11), 'Ask about the ramp.')),
    for (var i = 0; i < 6; i++)
      DayLogEntry(
        logAudio(
          'tram-$i',
          logAt(13 + i),
          place: alexanderplatz,
          words: 'On the tram, number $i.',
        ),
      ),
  ];
  late List<String> went;

  setUp(() async {
    went = [];
    nav_service.beamToNamedOverride = went.add;
    await setUpTestGetIt(
      additionalSetup: () => getIt.registerSingleton<Directory>(
        Directory.systemTemp,
      ),
    );
  });
  tearDown(() async {
    nav_service.beamToNamedOverride = null;
    await tearDownTestGetIt();
  });

  Future<void> pump(
    WidgetTester tester,
    FutureOr<List<DayLogEntry>> Function() log, {
    Size size = const Size(390, 640),
    bool isStill = false,
    Widget? header,
  }) async {
    setTestSurfaceSize(tester, size);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: DayLogView(date: logDay, header: header),
        ),
        mediaQueryData: MediaQueryData(size: size, disableAnimations: isStill),
        overrides: [
          dayLogProvider.overrideWith((ref, _) => log()),
          audioWaveformProvider.overrideWith((ref, _) async => null),
          mapTilesProvider.overrideWith((ref, _) {
            final tiles = MapTiles(
              (_) => throw const SocketException('offline'),
              MockDomainLogger(),
            );
            ref.onDispose(tiles.dispose);
            return tiles;
          }),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  DayMapFocus focus(WidgetTester tester) =>
      tester.widget<DayMap>(find.byType(DayMap)).focus.value!;
  Finder wholeDay(WidgetTester tester) => find.text(
    tester.element(find.byType(DayLogView)).messages.dailyOsNextMapWholeDay,
  );
  Finder rowOf(String id) => find.byWidgetPredicate(
    (it) => it.key == ValueKey(id) && '$it'.startsWith('_DayLogRow'),
    skipOffstage: false,
  );
  List<String> titles(WidgetTester tester) => [
    for (final row in tester.widgetList<DayRowScaffold>(
      find.byType(DayRowScaffold),
    ))
      (row.child as Text).data!,
  ];

  testWidgets('has the day in order, by its parts, each with what it is', (
    tester,
  ) async {
    await pump(tester, () => busy, size: const Size(390, 3000));
    expect(titles(tester), [
      'Plan the menu',
      'Voice note',
      'Note',
      for (var i = 0; i < 6; i++) 'Voice note',
    ]);
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Morning'), lessThan(top('The slow one first.')));
    expect(top('Ask about the ramp.'), lessThan(top('Afternoon')));
    expect(top('Afternoon'), lessThan(top('On the tram, number 4.')));
    expect(top('On the tram, number 4.'), lessThan(top('Evening')));
    expect(top('Evening'), lessThan(top('On the tram, number 5.')));
    expect(find.text('1h 35m'), findsOneWidget);
    expect(find.byType(AudioPlayerWidget), findsNWidgets(7));
    // Only the note was made without a place.
    expect(find.textContaining('No position saved'), findsOneWidget);
  });

  testWidgets('a row leads to its entry, tracked time to its task', (
    tester,
  ) async {
    await pump(tester, () => busy, size: const Size(390, 3000));
    await tester.tap(find.text('Plan the menu'));
    await tester.tap(find.text('Note'));
    expect(went, ['/tasks/menu', '/journal/ramp']);
  });

  testWidgets('shows one kind or several, on the map too', (tester) async {
    await pump(tester, () => busy, size: const Size(390, 3000));
    expect(
      [
        for (final chip in tester.widgetList<DesignSystemChip>(
          find.byType(DesignSystemChip),
        ))
          chip.label,
      ],
      ['Recordings 7', 'Time 1h 35m', 'Notes 1'],
    );
    await tester.tap(find.text('Time 1h 35m'));
    await tester.pumpAndSettle();
    expect(titles(tester), ['Plan the menu']);
    expect(
      tester.widget<DayMap>(find.byType(DayMap)).entries.single.id,
      'cook',
    );
    await tester.tap(find.text('Notes 1'));
    await tester.pumpAndSettle();
    expect(titles(tester), ['Plan the menu', 'Note']);
    // A day without a place needs no map, nor a word about it.
    await tester.tap(find.text('Time 1h 35m'));
    await tester.pumpAndSettle();
    expect(titles(tester), ['Note']);
    expect(find.byType(DayMap), findsNothing);
    expect(find.textContaining('No position saved'), findsNothing);
    await tester.tap(find.text('Notes 1'));
    await tester.pumpAndSettle();
    expect(titles(tester), hasLength(9));
  });

  for (final (name, size) in [
    ('over the list on a phone', const Size(390, 640)),
    ('beside it where there is room', const Size(900, 500)),
  ]) {
    testWidgets('the map $name follows what is in view', (tester) async {
      await pump(
        tester,
        () => busy,
        size: size,
        header: const SizedBox(height: 120, child: Text('Briefing')),
      );
      final map = find.byType(DayMap);
      expect(
        tester.getSize(map).width,
        size.width > 640 ? lessThan(400) : greaterThan(300),
      );
      expect(focus(tester).isWhole, isTrue);
      expect(focus(tester).inView, contains('cook'));
      expect(focus(tester).inView, isNot(contains('tram-5')));
      expect(wholeDay(tester), findsNothing);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pumpAndSettle();
      final (:inView, :isWhole) = focus(tester);
      expect(isWhole, isFalse);
      expect(inView, isNotEmpty);
      // Those that can be seen, and not what is under the map.
      final top = size.width > 640 ? 0.0 : tester.getBottomLeft(map).dy;
      for (var i = 0; i < 6; i++) {
        final row = rowOf('tram-$i');
        final place = tester.any(row) ? tester.getRect(row) : Rect.zero;
        expect(
          inView.contains('tram-$i'),
          place.center.dy > top && place.center.dy < size.height,
          reason: 'tram-$i at $place',
        );
      }

      await tester.tap(wholeDay(tester));
      await tester.pumpAndSettle();
      expect(focus(tester).isWhole, isTrue);
      expect(find.text('Briefing').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('goes back to the whole day at once with animations off', (
    tester,
  ) async {
    await pump(tester, () => busy, isStill: true);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.tap(wholeDay(tester));
    await tester.pump();
    await tester.pump();
    expect(focus(tester).isWhole, isTrue);
  });

  testWidgets('stays as it is while the day is read again', (tester) async {
    var log = Completer<List<DayLogEntry>>()..complete(busy);
    await pump(tester, () => log.future);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DayLogView)),
    );
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first);
    final row = tester.state(rowOf('tram-2'));
    final offset = scroll.position.pixels;

    log = Completer();
    container.invalidate(dayLogProvider(logDay));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.state(rowOf('tram-2')), same(row));

    log.completeError(StateError('unreadable'));
    await tester.pump();
    expect(find.byType(DayLoadFailedState), findsNothing);
    expect(tester.state(rowOf('tram-2')), same(row));

    log = Completer()
      ..complete(
        [
          DayLogEntry(logNote('new', logAt(12, 30), 'Came by sync.')),
          ...busy,
        ]..sort((a, b) => a.at.compareTo(b.at)),
      );
    container.invalidate(dayLogProvider(logDay));
    await tester.pumpAndSettle();
    expect(scroll.position.pixels, offset);
    expect(
      tester.state(rowOf('tram-2')),
      same(row),
    );
  });

  testWidgets('keeps its rows when an earlier part of the day appears', (
    tester,
  ) async {
    final afternoon = DayLogEntry(logNote('late', logAt(14), 'Afternoon.'));
    var log = [afternoon];
    await pump(tester, () => log);
    final row = tester.state(rowOf('late'));
    log = [DayLogEntry(logNote('early', logAt(9), 'Came by sync.')), afternoon];
    ProviderScope.containerOf(
      tester.element(find.byType(DayLogView)),
    ).invalidate(dayLogProvider(logDay));
    await tester.pumpAndSettle();
    expect(find.text('Morning'), findsOneWidget);
    expect(tester.state(rowOf('late')), same(row));
  });

  testWidgets('says that nothing was recorded, or offers to try again', (
    tester,
  ) async {
    await pump(tester, () => const [], header: const Text('Briefing'));
    expect(find.text('Nothing was recorded on this day.'), findsOneWidget);
    expect(find.text('Briefing'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    var isBroken = true;
    await pump(tester, () => isBroken ? throw StateError('unreadable') : busy);
    expect(find.byType(DayLoadFailedState), findsOneWidget);
    isBroken = false;
    await tester.tap(
      find.text(
        tester
            .element(find.byType(DayLogView))
            .messages
            .dailyOsNextActivityRetryLoad,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Plan the menu'), findsOneWidget);
  });
}
