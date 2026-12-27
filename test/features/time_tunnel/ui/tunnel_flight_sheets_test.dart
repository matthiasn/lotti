import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_calm_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_tick_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_flight_sheets.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_rest_view.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_trail.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:lotti/widgets/settings/settings_switch_row.dart';
import 'package:material_ui/material_ui.dart';

import '../flight_bench.dart';
import '../test_utils.dart';

void main() {
  Future<void> open(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  group('View options', () {
    Finder row(String title) => find.ancestor(
      of: find.text(title),
      matching: find.byType(SettingsSwitchRow),
    );
    SettingsSwitchRow at(WidgetTester tester, String title) =>
        tester.widget(row(title));

    Future<void> close(WidgetTester tester) async {
      Navigator.of(tester.element(find.byType(TunnelViewOptions))).pop();
      await tester.pumpAndSettle();
    }

    void onPhone({required bool value}) {
      final before = platform.isMobile;
      platform.isMobile = value;
      addTearDown(() => platform.isMobile = before);
    }

    testWidgets('without posts from social media the flight goes on at the '
        'memory next to them', (tester) async {
      final bench = FlightBench(
        checkIns: [
          ...penguinCheckIns(),
          penguinPost('post', DateTime(2026, 12, 9)),
        ],
      );
      await bench.pump(tester);
      Set<String> shown() => {
        for (final it in bench.scene(tester).moments) it.moment.id,
      };
      final all = shown();
      bench.motion(tester).flyTo('post');
      await tester.pumpAndSettle();
      expect(bench.focus(tester), 'The herring have names.');

      await open(tester, 'timeTunnelOptions');
      await tester.tap(find.text('Show social media posts'));
      await tester.pumpAndSettle();
      await close(tester);
      expect(shown(), all.difference({'post'}));
      expect(shown(), contains(bench.motion(tester).focused!.id));
      expect(tester.takeException(), isNull);

      await open(tester, 'timeTunnelOptions');
      await tester.tap(find.text('Show social media posts'));
      await tester.pumpAndSettle();
      expect(shown(), all);
    });

    testWidgets('only posts with pictures leaves out the birthday wishes', (
      tester,
    ) async {
      const only = 'Only posts with photos or videos';
      final bench = FlightBench(
        checkIns: [
          ...penguinCheckIns(),
          penguinPost('wish', DateTime(2026, 12, 9)),
          penguinPost('album', DateTime(2026, 12, 2), isPictured: true),
        ],
      );
      await bench.pump(tester);
      Set<String> shown() => {
        for (final it in bench.scene(tester).moments) it.moment.id,
      };
      final all = shown();
      expect(all, containsAll(['wish', 'album']));

      await open(tester, 'timeTunnelOptions');
      await tester.tap(find.text(only));
      await tester.pumpAndSettle();
      expect(shown(), all.difference({'wish'}));

      // Without any posts there is nothing to choose from.
      await tester.tap(find.text('Show social media posts'));
      await tester.pumpAndSettle();
      expect(at(tester, only).enabled, isFalse);
      expect(shown(), all.difference({'wish', 'album'}));
    });

    testWidgets('each choice says what it does, and works at once', (
      tester,
    ) async {
      onPhone(value: true);
      final bench = FlightBench();
      await bench.pump(tester);
      await open(tester, 'timeTunnelOptions');
      for (final (title, hint) in [
        ('Calm flight', 'Straight to the next memory, without rushing'),
        ('Light tick', 'A short tap for each memory you pass'),
        ('Show quiet memories', 'Until you leave the tunnel'),
        (
          'Show social media posts',
          'What you imported, such as from Facebook or Instagram',
        ),
        (
          'Only posts with photos or videos',
          'Leaves out posts of words alone, such as birthday wishes',
        ),
        ('Show tracked time', 'The hours of each week, with the memories'),
      ]) {
        expect(at(tester, title).subtitle, hint);
        expect(tester.getSize(row(title)).height, greaterThanOrEqualTo(48));
      }

      await tester.tap(find.text('Show quiet memories'));
      await tester.pumpAndSettle();
      expect(at(tester, 'Show quiet memories').value, isTrue);

      // With calm flight there is no tick, and it cannot be switched on.
      expect(at(tester, 'Light tick').value, isTrue);
      await tester.tap(find.text('Calm flight'));
      await tester.pumpAndSettle();
      expect(bench.motion(tester).calm, isTrue);
      expect(at(tester, 'Light tick').value, isFalse);
      expect(at(tester, 'Light tick').enabled, isFalse);
      await tester.tap(find.text('Light tick'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(bench.container.read(tunnelTickProvider), isTrue);

      await tester.tap(find.text('Calm flight'));
      await tester.pumpAndSettle();
      expect(bench.container.read(tunnelCalmProvider), isFalse);
      expect(at(tester, 'Light tick').value, isTrue);
      await tester.tap(find.text('Light tick'));
      await tester.pumpAndSettle();
      expect(bench.container.read(tunnelTickProvider), isFalse);

      // What was picked for this visit is still there.
      await close(tester);
      await open(tester, 'timeTunnelOptions');
      expect(at(tester, 'Show quiet memories').value, isTrue);
      expect(at(tester, 'Show tracked time').value, isFalse);
    });

    testWidgets('a quiet memory is flown through again when it is shown', (
      tester,
    ) async {
      final bench = FlightBench();
      await bench.pump(tester);
      bench.motion(tester).flyTo('market');
      await tester.pumpAndSettle();
      await tester.longPress(find.byType(TunnelRestCard));
      await tester.pumpAndSettle();
      expect(bench.motion(tester).track!['market'], isNull);
      await open(tester, 'timeTunnelOptions');
      await tester.tap(find.text('Show quiet memories'));
      await close(tester);
      expect(bench.motion(tester).track!['market'], isNotNull);
    });

    testWidgets('a desktop has no tick, and picks what lights the year', (
      tester,
    ) async {
      onPhone(value: false);
      final bench = FlightBench(size: flightDesktop);
      await bench.pump(tester);
      await open(tester, 'timeTunnelOptions');
      expect(find.text('Light tick'), findsNothing);
      expect(find.text('Steps: warmer in its good weeks'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('timeTunnelLight')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Run on the ice'));
      await tester.pumpAndSettle();
      expect(
        find.text('Run on the ice: warmer in its good weeks'),
        findsOneWidget,
      );
    });
  });

  group('Go to', () {
    List<String> rows(WidgetTester tester) => [
      for (final it in tester.widgetList<DesignSystemListItem>(
        find.byType(DesignSystemListItem),
      ))
        ?it.title,
    ];

    testWidgets('has all years, everything, and first who and what the memory '
        'in view is about', (tester) async {
      final bench = FlightBench();
      await bench.pump(tester);
      bench.motion(tester).flyTo('krill40');
      await tester.pumpAndSettle();
      await open(tester, 'timeTunnelPlaces');
      final chips = tester
          .widgetList<DesignSystemChip>(
            find.descendant(
              of: find.byType(TunnelPlaces),
              matching: find.byType(DesignSystemChip),
            ),
          )
          .toList();
      expect(chips.map((it) => (it.label, it.selected)), [
        ('2026', true),
        ('2025', false),
        ('2024', false),
      ]);
      final about = {
        for (final it
            in bench
                .scene(tester)
                .moments
                .firstWhere((it) => it.moment.id == 'krill40')
                .moment
                .about)
          if (it.filter.kind != TunnelFilterKind.event) it.name,
      };
      final names = rows(tester);
      expect(names.first, 'Everything');
      expect(names.skip(1).take(about.length).toSet(), about);
      expect(about, contains('Captain Krill'));
      expect(names.last, isNot(anyOf(about.map(equals).toList())));
      expect(find.textContaining(RegExp(r'^\d+ memories$')), findsWidgets);

      await tester.tap(find.text('2025').last);
      await tester.pumpAndSettle();
      expect(find.byType(TunnelPlaces), findsNothing);
      expect(bench.focus(tester), 'Night market on the ice');
    });

    testWidgets('narrows to somebody, keeps the way there with all of that '
        'week, and widens again', (tester) async {
      final bench = FlightBench();
      await bench.pump(tester);
      await open(tester, 'timeTunnelPlaces');
      const krill = TunnelFilter(TunnelFilterKind.person, 'krill');
      final there = find.byKey(const ValueKey(krill));
      expect(find.byKey(const ValueKey('timeTunnelWeek')), findsNothing);
      await tester.ensureVisible(there);
      await tester.pumpAndSettle();
      await tester.tap(there);
      await tester.pumpAndSettle();
      expect(bench.view.filter, krill);
      expect(find.text('With Captain Krill'), findsOneWidget);
      // From the newest memory to how things are with him now, not to a day
      // months ago.
      expect(bench.motion(tester).step, 0);

      await open(tester, 'timeTunnelPlaces');
      expect(tester.widget<DesignSystemListItem>(there).selected, isTrue);
      final count = bench.scene(tester).moments.length;
      await tester.tap(find.byKey(const ValueKey('timeTunnelWeek')));
      await tester.pumpAndSettle();
      expect(bench.scene(tester).moments.length, greaterThan(count));
      expect(bench.view.filter, krill);

      // The way there leads back to him alone, and closes the list.
      await open(tester, 'timeTunnelPlaces');
      expect(find.byKey(const ValueKey('timeTunnelWeek')), findsNothing);
      await tester.tap(
        find.descendant(
          of: find.byType(TunnelTrail),
          matching: find.text('Captain Krill'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TunnelPlaces), findsNothing);
      expect(bench.scene(tester).moments.length, count);

      await open(tester, 'timeTunnelPlaces');
      await tester.tap(find.text('Everything'));
      await tester.pumpAndSettle();
      expect(bench.view.filter, isNull);
    });

    testWidgets('a view that cannot be changed only offers the years', (
      tester,
    ) async {
      final bench = FlightBench(showsFilter: false);
      await bench.pump(tester);
      await open(tester, 'timeTunnelPlaces');
      expect(find.text('2024'), findsOneWidget);
      expect(find.text('Fly through'), findsNothing);
      expect(rows(tester), isEmpty);
    });
  });
}
