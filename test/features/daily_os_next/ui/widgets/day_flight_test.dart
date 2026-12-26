import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_flight.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart' as nav_service;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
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

  setUp(() async {
    picked = [];
    await setUpTestGetIt();
  });
  tearDown(tearDownTestGetIt);

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    MockJournalRepository? repository,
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

    testWidgets('go nowhere on a day of one entry, nor before one is known', (
      tester,
    ) async {
      for (final it in [
        controls('note', [day[1]]),
        controls(null),
      ]) {
        await pump(tester, it);
        await tester.tap(find.byTooltip('Earlier entry'), warnIfMissed: false);
        await tester.tap(find.byTooltip('Later entry'), warnIfMissed: false);
      }
      expect(picked, isEmpty);
    });
  });

  group('DayHourStrip', () {
    Finder strip() => find.byType(DayHourStrip);

    /// Where an hour is: 8 at the start of the line, 20 at its end.
    Offset at(WidgetTester tester, double hour) {
      final Rect(:left, :width, :top) = tester.getRect(strip());
      const edge = 10;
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
        // It is there already.
        await tester.tapAt(at(tester, 8.5));
        expect(picked, ['alex', 'note']);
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

    testWidgets('says which entry it is at', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, controls('alex'));
      expect(
        tester.getSemantics(strip()),
        isSemantics(label: 'Hours of the day', value: '4:00 PM, Photo'),
      );
      handle.dispose();
    });

    testWidgets('has a bar for tracked time in the colour of its category, a '
        'dot for each entry, hollow without a place, and a ring', (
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
      final gap = tokens.colors.background.level01;
      final start = at(tester, 8) - origin;
      final end = at(tester, 9.5) - origin;
      expect(
        canvas,
        paints
          ..line()
          ..rrect(
            rrect: RRect.fromLTRBR(
              start.dx,
              start.dy - 4,
              end.dx,
              start.dy + 4,
              const Radius.circular(4),
            ),
            color: orange.withValues(alpha: 0.4),
          )
          ..circle(color: gap)
          ..circle(color: orange, style: PaintingStyle.fill)
          ..circle(color: gap)
          ..circle(color: muted, style: PaintingStyle.stroke)
          ..circle(color: gap)
          ..circle(color: muted, style: PaintingStyle.fill)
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

    testWidgets('opens the entry in the logbook, tracked time too', (
      tester,
    ) async {
      final task = TestTaskFactory.create(id: 'choir', title: 'Rehearse');
      final entry = DayLogEntry(day.first.entity, task: task);
      for (final isInRow in [false, true]) {
        went.clear();
        await pump(tester, DayFlightEntry(entry: entry, isInRow: isInRow));
        expect(find.text('Rehearse'), findsOneWidget);
        expect(find.text('8:00 AM'), findsOneWidget);
        await tester.tap(find.byTooltip('Open entry'));
        expect(went, ['/journal/sing']);
      }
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
      await tester.tap(find.byTooltip('Remove location'));
      await tester.pumpAndSettle();
      expect(find.text('Remove this location?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => repository.removeGeolocation(any()));

      await tester.tap(find.byTooltip('Remove location'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove location'));
      await tester.pumpAndSettle();
      verify(() => repository.removeGeolocation('alex')).called(1);
      expect(find.textContaining('could not be removed'), findsNothing);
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
      await tester.tap(find.byTooltip('Remove location'));
      await tester.pumpAndSettle();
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
      expect(find.byTooltip('Remove location'), findsNothing);
    });
  });
}
