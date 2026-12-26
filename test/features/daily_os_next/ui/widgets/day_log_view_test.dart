import 'dart:async';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/day_log_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_map_shown_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_activity_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_flight.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/speech/state/audio_waveform_provider.dart';
import 'package:lotti/features/speech/ui/widgets/audio_player.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart' as nav_service;
import 'package:lotti/widgets/map/map_ground.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:lotti/widgets/media/thumb_hash_backed_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/journal_image_fixtures.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../categories/test_utils.dart';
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
  late List<String> asked;
  late TestGetItMocks mocks;
  late Directory documents;

  setUp(() async {
    went = [];
    asked = [];
    documents = Directory.systemTemp.createTempSync('day_log_view_');
    nav_service.beamToNamedOverride = went.add;
    mocks = await setUpTestGetIt(
      additionalSetup: () => getIt.registerSingleton<Directory>(
        documents,
      ),
    );
  });
  tearDown(() async {
    nav_service.beamToNamedOverride = null;
    await tearDownTestGetIt();
    documents.deleteSync(recursive: true);
  });

  Future<void> pump(
    WidgetTester tester,
    FutureOr<List<DayLogEntry>> Function() log, {
    Size size = const Size(390, 640),
    bool isStill = false,
    Widget? header,
    DateTime? date,
  }) async {
    setTestSurfaceSize(tester, size);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: DayLogView(date: date ?? logDay, header: header),
        ),
        mediaQueryData: MediaQueryData(size: size, disableAnimations: isStill),
        overrides: [
          dayLogProvider.overrideWith((ref, _) => log()),
          audioWaveformProvider.overrideWith((ref, _) async => null),
          mapTilesProvider.overrideWith((ref, _) {
            final tiles = MapTiles(
              (url) {
                asked.add(url);
                throw const SocketException('offline');
              },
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
      tester.widget<DayMap>(find.byType(DayMap).first).focus.value!;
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
      tester.widget<DayMap>(find.byType(DayMap).first).entries.single.id,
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
      final map = find.byType(DayMap).first;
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
      final DayMapFocus(:inView, :isWhole) = focus(tester);
      expect(isWhole, isFalse);
      expect(inView, isNotEmpty);
      // Those that can be seen, and not what is under the map and the hours.
      final top = size.width > 640
          ? 0.0
          : tester.getBottomLeft(find.byType(DayFlightControls)).dy;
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

  testWidgets(
    'the map can be hidden from anywhere in the list and brought back, '
    'and stays hidden for the next day',
    (tester) async {
      await pump(tester, () => busy);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pumpAndSettle();
      final hide = find.bySemanticsLabel('Hide map');
      final row = tester.state(rowOf('tram-2'));
      expect(tester.getSize(hide), const Size.square(kMinInteractiveDimension));
      await tester.tap(hide);
      await tester.pumpAndSettle();
      expect(find.byType(DayMap), findsNothing);
      expect(tester.state(rowOf('tram-2')), same(row));
      verify(
        () =>
            mocks.settingsDb.saveSettingsItem(dayMapShownSettingsKey, 'false'),
      ).called(1);

      await tester.pumpWidget(const SizedBox());
      when(
        () => mocks.settingsDb.itemByKey(dayMapShownSettingsKey),
      ).thenAnswer((_) async => 'false');
      asked.clear();
      await pump(tester, () => busy);
      expect(find.byType(DayMap), findsNothing);
      expect(asked, isEmpty);
      // It would speak of a map that is not there.
      expect(find.textContaining('No position saved'), findsNothing);
      await tester.tap(find.text('Show map'));
      await tester.pumpAndSettle();
      expect(find.byType(DayMap), findsOneWidget);
      expect(find.text('Show map'), findsNothing);
      expect(asked, isNotEmpty);
    },
  );

  group('an entry that was picked', () {
    const wide = Size(900, 600);
    const phone = Size(390, 640);
    final messages = AppLocalizationsEn();
    Finder pickedRow(String id) => find.descendant(
      of: rowOf(id),
      matching: find.byWidgetPredicate(
        (it) =>
            it is Material &&
            it.type == MaterialType.canvas &&
            [
              dsTokensLight,
              dsTokensDark,
            ].any((tokens) => it.color == tokens.colors.surface.selected),
      ),
    );
    DayMapCamera camera(WidgetTester tester) => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((it) => it.painter)
        .whereType<DayMapPainter>()
        .first
        .camera;

    /// Clicks on the dot of [place] on the large map.
    Future<void> clickDot(WidgetTester tester, (double, double) place) async {
      final map = find.byType(DayMap).first;
      await tester.tapAt(
        tester.getTopLeft(map) +
            MapGround.toScreen(
              worldPoint(place.$1, place.$2),
              tester.getSize(map),
              camera(tester).view,
            ),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
    }

    /// One place each, and more rows between them than are built at once, of many
    /// heights.
    final spread = [
      DayLogEntry(logAudio('gate', logAt(8), place: brandenburgGate)),
      for (var i = 0; i < 30; i++)
        DayLogEntry(
          logNote('note-$i', logAt(13, i), 'Note $i. ' * (i > 9 ? 30 : 1)),
        ),
      DayLogEntry(logAudio('alex', logAt(14), place: alexanderplatz)),
      for (var i = 0; i < 20; i++)
        DayLogEntry(logNote('later-$i', logAt(19, i), 'Later number $i.')),
    ];

    for (final (name, size) in [('phone', phone), ('desktop', wide)]) {
      testWidgets('on the map comes to the top of the list, however far away, '
          'on a $name', (tester) async {
        await pump(tester, () => spread, size: size);
        expect(rowOf('alex'), findsNothing);
        await clickDot(tester, alexanderplatz);
        final top = size == wide
            ? 0.0
            : tester.getBottomLeft(find.byType(DayFlightControls)).dy +
                  dsTokensLight.spacing.step3;
        expect(tester.getTopLeft(pickedRow('alex')).dy, closeTo(top, 2));
        expect(pickedRow('note-29'), findsNothing);
        expect(
          (focus(tester).selected, focus(tester).current),
          (
            'alex',
            'alex',
          ),
        );
        // And back up again.
        await tester.tap(wholeDay(tester));
        await tester.pumpAndSettle();
        expect(focus(tester).selected, isNull);
        expect(focus(tester).isWhole, isTrue);
        await clickDot(tester, alexanderplatz);
        for (final id in ['note-29', 'gate', 'later-0', 'note-15']) {
          tester
              .widget<DayFlightControls>(find.byType(DayFlightControls))
              .onPick(spread.firstWhere((it) => it.id == id));
          await tester.pumpAndSettle();
          expect(pickedRow(id), findsOneWidget, reason: id);
          expect(
            tester.getTopLeft(pickedRow(id)).dy,
            closeTo(top, 2),
            reason: id,
          );
        }
      });
    }

    testWidgets('is let go of by a scroll, which the map follows again', (
      tester,
    ) async {
      await pump(tester, () => busy, size: wide);
      await tester.tap(find.byTooltip(messages.dailyOsNextMapLater));
      await tester.pumpAndSettle();
      expect(focus(tester).selected, 'song');
      expect(pickedRow('song'), findsOneWidget);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(focus(tester).selected, isNull);
      expect(pickedRow('song'), findsNothing);
      expect(focus(tester).current, isNot('song'));
    });

    testWidgets('can be another one before the list got to the first, and is '
        'none that has just been deleted', (tester) async {
      await pump(tester, () => spread, size: wide);
      void pick(DayLogEntry entry) => tester
          .widget<DayFlightControls>(find.byType(DayFlightControls))
          .onPick(entry);
      DayLogEntry named(String id) => spread.firstWhere((it) => it.id == id);
      pick(named('later-19'));
      pick(named('note-15'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(pickedRow('note-15')).dy, closeTo(0, 2));

      pick(DayLogEntry(logNote('deleted', logAt(12), '')));
      await tester.pumpAndSettle();
      expect(focus(tester).selected, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('steps lead through the day to its end, with those that have '
        'no place', (tester) async {
      await pump(tester, () => busy);
      final seen = [focus(tester).current];
      final later = find.byTooltip(messages.dailyOsNextMapLater);
      for (var i = 1; i < busy.length; i++) {
        await tester.tap(later);
        await tester.pumpAndSettle();
        seen.add(focus(tester).current);
        expect(pickedRow(seen.last!).hitTestable(), findsOneWidget);
      }
      expect(seen, [for (final it in busy) it.id]);
      await tester.tap(later, warnIfMissed: false);
      expect(focus(tester).current, 'tram-5');
    });

    testWidgets('leads to its page, also once the map was moved', (
      tester,
    ) async {
      for (final size in [phone, wide]) {
        went.clear();
        await pump(tester, () => spread, size: size);
        final map = find.byType(DayMap).first;
        final before = camera(tester).view;
        await tester.dragFrom(
          tester.getCenter(map),
          const Offset(-50, 0),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(focus(tester).isHeld, isTrue);
        expect(camera(tester).view, isNot(before));
        await clickDot(tester, alexanderplatz);
        await tester.tap(find.byTooltip(messages.dailyOsNextMapOpenEntry));
        expect(went, ['/journal/alex']);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('without its place, or without itself, is gone from map, hours '
        'and list at once', (tester) async {
      var day = busy.sublist(0, 4);
      await pump(tester, () => day, size: wide);
      Future<void> become(List<DayLogEntry> next) async {
        day = next;
        ProviderScope.containerOf(
          tester.element(find.byType(DayLogView)),
        ).invalidate(dayLogProvider);
        await tester.pumpAndSettle();
      }

      List<String> stops() => [
        for (final it
            in tester
                .widgetList<CustomPaint>(find.byType(CustomPaint))
                .map((it) => it.painter)
                .whereType<DayMapPainter>()
                .first
                .stops)
          it.id,
      ];
      await clickDot(tester, alexanderplatz);
      expect(stops(), ['cook', 'song', 'tram-0']);
      expect(focus(tester).selected, 'tram-0');

      // Its place was removed: it stays in the list and on the hours.
      final placeless = DayLogEntry(logAudio('tram-0', logAt(13)));
      await become([...busy.sublist(0, 3), placeless]);
      expect(stops(), ['cook', 'song']);
      expect(focus(tester).selected, 'tram-0');
      expect(
        find.byTooltip(messages.dailyOsNextMapRemovePlace),
        findsNothing,
      );
      expect(
        tester
            .widget<DayHourStrip>(find.byType(DayHourStrip))
            .entries
            .last
            .place,
        isNull,
      );

      // Moved to the morning, then deleted.
      final early = DayLogEntry(logAudio('tram-0', logAt(7)));
      await become([early, ...busy.sublist(0, 3)]);
      expect(find.text('7:00 AM'), findsWidgets);
      expect(focus(tester).current, 'tram-0');
      await become(busy.sublist(0, 3));
      expect(focus(tester).selected, isNull);
      expect(focus(tester).current, isNot('tram-0'));
      // The last place gone, there is nothing for a map to show.
      await become([busy[2]]);
      expect(find.byType(DayMap), findsNothing);
      expect(find.byType(DayHourStrip), findsOneWidget);
    });

    testWidgets('a map moved by hand stays while the day is read again, and is '
        'let go of for another day', (tester) async {
      await pump(tester, () => [...busy], size: wide);
      await tester.dragFrom(
        tester.getCenter(find.byType(DayMap).first),
        const Offset(-50, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      final moved = camera(tester).view;
      ProviderScope.containerOf(
        tester.element(find.byType(DayLogView)),
      ).invalidate(dayLogProvider);
      await tester.pumpAndSettle();
      expect(camera(tester).view, moved);
      expect(wholeDay(tester), findsOneWidget);
      await pump(
        tester,
        () => busy,
        size: wide,
        date: logDay.add(const Duration(days: 1)),
      );
      expect(focus(tester).isHeld, isFalse);
      expect(camera(tester).view, isNot(moved));
    });
  });

  testWidgets(
    'the hours are there without a map, and in a low window without a '
    'map in the corner',
    (tester) async {
      await pump(tester, () => busy, size: const Size(900, 600));
      expect(find.byType(DayMap), findsNWidgets(2));
      expect(find.byType(DayFlightEntry), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await pump(tester, () => busy, size: const Size(900, 400));
      expect(find.byType(DayMap), findsOneWidget);
      expect(find.byType(DayFlightEntry), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await pump(tester, () => [busy[2]]);
      expect(find.byType(DayMap), findsNothing);
      expect(find.byType(DayHourStrip), findsOneWidget);
    },
  );

  testWidgets('a day without a place offers no map', (tester) async {
    when(
      () => mocks.settingsDb.itemByKey(dayMapShownSettingsKey),
    ).thenAnswer((_) async => 'false');
    await pump(
      tester,
      () => [DayLogEntry(logNote('ramp', logAt(11), 'Ask about the ramp.'))],
    );
    expect(find.text('Show map'), findsNothing);
  });

  testWidgets('has the photos in it, and tracked time in the colour of its '
      'category', (tester) async {
    final cache = MockEntitiesCacheService();
    getIt.registerSingleton<EntitiesCacheService>(cache);
    when(() => cache.getCategoryById('choir')).thenReturn(
      CategoryTestUtils.createTestCategory(id: 'choir', color: '#FF8800'),
    );
    final there = logPhoto('there', logAt(9));
    createImageFile(there);
    await pump(
      tester,
      () => [
        DayLogEntry(logTime('sing', logAt(8), minutes: 90, category: 'choir')),
        DayLogEntry(there),
        DayLogEntry(logPhoto('lost', logAt(10))),
      ],
      size: const Size(390, 1200),
    );
    expect(titles(tester), ['Time recording', 'Photo', 'Photo']);
    expect(find.byType(ThumbHashBackedImage), findsOneWidget);
    // Along the time and the photo taken during it, not the later one.
    expect(
      find.byWidgetPredicate(
        (it) => it is ColoredBox && it.color == const Color(0xFFFF8800),
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('a row taller than the screen is in view once it fills half of '
      'it', (tester) async {
    final view = logPhoto('talk', logAt(9), place: brandenburgGate);
    createImageFile(view);
    await pump(
      tester,
      () => [
        DayLogEntry(view),
        DayLogEntry(logAudio('song', logAt(10), place: alexanderplatz)),
      ],
      size: const Size(900, 260),
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(rowOf('talk')).height,
      greaterThan(260),
    );
    expect(focus(tester).inView, {'talk'});
  });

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
