import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/glass_action_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_years.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_goal.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_controls.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/test_app.dart';
import '../test_utils.dart';

void main() {
  late TunnelScene scene;
  late TunnelMotionController motion;

  void build(WidgetTester tester, TunnelYear year) {
    scene = TunnelScene(
      year,
      freeMomentColor: dsTokensDark.colors.text.highEmphasis,
    );
    motion = TunnelMotionController(vsync: tester)..setWeeks(year.weeks);
    addTearDown(motion.dispose);
  }

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    makeTestableWidgetNoScroll(
      Scaffold(
        body: Center(child: SizedBox(width: 358, child: child)),
      ),
      theme: ThemeData.dark(),
    ),
  );

  group('TunnelReadout', () {
    testWidgets('says how much of the goal the week had, in its unit', (
      tester,
    ) async {
      for (final (unit, unitName, value, line) in [
        (TunnelGoalUnit.reading, 'kg', 9.5, 'Chores: avg. 9.5 kg'),
        (TunnelGoalUnit.reading, null, 9.5, 'Chores: avg. 9.5'),
        (TunnelGoalUnit.hoursADay, null, 1.5, 'Chores: avg. 1.5 h a day'),
        (TunnelGoalUnit.minutesADay, null, 4, 'Chores: avg. 4 min a day'),
        (TunnelGoalUnit.timesAWeek, null, 1, 'Chores: 7 times that week'),
      ]) {
        build(
          tester,
          buildTunnelYear(
            penguinTunnelSources().withGoal(
              TunnelGoal(
                id: 'g',
                title: 'Chores',
                unit: unit,
                unitName: unitName,
              ),
              {
                for (var back = 1; back <= 14; back++)
                  DateTime.utc(2026, 12, 22 - back): value,
              },
            ),
          ),
        );
        await pump(tester, TunnelReadout(scene: scene, motion: motion));
        expect(find.text(line), findsOneWidget, reason: line);
      }
    });

    testWidgets('says the date in focus, how far back, and the steps', (
      tester,
    ) async {
      build(tester, penguinTunnelYear());
      await pump(tester, TunnelReadout(scene: scene, motion: motion));

      expect(find.text('Dec 21, 2026'), findsOneWidget);
      expect(find.text('This week'), findsOneWidget);
      // The week's average, to the nearest hundred.
      final steps = (scene.goalValueAt(0)! / 100).round() * 100;
      expect(steps, inInclusiveRange(6000, 9000));
      final shown =
          '${steps ~/ 1000},${(steps % 1000).toString().padLeft(3, '0')}';
      expect(find.text('Avg. $shown steps a day'), findsOneWidget);

      motion.jumpToWeek(motion.tau + 1);
      await tester.pump();
      expect(find.text('Dec 15, 2026'), findsOneWidget);
      expect(find.text('One week back'), findsOneWidget);

      motion.jumpToWeek(motion.tau + 5);
      await tester.pump();
      expect(find.text('Nov 10, 2026'), findsOneWidget);
      expect(find.text('6 weeks back'), findsOneWidget);
      // The expedition weeks were the strongest of the year.
      expect(find.text('Avg. 12,600 steps a day'), findsOneWidget);
    });

    testWidgets('rounds to the nearest week', (tester) async {
      build(tester, penguinTunnelYear());
      await pump(tester, TunnelReadout(scene: scene, motion: motion));
      motion
        ..travel(motion.depths.zOf(0.4))
        ..stop();
      await tester.pump();
      expect(find.text('This week'), findsOneWidget);
      motion
        ..travel(motion.depths.zOf(1.6) - motion.cameraZ)
        ..stop();
      await tester.pump();
      expect(find.text('2 weeks back'), findsOneWidget);
    });

    testWidgets('counts in years once it is two of them back', (tester) async {
      build(
        tester,
        buildTunnelYears([
          for (var back = 0; back < 4; back++)
            TunnelSources(
              now: penguinTunnelNow.subtract(Duration(days: 364 * back)),
            ),
        ], lifeWeeks: 208),
      );
      await pump(tester, TunnelReadout(scene: scene, motion: motion));
      for (final (weeks, text) in [
        (103.0, '103 weeks back'),
        (104.0, '2 years back'),
        (160.0, '3 years back'),
      ]) {
        motion.jumpToWeek(weeks);
        await tester.pump();
        expect(find.text(text), findsOneWidget);
      }
    });

    testWidgets('leaves the steps out when the week has no reading', (
      tester,
    ) async {
      build(tester, buildTunnelYear(TunnelSources(now: penguinTunnelNow)));
      await pump(tester, TunnelReadout(scene: scene, motion: motion));
      expect(find.text('This week'), findsOneWidget);
      expect(find.textContaining('steps a day'), findsNothing);
    });
  });

  group('TunnelActions', () {
    late List<String> calls;

    Future<void> show(WidgetTester tester, {bool stepwise = false}) {
      calls = [];
      motion.setWeeks(scene.year.weeks, moments: scene.moments);
      return pump(
        tester,
        TunnelActions(
          motion: motion,
          stepwise: stepwise,
          onPlay: () => calls.add('play'),
          onNext: () => calls.add('next'),
          onHome: () => calls.add('home'),
          onCalm: () => calls.add('calm'),
        ),
      );
    }

    DsGlassRoundButton button(WidgetTester tester, String key) => tester.widget(
      find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(DsGlassRoundButton),
        matchRoot: true,
      ),
    );

    testWidgets('at now the year can be played, calmly if picked', (
      tester,
    ) async {
      build(tester, penguinTunnelYear());
      await show(tester);
      expect(find.text('Today').hitTestable(), findsNothing);
      await tester.tap(find.bySemanticsLabel('Play my year'));
      await tester.tap(find.bySemanticsLabel('Calm'));
      expect(calls, ['play', 'calm']);
      expect(button(tester, 'timeTunnelCalm').outlineColor, isNull);
      SemanticsNode calm() =>
          tester.getSemantics(find.byKey(const ValueKey('timeTunnelCalm')));
      expect(calm(), isSemantics(label: 'Calm', isToggled: false));
      motion.calm = true;
      await tester.pumpAndSettle();
      expect(button(tester, 'timeTunnelCalm').outlineColor, isNotNull);
      expect(calm(), isSemantics(label: 'Calm', isToggled: true));
    });

    testWidgets('further back it plays on from the same place, and there is a '
        'way home', (tester) async {
      build(tester, penguinTunnelYear());
      await show(tester);
      final play = tester.getRect(find.bySemanticsLabel('Play my year'));
      final calm = tester.getRect(find.bySemanticsLabel('Calm'));
      motion.jumpToWeek(motion.tau + 5);
      await tester.pump();
      expect(tester.getRect(find.bySemanticsLabel('Play my year')), play);
      expect(tester.getRect(find.bySemanticsLabel('Calm')), calm);
      expect(find.bySemanticsLabel('Next memory'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Play my year'));
      await tester.tap(find.text('Today'));
      expect(calls, ['play', 'home']);
      expect(find.bySemanticsLabel('Back to today'), findsOneWidget);
    });

    testWidgets('play is the pause while the ride goes', (tester) async {
      build(tester, penguinTunnelYear());
      await show(tester);
      expect(button(tester, 'timeTunnelPlay').icon, LottiIconsFilled.play);
      motion.play(onEnd: () {});
      await tester.pump();
      expect(button(tester, 'timeTunnelPlay').icon, LottiIconsFilled.pause);
      expect(find.bySemanticsLabel('Pause'), findsOneWidget);
      motion.stopRide();
      await tester.pump();
      expect(find.bySemanticsLabel('Play my year'), findsOneWidget);
    });

    testWidgets('stepwise, the next memory is offered until the last', (
      tester,
    ) async {
      build(tester, penguinTunnelYear());
      await show(tester, stepwise: true);
      expect(find.bySemanticsLabel('Calm'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Next memory'));
      motion.jumpToWeek(motion.tau + 5);
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Next memory'));
      expect(calls, ['next', 'next']);
      motion.jumpToWeek(52);
      await tester.pump();
      expect(
        find.bySemanticsLabel('Next memory').hitTestable(),
        findsNothing,
      );
      expect(find.text('Today').hitTestable(), findsOneWidget);
    });

    testWidgets('an empty year has nothing to play', (tester) async {
      build(tester, buildTunnelYear(TunnelSources(now: penguinTunnelNow)));
      await show(tester);
      expect(find.bySemanticsLabel('Play my year'), findsNothing);
      expect(find.bySemanticsLabel('Calm'), findsNothing);
    });
  });
}
