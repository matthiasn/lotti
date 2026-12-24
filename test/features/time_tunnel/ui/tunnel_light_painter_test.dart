import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_track.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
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
    // Then the light at the far end, in three soft gradients.
    for (final glow in canvas.rects.skip(1)) {
      expect(glow.rect, Offset.zero & _size);
      expect(glow.shaded, isTrue);
    }
    expect(canvas.rects, hasLength(4));
    // The walls and their strands, all added light; no month in two weeks.
    expect(canvas.meshes, [BlendMode.plus, BlendMode.plus]);
    expect(canvas.circles, isEmpty);
    expect(canvas.texts, isEmpty);
  });

  testWidgets('a current is one ribbon of added light', (
    tester,
  ) async {
    final bench = _Bench(
      tester,
      buildTunnelYear(TunnelSources(now: _now, projects: [_project()])),
    );
    final without = _Bench(tester, buildTunnelYear(TunnelSources(now: _now)));

    final canvas = bench.paint();

    expect(
      canvas.meshes,
      List.filled(without.paint().meshes.length + 1, BlendMode.plus),
    );
    // Its name is the one text more than the month names alone.
    expect(canvas.texts, hasLength(without.paint().texts.length + 1));
  });

  testWidgets('a thread is broader the more time went into its category', (
    tester,
  ) async {
    TunnelCategorySource category(String id, int place, int hours) =>
        TunnelCategorySource(
          id: id,
          name: id,
          color: _blue,
          place: place,
          weekSeconds: List.filled(tunnelWeekCount, hours * 3600),
        );
    Future<List<int>> pixels(List<TunnelCategorySource> categories) async {
      final bench = _Bench(
        tester,
        buildTunnelYear(TunnelSources(now: _now, categories: categories)),
      );
      final recorder = ui.PictureRecorder();
      bench.painter.paint(Canvas(recorder), _size);
      final picture = recorder.endRecording();
      final data = await tester.runAsync(() async {
        final image = await picture.toImage(
          _size.width.round(),
          _size.height.round(),
        );
        final bytes = await image.toByteData();
        image.dispose();
        return bytes!.buffer.asUint8List().toList();
      });
      picture.dispose();
      return data!;
    }

    // The scale is set by a second category, the same in all three.
    final other = category('habitat', 1, 40);
    final without = await pixels([other]);
    Future<int> lit(int hours) async {
      final drawn = await pixels([other, category('colony', 0, hours)]);
      final light = [
        for (var i = 2; i < drawn.length; i += 4) (drawn[i] - without[i]).abs(),
      ];
      // Against its own brightest spot, so more light alone is not width.
      final half = light.reduce(math.max) / 2;
      return light.where((value) => value > half).length;
    }

    final quiet = await lit(2);
    final busy = await lit(36);
    expect(quiet, greaterThan(0));
    expect(busy, greaterThan(2 * quiet));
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

    int ribbons() {
      months.motion.jumpToFraction(bench.motion.fraction);
      return bench.paint().meshes.length - months.paint().meshes.length;
    }

    // From now it lies beyond the far end.
    expect(ribbons(), 0);
    expect(names(bench, months), 0);

    // Coming closer it is a ribbon ahead, not yet named.
    bench.motion
      ..travel(0.75 * 24)
      ..stop();
    expect(ribbons(), 1);
    expect(names(bench, months), 0);

    // Inside its life it is named.
    bench.motion
      ..travel(0.75 * 11)
      ..stop();
    expect(bench.motion.tau, closeTo(35, 1e-9));
    expect(ribbons(), 1);
    expect(names(bench, months), 1);

    // Past its start there is nothing of it ahead.
    bench.motion
      ..travel(0.75 * 8)
      ..stop();
    expect(ribbons(), 0);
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
    expect(canvas.meshes.length, greaterThan(3));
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
    expect(point.scale, lessThan(tunnelCardAppearScale));
    // A glow in the colour of the current around a white core.
    final dot = far.circles.where((c) => _near(c.centre, point.at)).toList();
    expect(dot, hasLength(2));
    expect(dot.first.radius, closeTo(10 * (0.7 + 1.3 * point.scale), 1e-9));
    expect(dot.last.radius, lessThan(dot.first.radius));
    final thread = far.lines.singleWhere((l) => _near(l.from, point.at));
    expect(_near(thread.to, end.at), isTrue);

    // In focus: the card is there, so no point; the thread still ties it.
    bench.motion
      ..travel(bench.motion.depths.zOf(placed.tau))
      ..stop();
    final near = bench.paint();
    final focused = tunnelLayout(
      bench.scene.moments,
      bench.projection,
      bench.motion.depths,
    )[placed.moment.id]!;
    expect(focused.scale, closeTo(1.4, 1e-9));
    expect(near.circles.where((c) => _near(c.centre, focused.centre)), isEmpty);
    expect(
      near.lines.singleWhere((l) => _near(l.from, focused.centre)).width,
      closeTo(1.1 * 1.4, 1e-6),
    );

    // Once passed, it is gone altogether.
    bench.motion
      ..travel(1)
      ..stop();
    expect(bench.paint().circles, isEmpty);
  });

  // A card on the way from memory to memory is not at the end of its thread.
  testWidgets('from memory to memory no thread ties a card', (tester) async {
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

    bench.motion.setWeeks(
      bench.scene.year.weeks,
      moments: bench.scene.moments,
      track: TunnelTrack.through(bench.scene.moments),
    );
    await tester.pumpAndSettle();
    expect(bench.motion.tau, closeTo(placed.tau, 1e-9));
    final flying = bench.motion.layoutOf(
      bench.scene.moments,
      bench.projection,
    )[placed.moment.id]!;
    expect(flying.opacity, 1);
    expect(
      bench.paint().lines.where((l) => _near(l.from, flying.centre)),
      isEmpty,
    );
  });

  testWidgets('the more an event was liked, the brighter its point', (
    tester,
  ) async {
    // How bright the screen is where its point is.
    Future<int> lightWith(double stars) async {
      final bench = _Bench(
        tester,
        buildTunnelYear(
          TunnelSources(
            now: _now,
            events: [
              TunnelEventSource(
                id: 'liftoff',
                at: _back(8),
                title: 'Lift-off',
                stars: stars,
              ),
            ],
          ),
        ),
      );
      final placed = bench.scene.moments.single;
      final point = bench.onScreen(placed.anchor, placed.tau).at;
      final recorder = ui.PictureRecorder();
      bench.painter.paint(Canvas(recorder), _size);
      final width = _size.width.toInt();
      final image = recorder.endRecording().toImageSync(
        width,
        _size.height.toInt(),
      );
      addTearDown(image.dispose);
      final pixels = await image.toByteData();
      final at = 4 * (point.dy.round() * width + point.dx.round() + 3);
      return [for (var i = 0; i < 3; i++) pixels!.getUint8(at + i)].sum;
    }

    final light = await tester.runAsync(
      () async => [
        for (final stars in [1.0, 0.0, 5.0]) await lightWith(stars),
      ],
    );
    expect(light![0], lessThan(light[1]));
    expect(light[1], lessThan(light[2]));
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
    final dot = bench.paint().circles.firstWhere(
      (c) => _near(c.centre, point.at),
    );
    expect(dot.radius, closeTo(15 * (0.7 + 1.3 * point.scale), 1e-9));
  });

  testWidgets('a check-in is a smaller, warm point', (tester) async {
    final bench = _Bench(
      tester,
      buildTunnelYear(
        TunnelSources(
          now: _now,
          checkIns: [
            TunnelCheckInSource(
              id: 'said',
              at: _back(8),
              checkIn: const TunnelCheckIn(
                kind: TunnelCheckInKind.goal,
                name: 'Ice journal',
                path: '/goals/details/coach/entries/said',
                summary: 'The choir stayed on.',
              ),
            ),
          ],
        ),
      ),
    );
    final placed = bench.scene.moments.single;
    final point = bench.onScreen(placed.anchor, placed.tau);
    final dot = bench.paint().circles.firstWhere(
      (c) => _near(c.centre, point.at),
    );
    expect(placed.color, TunnelSceneHues.warm);
    expect(dot.radius, closeTo(6 * (0.7 + 1.3 * point.scale), 1e-9));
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
    int motes(TunnelRecordingCanvas canvas) => canvas.lines.length;

    final weak = motes(_Bench(tester, year(0)).paint());
    final strong = motes(_Bench(tester, year(1)).paint());

    expect(weak, greaterThan(3));
    expect(strong, greaterThan(weak * 2));
  });

  testWidgets('a fling draws the dust out into streaks', (tester) async {
    final bench = _Bench(tester, buildTunnelYear(TunnelSources(now: _now)));
    double longest() => bench
        .paint()
        .lines
        .map((l) => (l.to - l.from).distance)
        .reduce(math.max);
    bench.motion
      ..travel(6)
      ..stop();
    final still = longest();
    bench.motion.dragEnd(1200);
    expect(bench.motion.speed, closeTo(16.8, 1e-9));
    expect(longest(), greaterThan(still * 3));
    // A finger on the screen holds the scene still again.
    bench.motion.dragStart();
    expect(bench.motion.speed, 0);
    expect(longest(), still);
  });

  testWidgets('names in one place are written one below the other', (
    tester,
  ) async {
    TunnelCurrent current(String name) => TunnelCurrent(
      id: name,
      name: name,
      kind: TunnelCurrentKind.project,
      color: _blue,
      home: const Offset(0, 40),
      intensity: List.filled(52, 1),
    );
    final bench = _Bench(
      tester,
      TunnelYear(
        now: _now,
        weeks: List.filled(
          52,
          const TunnelWeek(
            weight: 1,
            unmarkedWeight: 1,
            goalLevel: 0.5,
            goalValue: null,
          ),
        ),
        currents: [current('Project a'), current('Project b')],
        moments: const [],
      ),
    );
    final size = bench.labels.names['Project a']!.size;
    var together = 0;
    for (var step = 0; step < 300; step++) {
      bench.motion
        ..travel(0.1)
        ..stop();
      // The names are painted last, after the months.
      final texts = bench.paint().texts;
      final [a, b] = [
        for (final at in texts.sublist(texts.length - 2)) at & size,
      ];
      final shared = a.intersect(b);
      if (shared.width < 6) continue;
      expect(shared.height, lessThanOrEqualTo(1e-6), reason: 'step $step');
      if ((b.top - a.bottom).abs() < 1e-6) together++;
    }
    expect(together, greaterThan(0));
  });

  testWidgets('a month gives way to the name of a line', (tester) async {
    TunnelYear year(List<TunnelCurrent> currents) => TunnelYear(
      now: _now,
      weeks: List.filled(
        52,
        const TunnelWeek(
          weight: 1,
          unmarkedWeight: 1,
          goalLevel: 0.5,
          goalValue: null,
        ),
      ),
      currents: currents,
      moments: const [],
    );
    // In the upper left, where the months pass.
    final named = _Bench(
      tester,
      year([
        TunnelCurrent(
          id: 'colony',
          name: 'Colony',
          kind: TunnelCurrentKind.thread,
          color: _blue,
          home: const Offset(-95, -150),
          intensity: List.filled(52, 1),
        ),
      ]),
    );
    final bare = _Bench(tester, year(const []));
    final label = named.labels.names['colony']!.size;
    var hidden = 0;
    for (var step = 0; step < 120; step++) {
      for (final bench in [named, bare]) {
        bench.motion
          ..travel(0.1)
          ..stop();
      }
      final texts = named.paint().texts;
      final name = (texts.removeLast() & label).deflate(3);
      // Written nowhere on the name; the other months are where they were.
      final months = bare.paint().texts;
      for (final month in months) {
        if (texts.contains(month)) {
          expect(name.contains(month), isFalse, reason: 'step $step');
        } else {
          hidden++;
        }
      }
    }
    expect(hidden, greaterThan(0));
  });

  testWidgets('a name gives way to a card in front of it', (tester) async {
    TunnelYear year({required bool withCard}) => TunnelYear(
      now: _now,
      weeks: List.filled(
        52,
        const TunnelWeek(
          weight: 1,
          unmarkedWeight: 1,
          goalLevel: 0.5,
          goalValue: null,
        ),
      ),
      currents: [
        TunnelCurrent(
          id: 'waddle',
          name: 'Project Waddle',
          kind: TunnelCurrentKind.project,
          color: _blue,
          home: const Offset(0, 40),
          intensity: List.filled(52, 1),
        ),
      ],
      moments: [
        if (withCard)
          for (var i = 0; i < 6; i++)
            TunnelMoment(
              id: 'm$i',
              at: _back(4 + i * 0.01),
              title: 'm$i',
              cue: '',
              weight: 1,
            ),
      ],
    );
    final open = _Bench(tester, year(withCard: false));
    final covered = _Bench(tester, year(withCard: true));
    for (final bench in [open, covered]) {
      bench.motion
        ..travel(bench.motion.depths.zOf(4))
        ..stop();
    }
    // Six cards of one hour fill the screen, the name's place included.
    expect(covered.paint().texts.length, open.paint().texts.length - 1);
  });

  testWidgets('month names come into view along the path', (tester) async {
    final bench = _Bench(tester, buildTunnelYear(TunnelSources(now: _now)));
    final canvas = bench.paint();
    // December, November, October and September start within 18 weeks.
    expect(canvas.texts, hasLength(4));
    // Each fades through its own layer.
    expect(canvas.layers, 4);

    bench.motion
      ..travel(0.75 * 30)
      ..stop();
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
    bench.motion
      ..travel(12)
      ..stop();
    expect(bench.paint().meshes, isNotEmpty);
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
