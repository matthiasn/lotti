import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_scene/scene.dart';

/// Collects triangles for one [MeshGeometry].
class _Builder {
  final List<double> positions = [];
  final List<double> normals = [];
  final List<double> uvs = [];
  final List<double> colors = [];
  final List<int> indices = [];

  int add(
    double x,
    double y,
    double z, {
    (double, double, double) normal = (0, 0, 1),
    (double, double) uv = (0, 0),
    (double, double, double) color = (1, 1, 1),
  }) {
    positions.addAll([x, y, z]);
    normals.addAll([normal.$1, normal.$2, normal.$3]);
    uvs.addAll([uv.$1, uv.$2]);
    colors.addAll([color.$1, color.$2, color.$3, 1]);
    return positions.length ~/ 3 - 1;
  }

  void quad(int a, int b, int c, int d) => indices.addAll([a, b, c, a, c, d]);

  MeshGeometry build() => MeshGeometry.fromArrays(
    positions: Float32List.fromList(positions),
    normals: Float32List.fromList(normals),
    texCoords: Float32List.fromList(uvs),
    colors: Float32List.fromList(colors),
    indices: indices,
  );
}

/// An upright pane facing +z, its texture the right way up.
MeshGeometry spacePane(double width, double height, {double lift = 0}) {
  final (x, y) = (width / 2, height / 2);
  final b = _Builder();
  b.quad(
    b.add(-x, lift - y, 0, uv: (0, 1)),
    b.add(x, lift - y, 0, uv: (1, 1)),
    b.add(x, lift + y, 0, uv: (1, 0)),
    b.add(-x, lift + y, 0),
  );
  return b.build();
}

/// A ring round the z axis, or [arc] of one.
MeshGeometry spaceRing(
  double radius,
  double tube, {
  int around = 128,
  int along = 8,
  double arc = 2 * math.pi,
}) {
  final b = _Builder();
  for (var i = 0; i <= around; i++) {
    final a = i / around * arc;
    final (ca, sa) = (math.cos(a), math.sin(a));
    for (var j = 0; j <= along; j++) {
      final t = j / along * 2 * math.pi;
      final (ct, st) = (math.cos(t), math.sin(t));
      final r = radius + tube * ct;
      b.add(r * ca, r * sa, tube * st, normal: (ct * ca, ct * sa, st));
    }
  }
  final row = along + 1;
  for (var i = 0; i < around; i++) {
    for (var j = 0; j < along; j++) {
      final at = i * row + j;
      b.quad(at, at + row, at + row + 1, at + 1);
    }
  }
  return b.build();
}

/// One short bar for each day of a month, every seventh longer.
MeshGeometry spaceDayTicks({int days = 31, double radius = 3.1}) {
  final b = _Builder();
  for (var i = 0; i < days; i++) {
    final a = i / days * 2 * math.pi;
    final half = i % 7 == 0 ? 0.105 : 0.055;
    const w = 0.007;
    final (ca, sa) = (math.cos(a), math.sin(a));
    (double, double) at(double out, double side) => (
      (radius - 0.05 + out) * ca - side * sa,
      (radius - 0.05 + out) * sa + side * ca,
    );
    final corners = [at(-half, -w), at(half, -w), at(half, w), at(-half, w)];
    final front = [for (final (x, y) in corners) b.add(x, y, w)];
    final back = [
      for (final (x, y) in corners) b.add(x, y, -w, normal: (0, 0, -1)),
    ];
    b
      ..quad(front[0], front[1], front[2], front[3])
      ..quad(back[3], back[2], back[1], back[0]);
    for (var k = 0; k < 4; k++) {
      final n = (k + 1) % 4;
      b.quad(front[k], back[k], back[n], front[n]);
    }
  }
  return b.build();
}

/// Fine wires along the walls. The vertex colour carries each wire's seed.
MeshGeometry spaceWires({int count = 120, double length = 110}) {
  final random = math.Random(21);
  final b = _Builder();
  for (var i = 0; i < count; i++) {
    final a = random.nextDouble() * 2 * math.pi;
    final d = 3.5 + random.nextDouble() * 0.75;
    final r = 0.006 + random.nextDouble() * 0.006;
    final color = (random.nextDouble(), 0.0, 0.0);
    final (x, y) = (math.cos(a) * d, math.sin(a) * d);
    const sides = 4;
    final ids = [
      for (var k = 0; k < sides; k++)
        for (final z in [length / 2, -length / 2])
          b.add(
            x + r * math.cos(k / sides * 2 * math.pi),
            y + r * math.sin(k / sides * 2 * math.pi),
            z,
            normal: (
              math.cos(k / sides * 2 * math.pi),
              math.sin(k / sides * 2 * math.pi),
              0,
            ),
            color: color,
          ),
    ];
    for (var k = 0; k < sides; k++) {
      final n = (k + 1) % sides;
      b.quad(ids[k * 2], ids[k * 2 + 1], ids[n * 2 + 1], ids[n * 2]);
    }
  }
  return b.build();
}

/// Specks: four corners in one place each, which the shader opens.
MeshGeometry spaceMotes({int count = 1500}) {
  final random = math.Random(4);
  final b = _Builder();
  for (var i = 0; i < count; i++) {
    final (x, y, z) = (
      -5 + random.nextDouble() * 10,
      -3 + random.nextDouble() * 8.5,
      -52 + random.nextDouble() * 68,
    );
    final color = (random.nextDouble(), random.nextDouble(), 0.0);
    b.quad(
      b.add(x, y, z, color: color),
      b.add(x, y, z, uv: (1, 0), color: color),
      b.add(x, y, z, uv: (1, 1), color: color),
      b.add(x, y, z, uv: (0, 1), color: color),
    );
  }
  return b.build();
}

/// A pane of glass with round corners. Red marks its cut edge, green its front.
MeshGeometry spaceGlass(Size size, {double corner = 0.045}) {
  const thick = 0.007;
  final (x, y) = (size.width / 2, size.height / 2);
  final outline = <(double, double, double)>[];
  for (final (cx, cy, from) in [
    (x - corner, -y + corner, -math.pi / 2),
    (x - corner, y - corner, 0.0),
    (-x + corner, y - corner, math.pi / 2),
    (-x + corner, -y + corner, math.pi),
  ]) {
    for (var i = 0; i <= 6; i++) {
      final a = from + i / 6 * math.pi / 2;
      outline.add((cx + corner * math.cos(a), cy + corner * math.sin(a), a));
    }
  }
  final b = _Builder();
  (double, double) uv(double px, double py) =>
      (px / size.width + 0.5, py / size.height + 0.5);
  for (final front in [true, false]) {
    final z = front ? thick : -thick;
    final normal = (0.0, 0.0, front ? 1.0 : -1.0);
    final color = (0.0, front ? 1.0 : 0.0, 0.0);
    final middle = b.add(0, 0, z, normal: normal, uv: (0.5, 0.5), color: color);
    final rim = [
      for (final (px, py, _) in outline)
        b.add(px, py, z, normal: normal, uv: uv(px, py), color: color),
    ];
    for (var i = 0; i < rim.length; i++) {
      final n = rim[(i + 1) % rim.length];
      b.indices.addAll(front ? [middle, rim[i], n] : [middle, n, rim[i]]);
    }
  }
  final edge = [
    for (final (px, py, a) in outline)
      for (final z in [thick, -thick])
        b.add(
          px,
          py,
          z,
          normal: (math.cos(a), math.sin(a), 0),
          uv: uv(px, py),
          color: (1, 0, 0),
        ),
  ];
  for (var i = 0; i < outline.length; i++) {
    final n = (i + 1) % outline.length;
    b.quad(edge[i * 2], edge[i * 2 + 1], edge[n * 2 + 1], edge[n * 2]);
  }
  return b.build();
}
