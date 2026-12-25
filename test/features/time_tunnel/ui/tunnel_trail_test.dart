import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_trail.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/test_app.dart';

void main() {
  const pebble = TunnelFilter(TunnelFilterKind.person, 'pebble');
  const shelf = TunnelFilter(TunnelFilterKind.project, 'shelf');
  late List<Object> asked;
  final chip = find.byKey(const ValueKey('timeTunnelFilter'));

  Future<void> pump(
    WidgetTester tester,
    List<TunnelTrailStep> steps, {
    bool withWeek = false,
    double width = 370,
  }) {
    asked = [];
    return tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: TunnelTrail(
                steps: steps,
                withWeek: withWeek,
                onStep: asked.add,
                onAll: () => asked.add('all'),
                onWeek: () => asked.add('week'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('the last step is a chip that widens rung by rung, and says '
      'so', (tester) async {
    const steps = [(filter: pebble, name: 'Pebble')];
    await pump(tester, steps);
    expect(find.text('With Pebble'), findsOneWidget);
    expect(find.byIcon(LottiIcons.person), findsOneWidget);
    expect(
      tester.getSemantics(chip).label,
      contains('With Pebble, Show all of that week'),
    );
    await tester.tap(chip);
    expect(asked, ['week']);

    await pump(tester, steps, withWeek: true);
    expect(find.text('That week'), findsOneWidget);
    expect(tester.getSemantics(chip).label, contains('Show everything'));
    await tester.tap(chip);
    // The person is a step to go back to now.
    await tester.tap(find.text('Pebble'));
    expect(asked, ['all', pebble]);
  });

  testWidgets('what is around an event says which', (tester) async {
    await pump(tester, const [
      (
        filter: TunnelFilter(TunnelFilterKind.event, 'liftoff'),
        name: 'Liftoff',
      ),
    ]);
    expect(find.text('Around Liftoff'), findsOneWidget);
    expect(find.byIcon(LottiIcons.calendar), findsOneWidget);
  });

  testWidgets('a month has no wider week: it widens to everything', (
    tester,
  ) async {
    await pump(tester, [
      (filter: TunnelFilter.month(DateTime(2026, 11)), name: 'November 2026'),
    ]);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.byIcon(LottiIcons.calendar), findsOneWidget);
    expect(
      tester.getSemantics(chip).label,
      contains('November 2026, Show everything'),
    );
  });

  testWidgets('every step before leads back to it', (tester) async {
    await pump(tester, const [
      (filter: pebble, name: 'Pebble'),
      (filter: shelf, name: 'Ice shelf'),
    ]);
    // Only a person is someone to be with.
    expect(
      find.descendant(of: chip, matching: find.text('Ice shelf')),
      findsOneWidget,
    );
    await tester.tap(find.text('Pebble'));
    await tester.tap(find.text('All'));
    expect(asked, [pebble, 'all']);
  });

  testWidgets('a way too long for the screen shows its end', (tester) async {
    await pump(tester, [
      (filter: pebble, name: 'Pebble of the far floe ' * 3),
      (filter: shelf, name: 'Ice shelf'),
    ], width: 200);
    expect(tester.takeException(), isNull);
    final trail = tester.getRect(find.byType(TunnelTrail));
    expect(tester.getRect(chip).right, lessThanOrEqualTo(trail.right));
    expect(tester.getRect(chip).left, greaterThanOrEqualTo(trail.left));
  });
}
