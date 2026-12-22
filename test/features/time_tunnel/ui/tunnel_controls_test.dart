import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_controls.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_style.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/test_app.dart';
import '../test_utils.dart';

final _style = TunnelStyle.fromTokens(dsTokensDark);

void main() {
  late TunnelScene scene;
  late TunnelMotionController motion;
  late TunnelLabels labels;

  void build(WidgetTester tester, TunnelYear year) {
    scene = TunnelScene(year, freeMomentColor: _style.light);
    motion = TunnelMotionController(vsync: tester)..setWeeks(year.weeks);
    labels = tunnelTestLabels(scene, _style);
    addTearDown(motion.dispose);
    addTearDown(labels.dispose);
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
    testWidgets('says the date in focus, how far back, and the steps', (
      tester,
    ) async {
      build(tester, penguinTunnelYear());
      await pump(tester, TunnelReadout(scene: scene, motion: motion));

      expect(find.text('Dec 22, 2026'), findsOneWidget);
      expect(find.text('This week'), findsOneWidget);
      // The week's average, to the nearest hundred.
      final steps = (scene.goalValueAt(0)! / 100).round() * 100;
      expect(steps, inInclusiveRange(6000, 9000));
      final shown =
          '${steps ~/ 1000},${(steps % 1000).toString().padLeft(3, '0')}';
      expect(find.text('Avg. $shown steps a day'), findsOneWidget);

      motion.stepWeeks(1);
      await tester.pump();
      expect(find.text('Dec 15, 2026'), findsOneWidget);
      expect(find.text('One week back'), findsOneWidget);

      motion.stepWeeks(5);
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

    testWidgets('leaves the steps out when the week has no reading', (
      tester,
    ) async {
      build(tester, buildTunnelYear(TunnelSources(now: penguinTunnelNow)));
      await pump(tester, TunnelReadout(scene: scene, motion: motion));
      expect(find.text('This week'), findsOneWidget);
      expect(find.textContaining('steps a day'), findsNothing);
    });
  });

  group('TunnelHint', () {
    testWidgets('shows until the traveller first moves', (tester) async {
      build(tester, penguinTunnelYear());
      await pump(tester, TunnelHint(motion: motion));
      double opacity() =>
          tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

      expect(find.text('Pull down to drift back'), findsOneWidget);
      expect(opacity(), 1);

      motion
        ..travel(0.5)
        ..stop();
      await tester.pump();
      expect(opacity(), 0);
      await tester.pumpAndSettle();
      // Coming back to now does not bring it back.
      motion
        ..travel(-0.5)
        ..stop();
      await tester.pump();
      expect(opacity(), 0);
    });
  });

  group('TunnelWeekTimeLine', () {
    testWidgets('names the projects of the week in focus, with their time', (
      tester,
    ) async {
      build(tester, penguinTunnelYear());
      await pump(tester, TunnelWeekTimeLine(scene: scene, motion: motion));
      expect(find.text('Sardine supply run'), findsOneWidget);
      expect(find.text('11h 12m'), findsOneWidget);

      // Mid-September: the two with the most time, the most first.
      motion
        ..travel(motion.depths.zOf(13.5))
        ..stop();
      await tester.pump();
      final times = scene.timeAt(motion.tau);
      expect(times.length, greaterThanOrEqualTo(2));
      final names = tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data);
      expect(names.first, times.first.current.name);
      expect(names, hasLength(4));
      expect(names.elementAt(2), times[1].current.name);
      final dots = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(TunnelWeekTimeLine),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => (box.decoration as BoxDecoration).color);
      expect(dots, [for (final time in times.take(2)) time.current.color]);
    });

    testWidgets('says nothing for a week without tracked time', (tester) async {
      build(tester, buildTunnelYear(TunnelSources(now: penguinTunnelNow)));
      await pump(tester, TunnelWeekTimeLine(scene: scene, motion: motion));
      expect(find.byType(Text), findsNothing);
    });
  });

  group('TunnelYearStrip', () {
    Future<void> pumpStrip(WidgetTester tester) => pump(
      tester,
      TunnelYearStrip(
        scene: scene,
        motion: motion,
        style: _style,
        labels: labels,
      ),
    );

    testWidgets('tapping or dragging along it jumps to that place', (
      tester,
    ) async {
      build(tester, penguinTunnelYear());
      await pumpStrip(tester);
      final strip = tester.getRect(find.byType(TunnelYearStrip));
      expect(strip.width, 358);

      await tester.tapAt(strip.center);
      await tester.pump();
      expect(motion.fraction, closeTo(0.5, 0.01));

      await tester.tapAt(
        Offset(strip.left + strip.width * 0.25, strip.top + 10),
      );
      await tester.pump();
      expect(motion.fraction, closeTo(0.25, 0.01));

      // Dragging scrubs; the right end is now.
      await tester.dragFrom(
        Offset(strip.left + 40, strip.center.dy),
        Offset(strip.width, 0),
      );
      await tester.pump();
      expect(motion.fraction, 1);
      expect(motion.tau, 0);
    });

    testWidgets('is a slider whose value reads as a date', (tester) async {
      build(tester, penguinTunnelYear());
      await pumpStrip(tester);
      final slider = find.semantics.byLabel('Position in the year');
      SemanticsData data() => slider.evaluate().single.getSemanticsData();

      expect(data().flagsCollection.isSlider, isTrue);
      expect(data().value, 'Dec 22, 2026');
      // At now there is nothing later to go to.
      expect(data().increasedValue, 'Dec 22, 2026');
      expect(data().decreasedValue, 'Dec 15, 2026');

      tester.semantics.decrease(slider);
      await tester.pump();
      expect(motion.tau, 1);
      expect(data().value, 'Dec 15, 2026');
      expect(data().increasedValue, 'Dec 22, 2026');
      expect(data().decreasedValue, 'Dec 8, 2026');

      tester.semantics.increase(slider);
      await tester.pump();
      expect(motion.tau, 0);
    });

    group('painter', () {
      TunnelRecordingCanvas paint(Size size) {
        final canvas = TunnelRecordingCanvas();
        TunnelYearStripPainter(
          scene: scene,
          motion: motion,
          style: _style,
          labels: labels,
          barsHeight: 40,
          labelGap: 4,
        ).paint(canvas, size);
        return canvas;
      }

      TunnelYear yearOf(List<TunnelCurrent> currents) => TunnelYear(
        now: penguinTunnelNow,
        weeks: [
          for (final weight in [0.3, 3.0, 0.3])
            TunnelWeek(
              weight: weight,
              unmarkedWeight: weight,
              goalLevel: 0.5,
              goalValue: null,
            ),
        ],
        currents: currents,
        moments: const [],
      );
      TunnelCurrent project(String id, Color color, List<int> seconds) =>
          TunnelCurrent(
            id: id,
            name: id,
            kind: TunnelCurrentKind.project,
            color: color,
            home: Offset.zero,
            weekSeconds: seconds,
          );
      int seasonOf(int week) => _style
          .season(scene.year.dateAt(week + 0.5))
          .crest
          .withValues(alpha: 0.4)
          .toARGB32();

      testWidgets('draws a bar per week, as wide as the week is deep', (
        tester,
      ) async {
        build(tester, yearOf(const []));
        const size = Size(358, 64);
        final bars = paint(size).rects;
        expect(bars, hasLength(3));
        final depths = motion.depths;
        for (var week = 0; week < 3; week++) {
          final bar = bars[week].rect;
          // This week is at the right end, a year ago at the left.
          final right =
              (1 - depths.boundaries[week] / depths.total) * size.width;
          final left =
              (1 - depths.boundaries[week + 1] / depths.total) * size.width;
          expect(bar.left, closeTo(left, 1e-6));
          expect(bar.right, lessThanOrEqualTo(right));
          expect(bar.bottom, 40);
          // In a year without tracked time: its season, dimmed.
          expect(bars[week].color.toARGB32(), seasonOf(week));
        }
        // And as high as what the week holds.
        expect(bars[1].rect.height, 40);
        expect(bars[0].rect.height, lessThan(12));
        expect(bars[1].rect.width, greaterThan(bars[0].rect.width));
      });

      testWidgets('a bar is as high as the time tracked in the week, in the '
          'colours of its projects', (tester) async {
        const blue = Color(0xFF7FA8FF);
        const pink = Color(0xFFF27DB5);
        build(
          tester,
          yearOf([
            project('ice', blue, [3600, 0, 7200]),
            project('krill', pink, [10800, 0, 0]),
          ]),
        );
        final bars = paint(const Size(358, 64)).rects;
        int lit(Color color) => _style.lifted(color, 0.12).toARGB32();
        // The busiest week: its smaller part on top, the larger below.
        expect(bars[0].rect.height, 40);
        expect(bars[0].color.toARGB32(), lit(blue));
        expect(bars[1].color.toARGB32(), lit(pink));
        expect(bars[1].rect.height, closeTo(30, 1e-6));
        expect(bars[1].rect.bottom, 40);
        expect(bars[1].rect.width, bars[0].rect.width);
        // Nothing tracked, however much the week holds: low, in its season.
        expect(bars[2].rect.height, closeTo(40 * 0.14, 1e-6));
        expect(bars[2].color.toARGB32(), seasonOf(1));
        // Half the time of the busiest.
        expect(bars[3].rect.height, closeTo(40 * (0.14 + 0.86 / 2), 1e-6));
        expect(bars[3].color.toARGB32(), lit(blue));
      });

      testWidgets('in calendar time every bar is as wide as the next', (
        tester,
      ) async {
        build(tester, penguinTunnelYear());
        motion
          ..setReduceMotion(value: true)
          ..mode = TunnelTimeMode.calendar;
        final bars = paint(const Size(520, 64)).rects;
        expect({for (final bar in bars) bar.rect.left}, hasLength(52));
        for (final bar in bars) {
          expect(bar.rect.width, closeTo(9, 1e-6));
        }
      });

      testWidgets('marks the place in focus and names the months', (
        tester,
      ) async {
        build(tester, penguinTunnelYear());
        const size = Size(358, 64);
        motion.jumpToFraction(0.25);
        final canvas = paint(size);

        // A soft line under a crisp one, both at the playhead.
        expect(canvas.lines, hasLength(2));
        for (final line in canvas.lines) {
          expect(line.from.dx, closeTo(size.width * 0.25, 1e-6));
          expect(line.to.dx, line.from.dx);
          expect(line.to.dy, greaterThan(40));
        }
        expect(canvas.lines.last.width, closeTo(2, 1e-6));

        // Month names sit under the bars, and crowded ones are left out.
        expect(canvas.texts.length, inInclusiveRange(4, 12));
        final xs = [for (final text in canvas.texts) text.dx];
        for (var i = 1; i < xs.length; i++) {
          expect(xs[i], lessThan(xs[i - 1]));
        }
        for (final text in canvas.texts) {
          expect(text.dy, 44);
          expect(text.dx, greaterThanOrEqualTo(0));
        }
      });

      testWidgets('draws nothing for a year with no depth', (tester) async {
        build(
          tester,
          TunnelYear(
            now: penguinTunnelNow,
            weeks: const [],
            currents: const [],
            moments: const [],
          ),
        );
        final canvas = paint(const Size(358, 64));
        expect(canvas.rects, isEmpty);
        expect(canvas.lines, isEmpty);
      });

      testWidgets('repaints only when its inputs change', (tester) async {
        build(tester, penguinTunnelYear());
        TunnelYearStripPainter painter({
          TunnelScene? ofScene,
          TunnelStyle? ofStyle,
        }) => TunnelYearStripPainter(
          scene: ofScene ?? scene,
          motion: motion,
          style: ofStyle ?? _style,
          labels: labels,
          barsHeight: 40,
          labelGap: 4,
        );
        expect(painter().shouldRepaint(painter()), isFalse);
        expect(
          painter().shouldRepaint(
            painter(
              ofScene: TunnelScene(
                penguinTunnelYear(),
                freeMomentColor: _style.light,
              ),
            ),
          ),
          isTrue,
        );
        expect(
          painter().shouldRepaint(
            painter(ofStyle: TunnelStyle.fromTokens(dsTokensLight)),
          ),
          isTrue,
        );
      });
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

    testWidgets('at now the year can be played, calmly if picked', (
      tester,
    ) async {
      build(tester, penguinTunnelYear());
      await show(tester);
      expect(find.text('Back to today'), findsNothing);
      await tester.tap(find.text('Play my year'));
      await tester.tap(find.text('Calm'));
      expect(calls, ['play', 'calm']);
      DesignSystemChip chip() => tester.widget(find.byType(DesignSystemChip));
      expect(chip().selected, isFalse);
      motion.calm = true;
      await tester.pumpAndSettle();
      expect(chip().selected, isTrue);
    });

    testWidgets('further back there is a way home', (tester) async {
      build(tester, penguinTunnelYear());
      await show(tester);
      motion.stepWeeks(5);
      await tester.pump();
      expect(find.text('Play my year'), findsNothing);
      expect(find.text('Next memory'), findsNothing);
      await tester.tap(find.text('Back to today'));
      expect(calls, ['home']);
    });

    testWidgets('stepwise, the next memory is offered until the last', (
      tester,
    ) async {
      build(tester, penguinTunnelYear());
      await show(tester, stepwise: true);
      expect(find.text('Calm'), findsNothing);
      await tester.tap(find.text('Play my year'));
      motion.stepWeeks(5);
      await tester.pump();
      await tester.tap(find.text('Next memory'));
      expect(calls, ['next', 'next']);
      motion.jumpToFraction(0);
      await tester.pump();
      expect(find.text('Next memory'), findsNothing);
      expect(find.text('Back to today'), findsOneWidget);
    });

    testWidgets('an empty year has nothing to play', (tester) async {
      build(tester, buildTunnelYear(TunnelSources(now: penguinTunnelNow)));
      await show(tester);
      expect(find.text('Play my year'), findsNothing);
      expect(find.text('Calm'), findsNothing);
    });
  });
}
