import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_years.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_year_labels.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/test_app.dart';
import '../test_utils.dart';

/// Ten years, all of them read.
TunnelYear _life() => buildTunnelYears(
  [
    for (var back = 0; back < 10; back++)
      TunnelSources(
        now: penguinTunnelNow.subtract(Duration(days: 364 * back)),
      ),
  ],
  lifeWeeks: 520,
  // Nothing was written down in 2022.
  lifeYears: const [2026, 2025, 2024, 2023, 2021, 2020, 2019, 2018, 2017],
);

void main() {
  late TunnelMotionController motion;
  late List<int> asked;

  Future<void> pump(
    WidgetTester tester, {
    double width = 358,
    double at = 0,
  }) async {
    final year = _life();
    asked = [];
    motion = TunnelMotionController(vsync: tester)
      ..setWeeks(year.weeks, edges: tunnelYearEdges(year))
      ..jumpToWeek(at);
    addTearDown(motion.dispose);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: TunnelYearLabels(
                year: year,
                motion: motion,
                onYear: asked.add,
              ),
            ),
          ),
        ),
        theme: ThemeData.dark(),
      ),
    );
  }

  Color? colorOf(WidgetTester tester, String year) =>
      tester.widget<Text>(find.text(year)).style?.color;

  testWidgets('name the years that hold something, the newest last', (
    tester,
  ) async {
    await pump(tester, width: 700);
    expect(
      [for (final it in tester.widgetList<Text>(find.byType(Text))) it.data],
      [for (final it in _life().lifeYears.reversed) '$it'],
    );
    expect(
      tester.getCenter(find.text('2026')).dx,
      greaterThan(tester.getCenter(find.text('2025')).dx),
    );
    await tester.tap(find.text('2023'));
    expect(asked, [2023]);
    expect(
      tester.getSemantics(find.text('2023')),
      isSemantics(label: '2023', isButton: true, isSelected: false),
    );
    final box = tester.getSize(
      find.ancestor(of: find.text('2023'), matching: find.byType(InkWell)),
    );
    expect(box.height, greaterThanOrEqualTo(40));
  });

  testWidgets('light the year the traveller is in, and keep it in sight', (
    tester,
  ) async {
    await pump(tester, width: 200);
    final lit = dsTokensLight.colors.interactive.enabled;
    final color = colorOf(tester, '2026');
    expect(color, isNot(colorOf(tester, '2025')));
    expect(color, isNotNull);
    expect(lit, isNotNull);
    expect(find.text('2017').hitTestable(), findsNothing);

    motion.jumpToWeek(500);
    await tester.pumpAndSettle();
    expect(find.text('2017').hitTestable(), findsOneWidget);
    expect(colorOf(tester, '2017'), color);
    expect(colorOf(tester, '2026'), isNot(color));

    motion.jumpToWeek(0);
    await tester.pumpAndSettle();
    expect(find.text('2026').hitTestable(), findsOneWidget);
  });

  testWidgets('start with the year the traveller is in already', (
    tester,
  ) async {
    await pump(tester, width: 200, at: 500);
    await tester.pump();
    expect(find.text('2017').hitTestable(), findsOneWidget);
  });

  testWidgets('follow another traveller', (tester) async {
    await pump(tester, width: 700);
    final before = motion;
    await pump(tester, width: 700);
    before.jumpToWeek(200);
    await tester.pump();
    final color = colorOf(tester, '2026');
    motion.jumpToWeek(110);
    await tester.pump();
    expect(colorOf(tester, '2024'), color);
  });
}
