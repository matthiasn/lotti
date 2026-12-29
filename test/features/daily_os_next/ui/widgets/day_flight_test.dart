import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/day_log_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_flight.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/speech/ui/widgets/audio_player.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart' as nav_service;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../classes/listen_fixtures.dart';
import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/journal_image_fixtures.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../categories/test_utils.dart';
import '../../day_log_fixtures.dart';

void main() {
  final day = [
    DayLogEntry(
      logTime(
        'sing',
        logAt(8),
        minutes: 90,
        place: brandenburgGate,
        category: 'choir',
      ),
    ),
    DayLogEntry(logNote('note', logAt(12), 'Nowhere')),
    DayLogEntry(logPhoto('alex', logAt(16), place: alexanderplatz)),
  ];
  late List<String> picked;
  late Directory documents;

  setUp(() async {
    picked = [];
    documents = Directory.systemTemp.createTempSync('day_flight_');
    await setUpTestGetIt(
      additionalSetup: () => getIt.registerSingleton<Directory>(documents),
    );
  });
  tearDown(() async {
    await tearDownTestGetIt();
    documents.deleteSync(recursive: true);
  });

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    MockJournalRepository? repository,
    List<DayLogEntry>? log,
    bool isStill = false,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: Center(child: SizedBox(width: 360, child: child)),
        ),
        mediaQueryData: MediaQueryData(
          size: const Size(800, 600),
          disableAnimations: isStill,
        ),
        overrides: [
          if (repository != null)
            journalRepositoryProvider.overrideWithValue(repository),
          dayLogProvider.overrideWith((ref, _) => log ?? day),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  DayFlightControls controls(String? current, [List<DayLogEntry>? entries]) =>
      DayFlightControls(
        entries: entries ?? day,
        current: current,
        onPick: (entry) => picked.add(entry.id),
      );

  test('the hours are a working day, and more where there was more', () {
    expect(dayStripHours(day), (from: 8, to: 20));
    expect(
      dayStripHours([
        DayLogEntry(logNote('early', logAt(5, 40), '')),
        DayLogEntry(logTime('late', logAt(20, 30), minutes: 45)),
      ]),
      (from: 5, to: 22),
    );
    // Past midnight is another day.
    expect(
      dayStripHours([DayLogEntry(logTime('n', logAt(23), minutes: 300))]),
      (from: 8, to: 24),
    );
  });

  group('DayFlightControls', () {
    testWidgets('step from entry to entry, also to one without a place', (
      tester,
    ) async {
      await pump(tester, controls('note'));
      await tester.tap(find.byTooltip('Earlier entry'));
      await tester.tap(find.byTooltip('Later entry'));
      expect(picked, ['sing', 'alex']);
    });

    testWidgets('end with the day', (tester) async {
      for (final (current, dead, alive) in [
        ('sing', 'Earlier entry', 'Later entry'),
        ('alex', 'Later entry', 'Earlier entry'),
      ]) {
        picked.clear();
        await pump(tester, controls(current));
        await tester.tap(find.byTooltip(dead), warnIfMissed: false);
        expect(picked, isEmpty, reason: current);
        await tester.tap(find.byTooltip(alive));
        expect(picked, ['note'], reason: current);
      }
    });

    testWidgets('go nowhere on a day of one entry, and to the first before one '
        'is picked', (tester) async {
      await pump(tester, controls('note', [day[1]]));
      await tester.tap(find.byTooltip('Earlier entry'), warnIfMissed: false);
      await tester.tap(find.byTooltip('Later entry'), warnIfMissed: false);
      expect(picked, isEmpty);
      await pump(tester, controls(null));
      await tester.tap(find.byTooltip('Earlier entry'), warnIfMissed: false);
      expect(picked, isEmpty);
      await tester.tap(find.byTooltip('Later entry'));
      expect(picked, ['sing']);
    });

    testWidgets('go on from where the whole day was asked for', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(
        tester,
        DayFlightControls(
          entries: day,
          current: null,
          last: 'note',
          onPick: (it) => picked.add(it.id),
        ),
      );
      await tester.tap(find.byTooltip('Later entry'));
      await tester.tap(find.byTooltip('Earlier entry'));
      expect(picked, ['alex', 'sing']);
      expect(
        tester.getSemantics(find.byType(DayHourStrip)),
        isSemantics(
          value: 'Whole day',
          increasedValue: '4:00 PM, Photo',
          decreasedValue: '8:00 AM, Time recording',
        ),
      );
      final DayHourStripPainter(:ring, :last, :marks) =
          tester
                  .widget<CustomPaint>(
                    find.descendant(
                      of: find.byType(DayHourStrip),
                      matching: find.byType(CustomPaint),
                    ),
                  )
                  .painter!
              as DayHourStripPainter;
      expect(ring, isNull);
      // A thin one there.
      expect(last, marks[1].at);
      handle.dispose();
    });
  });

  group('DayHourStrip', () {
    Finder strip() => find.byType(DayHourStrip);

    /// Where an hour is: 8 at the start of the line, 20 at its end.
    Offset at(WidgetTester tester, double hour) {
      final Rect(:left, :width, :top) = tester.getRect(strip());
      final style = tester
          .element(strip())
          .designTokens
          .typography
          .styles
          .others
          .caption;
      // Which one is the widest depends on the font, and another file of the same run may
      // have loaded a real one.
      var edge = 0.0;
      for (var hour = 8; hour <= 20; hour++) {
        final words = TextPainter(
          text: TextSpan(
            text: '${(hour + 11) % 12 + 1} ${hour < 12 ? 'AM' : 'PM'}',
            style: style.copyWith(fontFeatures: dayFigures),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        edge = math.max(edge, words.width / 2);
        words.dispose();
      }
      return Offset(
        left + edge + (hour - 8) / 12 * (width - 2 * edge),
        top + TapTargets.minimum / 2,
      );
    }

    testWidgets(
      'a tap picks the entry nearest to it, a drag each it comes to',
      (
        tester,
      ) async {
        await pump(tester, controls('sing'));
        await tester.tapAt(at(tester, 14.5));
        expect(picked, ['alex']);
        await tester.tapAt(at(tester, 13));
        expect(picked, ['alex', 'note']);
        // Also the one it is at, from where the map was moved to.
        await tester.tapAt(at(tester, 8.5));
        expect(picked, ['alex', 'note', 'sing']);
        picked.clear();
        final finger = await tester.startGesture(at(tester, 9));
        for (final hour in [10.5, 11.0, 13.0, 15.0]) {
          await finger.moveTo(at(tester, hour));
        }
        await finger.up();
        expect(picked.toSet(), {'note', 'alex'});
        expect(picked.last, 'alex');
      },
    );

    testWidgets('says which entry it is at, and steps for a screen reader', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, controls('note'));
      expect(
        tester.getSemantics(strip()),
        isSemantics(
          label: 'Hours of the day',
          value: '12:00 PM, Nowhere · No location saved',
          increasedValue: '4:00 PM, Photo',
          decreasedValue: '8:00 AM, Time recording',
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      await pump(tester, controls(null));
      expect(
        tester.getSemantics(strip()),
        isSemantics(
          value: 'Whole day',
          increasedValue: '8:00 AM, Time recording',
        ),
      );
      handle.dispose();
    });

    DayHourStripPainter painter(WidgetTester tester) =>
        tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: strip(),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as DayHourStripPainter;

    testWidgets('says what is under the pointer before it is picked', (
      tester,
    ) async {
      await pump(tester, controls('sing'));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      expect(painter(tester).hint, isNull);
      await mouse.moveTo(at(tester, 12.3));
      await tester.pump();
      expect(
        painter(tester).hint!.words,
        '12:00 PM, Nowhere · No location saved',
      );
      expect(picked, isEmpty);
      expect(
        find.descendant(of: strip(), matching: find.byType(CustomPaint)),
        paints..something(
          (method, arguments) =>
              method == #drawCircle &&
              (arguments[0] as Offset).dx == painter(tester).hint!.at &&
              arguments[1] == 8.0,
        ),
      );
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(painter(tester).hint, isNull);
      await mouse.removePointer();
    });

    testWidgets('says where a finger is that is drawn along it', (
      tester,
    ) async {
      await pump(tester, controls('sing'));
      final finger = await tester.startGesture(at(tester, 8.5));
      await finger.moveTo(at(tester, 11));
      await finger.moveTo(at(tester, 15));
      await tester.pump();
      expect(painter(tester).hint!.words, '4:00 PM, Photo');
      expect(picked.last, 'alex');
      await finger.up();
      await tester.pump();
      expect(painter(tester).hint, isNull);
    });

    test('dots that are too near each other are moved apart, as little as can '
        'be and in order', () {
      expect(spreadApart([10, 50, 90], 12, 0, 100), [10, 50, 90]);
      expect(spreadApart([48, 50, 52], 12, 0, 100), [38, 50, 62]);
      // Never past the ends, and closer where there is no room.
      expect(spreadApart([0, 1], 12, 0, 100), [0, 12]);
      expect(spreadApart([99, 100], 12, 0, 100), [88, 100]);
      expect(spreadApart([5, 5, 5], 12, 0, 10), [0, 5, 10]);
    });

    testWidgets('a stay never runs into the dot of the next place', (
      tester,
    ) async {
      final near = [
        DayLogEntry(
          logTime('sing', logAt(8), minutes: 60, place: brandenburgGate),
        ),
        DayLogEntry(logAudio('song', logAt(9), place: brandenburgGate)),
        DayLogEntry(logPhoto('alex', logAt(9, 5), place: alexanderplatz)),
      ];
      await pump(tester, controls(null, near));
      final DayHourStripPainter(:stays, :marks) = painter(tester);
      expect(stays.first.to, greaterThan(stays.first.from));
      expect(stays[1].to, lessThan(marks.last.at));
    });

    testWidgets('a stay goes on to the next entry at the same dot, though it '
        'was measured a little off', (tester) async {
      Future<double> stayedUntil((num, num) next) async {
        await tester.pumpWidget(const SizedBox());
        await pump(
          tester,
          controls(null, [
            DayLogEntry(logPhoto('one', logAt(9), place: alexanderplatz)),
            DayLogEntry(logPhoto('two', logAt(12), place: next)),
          ]),
        );
        final DayHourStripPainter(:stays, :marks) = painter(tester);
        return marks.last.at - stays.first.to;
      }

      expect(await stayedUntil((52.52195, 13.41322)), 0);
      expect(await stayedUntil(brandenburgGate), greaterThan(0));
    });

    testWidgets('has fewer hours where the text is large', (tester) async {
      Future<int> labels(double scale) async {
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            Scaffold(
              body: Center(child: SizedBox(width: 360, child: controls(null))),
            ),
            mediaQueryData: MediaQueryData(
              size: const Size(800, 600),
              textScaler: TextScaler.linear(scale),
            ),
          ),
        );
        var count = 0;
        expect(
          find.descendant(of: strip(), matching: find.byType(CustomPaint)),
          paints..everything((method, _) {
            if (method == #drawParagraph) count++;
            return true;
          }),
        );
        return count;
      }

      expect(await labels(1), greaterThan(await labels(5)));
      expect(await labels(5), 2);
    });

    testWidgets('shows that it has the keyboard', (tester) async {
      await pump(tester, controls('note'));
      final canvas = find.descendant(
        of: strip(),
        matching: find.byType(CustomPaint),
      );
      final teal = tester
          .element(strip())
          .designTokens
          .colors
          .interactive
          .enabled;
      expect(
        canvas,
        isNot(
          paints
            ..line()
            ..rrect(color: teal),
        ),
      );
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      Focus.of(tester.element(canvas)).requestFocus();
      await tester.pumpAndSettle();
      expect(
        canvas,
        paints
          ..line()
          ..rrect(color: teal),
      );
    });

    testWidgets('has a dot for each entry, hollow without a place, a ring, and '
        'a line under them for tracked time in the colour of its category', (
      tester,
    ) async {
      final cache = MockEntitiesCacheService();
      getIt.registerSingleton<EntitiesCacheService>(cache);
      const orange = Color(0xFFFF8800);
      when(() => cache.getCategoryById('choir')).thenReturn(
        CategoryTestUtils.createTestCategory(id: 'choir', color: '#FF8800'),
      );
      await pump(tester, controls('sing'));
      final canvas = find.descendant(
        of: strip(),
        matching: find.byType(CustomPaint),
      );
      final origin = tester.getTopLeft(strip());
      final tokens = tester.element(strip()).designTokens;
      final muted = tokens.colors.text.mediumEmphasis;
      final teal = tokens.colors.interactive.enabled;
      final gap = tokens.colors.background.level01;
      final start = at(tester, 8) - origin;
      final end = at(tester, 9.5) - origin;
      PaintPatternPredicate isLine(Offset from, Offset to, Color color) =>
          (method, arguments) =>
              method == #drawLine &&
              ((arguments[0] as Offset) - from).distance < 0.01 &&
              ((arguments[1] as Offset) - to).distance < 0.01 &&
              (arguments[2] as Paint).color.toARGB32() == color.toARGB32();
      expect(
        canvas,
        paints
          // The stay, as long as the time that was tracked there.
          ..path(
            includes: [
              start + const Offset(1, 0),
              end - const Offset(1, 0),
            ],
            excludes: [end + const Offset(1, 0)],
            color: tokens.colors.text.lowEmphasis,
          )
          ..something(
            isLine(
              Offset(start.dx, start.dy + 16),
              Offset(end.dx, start.dy + 16),
              orange,
            ),
          )
          // The note and the photo, and over them the one it is at.
          ..circle(color: gap)
          ..circle(color: muted, style: PaintingStyle.stroke)
          ..circle(color: gap)
          ..circle(color: teal, style: PaintingStyle.fill)
          ..circle(color: gap)
          ..circle(
            x: start.dx,
            color: tokens.colors.text.highEmphasis,
            style: PaintingStyle.fill,
          )
          ..circle(
            x: start.dx,
            color: tokens.colors.text.highEmphasis,
            style: PaintingStyle.stroke,
          ),
      );
      final still = controls('alex');
      await pump(tester, still, isStill: true);
      await tester.pumpWidget(const SizedBox());
      await pump(tester, still, isStill: true);
      expect(
        canvas,
        paints..something((method, arguments) {
          if (method != #drawCircle) return false;
          return arguments[1] == 8.0 &&
              ((arguments[0] as Offset).dx - (at(tester, 16) - origin).dx)
                      .abs() <
                  0.01;
        }),
      );
    });
  });

  group('DayFlightEntry', () {
    late List<String> went;
    late MockJournalRepository repository;
    setUp(() {
      went = [];
      repository = MockJournalRepository();
      nav_service.beamToNamedOverride = went.add;
    });
    tearDown(() => nav_service.beamToNamedOverride = null);

    Future<void> removePlace(WidgetTester tester) async {
      await tester.tap(find.byType(DesignSystemContextMenuButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove location'));
      await tester.pumpAndSettle();
    }

    testWidgets('opens the entry in the logbook, tracked time too', (
      tester,
    ) async {
      final task = TestTaskFactory.create(id: 'choir', title: 'Rehearse');
      final entry = DayLogEntry(day.first.entity, task: task);
      await pump(tester, DayFlightEntry(entry: entry));
      expect(find.text('8:00 AM · 1h 30m'), findsOneWidget);
      await tester.tap(find.byTooltip('Open entry'));
      // The words are to be read.
      await tester.tap(find.text('Rehearse'));
      expect(went, ['/journal/sing']);
    });

    testWidgets('opens it from its photo, too', (tester) async {
      createImageFile(day.last.entity as JournalImage);
      await pump(
        tester,
        SizedBox(height: 300, child: DayFlightEntry(entry: day.last)),
      );
      await tester.tap(find.byType(DayPhoto));
      expect(went, ['/journal/alex']);
    });

    testWidgets('says which of the entries of its place it is, and asks for '
        'another', (tester) async {
      var asked = 0;
      final others = [day.first, day.last];
      await pump(
        tester,
        DayFlightEntry(
          entry: day.last,
          others: others,
          onChoose: () => asked++,
        ),
      );
      await tester.tap(find.text('2 of 2'));
      expect(asked, 1);
      await pump(tester, DayFlightEntry(entry: day.last, others: [day.last]));
      expect(find.text('1 of 1'), findsNothing);
    });

    testWidgets('takes the location off once that is confirmed', (
      tester,
    ) async {
      when(
        () => repository.removeGeolocation('alex'),
      ).thenAnswer((_) async => true);
      await pump(
        tester,
        DayFlightEntry(entry: day.last),
        repository: repository,
      );
      await removePlace(tester);
      expect(find.text('Remove this location?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => repository.removeGeolocation(any()));

      await removePlace(tester);
      await tester.tap(find.text('Remove location'));
      await tester.pumpAndSettle();
      verify(() => repository.removeGeolocation('alex')).called(1);
      expect(find.textContaining('could not be removed'), findsNothing);
    });

    testWidgets('tells the same of a place that is too rough for the map', (
      tester,
    ) async {
      final rough = DayLogEntry(day.last.entity, isTooRough: true);
      await pump(
        tester,
        Consumer(
          builder: (context, ref, child) {
            ref.watch(dayLogProvider(logDay));
            return child!;
          },
          child: DayFlightEntry(entry: rough),
        ),
        repository: repository,
        log: [
          ...day,
          DayLogEntry(logAudio('b', logAt(17), place: alexanderplatz)),
        ],
      );
      expect(find.text('Only a rough location saved'), findsOneWidget);
      await removePlace(tester);
      expect(find.textContaining('1 more entry of this day'), findsOneWidget);
    });

    testWidgets('tells how many others of its place keep theirs', (
      tester,
    ) async {
      for (final (count, words) in [
        (0, 'more entr'),
        (1, '1 more entry of this day was made here and keeps'),
        (2, '2 more entries of this day were made here and keep'),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await pump(
          tester,
          // As the list does.
          Consumer(
            builder: (context, ref, child) {
              ref.watch(dayLogProvider(logDay));
              return child!;
            },
            child: DayFlightEntry(entry: day.last),
          ),
          repository: repository,
          log: [
            ...day,
            for (var i = 0; i < count; i++)
              // Never measured quite the same, yet one dot on the map.
              DayLogEntry(
                logAudio('b$i', logAt(17), place: (52.52195, 13.41322)),
              ),
          ],
        );
        await removePlace(tester);
        expect(
          find.textContaining(words),
          count == 0 ? findsNothing : findsOneWidget,
          reason: '$count',
        );
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('says so when that did not work', (tester) async {
      when(
        () => repository.removeGeolocation('alex'),
      ).thenAnswer((_) async => false);
      await pump(
        tester,
        DayFlightEntry(entry: day.last),
        repository: repository,
      );
      await removePlace(tester);
      await tester.tap(find.text('Remove location'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.text('The location could not be removed — try again'),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('has no location to take off where none was saved', (
      tester,
    ) async {
      await pump(tester, DayFlightEntry(entry: day[1]));
      expect(find.byTooltip('Open entry'), findsOneWidget);
      expect(find.byType(DesignSystemContextMenuButton), findsNothing);
      expect(find.text('No location saved'), findsOneWidget);
    });

    testWidgets('has the player of a recording, and all of its words, which '
        'scroll where they are too long', (tester) async {
      final words = 'So many herrings. ' * 100;
      await pump(
        tester,
        SizedBox(
          height: 240,
          child: DayFlightEntry(
            entry: DayLogEntry(
              logAudio('talk', logAt(9), place: alexanderplatz, words: words),
            ),
          ),
        ),
      );
      expect(find.byType(AudioPlayerWidget), findsOneWidget);
      final text = find.text(words.trim());
      final before = tester.getTopLeft(text).dy;
      await tester.drag(
        find.ancestor(
          of: text,
          matching: find.byType(SingleChildScrollView),
        ),
        const Offset(0, -100),
      );
      await tester.pump();
      expect(tester.getTopLeft(text).dy, lessThan(before - 50));
    });

    testWidgets('has all songs of a sitting, each with its page', (
      tester,
    ) async {
      final went = <String>[];
      nav_service.beamToNamedOverride = went.add;
      addTearDown(() => nav_service.beamToNamedOverride = null);
      await pump(
        tester,
        DayFlightEntry(
          entry: DayLogEntry.listening([
            for (var i = 0; i < 4; i++)
              listenEntry(
                id: 'song-$i',
                at: logAt(9, 4 * i),
                data: iceSong.copyWith(title: 'Song $i'),
              ),
          ]),
        ),
      );
      expect(find.text('4 songs'), findsOneWidget);
      expect(find.text('No location saved'), findsNothing);
      expect(find.byTooltip('Open entry'), findsNothing);
      await tester.tap(find.text('Song 3'));
      expect(went, ['/journal/song-3']);
    });

    testWidgets('opens a song on its own like any entry', (tester) async {
      await pump(
        tester,
        DayFlightEntry(
          entry: DayLogEntry.listening([listenEntry(at: logAt(9))]),
        ),
      );
      expect(find.byTooltip('Open entry'), findsOneWidget);
    });
  });
}
