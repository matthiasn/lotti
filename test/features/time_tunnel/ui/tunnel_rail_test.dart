import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_rest.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_rail.dart';
import 'package:material_ui/material_ui.dart';

import '../flight_bench.dart';
import '../test_utils.dart';

void main() {
  final rail = find.byType(TunnelRail);
  final painted = find.descendant(of: rail, matching: find.byType(CustomPaint));

  TunnelRailPainter painter(WidgetTester tester) =>
      tester.widget<CustomPaint>(painted).painter! as TunnelRailPainter;

  /// Where the memory [id] stands on the rail.
  Offset on(WidgetTester tester, String id) {
    final it = painter(tester).memories.firstWhere((it) => it.moment.id == id);
    final box = tester.getRect(rail);
    return Offset(
      box.left + tunnelShareOfYear(it.moment.at) * box.width,
      box.top + 12,
    );
  }

  testWidgets('has one dot for each memory of the year in view, at its date', (
    tester,
  ) async {
    final bench = FlightBench();
    await bench.pump(tester);
    final motion = bench.motion(tester);
    var it = painter(tester);
    expect(it.year, 2026);
    expect(
      it.memories.map((it) => it.moment.id).toSet(),
      {
        for (final placed in bench.scene(tester).moments)
          if (placed.moment.at.year == 2026 &&
              motion.track![placed.moment.id] != null)
            placed.moment.id,
      },
    );
    final width = tester.getSize(rail).width;
    expect(
      painted,
      paints..everything((method, arguments) {
        if (method != #drawCircle) return true;
        final centre = arguments.first as Offset;
        return centre.dy == 20 && centre.dx >= 0 && centre.dx <= width;
      }),
    );
    // The dots, and the ring of the traveller.
    expect(
      painted,
      paintsExactlyCountTimes(#drawCircle, it.memories.length + 1),
    );
    expect(painted, paintsExactlyCountTimes(#drawRect, 0));

    await tester.tap(find.text('2025'));
    await tester.pumpAndSettle();
    it = painter(tester);
    expect(it.year, 2025);
    expect(it.memories.map((it) => it.moment.at.year).toSet(), {2025});
  });

  testWidgets('a photo makes the dot of an event larger, not that of a post', (
    tester,
  ) async {
    Future<Set<double>> radii(String? photo) async {
      final bench = FlightBench(
        photoOf: (id) => id == 'market' ? photo : null,
        checkIns: [
          penguinPost('post', DateTime(2026, 12, 9), photoPath: '/a.jpg'),
        ],
      );
      await bench.pump(tester);
      expect(
        painter(tester).memories.map((it) => it.moment.id),
        contains('post'),
      );
      final found = <double>{};
      expect(
        painted,
        paints..everything((method, arguments) {
          if (method == #drawCircle) found.add(arguments[1] as double);
          return true;
        }),
      );
      return found;
    }

    // The dots and the ring of the traveller, and then the large dot too.
    expect(await radii(null), hasLength(2));
    await tester.pumpWidget(const SizedBox());
    expect(await radii('/b.jpg'), hasLength(3));
  });

  testWidgets('a tap or a drag flies to the memory next to it', (
    tester,
  ) async {
    final bench = FlightBench();
    await bench.pump(tester);
    final motion = bench.motion(tester);
    final all = painter(tester).memories;
    await tester.tapAt(on(tester, all.first.moment.id));
    expect(motion.isAnimating, isTrue);
    await tester.pumpAndSettle();
    expect(motion.focused!.id, all.first.moment.id);

    final from = on(tester, all.first.moment.id);
    final middle = all[all.length ~/ 2];
    final drag = await tester.startGesture(from);
    final to = on(tester, middle.moment.id);
    for (var i = 1; i <= 20; i++) {
      await drag.moveTo(Offset.lerp(from, to, i / 20)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await drag.up();
    await tester.pumpAndSettle();
    expect(motion.focused!.tau, closeTo(middle.tau, 0.2));
  });

  testWidgets('is a slider for a screen reader, that names the memories', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final bench = FlightBench();
    await bench.pump(tester);
    bench.motion(tester).press(2);
    await tester.pumpAndSettle();
    SemanticsNode node() =>
        find.semantics.byLabel('Memories of 2026').evaluate().single;
    final data = node().getSemanticsData();
    expect(data.flagsCollection.isSlider, isTrue);
    expect(data.value, contains(bench.focus(tester)));
    final newer = data.increasedValue;
    final older = data.decreasedValue;

    void act(SemanticsAction action) => node().owner!.performAction(
      node().id,
      action,
    );
    act(SemanticsAction.decrease);
    await tester.pumpAndSettle();
    expect(older, contains(bench.focus(tester)));
    act(SemanticsAction.increase);
    await tester.pumpAndSettle();
    act(SemanticsAction.increase);
    await tester.pumpAndSettle();
    expect(newer, contains(bench.focus(tester)));
    act(SemanticsAction.increase);
    await tester.pumpAndSettle();
    // At the newest one there is no more of them.
    expect(bench.motion(tester).step, 0);
    expect(
      node().getSemanticsData().hasAction(SemanticsAction.increase),
      isFalse,
    );
    handle.dispose();
  });

  testWidgets(
    'carries the tracked hours of each week when they are asked for',
    (
      tester,
    ) async {
      final bench = FlightBench();
      await bench.pump(tester);
      await tester.tap(find.byKey(const ValueKey('timeTunnelOptions')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show tracked time'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(20, 60));
      await tester.pumpAndSettle();
      final width = tester.getSize(rail).width;
      expect(painter(tester).showsHours, isTrue);
      expect(
        painted,
        paints..everything((method, arguments) {
          if (method != #drawRect) return true;
          final bar = arguments.first as Rect;
          return bar.left >= 0 &&
              bar.right <= width + 1 &&
              bar.top >= -1e-9 &&
              bar.bottom <= 20 + 1e-9;
        }),
      );
      expect(painted, isNot(paintsExactlyCountTimes(#drawRect, 0)));
      expect(
        find.text('That week'),
        findsOneWidget,
        reason: 'the hours of the week stay beside the memory',
      );
    },
  );
}
