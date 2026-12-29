import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_post_event_port.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_opened_card.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_rest_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../events/post_event_fixtures.dart';
import '../flight_bench.dart';
import '../test_utils.dart';

void main() {
  final at = DateTime(2026, 12, 9, 15);
  final action = find.byKey(const ValueKey('timeTunnelPostAction'));
  late List<String> asked;
  late void Function() takeBack;

  /// What is in the journal: once [isDone], the post is part of an event.
  late bool isDone;
  late bool makes;

  setUp(() {
    asked = [];
    isDone = false;
    makes = true;
  });

  FlightBench bench({
    bool isOn = true,
    bool hasTrip = false,
    TunnelCheckInKind kind = TunnelCheckInKind.post,
  }) => FlightBench(
    lastYear: () {
      final it = penguinTunnelSources(
        checkIns: [
          if (!isDone) penguinPost('post', at, kind: kind),
        ],
      );
      return TunnelSources(
        now: it.now,
        categories: it.categories,
        projects: it.projects,
        people: it.people,
        checkIns: it.checkIns,
        daySeconds: it.daySeconds,
        marks: it.marks,
        events: [
          ...it.events,
          if (hasTrip || isDone)
            TunnelEventSource(
              id: 'trip',
              at: DateTime(2026, 12, 8),
              until: at,
              title: 'Nuuk',
              postPlaces: [nuuk(at)],
            ),
        ],
      );
    },
    overrides: [
      if (isOn)
        tunnelPostEventsProvider.overrideWithValue((
          make: (context, postId) async {
            asked.add('make $postId');
            if (!makes) return null;
            isDone = true;
            return 'trip';
          },
          add: (context, postId, event, {required onTakenBack}) async {
            asked.add('add $postId to ${event.id}');
            takeBack = onTakenBack;
            if (!makes) return false;
            isDone = true;
            return true;
          },
        )),
    ],
  );

  Future<void> fly(WidgetTester tester, FlightBench bench) async {
    await bench.pump(tester);
    bench.motion(tester).flyTo('post');
    await tester.pumpAndSettle();
  }

  Finder onRest(String text) =>
      find.descendant(of: action, matching: find.text(text));

  Future<void> open(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(TunnelRestCard),
        matching: find.text('The herring have names.'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TunnelOpenedCard), findsOneWidget);
  }

  testWidgets('a post becomes an event from its card, and the flight is at '
      'the event', (tester) async {
    final it = bench();
    await fly(tester, it);
    expect(onRest('Make it an event'), findsOneWidget);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(asked, ['make post']);
    expect(it.focus(tester), 'Nuuk');
    expect(it.scene(tester).moments.any((m) => m.moment.id == 'post'), isFalse);
  });

  testWidgets('one that belongs to an event is added to it, and is back when '
      'that is undone', (tester) async {
    final it = bench(hasTrip: true);
    await fly(tester, it);
    expect(onRest('Add to Nuuk'), findsOneWidget);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(asked, ['add post to trip']);
    expect(it.focus(tester), 'Nuuk');

    isDone = false;
    takeBack();
    await tester.pumpAndSettle();
    expect(it.scene(tester).moments.any((m) => m.moment.id == 'post'), isTrue);
  });

  testWidgets('opened, it can still be an event of its own', (tester) async {
    await fly(tester, bench(hasTrip: true));
    await open(tester);
    Finder button(String label) => find.descendant(
      of: find.byType(TunnelOpenedCard),
      matching: find.text(label),
    );
    expect(button('Add to Nuuk'), findsOneWidget);
    await tester.tap(button('Make it an event'));
    await tester.pumpAndSettle();
    expect(asked, ['make post']);
    expect(find.byType(TunnelOpenedCard), findsNothing);
  });

  testWidgets('nothing moves when no event was made', (tester) async {
    makes = false;
    final it = bench(hasTrip: true);
    await fly(tester, it);
    final before = it.focus(tester);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(asked, hasLength(1));
    expect(it.focus(tester), before);
  });

  testWidgets('there is no such offer while Events are off', (
    tester,
  ) async {
    await fly(tester, bench(isOn: false));
    expect(action, findsNothing);
    await open(tester);
    expect(find.text('Make it an event'), findsNothing);
  });

  testWidgets('a check-in has none', (tester) async {
    await fly(tester, bench(kind: TunnelCheckInKind.goal));
    expect(action, findsNothing);
  });
}
