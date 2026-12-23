import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/glass_action_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_years.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_goal.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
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

  /// [color] as the strip of [width] shows it around [x]: full at the playhead,
  /// dimmer away from there.
  Color dimmed(Color color, double x, double width) {
    final away = (x - motion.fraction * width).abs() / (width * 0.22);
    return Color.lerp(
      color,
      TunnelSceneHues.space,
      0.45 * tunnelSmoothStep(away.clamp(0.0, 1.0)),
    )!;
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

    testWidgets('the light can be picked, also where nothing lights it yet', (
      tester,
    ) async {
      var picks = 0;
      build(
        tester,
        buildTunnelYear(
          penguinTunnelSources().withGoal(const TunnelGoal(), const {}),
        ),
      );
      await pump(
        tester,
        TunnelReadout(scene: scene, motion: motion, onLight: () => picks++),
      );
      await tester.tap(find.text('What lights the year'));
      expect(picks, 1);
      await pump(tester, TunnelReadout(scene: scene, motion: motion));
      expect(find.text('What lights the year'), findsNothing);
    });

    testWidgets('what sits beside the date stays there, however long the name '
        'of the goal', (tester) async {
      for (final title in ['Swim', 'Swim to the far floe and back ' * 3]) {
        build(
          tester,
          buildTunnelYear(
            penguinTunnelSources().withGoal(
              TunnelGoal(
                id: 'g',
                title: title,
                unit: TunnelGoalUnit.hoursADay,
              ),
              {DateTime.utc(2026, 12, 20): 7},
            ),
          ),
        );
        await pump(
          tester,
          TunnelReadout(
            scene: scene,
            motion: motion,
            onLight: () {},
            trailing: const Text('switch'),
          ),
        );
        expect(
          tester.getTopLeft(find.text('switch')).dy,
          tester.getTopLeft(find.text('Dec 21, 2026')).dy,
        );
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

    testWidgets('quiet memories can be shown where there are any', (
      tester,
    ) async {
      // Also in a year that nothing lights.
      build(tester, buildTunnelYear(TunnelSources(now: penguinTunnelNow)));
      await pump(tester, TunnelReadout(scene: scene, motion: motion));
      final quiet = find.byKey(const ValueKey('timeTunnelShowQuiet'));
      expect(quiet, findsNothing);
      var asked = 0;
      for (final (isOn, icon) in [
        (false, LottiIcons.hidden),
        (true, LottiIcons.visible),
      ]) {
        await pump(
          tester,
          TunnelReadout(
            scene: scene,
            motion: motion,
            onQuiet: () => asked++,
            showsQuiet: isOn,
          ),
        );
        asked = 0;
        await tester.tap(quiet);
        expect(asked, 1);
        expect(
          find.descendant(of: quiet, matching: find.byIcon(icon)),
          findsOneWidget,
        );
        expect(
          tester.getSemantics(quiet),
          isSemantics(label: 'Show quiet memories', isToggled: isOn),
        );
      }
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
      expect(data().value, 'Dec 21, 2026');
      // At now there is nothing later to go to.
      expect(data().increasedValue, 'Dec 21, 2026');
      expect(data().decreasedValue, 'Dec 15, 2026');

      tester.semantics.decrease(slider);
      await tester.pump();
      expect(motion.tau, 1);
      expect(data().value, 'Dec 15, 2026');
      expect(data().increasedValue, 'Dec 21, 2026');
      expect(data().decreasedValue, 'Dec 8, 2026');

      tester.semantics.increase(slider);
      await tester.pump();
      expect(motion.tau, 0);
    });

    group('painter', () {
      TunnelRecordingCanvas paint(Size size, {DateTime? month}) {
        final canvas = TunnelRecordingCanvas();
        TunnelYearStripPainter(
          scene: scene,
          motion: motion,
          style: _style,
          labels: labels,
          barsHeight: 40,
          labelGap: 4,
          month: month,
        ).paint(canvas, size);
        return canvas;
      }

      TunnelYear yearOf(
        List<TunnelCurrent> currents, [
        Map<DateTime, Map<String?, int>> days = const {},
        Set<int>? litWeeks,
      ]) => TunnelYear(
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
        daySeconds: days,
        litWeeks: litWeeks,
      );
      TunnelCurrent category(String id, Color color) => TunnelCurrent(
        id: id,
        name: id,
        kind: TunnelCurrentKind.thread,
        color: color,
        home: Offset.zero,
      );
      Color seasonOf(int week) => _style
          .season(scene.year.dateAt(week + 0.5))
          .crest
          .withValues(alpha: 0.4);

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
          expect(
            bars[week].color,
            isSameColorAs(dimmed(seasonOf(week), bar.center.dx, size.width)),
          );
        }
        // And as high as what the week holds.
        expect(bars[1].rect.height, 40);
        expect(bars[0].rect.height, lessThan(12));
        expect(bars[1].rect.width, greaterThan(bars[0].rect.width));
      });

      testWidgets('marks the month the visit is about, from its first day to '
          'its last', (tester) async {
        build(tester, penguinTunnelYear());
        const size = Size(358, 64);
        final plain = paint(size).rects;
        final marked = paint(size, month: DateTime(2026, 11)).rects;
        expect(marked, hasLength(plain.length + 1));
        double xOf(DateTime at) =>
            (1 -
                motion.depths.zOf(scene.year.weeksBack(at)) /
                    motion.depths.total) *
            size.width;
        // Beneath the bars, so it comes first.
        final mark = marked.first.rect;
        expect(mark.left, closeTo(xOf(DateTime(2026, 11)), 1e-6));
        expect(mark.right, closeTo(xOf(DateTime(2026, 12)), 1e-6));
        // It leaves the names of the months alone.
        expect(mark.bottom, 40);

        // The month that runs ends at now; one the year does not hold has
        // nothing to mark.
        expect(
          paint(size, month: DateTime(2026, 12)).rects.first.rect.right,
          closeTo(size.width, 1e-6),
        );
        expect(
          paint(size, month: DateTime(2024, 5)).rects,
          hasLength(plain.length),
        );
      });

      testWidgets('a narrowed year dims the weeks that hold nothing of it', (
        tester,
      ) async {
        const blue = Color(0xFF7FA8FF);
        final days = {
          for (final day in [21, 14, 7])
            DateTime(2026, 12, day): <String?, int>{'colony': 3600},
        };
        List<Color> bars(Set<int>? lit) {
          build(tester, yearOf([category('colony', blue)], days, lit));
          return [
            for (final bar in paint(const Size(358, 64)).rects) bar.color,
          ];
        }

        final all = bars({0, 1, 2});
        final some = bars({1});
        // Dim says only that: being far from the traveller does not count.
        expect(all.toSet(), hasLength(1));
        expect(some[1], all[1]);
        for (final week in [0, 2]) {
          expect(
            some[week].computeLuminance(),
            lessThan(all[week].computeLuminance() / 3),
          );
          expect(some[week].a, 1);
        }
      });

      testWidgets('a bar is as high as the time tracked in the week, in the '
          'colours of its categories', (tester) async {
        const blue = Color(0xFF7FA8FF);
        const pink = Color(0xFFF27DB5);
        build(
          tester,
          yearOf(
            [category('krill', pink), category('ice', blue)],
            {
              DateTime(2026, 12, 21): {'ice': 3600, 'krill': 7200},
              DateTime(2026, 12, 16): {'krill': 3600},
              DateTime(2026, 12, 2): {'ice': 3600, null: 3600},
            },
          ),
        );
        final bars = paint(const Size(358, 64)).rects;
        // What bar [i] shows of [color].
        Matcher shown(int i, Color color) => isSameColorAs(
          dimmed(color, bars[i].rect.center.dx, 358),
        );
        Color lit(Color color) => _style.lifted(color, 0.12);
        // The busiest week: the busiest category of the year is at the bottom.
        expect(bars[0].rect.height, 40);
        expect(bars[0].color, shown(0, lit(blue)));
        expect(bars[1].color, shown(1, lit(pink)));
        expect(bars[1].rect.height, closeTo(30, 1e-6));
        expect(bars[1].rect.bottom, 40);
        expect(bars[1].rect.width, bars[0].rect.width);
        // Nothing tracked, however much the week holds: low, in its season.
        expect(bars[2].rect.height, closeTo(40 * 0.14, 1e-6));
        expect(bars[2].color, shown(2, seasonOf(1)));
        // Half the time of the busiest.
        expect(bars[3].rect.height, closeTo(40 * (0.14 + 0.86 / 2), 1e-6));
        expect(
          bars[3].color,
          shown(3, _style.light.withValues(alpha: 0.4)),
        );
        expect(bars[4].color, shown(4, lit(blue)));
      });

      testWidgets('shows the bars and months of the year in focus only', (
        tester,
      ) async {
        const hour = 3600;
        TunnelSources tracked(int back, int hours) {
          final now = penguinTunnelNow.subtract(Duration(days: 364 * back));
          return TunnelSources(
            now: now,
            categories: const [
              TunnelCategorySource(
                id: 'choir',
                name: 'Choir',
                color: Color(0xFF7FA8FF),
                place: 0,
              ),
            ],
            daySeconds: {
              for (var week = 0; week < 52; week++)
                DateTime(now.year, now.month, now.day - 7 * week - 3): {
                  'choir': hours * hour,
                },
            },
          );
        }

        build(
          tester,
          buildTunnelYears([
            tracked(0, 1),
            tracked(1, 40),
            tracked(2, 2),
          ], lifeWeeks: 156),
        );
        motion.setWeeks(scene.year.weeks, edges: scene.yearEdges);
        List<({Rect rect, Color color, bool shaded})> bars() =>
            paint(const Size(520, 64)).rects;

        // The one busy week of another year does not press these down.
        expect(bars(), hasLength(52));
        expect(bars().first.rect.height, closeTo(40, 1e-6));
        final months = paint(const Size(520, 64)).texts.length;

        motion.jumpToWeek(scene.yearEdges[1]);
        // From here to the first of January, a week cut off at the end.
        final older = bars();
        expect(older.length, scene.yearEdges[2].ceil() - 52);
        expect(older.first.rect.right, closeTo(520, 1));
        expect(older.last.rect.left, lessThanOrEqualTo(0));
        expect(older.first.rect.height, closeTo(40, 1e-6));
        expect(
          paint(const Size(520, 64)).texts.length,
          inInclusiveRange(months - 1, months + 1),
        );
        expect(
          paint(const Size(520, 64)).lines.last.from.dx,
          closeTo(520, 1e-6),
        );
      });

      testWidgets('is lit where the traveller is and dims away from there', (
        tester,
      ) async {
        build(tester, penguinTunnelYear());
        // The nearest and the farthest bar, before and after the way there.
        double light(int end) {
          final bars = paint(const Size(358, 64)).rects;
          return (end == 0 ? bars.first : bars.last).color.computeLuminance();
        }

        final nearHere = light(0);
        final farThere = light(1);
        motion.jumpToFraction(0);
        expect(light(0), lessThan(nearHere * 0.6));
        expect(light(1), greaterThan(farThere * 1.6));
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
        // With a handle on it, clear of the bars.
        final handle = canvas.circles.single;
        expect(handle.centre.dx, closeTo(size.width * 0.25, 1e-6));
        expect(handle.centre.dy + handle.radius, lessThan(0));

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
          legend: const Text('Kitchen'),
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
      motion.stepWeeks(5);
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
      motion.stepWeeks(5);
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Next memory'));
      expect(calls, ['next', 'next']);
      final legend = tester.getRect(find.text('Kitchen'));
      motion.jumpToFraction(0);
      await tester.pump();
      expect(tester.getRect(find.text('Kitchen')), legend);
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
