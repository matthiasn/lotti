import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_light_painter.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_style.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils.dart';

final _style = TunnelStyle.fromTokens(dsTokensDark);
final _now = DateTime(2026, 12, 22);
const Size _size = tunnelDesignSize;
const _blue = Color(0xFF7FA8FF);
const _mint = Color(0xFF62E0B8);

DateTime _back(double weeks) => _now.subtract(
  Duration(microseconds: (weeks * 7 * Duration.microsecondsPerDay).round()),
);

TunnelProjectSource _project({DateTime? createdAt, DateTime? endedAt}) =>
    TunnelProjectSource(
      id: 'waddle',
      title: 'Project Waddle',
      color: _blue,
      createdAt: createdAt ?? DateTime(2024),
      endedAt: endedAt,
      weekSeconds: List.filled(tunnelWeekCount, 3600),
    );

/// A painter over a year, with the canvas it last painted on.
class _Bench {
  new(WidgetTester tester, TunnelYear year)
    : scene = TunnelScene(year, freeMomentColor: _style.light),
      motion = TunnelMotionController(vsync: tester) {
    motion.setWeeks(year.weeks);
    labels = tunnelTestLabels(scene, _style);
    addTearDown(motion.dispose);
    addTearDown(labels.dispose);
  }

  final TunnelScene scene;
  final TunnelMotionController motion;
  late final TunnelLabels labels;

  TunnelLightPainter get painter => TunnelLightPainter(
    scene: scene,
    motion: motion,
    style: _style,
    labels: labels,
  );

  TunnelRecordingCanvas paint([Size size = _size]) {
    final canvas = TunnelRecordingCanvas();
    painter.paint(canvas, size);
    return canvas;
  }

  TunnelProjection get projection =>
      TunnelProjection(size: _size, cameraZ: motion.cameraZ);

  /// Where the design-frame point [at] at [tau] weeks back is on screen.
  ({Offset at, double scale}) onScreen(Offset at, double tau) {
    final q = projection.project(at.dx, at.dy, motion.depths.zOf(tau));
    return (at: Offset(q.x, q.y), scale: q.scale);
  }
}

bool _near(Offset a, Offset b) => (a - b).distance < 1e-6;

void main() {
  testWidgets('an empty year is space, a glow and dust', (tester) async {
    final bench = _Bench(
      tester,
      buildTunnelYear(TunnelSources(now: _now), weekCount: 2),
    );
    final canvas = bench.paint();

    // The dark of space goes down first, over the whole canvas.
    expect(canvas.rects.first.rect, Offset.zero & _size);
    expect(canvas.rects.first.color.toARGB32(), _style.space.toARGB32());
    expect(canvas.rects.first.shaded, isFalse);
    // Then the light of the week in focus, as a gradient.
    expect(canvas.rects[1].rect, Offset.zero & _size);
    expect(canvas.rects[1].shaded, isTrue);
    expect(canvas.ribbons, isEmpty);
    expect(canvas.lines, isEmpty);
    expect(canvas.texts, isEmpty);
  });

  testWidgets('a current is a ribbon of four layers of added light', (
    tester,
  ) async {
    final bench = _Bench(
      tester,
      buildTunnelYear(TunnelSources(now: _now, projects: [_project()])),
    );
    final without = _Bench(tester, buildTunnelYear(TunnelSources(now: _now)));

    final canvas = bench.paint();

    expect(canvas.ribbons, List.filled(4, BlendMode.plus));
    // Its name is the one text more than the month names alone.
    expect(canvas.texts, hasLength(without.paint().texts.length + 1));
    expect(without.paint().ribbons, isEmpty);
  });

  testWidgets('a finished project shows only where it was alive', (
    tester,
  ) async {
    final bench = _Bench(
      tester,
      buildTunnelYear(
        TunnelSources(
          now: _now,
          projects: [_project(createdAt: _back(40), endedAt: _back(30))],
        ),
      ),
    );
    final months = _Bench(tester, buildTunnelYear(TunnelSources(now: _now)));
    int names(_Bench of, _Bench plain) {
      plain.motion.jumpToFraction(of.motion.fraction);
      return of.paint().texts.length - plain.paint().texts.length;
    }

    // From now it lies beyond the far end.
    expect(bench.paint().ribbons, isEmpty);
    expect(names(bench, months), 0);

    // Coming closer it is a ribbon ahead, not yet named.
    bench.motion.travel(0.75 * 24);
    expect(bench.paint().ribbons, hasLength(4));
    expect(names(bench, months), 0);

    // Inside its life it is named.
    bench.motion.travel(0.75 * 11);
    expect(bench.motion.tau, closeTo(35, 1e-9));
    expect(bench.paint().ribbons, hasLength(4));
    expect(names(bench, months), 1);

    // Past its start there is nothing of it ahead.
    bench.motion.travel(0.75 * 8);
    expect(bench.paint().ribbons, isEmpty);
    expect(names(bench, months), 0);
  });

  testWidgets('a person shows a bead of light at each contact in view', (
    tester,
  ) async {
    final bench = _Bench(
      tester,
      buildTunnelYear(
        TunnelSources(
          now: _now,
          people: [
            TunnelPersonSource(
              id: 'pebble',
              name: 'Pebble',
              color: _mint,
              checkIns: [_back(2), _back(5), _back(40)],
            ),
          ],
        ),
      ),
    );
    final path = bench.scene.paths['pebble']!;
    final canvas = bench.paint();

    for (final tau in [2.0, 5.0]) {
      final bead = bench.onScreen(path.positionAt(tau), tau);
      final drawn = canvas.circles.where((c) => _near(c.centre, bead.at));
      expect(drawn, hasLength(1), reason: 'contact $tau weeks back');
      expect(drawn.single.radius, closeTo(math.max(3, 13 * bead.scale), 1e-9));
      expect(drawn.single.blendMode, BlendMode.plus);
    }
    // The contact forty weeks back is far beyond the far end.
    final far = bench.onScreen(path.positionAt(40), 40);
    expect(canvas.circles.where((c) => _near(c.centre, far.at)), isEmpty);
    // A lit stretch around each contact in view.
    expect(canvas.ribbons.length, greaterThanOrEqualTo(4));
  });

  testWidgets('a far moment is a point on a thread; up close the card takes '
      'over and only the thread stays', (tester) async {
    final bench = _Bench(
      tester,
      buildTunnelYear(
        TunnelSources(
          now: _now,
          projects: [_project()],
          events: [
            TunnelEventSource(
              id: 'liftoff',
              at: _back(8),
              title: 'Lift-off',
              projectId: 'waddle',
            ),
          ],
        ),
      ),
    );
    final placed = bench.scene.moments.single;

    final far = bench.paint();
    final point = bench.onScreen(placed.anchor, placed.tau);
    final end = bench.onScreen(placed.threadEnd!, placed.tau);
    expect(point.scale, lessThan(0.34));
    final dot = far.circles.where((c) => _near(c.centre, point.at));
    expect(dot, hasLength(1));
    expect(dot.single.radius, closeTo(10 * (0.55 + point.scale), 1e-9));
    final thread = far.lines.single;
    expect(_near(thread.from, point.at), isTrue);
    expect(_near(thread.to, end.at), isTrue);
    expect(thread.color.a, closeTo(0.45 * tunnelCardFade(8 * 0.75 - 0), 0.2));

    // In focus: the card is there, so no point; the thread still ties it.
    bench.motion.travel(bench.motion.depths.zOf(placed.tau));
    final near = bench.paint();
    final focused = bench.onScreen(placed.anchor, placed.tau);
    expect(focused.scale, 1);
    expect(near.circles.where((c) => _near(c.centre, focused.at)), isEmpty);
    expect(_near(near.lines.single.from, focused.at), isTrue);
    expect(near.lines.single.width, closeTo(1.1, 1e-6));

    // Once passed, it is gone altogether.
    bench.motion.travel(1);
    expect(bench.paint().lines, isEmpty);
  });

  testWidgets('a summary shows as a larger point than an event', (
    tester,
  ) async {
    final bench = _Bench(
      tester,
      buildTunnelYear(
        TunnelSources(
          now: _now,
          projects: [
            TunnelProjectSource(
              id: 'waddle',
              title: 'Project Waddle',
              color: _blue,
              createdAt: _back(20),
              endedAt: _back(8),
              completed: true,
              weekSeconds: List.filled(tunnelWeekCount, 3600),
            ),
          ],
        ),
      ),
    );
    final placed = bench.scene.moments.single;
    final point = bench.onScreen(placed.anchor, placed.tau);
    final dot = bench.paint().circles.singleWhere(
      (c) => _near(c.centre, point.at),
    );
    expect(dot.radius, closeTo(15 * (0.55 + point.scale), 1e-9));
  });

  testWidgets('dust is denser where the weeks were strong', (tester) async {
    TunnelYear year(double level) => TunnelYear(
      now: _now,
      weeks: List.filled(
        52,
        TunnelWeek(
          weight: 1,
          unmarkedWeight: 1,
          goalLevel: level,
          goalValue: null,
        ),
      ),
      currents: const [],
      moments: const [],
    );
    int motes(TunnelRecordingCanvas canvas) =>
        canvas.rects.length + canvas.circles.length;

    final weak = motes(_Bench(tester, year(0)).paint());
    final strong = motes(_Bench(tester, year(1)).paint());

    expect(weak, greaterThan(3));
    expect(strong, greaterThan(weak * 2));
  });

  testWidgets('month names come into view along the path', (tester) async {
    final bench = _Bench(tester, buildTunnelYear(TunnelSources(now: _now)));
    final canvas = bench.paint();
    // December, November, October and September start within 18 weeks.
    expect(canvas.texts, hasLength(4));
    // Each fades through its own layer.
    expect(canvas.layers, 4);

    bench.motion.travel(0.75 * 30);
    expect(bench.paint().texts, isNotEmpty);
  });

  testWidgets('paints at any size', (tester) async {
    final bench = _Bench(tester, penguinTunnelYear());
    for (final size in [
      Size.zero,
      const Size(120, 80),
      const Size(1280, 800),
    ]) {
      // Regression: a canvas too small for names used to throw.
      final canvas = bench.paint(size);
      expect(canvas.rects.first.rect, Offset.zero & size);
    }
    // Too small for names, large enough for the light.
    expect(
      bench.paint(const Size(120, 80)).texts.length,
      lessThan(
        bench.paint().texts.length,
      ),
    );
    bench.motion.travel(12);
    expect(bench.paint().ribbons, isNotEmpty);
  });

  testWidgets('repaints only when the year, style or labels change', (
    tester,
  ) async {
    final bench = _Bench(tester, penguinTunnelYear());
    final other = _Bench(tester, penguinTunnelYear());
    expect(bench.painter.shouldRepaint(bench.painter), isFalse);
    expect(bench.painter.shouldRepaint(other.painter), isTrue);
    for (final changed in [
      TunnelLightPainter(
        scene: bench.scene,
        motion: bench.motion,
        style: TunnelStyle.fromTokens(dsTokensLight),
        labels: bench.labels,
      ),
      TunnelLightPainter(
        scene: bench.scene,
        motion: bench.motion,
        style: _style,
        labels: other.labels,
      ),
      TunnelLightPainter(
        scene: bench.scene,
        motion: other.motion,
        style: _style,
        labels: bench.labels,
      ),
    ]) {
      expect(bench.painter.shouldRepaint(changed), isTrue);
    }
  });
}
