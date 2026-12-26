import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/day_log_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_task_notes_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/repository/time_tunnel_repository.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_day_panel.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/test_app.dart';
import '../../../mocks/mocks.dart';
import '../../daily_os_next/day_log_fixtures.dart';
import '../test_utils.dart';

const _blue = Color(0xFF7FA8FF);
const _pink = Color(0xFFF27DB5);
const _mint = Color(0xFF5ED4B7);

void main() {
  final day = DateTime(2026, 12, 21);
  late TunnelScene scene;
  late TunnelMotionController motion;
  late List<TunnelDayDetail> asked;
  late List<String> went;
  late List<String> opened;

  TunnelCurrent current(
    String id,
    String name,
    Color color, {
    TunnelCurrentKind kind = TunnelCurrentKind.thread,
    List<DateTime> contacts = const [],
  }) => TunnelCurrent(
    id: id,
    name: name,
    kind: kind,
    color: color,
    home: Offset.zero,
    contacts: contacts,
  );
  TunnelMoment moment(String id, DateTime at, {TunnelMark? mark}) =>
      TunnelMoment(
        id: id,
        at: at,
        title: 'Event $id',
        cue: '',
        weight: 0.5,
        mark: mark ?? TunnelMark.none,
      );

  TunnelYear yearOf(Map<DateTime, Map<String?, int>> days) => TunnelYear(
    now: penguinTunnelNow,
    weeks: List.filled(
      3,
      const TunnelWeek(
        weight: 1,
        unmarkedWeight: 1,
        goalLevel: 0.5,
        goalValue: null,
      ),
    ),
    currents: [
      current('colony', 'Colony', _blue),
      current('kitchen', 'Kitchen', _pink),
      current('choir', 'Choir', _mint),
      current(
        'pebble',
        'Pebble',
        _mint,
        kind: TunnelCurrentKind.person,
        contacts: [day.add(const Duration(hours: 9))],
      ),
      current(
        'flaps',
        'Sir Flaps-a-Lot',
        _mint,
        kind: TunnelCurrentKind.person,
        contacts: [DateTime(2026, 12, 18)],
      ),
    ],
    moments: [
      moment('feast', day.add(const Duration(hours: 18))),
      moment(
        'quarrel',
        day.add(const Duration(hours: 19)),
        mark: TunnelMark.quiet,
      ),
      moment('dive', DateTime(2026, 12, 19)),
      TunnelMoment(
        id: 'with-pebble',
        at: day.add(const Duration(hours: 23)),
        title: 'The two of us',
        cue: '',
        weight: 0.5,
        isSummary: true,
        summaryKind: TunnelCurrentKind.person,
      ),
    ],
    daySeconds: days,
  );
  final busy = yearOf({
    day: {'colony': 5400, 'kitchen': 7200, 'choir': 600, null: 300},
    DateTime(2026, 12, 14): {'choir': 3600},
  });

  Future<void> pump(
    WidgetTester tester,
    TunnelDayDetail detail, {
    TunnelYear? year,
    List<TunnelDayEntry> entries = const [],
    ValueNotifier<Future<Map<String, String>>>? notes,
    List<DayLogEntry> log = const [],
    double width = 358,
  }) async {
    final settings = MockSettingsDb();
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenAnswer((_) async => 1);
    scene = TunnelScene(year ?? busy, freeMomentColor: _blue);
    motion = TunnelMotionController(vsync: tester)..setWeeks(scene.year.weeks);
    addTearDown(motion.dispose);
    asked = [];
    went = [];
    opened = [];
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TunnelDayPanel(
                    scene: scene,
                    motion: motion,
                    detail: detail,
                    onDetail: asked.add,
                    fullHeight: 500,
                    onOpenMoment: (placed) => opened.add(placed.moment.id),
                    goTo: (path) => path.startsWith('/journal')
                        ? null
                        : () => went.add(path),
                  ),
                ],
              ),
            ),
          ),
        ),
        theme: DesignSystemTheme.dark(),
        overrides: [
          tunnelDayEntriesProvider.overrideWith(
            (ref, of) async => of == day ? entries : const [],
          ),
          settingsDbProvider.overrideWithValue(settings),
          dayLogProvider.overrideWith((ref, of) => of == day ? log : const []),
          mapTilesProvider.overrideWith((ref, _) {
            final tiles = MapTiles(
              (_) => throw const SocketException('offline'),
              MockDomainLogger(),
            );
            ref.onDispose(tiles.dispose);
            return tiles;
          }),
          dayTaskNotesProvider.overrideWith((ref, day) async {
            notes?.addListener(ref.invalidateSelf);
            ref.onDispose(() => notes?.removeListener(ref.invalidateSelf));
            return await notes?.value ?? const {};
          }),
        ],
      ),
    );
    // The panel has grown to its size.
    await tester.pumpAndSettle();
  }

  List<String?> texts(WidgetTester tester) => [
    for (final text in tester.widgetList<Text>(find.byType(Text))) text.data,
  ];
  List<Color?> dots(WidgetTester tester) => [
    for (final box in tester.widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(TunnelDayPanel),
        matching: find.byType(DecoratedBox),
      ),
    ))
      if (box.decoration case BoxDecoration(
        shape: BoxShape.circle,
        :final color,
      ))
        color,
  ];

  group('the line', () {
    testWidgets('names the two largest categories of the day in focus', (
      tester,
    ) async {
      await pump(tester, TunnelDayDetail.line);
      expect(texts(tester), ['Kitchen', 'Colony']);
      expect(dots(tester), [_pink, _blue]);

      motion.stepWeeks(1);
      await tester.pump();
      // Dec 15 has nothing; the day before it does.
      expect(texts(tester), ['No time tracked']);
      motion.jumpTo(
        scene.moments.singleWhere((placed) => placed.moment.id == 'feast'),
      );
      await tester.pumpAndSettle();
      expect(texts(tester), ['Kitchen', 'Colony']);
    });

    testWidgets('names only the largest where two do not fit', (tester) async {
      await pump(tester, TunnelDayDetail.line, width: 140);
      expect(texts(tester), ['Kitchen']);
      expect(dots(tester), [_pink]);
    });

    testWidgets('asks for the summary when tapped, and says so', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, TunnelDayDetail.line);
      final line = find.byKey(const ValueKey('timeTunnelShowDay'));
      expect(
        tester.getSemantics(line),
        isSemantics(isButton: true, hint: 'Show the day', hasTapAction: true),
      );
      await tester.tap(line);
      expect(asked, [TunnelDayDetail.summary]);
      semantics.dispose();
    });

    testWidgets('is not there in a year without tracked time', (tester) async {
      await pump(tester, TunnelDayDetail.line, year: yearOf(const {}));
      expect(find.byType(Text), findsNothing);
    });
  });

  group('the summary', () {
    testWidgets('has every category with its time, under their total', (
      tester,
    ) async {
      await pump(tester, TunnelDayDetail.summary);
      expect(texts(tester), [
        '3h 45m tracked',
        'Kitchen',
        '2h',
        'Colony',
        '1h 30m',
        'Choir',
        '10m',
        'Uncategorized',
        '5m',
      ]);
      // The bar: each as wide as its share.
      final bar = tester
          .widgetList<ColoredBox>(
            find.descendant(
              of: find.byType(ClipRRect),
              matching: find.byType(ColoredBox),
            ),
          )
          .map((box) => box.color)
          .toList();
      expect(bar.take(3), [_pink, _blue, _mint]);
      expect(find.byType(InkWell), findsWidgets);
    });

    testWidgets('grows and shrinks by its buttons and by a drag', (
      tester,
    ) async {
      await pump(tester, TunnelDayDetail.summary);
      await tester.tap(find.byKey(const ValueKey('timeTunnelDayMore')));
      await tester.tap(find.byKey(const ValueKey('timeTunnelDayLess')));
      final head = find.text('3h 45m tracked');
      await tester.fling(head, const Offset(0, -60), 800);
      await tester.fling(head, const Offset(0, 60), 800);
      expect(asked, [
        TunnelDayDetail.full,
        TunnelDayDetail.line,
        TunnelDayDetail.full,
        TunnelDayDetail.line,
      ]);
    });

    testWidgets('of a day without tracked time says so', (tester) async {
      await pump(
        tester,
        TunnelDayDetail.summary,
        year: yearOf({
          DateTime(2026, 12, 14): {'choir': 3600},
        }),
      );
      expect(texts(tester), ['No time tracked']);
    });
  });

  group('all of it', () {
    const entries = <TunnelDayEntry>[
      (
        id: 'menu',
        title: 'Plan the feast menu',
        categoryId: 'kitchen',
        isTask: true,
        seconds: 5400,
      ),
      (
        id: 'soup',
        title: 'Soup for twelve',
        categoryId: 'kitchen',
        isTask: false,
        seconds: 1800,
      ),
      (
        id: 'stray',
        title: 'Sweep the landing pad',
        categoryId: null,
        isTask: true,
        seconds: 300,
      ),
    ];

    testWidgets('has the events, people and tasks of that day only', (
      tester,
    ) async {
      await pump(tester, TunnelDayDetail.full, entries: entries);
      expect(texts(tester), [
        '3h 45m tracked',
        'Event feast',
        'Pebble',
        'Kitchen',
        '2h',
        'Plan the feast menu',
        '1h 30m',
        'Soup for twelve',
        '30m',
        'Colony',
        '1h 30m',
        'Choir',
        '10m',
        'Uncategorized',
        '5m',
        'Sweep the landing pad',
        '5m',
      ]);
    });

    testWidgets('says what was done under each task, and stays while the rest '
        'is written', (tester) async {
      final notes = ValueNotifier(
        Future.syncValue({
          'menu': 'Settled on fish soup and krill.',
          'gone': 'Hidden.',
        }),
      );
      addTearDown(notes.dispose);
      await pump(
        tester,
        TunnelDayDetail.full,
        entries: entries,
        notes: notes,
      );
      await tester.pump();
      await tester.pump();
      List<String?> around(String line) {
        final all = texts(tester);
        final at = all.indexOf(line);
        return all.sublist(at - 1, at + 2);
      }

      const menu = [
        'Plan the feast menu',
        'Settled on fish soup and krill.',
        '1h 30m',
      ];
      expect(around(menu[1]), menu);
      expect(find.text('Hidden.'), findsNothing);

      // Nothing goes or is built anew while they are read again.
      final shown = tester.element(find.text(menu[1]));
      final again = Completer<Map<String, String>>();
      notes.value = again.future;
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(around(menu[1]), menu);

      again.complete({
        'menu': 'Settled on fish soup and krill.',
        'stray': 'Swept all of it.',
      });
      await tester.pump();
      await tester.pump();
      expect(around(menu[1]), menu);
      expect(around('Swept all of it.').first, 'Sweep the landing pad');
      expect(tester.element(find.text(menu[1])), same(shown));
    });

    testWidgets('has what was said about that day, with a sign for how', (
      tester,
    ) async {
      final said = [
        for (final (id, spoken) in [('spoken', true), ('typed', false)])
          TunnelCheckInSource(
            id: id,
            at: day.add(const Duration(hours: 12)),
            checkIn: TunnelCheckIn(
              kind: TunnelCheckInKind.goal,
              name: 'Ice journal',
              path: '/goals/details/coach/entries/$id',
              summary: 'This was $id.',
              recording: spoken ? penguinRecording(id, day, '') : null,
            ),
          ),
      ];
      await pump(
        tester,
        TunnelDayDetail.full,
        year: buildTunnelYear(
          TunnelSources(
            now: busy.now,
            checkIns: said,
            daySeconds: busy.daySeconds,
          ),
        ),
      );
      for (final (text, icon) in [
        ('This was spoken.', LottiIcons.voice),
        ('This was typed.', LottiIcons.note),
      ]) {
        final row = tester.getCenter(find.text(text)).dy;
        expect(
          tester.getCenter(find.byIcon(icon)).dy,
          moreOrLessEquals(row, epsilon: 6),
        );
        await tester.tap(find.text(text));
      }
      expect(opened, ['spoken', 'typed']);
    });

    testWidgets('leads to each original it can open', (tester) async {
      await pump(tester, TunnelDayDetail.full, entries: entries);
      await tester.tap(find.text('Event feast'));
      expect(opened, ['feast']);
      await tester.tap(find.text('Pebble'));
      await tester.tap(find.text('Plan the feast menu'));
      // Its tab is off.
      await tester.tap(find.text('Soup for twelve'));
      expect(went, ['/people/pebble', '/tasks/menu']);
      await tester.tap(find.byKey(const ValueKey('timeTunnelDayLess')));
      expect(asked, [TunnelDayDetail.summary]);
    });

    for (final (name, place) in [
      ('has a map of where the day was', brandenburgGate),
      ('needs no map for a day without a place', null),
    ]) {
      testWidgets('as a sheet $name', (tester) async {
        await pump(
          tester,
          TunnelDayDetail.line,
          log: [
            DayLogEntry(logAudio('song', logAt(9), place: place)),
            DayLogEntry(logAudio('nowhere', logAt(10))),
          ],
        );
        expect(find.byType(DayMap), findsNothing);
        showTunnelDay(
          tester.element(find.byType(TunnelDayPanel)),
          scene: scene,
          day: day,
          onOpenMoment: (_) {},
          goTo: (_) => null,
        ).ignore();
        await tester.pumpAndSettle();
        expect(
          find.byType(DayMap),
          place == null ? findsNothing : findsOneWidget,
        );
        if (place == null) return;
        final map = tester.widget<DayMap>(find.byType(DayMap));
        // All of the day, as there is no list for it to follow.
        expect(map.focus.value, isNull);
        expect(dayMapStops(map.entries).single.id, 'song');
        await tester.tap(find.bySemanticsLabel('Hide map'));
        await tester.pumpAndSettle();
        expect(find.byType(DayMap), findsNothing);
        await tester.tap(find.text('Show map'));
        await tester.pumpAndSettle();
        expect(find.byType(DayMap), findsOneWidget);
      });
    }

    testWidgets('as a sheet has all of it too, and closes before it leads '
        'anywhere', (tester) async {
      await pump(tester, TunnelDayDetail.line, entries: entries);
      Future<void> open() async {
        showTunnelDay(
          tester.element(find.byType(TunnelDayPanel)),
          scene: scene,
          day: day,
          onOpenMoment: (placed) => opened.add(placed.moment.id),
          goTo: (path) =>
              path.startsWith('/journal') ? null : () => went.add(path),
        ).ignore();
        await tester.pumpAndSettle();
      }

      await open();
      expect(find.text('December 21, 2026'), findsOneWidget);
      expect(find.text('3h 45m tracked'), findsOneWidget);
      // Its tab is off.
      await tester.tap(find.text('Soup for twelve'));
      await tester.pumpAndSettle();
      expect(find.text('December 21, 2026'), findsOneWidget);
      await tester.tap(find.text('Plan the feast menu'));
      await tester.pumpAndSettle();
      expect(find.text('December 21, 2026'), findsNothing);
      expect(went, ['/tasks/menu']);

      await open();
      await tester.tap(find.text('Event feast'));
      await tester.pumpAndSettle();
      expect(find.text('December 21, 2026'), findsNothing);
      expect(opened, ['feast']);
    });
  });
}
