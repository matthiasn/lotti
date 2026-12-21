import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:lotti/features/time_tunnel/logic/tunnel_currents.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_style.dart';
import 'package:material_ui/material_ui.dart';

/// One layer of a ribbon: painted wide and faint first, narrow and bright
/// last, all added together.
typedef _RibbonPass = ({double width, double extra, double opacity, bool core});

const List<_RibbonPass> _ribbonPasses = [
  (width: 4.2, extra: 1, opacity: 0.07, core: false), // halo
  (width: 2, extra: 0.3, opacity: 0.2, core: false), // glow
  (width: 1, extra: 0, opacity: 0.5, core: false), // body
  (width: 0.36, extra: 0, opacity: 0.8, core: true), // core
];

typedef _Sample = ({
  Offset at,
  double scale,
  double light,
  double presence,
  double fade,
});

/// Everything in the tunnel that is made of light: the glow of the week in
/// focus, dust, currents, contact beads, threads, far moments as points,
/// month names and the names of the currents. Cards are widgets above it.
///
/// Repaints from [motion] alone; the scene, style and labels change only
/// when the year does.
class TunnelLightPainter extends CustomPainter {
  new({
    required this.scene,
    required this.motion,
    required this.style,
    required this.labels,
  }) : super(repaint: motion);

  final TunnelScene scene;
  final TunnelMotionController motion;
  final TunnelStyle style;
  final TunnelLabels labels;

  /// The band at the top and bottom the controls own; names stay out of it.
  static const double _nameTopInset = 96;
  static const double _nameBottomInset = 120;

  @override
  void paint(Canvas canvas, Size size) {
    final depths = motion.depths;
    final tau = motion.tau;
    final cameraZ = depths.zOf(tau);
    final projection = TunnelProjection(size: size, cameraZ: cameraZ);

    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = style.space);
    _paintGlow(canvas, size, projection, depths, tau);
    _paintDust(canvas, size, projection, depths);
    for (final path in scene.paths.values) {
      _paintCurrent(canvas, projection, depths, path);
    }
    for (final moment in scene.moments) {
      _paintMoment(canvas, projection, depths, moment);
    }
    _paintMonths(canvas, projection, depths);
    _paintNames(canvas, size, projection, tau);
    canvas.restore();
  }

  /// The light of the week in focus: a wide glow at the far end of the
  /// path, cool and thin on weak weeks, warm and full on strong ones.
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
    final ambient = style.ambient(level);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          centre,
          size.height * 0.8,
          [
            ambient.withValues(alpha: 0.1 + 0.26 * level),
            ambient.withValues(alpha: 0.04 + 0.11 * level),
            ambient.withValues(alpha: 0),
          ],
          const [0, 0.3, 1],
        ),
    );
    final ahead = scene.levelAt(
      depths.tauOf(math.min(depths.total, projection.cameraZ + 5)),
    );
    _glowDot(
      canvas,
      centre,
      120 * projection.unitX,
      style.ambient(ahead),
      0.2 + 0.25 * ahead,
      blendMode: BlendMode.srcOver,
    );
  }

  /// Motes: denser and warmer where the weeks were strong.
  void _paintDust(
    Canvas canvas,
    Size size,
    TunnelProjection projection,
    TunnelDepths depths,
  ) {
    final paint = Paint()..blendMode = BlendMode.plus;
    for (final mote in TunnelScene.motes) {
      final r = mote.z - projection.cameraZ;
      if (r < tunnelNearDepth || r > tunnelFarDepth) continue;
      if (mote.z < 0 || mote.z > depths.total) continue;
      final level = scene.levelAt(depths.tauOf(mote.z));
      if (mote.threshold > 0.3 + level) continue;
      final q = projection.project(mote.x, mote.y, mote.z);
      if (q.x < -6 || q.x > size.width + 6) continue;
      if (q.y < -6 || q.y > size.height + 6) continue;
      final alpha =
          (0.3 + 0.6 * level) * tunnelFade(r) * math.min(1, mote.size);
      final extent = 1.2 * q.scale * mote.size * projection.unitX;
      final tint = style.ambient(level, gain: 1.2);
      if (extent > 1.4) {
        _glowDot(
          canvas,
          Offset(q.x, q.y),
          extent * 2.2,
          style.lifted(tint, 0.3),
          alpha,
        );
      } else {
        final side = math.max(0.7, extent);
        paint.color = style
            .lifted(tint, 0.35)
            .withValues(alpha: alpha.clamp(0.0, 1.0));
        canvas.drawRect(Rect.fromLTWH(q.x, q.y, side, side), paint);
      }
    }
  }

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
      if (z < 0 || z > depths.total) {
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
        presence: presence,
        fade: tunnelCurrentFade(r),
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
    final halfWidths = Float64List(count);
    final opacities = Float64List(count);
    for (var i = 0; i < count; i++) {
      final sample = run[i];
      halfWidths[i] =
          (path.baseWidth + path.widthGain * sample.light) *
          sample.scale *
          unitX /
          2;
      opacities[i] =
          (path.baseOpacity * sample.presence +
              path.opacityGain * sample.light) *
          sample.fade;
    }
    final body = path.current.color.toARGB32() & 0x00ffffff;
    final core = style.lifted(path.current.color, 0.45).toARGB32() & 0x00ffffff;
    final paint = Paint()..blendMode = BlendMode.plus;
    final positions = Float32List(count * 4);
    final colors = Int32List(count * 2);
    for (final pass in _ribbonPasses) {
      final rgb = pass.core ? core : body;
      for (var i = 0; i < count; i++) {
        final half = math.max(0.35, halfWidths[i] * pass.width + pass.extra);
        final offset = normals[i] * half;
        positions[i * 4] = points[i].dx + offset.dx;
        positions[i * 4 + 1] = points[i].dy + offset.dy;
        positions[i * 4 + 2] = points[i].dx - offset.dx;
        positions[i * 4 + 3] = points[i].dy - offset.dy;
        final alpha = ((opacities[i] * pass.opacity).clamp(0.0, 1.0) * 255)
            .round();
        colors[i * 2] = colors[i * 2 + 1] = (alpha << 24) | rgb;
      }
      final vertices = ui.Vertices.raw(
        ui.VertexMode.triangleStrip,
        positions,
        colors: colors,
      );
      // dst keeps the vertex colours; the paint only adds them to the scene.
      canvas.drawVertices(vertices, BlendMode.dst, paint);
      vertices.dispose();
    }
  }

  /// A moment that is still far away: a thread to its current and a soft
  /// point of light, fading out as the card takes over.
  void _paintMoment(
    Canvas canvas,
    TunnelProjection projection,
    TunnelDepths depths,
    TunnelPlacedMoment placed,
  ) {
    final z = depths.zOf(placed.tau);
    final r = z - projection.cameraZ;
    final fade = tunnelCardFade(r);
    if (r > tunnelFarDepth || fade <= 0.01) return;
    final q = projection.project(placed.anchor.dx, placed.anchor.dy, z);
    final at = Offset(q.x, q.y);
    final screenScale = q.scale * projection.unitX;
    final threadEnd = placed.threadEnd;
    if (threadEnd != null) {
      final end = projection.project(threadEnd.dx, threadEnd.dy, z);
      canvas.drawLine(
        at,
        Offset(end.x, end.y),
        Paint()
          ..blendMode = BlendMode.plus
          ..color = placed.color.withValues(alpha: 0.45 * fade)
          ..strokeWidth = math.max(0.6, 1.1 * screenScale),
      );
    }
    final nearness = tunnelCardNearness(screenScale);
    if (nearness >= 1) return;
    final radius = placed.moment.isSummary
        ? tunnelSummaryPointRadius
        : tunnelPointRadius;
    _glowDot(
      canvas,
      at,
      radius * (0.55 + screenScale),
      style.lifted(placed.color, 0.5),
      (1 - nearness) * fade * (0.75 + 0.25 * placed.moment.weight),
    );
  }

  void _paintMonths(
    Canvas canvas,
    TunnelProjection projection,
    TunnelDepths depths,
  ) {
    final base = style.monthStyle.fontSize ?? 12;
    for (var i = 0; i < scene.monthStarts.length; i++) {
      final z = depths.zOf(scene.monthStarts[i].tau);
      final r = z - projection.cameraZ;
      if (r < -0.4 * tunnelEyeDistance || r > tunnelFarDepth) continue;
      final q = projection.project(-150, -258, z);
      if (q.scale < 0.14) continue;
      final label = labels.months[i];
      _paintLabel(
        canvas,
        label,
        Offset(q.x, q.y),
        alignment: Alignment.center,
        scale: (6.5 + 6 * q.scale).clamp(8.0, 14.0) / base,
        opacity: 0.7 * tunnelCardFade(r),
      );
    }
  }

  /// The name of every current that is alive in focus, upright beside the
  /// place it crosses the plane in focus.
  void _paintNames(
    Canvas canvas,
    Size size,
    TunnelProjection projection,
    double tau,
  ) {
    // No room between the bands the controls own: no names.
    if (size.width <= 20) return;
    if (size.height <= _nameTopInset + _nameBottomInset) return;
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
        _nameTopInset,
        size.height - _nameBottomInset,
      );
      _paintLabel(
        canvas,
        label,
        Offset(onLeft ? x - 12 : x + 12, y),
        alignment: onLeft ? Alignment.centerRight : Alignment.centerLeft,
        opacity: 0.95 * tunnelSmoothStep((light - tunnelNameThreshold) / 0.1),
      );
    }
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
    double opacity, {
    BlendMode blendMode = BlendMode.plus,
  }) {
    final alpha = opacity.clamp(0.0, 1.0);
    if (alpha <= 0.003 || radius <= 0) return;
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..blendMode = blendMode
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
      oldDelegate.motion != motion;
}
