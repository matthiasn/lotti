import 'dart:async';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/day_log_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_map_precise_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_map_shown_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_activity_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_flight.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map_camera.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/video_thumbnail.dart';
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

import '../../../../classes/listen_fixtures.dart';
import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fake_video.dart';
import '../../../../helpers/journal_image_fixtures.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../categories/test_utils.dart';
import '../../day_log_fixtures.dart';

/// Not that of the chips.
final Finder listScroller = find
    .descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    )
    .first;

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
      switch (row.child) {
        final Text title => title.data!,
        // A photo of the index, with what it shows beside it.
        final child =>
          (((child as Row).children.last as Expanded).child as Text).data!,
      },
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
    expect(find.textContaining('No location saved'), findsOneWidget);
  });

  testWidgets(
    'a row leads to its entry, also that of time tracked for a task',
    (
      tester,
    ) async {
      await pump(tester, () => busy, size: const Size(390, 3000));
      await tester.tap(find.text('Plan the menu'));
      await tester.tap(find.text('Note'));
      expect(went, ['/journal/cook', '/journal/ramp']);
    },
  );

  testWidgets('a header taller than the screen leaves the map below it, with '
      'nothing in view', (tester) async {
    await pump(tester, () => busy, header: const SizedBox(height: 900));
    expect(tester.takeException(), isNull);

    await tester.drag(listScroller, const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<DayMap>(find.byType(DayMap, skipOffstage: false))
          .focus
          .value!
          .inView,
      isEmpty,
    );
  });

  testWidgets('names a task in full, however long its name is', (tester) async {
    const long =
        'Plan the menu for the whole colony, with a second sitting for '
        'everyone who comes back late from the ice shelf, and a third';
    await pump(
      tester,
      () => [
        DayLogEntry(
          logTime('cook', logAt(8), minutes: 95),
          task: menu.copyWith(data: menu.data.copyWith(title: long)),
        ),
      ],
    );
    final name = tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(long), matching: find.byType(RichText)),
    );
    expect(name.didExceedMaxLines, isFalse);
    expect(
      name.size.height,
      greaterThan(
        name.getFullHeightForCaret(const TextPosition(offset: 0)) * 2,
      ),
    );
  });

  testWidgets('has the songs of a sitting in one row, which unfolds them, '
      'each leading to its page', (tester) async {
    final sitting = DayLogEntry.listening([
      for (var i = 0; i < 5; i++)
        listenEntry(
          id: 'song-$i',
          at: logAt(9, 4 * i),
          data: iceSong.copyWith(title: 'Song $i'),
        ),
      listenEntry(id: 'talk', at: logAt(9, 30), data: fishEpisode),
    ]);
    await pump(
      tester,
      () => [busy[0], sitting],
      size: const Size(390, 3000),
    );

    expect(find.text('5 songs · 1 episode'), findsOneWidget);
    expect(find.text('Music 6'), findsOneWidget);
    // A song has no place that could be missing.
    expect(find.byType(DayMap), findsOneWidget);
    expect(find.textContaining('No location saved'), findsNothing);
    await tester.tap(find.text('5 songs · 1 episode'));
    expect(went, isEmpty);

    expect(find.text('Song 4'), findsNothing);
    await tester.tap(find.text('Show more'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Song 4'));
    await tester.tap(find.text('Where the herring went'));
    expect(went, ['/journal/song-4', '/journal/talk']);
  });

  testWidgets('a song on its own leads to its page', (tester) async {
    await pump(
      tester,
      () => [
        DayLogEntry.listening([listenEntry(at: logAt(9))]),
      ],
      size: const Size(390, 3000),
    );
    await tester.tap(find.text('1 song'));
    expect(went, ['/journal/listen-1']);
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
    await tester.ensureVisible(find.text('Notes 1'));
    await tester.tap(find.text('Notes 1'));
    await tester.pumpAndSettle();
    expect(titles(tester), ['Plan the menu', 'Note']);
    // A day without a place needs no map, nor a word about it.
    await tester.tap(find.text('Time 1h 35m'));
    await tester.pumpAndSettle();
    expect(titles(tester), ['Note']);
    expect(find.byType(DayMap), findsNothing);
    expect(find.textContaining('No location saved'), findsNothing);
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
        size.width > 640 ? inExclusiveRange(550, 600) : greaterThan(300),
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
          ? tester.getTopLeft(find.byType(CustomScrollView)).dy
          : tester.getBottomLeft(find.byType(DayFlightControls)).dy;
      for (var i = 0; i < 6; i++) {
        final row = rowOf('tram-$i');
        final place = tester.any(row) ? tester.getRect(row) : Rect.zero;
        // Where the list fades it may be either.
        if ((place.center.dy - top).abs() < 40) continue;
        expect(
          inView.contains('tram-$i'),
          place.center.dy > top && place.center.dy < size.height,
          reason: 'tram-$i at $place',
        );
      }

      // The list stays where it is, until it is scrolled on.
      final position = tester.state<ScrollableState>(listScroller).position;
      final offset = position.pixels;
      await tester.tap(wholeDay(tester));
      await tester.pumpAndSettle();
      expect(focus(tester).isWhole, isTrue);
      expect(position.pixels, offset);
      expect(wholeDay(tester), findsNothing);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 40));
      await tester.pumpAndSettle();
      expect(focus(tester).isWhole, isFalse);
    });
  }

  for (final size in const [Size(390, 640), Size(900, 500)]) {
    testWidgets('a kind that was chosen stays to be seen while the list is '
        'scrolled, at $size', (tester) async {
      await pump(
        tester,
        () => busy,
        size: size,
      );
      final kinds = find.widgetWithIcon(DesignSystemChip, LottiIcons.mic);
      Future<void> scroll(double by) async {
        await tester.drag(find.byType(CustomScrollView), Offset(0, by));
        await tester.pumpAndSettle();
      }

      await scroll(-600);
      // Beside the map there is room for them at all times.
      expect(
        kinds.hitTestable(),
        size.width > 640 ? findsOneWidget : findsNothing,
      );
      await scroll(600);
      final before = tester.getTopLeft(kinds);
      await tester.tap(kinds);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(kinds), before);
      await scroll(-200);
      expect(kinds.hitTestable(), findsOneWidget);
    });
  }

  for (final size in const [Size(390, 640), Size(900, 500)]) {
    testWidgets('each entry is the current one in turn while the list is '
        'scrolled, also the last ones, at $size', (tester) async {
      await pump(tester, () => busy, size: size);
      final position = tester.state<ScrollableState>(listScroller).position;
      final seen = <String?>[];
      for (var at = 0.0; at < position.maxScrollExtent; at += 8) {
        position.jumpTo(at);
        await tester.pump();
        await tester.pump();
        if (focus(tester).current case final id when id != seen.lastOrNull) {
          seen.add(id);
        }
      }
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      seen.add(focus(tester).current);
      expect(seen.toSet().toList(), [for (final it in busy) it.id]);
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
      expect(tester.getSize(hide).height, kMinInteractiveDimension);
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
      expect(find.textContaining('No location saved'), findsNothing);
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
      final map = find.byType(DayMap);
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

    /// On a phone at the top, right below the hours. Beside the map all of it can be
    /// seen, below where the list fades, and it only moves for that.
    void expectInView(WidgetTester tester, String id, Size size) {
      final row = tester.getRect(pickedRow(id));
      if (size == wide) {
        final spacing = dsTokensLight.spacing;
        expect(
          row.top,
          greaterThanOrEqualTo(spacing.sectionGap + spacing.step6 - 2),
          reason: id,
        );
        expect(row.bottom, lessThanOrEqualTo(size.height), reason: id);
      } else {
        final hours = tester.getRect(find.byType(DayFlightControls));
        expect(
          row.top,
          closeTo(hours.bottom + dsTokensLight.spacing.step4, 2),
          reason: id,
        );
      }
    }

    for (final (name, size) in [('phone', phone), ('desktop', wide)]) {
      testWidgets('on the map comes into view in the list, however far away, '
          'on a $name', (tester) async {
        await pump(tester, () => spread, size: size);
        expect(rowOf('alex'), findsNothing);
        await clickDot(tester, alexanderplatz);
        expectInView(tester, 'alex', size);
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
          expectInView(tester, id, size);
        }
      });
    }

    testWidgets('is named by the hours while the pointer is on its dot', (
      tester,
    ) async {
      await pump(tester, () => spread, size: wide);
      DayLogEntry? pointed() => tester
          .widget<DayFlightControls>(find.byType(DayFlightControls))
          .pointed;
      final map = tester.getTopLeft(find.byType(DayMap));
      final dot =
          map +
          MapGround.toScreen(
            worldPoint(alexanderplatz.$1, alexanderplatz.$2),
            tester.getSize(find.byType(DayMap)),
            camera(tester).view,
          );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: dot + const Offset(1, 0));
      await mouse.moveTo(dot);
      await tester.pump();
      expect(pointed()?.id, 'alex');
      expect(focus(tester).selected, isNull);
      // Off the map.
      await mouse.moveTo(map - const Offset(40, 0));
      await tester.pump();
      expect(pointed(), isNull);
      await mouse.removePointer();
    });

    testWidgets('is let go of by a scroll, which the map follows again', (
      tester,
    ) async {
      await pump(tester, () => busy, size: wide);
      await tester.tap(find.byTooltip(messages.dailyOsNextMapLater));
      await tester.pumpAndSettle();
      expect(focus(tester).selected, 'cook');
      expect(pickedRow('cook'), findsOneWidget);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(focus(tester).selected, isNull);
      expect(pickedRow('cook'), findsNothing);
      expect(focus(tester).current, isNot('cook'));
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
      expectInView(tester, 'note-15', wide);

      pick(DayLogEntry(logNote('deleted', logAt(12), '')));
      await tester.pumpAndSettle();
      expect(focus(tester).selected, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('steps lead through the day to its end, with those that have '
        'no place', (tester) async {
      await pump(tester, () => busy);
      final seen = <String?>[];
      final later = find.byTooltip(messages.dailyOsNextMapLater);
      for (var i = 0; i < busy.length; i++) {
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
        final map = find.byType(DayMap);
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
        if (size == phone) {
          await tester.tap(
            find.descendant(
              of: rowOf('alex'),
              matching: find.byIcon(LottiIcons.chevronRight),
            ),
          );
          expect(went, ['/journal/alex']);
        } else {
          // From the card on the map, and from the index.
          Finder open(Finder place) => find.descendant(
            of: place,
            matching: find.byTooltip(messages.dailyOsNextMapOpenEntry),
          );
          await tester.tap(open(find.byType(DayFlightEntry)));
          expect(went, ['/journal/alex']);
          // There the button comes with the pointer: a finger in its place picks.
          final button = tester.getCenter(open(rowOf('alex')));
          await tester.tapAt(button);
          await tester.pumpAndSettle();
          expect(went, hasLength(1));
          double shown() => tester
              .widget<Opacity>(
                find
                    .ancestor(
                      of: open(rowOf('alex')),
                      matching: find.byType(Opacity),
                    )
                    .first,
              )
              .opacity;
          expect(shown(), 0);
          final mouse = TestPointer(9, PointerDeviceKind.mouse, 9);
          await tester.sendEventToBinding(mouse.hover(button));
          await tester.pump();
          expect(shown(), 1);
          await tester.sendEventToBinding(mouse.down(button));
          await tester.sendEventToBinding(mouse.up());
          expect(went, ['/journal/alex', '/journal/alex']);
          await tester.sendEventToBinding(mouse.hover(Offset.zero));
          await tester.pump();
          expect(shown(), 0);
          // Or with the keyboard.
          Focus.of(
            tester.element(
              find.descendant(
                of: rowOf('alex'),
                matching: find.byIcon(LottiIcons.openPage),
              ),
            ),
          ).requestFocus();
          await tester.pump();
          expect(shown(), 1);
        }
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('in the index beside the map is shown there where the list is, '
        'and does not leave the day', (tester) async {
      await pump(tester, () => busy, size: wide);
      final scroll = tester.state<ScrollableState>(
        listScroller,
      );
      await tester.tap(find.text('Ask about the ramp.'));
      await tester.pumpAndSettle();
      expect(focus(tester).selected, 'ramp');
      expect(scroll.position.pixels, 0);
      expect(went, isEmpty);
      expect(
        tester.widget<DayFlightEntry>(find.byType(DayFlightEntry)).entry.id,
        'ramp',
      );
      // The player is on the map only.
      await tester.tap(find.text('The slow one first.'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(DayFlightEntry),
          matching: find.byType(AudioPlayerWidget),
        ),
        findsOneWidget,
      );
      expect(find.byType(AudioPlayerWidget), findsOneWidget);
    });

    testWidgets('left and right go through the day, and escape back to all of '
        'it', (tester) async {
      await pump(tester, () => busy, size: wide);
      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      await press(LogicalKeyboardKey.arrowRight);
      await press(LogicalKeyboardKey.arrowRight);
      expect(focus(tester).selected, 'song');
      await press(LogicalKeyboardKey.arrowLeft);
      expect(focus(tester).selected, 'cook');
      // There is none before the first.
      await press(LogicalKeyboardKey.arrowLeft);
      expect(focus(tester).selected, 'cook');
      await press(LogicalKeyboardKey.escape);
      expect(focus(tester).selected, isNull);
      expect(focus(tester).isWhole, isTrue);
    });

    testWidgets('on a phone has the menu of its place, and keeps its height', (
      tester,
    ) async {
      await pump(tester, () => busy);
      final before = tester.getSize(rowOf('cook')).height;
      expect(find.byType(DayLogPlaceMenu), findsNothing);
      await tester.tap(find.byTooltip(messages.dailyOsNextMapLater));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: pickedRow('cook'),
          matching: find.byType(DayLogPlaceMenu),
        ),
        findsOneWidget,
      );
      expect(tester.getSize(rowOf('cook')).height, before);
      // One without a place has nothing to remove.
      await tester.tap(find.byTooltip(messages.dailyOsNextMapLater));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(messages.dailyOsNextMapLater));
      await tester.pumpAndSettle();
      expect(focus(tester).current, 'ramp');
      expect(find.byType(DayLogPlaceMenu), findsNothing);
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
        tester.getCenter(find.byType(DayMap)),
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

  testWidgets('there is one map, and without one the hours are still there', (
    tester,
  ) async {
    await pump(tester, () => busy, size: const Size(900, 600));
    expect(find.byType(DayMap), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await pump(tester, () => [busy[2]]);
    expect(find.byType(DayMap), findsNothing);
    expect(find.byType(DayHourStrip), findsOneWidget);
  });

  group('a rough place on a day with a precise one', () {
    final day = [
      DayLogEntry(
        logAudio('gate', logAt(9), place: brandenburgGate, accuracy: 8),
      ),
      // The town, looked up from the IP address.
      DayLogEntry(
        logAudio('town', logAt(10), place: timesSquare, accuracy: 50000),
      ),
      DayLogEntry(
        logPhoto('photo', logAt(11), place: alexanderplatz),
      ),
    ];
    List<String> onMap(WidgetTester tester) => [
      for (final entry in tester.widget<DayMap>(find.byType(DayMap)).entries)
        if (entry.place != null) entry.id,
    ];
    const rough = 'Only a rough location saved';

    testWidgets('is off the map, and the entry stays and says why', (
      tester,
    ) async {
      await pump(tester, () => day, size: const Size(390, 1600));
      expect(onMap(tester), ['gate', 'photo']);
      expect(rowOf('town'), findsOneWidget);
      expect(find.text(rough), findsOneWidget);
      expect(find.text('No location saved'), findsNothing);
    });

    testWidgets('has its card at the foot, and can still be removed', (
      tester,
    ) async {
      await pump(tester, () => day, size: const Size(900, 600));
      await tester.tap(rowOf('town'));
      await tester.pumpAndSettle();
      final card = find.byType(DayFlightEntry);
      expect(tester.widget<DayFlightEntry>(card).entry.id, 'town');
      expect(
        find.descendant(of: card, matching: find.text(rough)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.byType(DayLogPlaceMenu)),
        findsOneWidget,
      );
    });

    testWidgets('is on the map again once the setting is off', (tester) async {
      when(
        () => mocks.settingsDb.itemByKey(dayMapPreciseSettingsKey),
      ).thenAnswer((_) async => 'false');
      await pump(tester, () => day, size: const Size(390, 1600));
      expect(onMap(tester), ['gate', 'town', 'photo']);
      expect(find.text(rough), findsNothing);

      // It is on while the app runs.
      await ProviderScope.containerOf(
        tester.element(find.byType(DayLogView)),
      ).read(dayMapPreciseProvider.notifier).toggle();
      await tester.pumpAndSettle();
      expect(onMap(tester), ['gate', 'photo']);
    });

    testWidgets('stays off the map when only its kind is shown', (
      tester,
    ) async {
      await pump(
        tester,
        () => [
          DayLogEntry(
            logTime('walk', logAt(8), minutes: 30, place: alexanderplatz),
          ),
          ...day,
        ],
        size: const Size(390, 1600),
      );
      await tester.tap(find.textContaining('Recordings'));
      await tester.pumpAndSettle();
      expect(onMap(tester), ['gate']);
    });

    testWidgets('says why and can be removed where no map is left', (
      tester,
    ) async {
      final mixed = [
        DayLogEntry(
          logTime(
            'walk',
            logAt(8),
            minutes: 30,
            place: brandenburgGate,
            accuracy: 8,
          ),
        ),
        day[1],
      ];
      await pump(tester, () => mixed, size: const Size(390, 1600));
      await tester.tap(find.textContaining('Recordings'));
      await tester.pumpAndSettle();
      expect(find.byType(DayMap), findsNothing);
      expect(find.text(rough), findsOneWidget);
      expect(
        find.descendant(
          of: rowOf('town'),
          matching: find.byType(DayLogPlaceMenu),
        ),
        findsOneWidget,
      );
    });

    testWidgets('is on the map of a day that has nothing better', (
      tester,
    ) async {
      await pump(tester, () => [day[1]], size: const Size(390, 1600));
      expect(onMap(tester), ['town']);
      expect(find.text(rough), findsNothing);
    });
  });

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

  testWidgets(
    'beside the map a photo has its caption, or only itself, and what '
    'was recorded during a task its own words',
    (tester) async {
      final seen = logPhoto('seen', logAt(9), place: brandenburgGate);
      createImageFile(seen);
      createImageFile(logPhoto('told', logAt(9, 30)));
      await pump(
        tester,
        () => [
          DayLogEntry(
            logTime('cook', logAt(8), minutes: 95, place: brandenburgGate),
            task: menu,
          ),
          DayLogEntry(
            logAudio(
              'song',
              logAt(8, 30),
              place: brandenburgGate,
              words: 'Twice the herrings.',
            ),
            task: menu,
          ),
          DayLogEntry(seen),
          DayLogEntry(
            logPhoto('told', logAt(9, 30), place: brandenburgGate).copyWith(
              entryText: const EntryText(plainText: 'The colony lines up.'),
            ),
          ),
          // Its file is yet to be synced.
          DayLogEntry(logPhoto('lost', logAt(10), place: brandenburgGate)),
          DayLogEntry(
            logAudio('late', logAt(12), place: alexanderplatz, words: 'More.'),
            task: menu,
          ),
        ],
        size: const Size(900, 700),
      );
      Finder within(String id, Finder it) =>
          find.descendant(of: rowOf(id), matching: it);
      expect(within('cook', find.text('Plan the menu')), findsOneWidget);
      expect(within('song', find.text('Twice the herrings.')), findsOneWidget);
      expect(within('song', find.text('Plan the menu')), findsNothing);
      expect(within('seen', find.byType(ThumbHashBackedImage)), findsOneWidget);
      expect(within('seen', find.text('Photo')), findsOneWidget);
      expect(within('told', find.text('The colony lines up.')), findsOneWidget);
      expect(within('lost', find.text('Photo')), findsOneWidget);
      // Not during it.
      expect(within('late', find.text('Plan the menu')), findsOneWidget);
      // The card on the map has the words.
      expect(within('late', find.text('More.')), findsNothing);
    },
  );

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
      size: const Size(390, 220),
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(rowOf('talk')).height,
      greaterThan(220),
    );
    expect(focus(tester).inView, {'talk'});
  });

  testWidgets('shows a video as wide as its row, and counts it by its kind', (
    tester,
  ) async {
    final video = testVideo('fjord').copyWith(meta: logMeta('fjord', logAt(9)));
    putVideoFile(video);
    await pump(
      tester,
      () => [
        DayLogEntry(logNote('ramp', logAt(8), 'Ask about the ramp.')),
        DayLogEntry(video),
      ],
      size: const Size(390, 1200),
    );

    final picture = tester.getSize(find.byType(VideoThumbnail));
    expect(picture.width, greaterThan(300));
    expect(picture.width / picture.height, closeTo(16 / 9, 0.01));
    expect(find.text('Videos 1'), findsOneWidget);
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
    // And to another entry.
    await tester.tap(find.byTooltip('Earlier entry'));
    await tester.pump();
    await tester.pump();
    expect(focus(tester).selected, isNotNull);
    final position = tester.state<ScrollableState>(listScroller).position;
    final offset = position.pixels;
    await tester.pumpAndSettle();
    expect(position.pixels, offset);
  });

  testWidgets('stays as it is while the day is read again', (tester) async {
    var log = Completer<List<DayLogEntry>>()..complete(busy);
    await pump(tester, () => log.future);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DayLogView)),
    );
    final scroll = tester.state<ScrollableState>(listScroller);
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
