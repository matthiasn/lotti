import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/day_log_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_task_notes_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_map_camera.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/repository/time_tunnel_repository.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_day_sheet.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/listen_fixtures.dart';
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
  late List<String> went;
  late List<String> opened;
  var logbookOpens = false;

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

  Future<void> open(WidgetTester tester) async {
    showTunnelDay(
      tester.element(find.byType(Scaffold)),
      scene: scene,
      day: day,
      onOpenMoment: (placed) => opened.add(placed.moment.id),
      goTo: (path) => path.startsWith('/journal') && !logbookOpens
          ? null
          : () => went.add(path),
    ).ignore();
    await tester.pumpAndSettle();
  }

  Future<void> pump(
    WidgetTester tester, {
    TunnelYear? year,
    List<TunnelDayEntry> entries = const [],
    ValueNotifier<Future<Map<String, String>>>? notes,
    List<DayLogEntry> log = const [],
  }) async {
    final settings = MockSettingsDb();
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenAnswer((_) async => 1);
    scene = TunnelScene(year ?? busy, freeMomentColor: _blue);
    went = [];
    opened = [];
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const Scaffold(),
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
    await open(tester);
  }

  List<String?> texts(WidgetTester tester) => [
    for (final text in tester.widgetList<Text>(find.byType(Text))) text.data,
  ];

  testWidgets('of a day without tracked time says so', (tester) async {
    await pump(
      tester,
      year: yearOf({
        DateTime(2026, 12, 14): {'choir': 3600},
      }),
    );
    expect(texts(tester).first, 'No time tracked');
  });

  group('the sheet', () {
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
      await pump(tester, entries: entries);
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
        'December 21, 2026',
      ]);
      // The bar: the busiest first.
      expect(
        tester
            .widgetList<ColoredBox>(
              find.descendant(
                of: find.byType(TunnelTimeBar),
                matching: find.byType(ColoredBox),
              ),
            )
            .map((box) => box.color)
            .take(3),
        [_pink, _blue, _mint],
      );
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
        penguinPost(
          'posted',
          day.add(const Duration(hours: 12)),
          words: 'This was posted.',
        ),
      ];
      await pump(
        tester,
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
        ('This was posted.', LottiIcons.chat),
      ]) {
        final row = tester.getCenter(find.text(text)).dy;
        expect(
          tester.getCenter(find.byIcon(icon)).dy,
          moreOrLessEquals(row, epsilon: 6),
        );
        await tester.tap(find.text(text));
        await tester.pumpAndSettle();
        await open(tester);
      }
      expect(opened, ['spoken', 'typed', 'posted']);
    });

    for (final (name, place) in [
      ('has a map of where the day was', brandenburgGate),
      ('needs no map for a day without a place', null),
    ]) {
      testWidgets(name, (tester) async {
        await pump(
          tester,
          log: [
            DayLogEntry(logAudio('song', logAt(9), place: place)),
            DayLogEntry(logAudio('nowhere', logAt(10))),
          ],
        );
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

    testWidgets('has rough places on its map too, which flies nowhere', (
      tester,
    ) async {
      await pump(
        tester,
        log: [
          DayLogEntry(
            logAudio('near', logAt(9), place: brandenburgGate, accuracy: 8),
          ),
          DayLogEntry(
            logAudio('town', logAt(10), place: timesSquare, accuracy: 50000),
          ),
        ],
      );
      final map = tester.widget<DayMap>(find.byType(DayMap));
      expect(dayMapStops(map.entries).map((it) => it.id), ['near', 'town']);
    });

    testWidgets('closes before it leads anywhere', (tester) async {
      await pump(tester, entries: entries);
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

      await open(tester);
      await tester.tap(find.text('Pebble'));
      await tester.pumpAndSettle();
      expect(went, ['/tasks/menu', '/people/pebble']);

      await open(tester);
      await tester.tap(find.text('Event feast'));
      await tester.pumpAndSettle();
      expect(find.text('December 21, 2026'), findsNothing);
      expect(opened, ['feast']);
    });
  });

  testWidgets(
    'has the music of the day in one row, and a song closes the sheet '
    'to open its page',
    (tester) async {
      logbookOpens = true;
      addTearDown(() => logbookOpens = false);
      DayLogEntry sitting(int hour) => DayLogEntry.listening([
        for (var i = 0; i < 3; i++)
          listenEntry(
            id: 'song-$hour-$i',
            at: day.add(Duration(hours: hour, minutes: 4 * i)),
            data: iceSong.copyWith(title: 'Song $hour-$i'),
          ),
      ]);
      await pump(tester, log: [sitting(9), sitting(18)]);

      expect(find.text('6 songs'), findsOneWidget);
      await tester.ensureVisible(find.text('Show more'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show more'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Song 18-2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Song 18-2'));
      await tester.pumpAndSettle();
      expect(went, ['/journal/song-18-2']);
      expect(find.text('6 songs'), findsNothing);
    },
  );

  testWidgets('says nothing of music on a day without any', (tester) async {
    await pump(tester);
    expect(find.byIcon(LottiIcons.music), findsNothing);
  });
}
