import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:lotti/features/time_tunnel/logic/tunnel_currents.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_style.dart';
import 'package:material_ui/material_ui.dart';

/// The cross-section of a ribbon from its centre line out: how far each lane
/// lies from the centre, as a share of the halo, and how bright it is. Light
/// blends between lanes, so the ribbon has no edges.
const List<({double at, double light})> _ribbonLanes = [
  (at: -1, light: 0),
  (at: -0.6, light: 0.045),
  (at: -0.34, light: 0.15),
  (at: -0.16, light: 0.45),
  (at: 0, light: 1),
  (at: 0.16, light: 0.45),
  (at: 0.34, light: 0.15),
  (at: 0.6, light: 0.045),
  (at: 1, light: 0),
];

/// The name of a current, where it is written this frame.
typedef _PlacedName = ({TextPainter label, Rect rect, double opacity});

/// The halo is this many times as wide as the ribbon itself.
const double _haloWidth = 5.5;

/// A thread is a broad band instead: even light across, soft at the edges, so
/// its width can be read.
const List<({double at, double light})> _threadLanes = [
  (at: -1, light: 0),
  (at: -0.72, light: 0.5),
  (at: -0.4, light: 0.9),
  (at: 0, light: 1),
  (at: 0.4, light: 0.9),
  (at: 0.72, light: 0.5),
  (at: 1, light: 0),
];
const double _threadHaloWidth = 1.4;

/// How finely the walls are drawn: steps around, and depths along.
const int _wallSteps = 72;
final List<double> _wallDepths = [
  for (var i = 0; i <= 30; i++)
    tunnelNearDepth * 0.8 +
        (tunnelFarDepth - tunnelNearDepth * 0.8) * math.pow(i / 30, 1.5),
];

/// The unit circle at every wall step, closed.
final List<Offset> _round = [
  for (var i = 0; i <= _wallSteps; i++)
    Offset.fromDirection(2 * math.pi * i / _wallSteps),
];

typedef _Sample = ({
  Offset at,
  double scale,
  double light,
  double gain,
  double presence,
  double fade,
});

/// Everything in the tunnel that is made of light: the glow at the far end,
/// the aurora on the walls, a ring at each month, dust, currents, contact
/// beads, threads, far moments as points and the names. Cards are widgets
/// above it.
///
/// Repaints from [motion] alone; the scene, style and labels change only
/// when the year does.
class TunnelLightPainter extends CustomPainter {
  new({
    required this.scene,
    required this.motion,
    required this.style,
    required this.labels,
    this.words = kAlwaysCompleteAnimation,
  }) : super(repaint: Listenable.merge([motion, words]));

  final TunnelScene scene;
  final TunnelMotionController motion;
  final TunnelStyle style;
  final TunnelLabels labels;

  /// How much of the names and months shows: none while travelling fast, and
  /// none on a ride.
  final Animation<double> words;

  @override
  void paint(Canvas canvas, Size size) {
    final depths = motion.depths;
    final tau = motion.tau;
    final cameraZ = depths.zOf(tau);
    final projection = TunnelProjection(
      size: size,
      cameraZ: cameraZ,
      sway: motion.sway,
    );

    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = style.space);
    final (from, to) = motion.inSight(scene.moments);
    final moments = scene.moments.sublist(from, to);
    final layout = motion.layoutOf(moments, projection);
    _paintGlow(canvas, size, projection, depths, tau);
    _paintWalls(canvas, projection, depths);
    _paintStrands(canvas, projection, depths);
    final names = _placeNames(size, projection, tau, moments, layout);
    _paintMonths(canvas, projection, depths, names);
    _paintDust(canvas, size, projection, depths);
    for (final path in scene.paths.values) {
      _paintCurrent(canvas, projection, depths, path);
    }
    for (final moment in moments) {
      _paintMoment(canvas, projection, moment, layout[moment.moment.id]);
    }
    for (final name in names) {
      _paintLabel(
        canvas,
        name.label,
        name.rect.center,
        alignment: Alignment.center,
        opacity: name.opacity,
      );
    }
    canvas.restore();
  }

  /// The light at the far end of the path: a haze in the colour of the
  /// season ahead around a small core, cool on weak weeks and warm on
  /// strong ones.
  void _paintGlow(
    Canvas canvas,
    Size size,
    TunnelProjection projection,
    TunnelDepths depths,
    double tau,
  ) {
    final level = scene.levelAt(tau);
    final far = projection.project(0, 0, projection.cameraZ + tunnelFarDepth);
    final centre = Offset(far.x, far.y);
    final season = _seasonAt(depths, projection.cameraZ + 6);
    canvas
      ..drawRect(
        Offset.zero & size,
        Paint()
          ..shader = _softGlow(
            centre,
            size.height * 0.62,
            season.body,
            0.3 + 0.1 * level,
          ),
      )
      ..drawRect(
        Offset.zero & size,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = _softGlow(
            centre,
            size.height * 0.2,
            season.crest,
            0.3,
          ),
      )
      ..drawRect(
        Offset.zero & size,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = _softGlow(
            centre,
            size.height * (0.05 + 0.05 * level),
            style.lifted(style.ambient(level), 0.35),
            0.45 + 0.45 * level,
          ),
      );
  }

  /// Light that falls off like a bell curve, so it never shows an edge.
  static ui.Gradient _softGlow(
    Offset centre,
    double radius,
    Color color,
    double alpha,
  ) => ui.Gradient.radial(
    centre,
    math.max(radius, 1),
    [
      for (final share in const [1.0, 0.8, 0.5, 0.22, 0.07, 0.0])
        color.withValues(alpha: alpha * share),
    ],
    const [0, 0.15, 0.32, 0.55, 0.78, 1],
  );

  ({Color body, Color crest}) _seasonAt(TunnelDepths depths, double z) =>
      style.season(scene.year.dateAt(depths.tauOf(z)));

  /// The aurora: one mesh around the path, coloured by the date it hangs
  /// at, so the next season shows ahead before you reach it.
  void _paintWalls(
    Canvas canvas,
    TunnelProjection projection,
    TunnelDepths depths,
  ) {
    const around = _wallSteps + 1;
    final count = _wallDepths.length * around;
    final positions = Float32List(count * 2);
    final colors = Int32List(count);
    var v = 0;
    for (final r in _wallDepths) {
      final z = projection.cameraZ + r;
      final season = _seasonAt(depths, z);
      final strength =
          (0.34 + 0.22 * scene.levelAt(depths.tauOf(z))) * _wallFade(r);
      for (var i = 0; i < around; i++) {
        final q = projection.projectWall(
          _round[i].dx * tunnelWallRadius.width,
          _round[i].dy * tunnelWallRadius.height,
          z,
        );
        final light = tunnelAurora(2 * math.pi * i / _wallSteps, z);
        positions[v * 2] = q.x;
        positions[v * 2 + 1] = q.y;
        colors[v] = _argb(
          Color.lerp(season.body, season.crest, light)!,
          strength * (0.12 + 0.88 * light),
        );
        v++;
      }
    }
    _drawMesh(canvas, positions, colors, _wallIndices);
  }

  static final Uint16List _wallIndices = _gridIndices(
    _wallDepths.length,
    _wallSteps + 1,
  );

  /// Walls come up out of the dark ahead and clear the view as they pass.
  static double _wallFade(double r) =>
      tunnelSmoothStep((tunnelFarDepth - r) / 9) *
      tunnelSmoothStep((r - tunnelNearDepth * 0.8) / 1.6);

  /// The strands: fine lines along the walls that carry the speed.
  void _paintStrands(
    Canvas canvas,
    TunnelProjection projection,
    TunnelDepths depths,
  ) {
    const lanes = 5;
    final positions = <double>[];
    final colors = <int>[];
    final indices = <int>[];
    final camera = projection.cameraZ;
    for (final strand in TunnelScene.strands) {
      // The first repeat that ends beyond the near edge.
      final near = camera + tunnelNearDepth * 0.8;
      final start =
          strand.z +
          tunnelStrandPeriod *
              ((near - strand.z - strand.length) / tunnelStrandPeriod).ceil();
      if (start > camera + tunnelFarDepth) continue;
      final x = math.cos(strand.angle) * tunnelWallRadius.width * strand.inset;
      final y = math.sin(strand.angle) * tunnelWallRadius.height * strand.inset;
      final color = _seasonAt(depths, start + strand.length / 2).crest;
      final base = positions.length ~/ 2;
      final points = <({double x, double y, double scale})>[];
      final lights = <double>[];
      for (var i = 0; i < lanes; i++) {
        final f = i / (lanes - 1);
        final z = math.max(near, start + strand.length * f);
        points.add(projection.projectWall(x, y, z));
        lights.add(
          strand.light *
              0.5 *
              math.sin(math.pi * f) *
              _wallFade(z - camera) *
              (0.35 + 0.65 * tunnelAurora(strand.angle, z)),
        );
      }
      for (var i = 0; i < lanes; i++) {
        final a = points[math.max(0, i - 1)];
        final b = points[math.min(lanes - 1, i + 1)];
        final along = Offset(b.x - a.x, b.y - a.y);
        final length = math.max(along.distance, 1e-6);
        final half =
            math.max(0.45, 0.9 * points[i].scale * projection.unitX) / length;
        positions
          ..add(points[i].x - along.dy * half)
          ..add(points[i].y + along.dx * half)
          ..add(points[i].x + along.dy * half)
          ..add(points[i].y - along.dx * half);
        final argb = _argb(color, lights[i]);
        colors
          ..add(argb)
          ..add(argb);
        if (i == 0) continue;
        final at = base + 2 * i;
        indices.addAll([at - 2, at - 1, at, at - 1, at + 1, at]);
      }
    }
    if (positions.isEmpty) return;
    _drawMesh(
      canvas,
      Float32List.fromList(positions),
      Int32List.fromList(colors),
      Uint16List.fromList(indices),
    );
  }

  /// Two triangles between every pair of neighbours in a grid of points.
  static Uint16List _gridIndices(int rows, int columns) {
    final indices = Uint16List((rows - 1) * (columns - 1) * 6);
    var i = 0;
    for (var row = 0; row < rows - 1; row++) {
      for (var column = 0; column < columns - 1; column++) {
        final a = row * columns + column;
        final b = a + columns;
        indices
          ..[i++] = a
          ..[i++] = a + 1
          ..[i++] = b
          ..[i++] = a + 1
          ..[i++] = b + 1
          ..[i++] = b;
      }
    }
    return indices;
  }

  static int _argb(Color color, double alpha) =>
      ((alpha.clamp(0.0, 1.0) * 255).round() << 24) |
      (color.toARGB32() & 0x00ffffff);

  /// Adds a mesh of coloured light to the scene.
  static void _drawMesh(
    Canvas canvas,
    Float32List positions,
    Int32List colors,
    Uint16List indices,
  ) {
    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      positions,
      colors: colors,
      indices: indices,
    );
    // dst keeps the vertex colours; the paint only adds them to the scene.
    canvas.drawVertices(
      vertices,
      BlendMode.dst,
      Paint()..blendMode = BlendMode.plus,
    );
    vertices.dispose();
  }

  /// Dust: denser where the weeks were strong, and drawn out into streaks
  /// by a fling.
  void _paintDust(
    Canvas canvas,
    Size size,
    TunnelProjection projection,
    TunnelDepths depths,
  ) {
    final paint = Paint()
      ..blendMode = BlendMode.plus
      ..strokeCap = StrokeCap.round;
    final streak = 0.03 + math.min(0.9, motion.streakSpeed * 0.06);
    // At speed the dust clears the edges of the view, where motion is felt
    // the most.
    final rush = math.min(1, motion.streakSpeed / 8);
    for (final mote in TunnelScene.motes) {
      final r = mote.z - projection.cameraZ;
      if (r < tunnelNearDepth || r > tunnelFarDepth) continue;
      if (mote.z < 0 || mote.z > depths.total) continue;
      final level = scene.levelAt(depths.tauOf(mote.z));
      if (mote.threshold > 0.35 + level) continue;
      final q = projection.projectWall(mote.x, mote.y, mote.z);
      if (q.x < -6 || q.x > size.width + 6) continue;
      if (q.y < -6 || q.y > size.height + 6) continue;
      final out = math.max(
        (2 * q.x / size.width - 1).abs(),
        (2 * q.y / size.height - 1).abs(),
      );
      final tail = projection.projectWall(mote.x, mote.y, mote.z + streak);
      final tint = Color.lerp(
        _seasonAt(depths, mote.z).crest,
        style.light,
        0.55,
      )!;
      paint
        ..strokeWidth = (1.5 * q.scale * mote.size * projection.unitX).clamp(
          0.6,
          3.2,
        )
        ..color = tint.withValues(
          alpha:
              ((0.35 + 0.5 * level) *
                      tunnelFade(r) *
                      (1 - rush * tunnelSmoothStep((out - 0.6) / 0.4)))
                  .clamp(0.0, 1.0),
        );
      canvas.drawLine(Offset(q.x, q.y), Offset(tail.x, tail.y), paint);
    }
  }

  /// The depth over which a current fades beyond the ends of the year.
  static const double _runOut = 2;

  /// One current: a seamless ribbon wherever the thing is alive, and a
  /// bright bead at each contact of a person.
  void _paintCurrent(
    Canvas canvas,
    TunnelProjection projection,
    TunnelDepths depths,
    TunnelCurrentPath path,
  ) {
    var run = <_Sample>[];
    void flush() {
      if (run.length > 1) _paintRibbon(canvas, run, path, projection.unitX);
      run = <_Sample>[];
    }

    for (final r in tunnelSampleDepths) {
      final z = projection.cameraZ + r;
      // Beyond either end of the year an open current runs on from where it
      // was, and fades: it has a before and an after, only not in here.
      final beyond = math.max(-z, z - depths.total);
      if (beyond > _runOut) {
        flush();
        continue;
      }
      final tau = depths.tauOf(z);
      final presence = path.presenceAt(tau);
      if (presence < tunnelDarkThreshold) {
        flush();
        continue;
      }
      final position = path.positionAt(tau);
      final q = projection.project(position.dx, position.dy, z);
      run.add((
        at: Offset(q.x, q.y),
        scale: q.scale,
        light: path.intensityAt(tau),
        gain: path.opacityGainAt(tau),
        presence: presence,
        fade:
            tunnelCurrentFade(r) *
            (beyond <= 0 ? 1 : tunnelSmoothStep(1 - beyond / _runOut)),
      ));
    }
    flush();

    final core = style.lifted(path.current.color, 0.45);
    for (final tau in path.contactTaus) {
      final z = depths.zOf(tau);
      final r = z - projection.cameraZ;
      if (r < tunnelNearDepth || r > tunnelFarDepth) continue;
      final position = path.positionAt(tau);
      final q = projection.project(position.dx, position.dy, z);
      _glowDot(
        canvas,
        Offset(q.x, q.y),
        math.max(3, 13 * q.scale * projection.unitX),
        core,
        0.9 * tunnelFade(r),
      );
    }
  }

  void _paintRibbon(
    Canvas canvas,
    List<_Sample> run,
    TunnelCurrentPath path,
    double unitX,
  ) {
    final count = run.length;
    final points = [for (final sample in run) sample.at];
    smoothTunnelRun(points);
    final normals = [
      for (var i = 0; i < count; i++) tunnelRunNormal(points, i),
    ];
    final profile = path.isThread ? _threadLanes : _ribbonLanes;
    final lanes = profile.length;
    final core = path.isThread
        ? path.current.color
        : style.lifted(path.current.color, 0.7);
    final positions = Float32List(count * lanes * 2);
    final colors = Int32List(count * lanes);
    for (var i = 0; i < count; i++) {
      final sample = run[i];
      // Where a thing begins or ends its light narrows to a point.
      final half = math.max(
        2.5,
        (path.baseWidth + path.widthGain * sample.light) *
            sample.scale *
            unitX /
            2 *
            (path.isThread ? _threadHaloWidth : _haloWidth) *
            tunnelSmoothStep(sample.presence),
      );
      final opacity =
          (path.baseOpacity * sample.presence + sample.gain * sample.light) *
          sample.fade;
      for (var lane = 0; lane < lanes; lane++) {
        final (:at, :light) = profile[lane];
        final v = i * lanes + lane;
        final point = points[i] + normals[i] * (half * at);
        positions[v * 2] = point.dx;
        positions[v * 2 + 1] = point.dy;
        colors[v] = _argb(
          Color.lerp(path.current.color, core, light * light)!,
          opacity * light,
        );
      }
    }
    _drawMesh(canvas, positions, colors, _gridIndices(count, lanes));
  }

  /// A moment that is still far away: a thread to its current and a point of
  /// light, fading out as the card takes over.
  void _paintMoment(
    Canvas canvas,
    TunnelProjection projection,
    TunnelPlacedMoment placed,
    TunnelPlacement? at,
  ) {
    if (at == null) return;
    final fade = tunnelCardFade(at.depth);
    final threadEnd = placed.threadEnd;
    // In a full week the strings to the category would hide it.
    final isLoose =
        placed.isCrowded && placed.current?.kind == TunnelCurrentKind.thread;
    // On the way from memory to memory a card is not where its thread ends.
    if (threadEnd != null && !isLoose && motion.track == null) {
      final end = projection.project(
        threadEnd.dx,
        threadEnd.dy,
        // Just out of view once passed.
        projection.cameraZ + math.max(tunnelNearDepth, at.depth),
      );
      canvas.drawLine(
        at.centre,
        Offset(end.x, end.y),
        Paint()
          ..blendMode = BlendMode.plus
          ..color = placed.color.withValues(alpha: 0.35 * fade)
          ..strokeWidth = math.max(0.6, 1.1 * at.scale),
      );
    }
    if (at.card >= 1) return;
    // Hundreds of them at full light would burn out the middle.
    final light =
        (1 - at.card) *
        fade *
        (placed.isCrowded ? 0.4 : 1) *
        placed.moment.glow;
    final radius = placed.moment.checkIn != null
        ? tunnelCheckInPointRadius
        : placed.moment.isSummary
        ? tunnelSummaryPointRadius
        : tunnelPointRadius;
    _glowDot(
      canvas,
      at.centre,
      radius * (0.7 + 1.3 * at.scale),
      placed.color,
      light,
    );
    _glowDot(
      canvas,
      at.centre,
      radius * 0.4 * (0.7 + at.scale),
      style.lifted(placed.color, 0.85),
      light,
    );
  }

  /// A thin ring of light around the tunnel where each month starts, with
  /// the month's name on it.
  void _paintMonths(
    Canvas canvas,
    TunnelProjection projection,
    TunnelDepths depths,
    List<_PlacedName> names,
  ) {
    final base = style.monthStyle.fontSize ?? 12;
    for (var i = 0; i < scene.monthStarts.length; i++) {
      final z = depths.zOf(scene.monthStarts[i].tau);
      final r = z - projection.cameraZ;
      if (r < tunnelNearDepth * 0.8 || r > tunnelFarDepth) continue;
      _paintRing(canvas, projection, z, _seasonAt(depths, z).crest);
      final q = projection.projectWall(
        _monthAt.dx * tunnelWallRadius.width,
        _monthAt.dy * tunnelWallRadius.height,
        z,
      );
      if (q.scale < 0.16) continue;
      final at = Offset(q.x, q.y);
      final scale = (7 + 8 * q.scale).clamp(8.0, 15.0) / base;
      final rect = Rect.fromCenter(
        center: at,
        width: labels.months[i].width * scale,
        height: labels.months[i].height * scale,
      );
      // The date in focus is written at the top, so a month gives way.
      var free = 1.0;
      for (final name in names) {
        free *= tunnelFree(rect, name.rect, name.opacity);
      }
      _paintLabel(
        canvas,
        labels.months[i],
        at,
        alignment: Alignment.center,
        scale: scale,
        opacity: 0.85 * free * _wallFade(r) * words.value,
      );
    }
  }

  /// Where on the ring the month's name sits, on the unit circle.
  static final Offset _monthAt = Offset.fromDirection(-0.68 * math.pi);

  void _paintRing(
    Canvas canvas,
    TunnelProjection projection,
    double z,
    Color color,
  ) {
    const lanes = [(-1.0, 0.0), (0.0, 1.0), (1.0, 0.0)];
    const around = _wallSteps + 1;
    final positions = Float32List(around * lanes.length * 2);
    final colors = Int32List(around * lanes.length);
    final r = z - projection.cameraZ;
    final width = 0.004 + 0.8 / tunnelWallRadius.width;
    var v = 0;
    for (var i = 0; i < around; i++) {
      final angle = 2 * math.pi * i / _wallSteps;
      // The ring opens where the name sits, and is brighter in the aurora.
      final gap = tunnelSmoothStep(
        ((_round[i] - _monthAt).distance - 0.16) / 0.3,
      );
      final light =
          0.5 * _wallFade(r) * gap * (0.25 + 0.75 * tunnelAurora(angle, z));
      for (final (at, share) in lanes) {
        final q = projection.projectWall(
          _round[i].dx * tunnelWallRadius.width * (1 + at * width),
          _round[i].dy * tunnelWallRadius.height * (1 + at * width),
          z,
        );
        positions[v * 2] = q.x;
        positions[v * 2 + 1] = q.y;
        colors[v] = _argb(color, light * share);
        v++;
      }
    }
    _drawMesh(canvas, positions, colors, _ringIndices);
  }

  static final Uint16List _ringIndices = _gridIndices(_wallSteps + 1, 3);

  /// The name of every current that is alive in focus, upright beside the
  /// place it crosses the plane in focus. A card in front takes its place.
  List<_PlacedName> _placeNames(
    Size size,
    TunnelProjection projection,
    double tau,
    List<TunnelPlacedMoment> moments,
    Map<String, TunnelPlacement> layout,
  ) {
    // No room between the bands the controls own: no names.
    if (size.width <= 20) return const [];
    if (size.height <= tunnelTopBand + tunnelBottomBand) return const [];
    final cards = [
      for (final placed in moments)
        if (layout[placed.moment.id] case final at? when tunnelIsCard(at))
          (
            rect: tunnelCardRect(placed, at),
            opacity: at.opacity,
          ),
    ];
    final names = <_PlacedName>[];
    for (final path in scene.paths.values) {
      final light = path.intensityAt(tau);
      if (light <= tunnelNameThreshold) continue;
      final label = labels.names[path.current.id];
      if (label == null) continue;
      final position = path.positionAt(tau);
      final q = projection.project(
        position.dx,
        position.dy,
        projection.cameraZ,
      );
      final joined = path.joinedAt(tau) > 0.5;
      // A joined person's name goes on the far side of the host's.
      final onLeft = (q.x > size.width * 0.56) != joined;
      final x = q.x.clamp(10.0, size.width - 10);
      final y = (q.y + (joined ? 15 : -1)).clamp(
        tunnelTopBand,
        size.height - tunnelBottomBand,
      );
      final start = onLeft ? x - 14 : x + 14;
      var rect = Rect.fromLTWH(
        onLeft ? start - label.width : start,
        y - label.height / 2,
        label.width,
        label.height,
      );
      // Two names in one place go one below the other, sliding there as they
      // come together.
      for (final (rect: name, label: _, opacity: _) in names) {
        final shared = rect.intersect(name);
        if (shared.width <= 0 || shared.height <= 0) continue;
        rect = rect.translate(
          0,
          (name.bottom - rect.top) * tunnelSmoothStep(shared.width / 6),
        );
      }
      var free = 1.0;
      for (final card in cards) {
        free *= tunnelFree(rect, card.rect, card.opacity);
      }
      names.add((
        label: label,
        rect: rect,
        // What is going on leads; the category is where it belongs.
        opacity:
            (path.isThread ? 0.6 : 0.95) *
            free *
            words.value *
            tunnelSmoothStep((light - tunnelNameThreshold) / 0.1),
      ));
    }
    return names;
  }

  /// Paints [label] with its [alignment] point at [at].
  void _paintLabel(
    Canvas canvas,
    TextPainter label,
    Offset at, {
    required Alignment alignment,
    required double opacity,
    double scale = 1,
  }) {
    if (opacity <= 0.01) return;
    final origin = alignment.alongSize(label.size);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(scale);
    final faded = opacity < 1;
    if (faded) {
      canvas.saveLayer(
        (Offset.zero - origin & label.size).inflate(12),
        Paint()..color = style.light.withValues(alpha: opacity),
      );
    }
    label.paint(canvas, Offset.zero - origin);
    if (faded) canvas.restore();
    canvas.restore();
  }

  void _glowDot(
    Canvas canvas,
    Offset centre,
    double radius,
    Color color,
    double opacity,
  ) {
    final alpha = opacity.clamp(0.0, 1.0);
    if (alpha <= 0.003 || radius <= 0) return;
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          centre,
          radius,
          [
            color.withValues(alpha: alpha),
            color.withValues(alpha: alpha * 0.35),
            color.withValues(alpha: 0),
          ],
          const [0, 0.35, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(TunnelLightPainter oldDelegate) =>
      oldDelegate.scene != scene ||
      oldDelegate.style != style ||
      oldDelegate.labels != labels ||
      oldDelegate.words != words ||
      oldDelegate.motion != motion;
}
