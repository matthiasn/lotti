import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';

void main() {
  test('the far end swings with the bend of the path', () {
    expect(tunnelBendX(0), closeTo(120 * math.sin(1), 1e-12));
    expect(tunnelBendY(0), closeTo(60 * math.sin(2.2), 1e-12));
    expect(tunnelBendX(5), closeTo(120 * math.sin(2.05), 1e-12));
  });

  test('things fade toward the far end and once they have passed', () {
    expect(tunnelFade(0), 1);
    expect(tunnelFade(7), closeTo(math.pow(0.5, 1.4), 1e-12));
    expect(tunnelFade(14), 0);
    expect(tunnelFade(20), 0);
    // Passed the plane in focus: dust lingers longest, cards leave first.
    expect(tunnelFade(-0.9), closeTo(0.5, 1e-12));
    expect(tunnelFade(-1.8), 0);
    expect(tunnelCurrentFade(-0.6), closeTo(0.5, 1e-12));
    expect(tunnelCurrentFade(-1.2), 0);
    expect(tunnelCardFade(-0.36), closeTo(0.5, 1e-12));
    expect(tunnelCardFade(-0.72), 0);
    expect(tunnelCardFade(-5), 0);
    // Behind the plane in focus all three agree.
    expect(tunnelCurrentFade(3), tunnelFade(3));
    expect(tunnelCardFade(3), tunnelFade(3));
  });

  test('sample depths run from just in front to the far end', () {
    expect(tunnelSampleDepths.first, closeTo(tunnelNearDepth, 1e-12));
    expect(tunnelSampleDepths.last, tunnelFarDepth);
    for (var i = 1; i < tunnelSampleDepths.length; i++) {
      expect(tunnelSampleDepths[i], greaterThan(tunnelSampleDepths[i - 1]));
    }
    // Each step is the same share of the distance from the eye.
    final first = tunnelSampleDepths[0] + tunnelEyeDistance;
    final second = tunnelSampleDepths[1] + tunnelEyeDistance;
    expect(second / first, closeTo(1.06, 1e-12));
    expect(() => tunnelSampleDepths.add(1), throwsUnsupportedError);
  });

  test('the scene origin sits a little above the middle of the screen', () {
    final projection = TunnelProjection(
      size: const Size(780, 1560),
      cameraZ: 3,
    );
    expect(projection.centerX, 390);
    expect(projection.centerY, closeTo(733.2, 1e-9));
    expect(projection.unitX, 2);
    expect(projection.unitY, 2);
    final origin = projection.project(0, 0, 3);
    expect(origin.x, 390);
    expect(origin.y, closeTo(733.2, 1e-9));
  });

  test('a wide window spreads the scene out without stretching it', () {
    final phone = TunnelProjection(size: tunnelDesignSize, cameraZ: 3);
    expect(phone.wallSpread, 1);
    expect(phone.spread, 1);
    expect(phone.projectWall(50, 20, 6), phone.project(50, 20, 6));

    // Three design frames side by side.
    final wide = TunnelProjection(size: const Size(1170, 780), cameraZ: 3);
    expect(wide.unitX, 1);
    expect(wide.unitX, wide.unitY);
    expect(wide.wallSpread, 3);
    expect(wide.spread, closeTo(1.9, 1e-9));
    // The walls reach the edges; what floats inside keeps closer.
    expect(wide.projectWall(195, 0, 3).x, closeTo(1170, 1e-9));
    expect(wide.project(195, 0, 3).x, closeTo(585 + 195 * 1.9, 1e-9));

    // A tall screen is set by its width.
    expect(
      TunnelProjection(size: const Size(195, 780), cameraZ: 0).unitX,
      0.5,
    );
    expect(TunnelProjection(size: Size.zero, cameraZ: 0).wallSpread, 1);
  });

  test('farther things are smaller and drift with the bend', () {
    final projection = TunnelProjection(size: tunnelDesignSize, cameraZ: 0);
    final near = projection.project(100, 0, 0);
    final far = projection.project(100, 0, 2.4);
    expect(near.scale, 1);
    expect(far.scale, 0.5);
    expect(TunnelProjection.scaleAt(-1.2), 2);
    expect(
      far.x,
      closeTo(195 + (100 + tunnelBendX(2.4) - tunnelBendX(0)) * 0.5, 1e-9),
    );
    expect(
      far.y,
      closeTo(366.6 + (tunnelBendY(2.4) - tunnelBendY(0)) * 0.5, 1e-9),
    );
  });

  glados.Glados3(
    glados.any.intInRange(0, 4000),
    glados.any.intInRange(-200, 201),
    glados.any.intInRange(-400, 401),
    glados.ExploreConfig(numRuns: 200),
  ).test('the plane in focus projects at scale 1', (depth, x, y) {
    final cameraZ = depth / 100;
    final projection = TunnelProjection(
      size: tunnelDesignSize,
      cameraZ: cameraZ,
    );
    final point = projection.project(x.toDouble(), y.toDouble(), cameraZ);
    expect(point.scale, 1);
    // At scale 1 a design unit is a screen unit and the bend cancels out.
    expect(point.x, closeTo(projection.centerX + x, 1e-9));
    expect(point.y, closeTo(projection.centerY + y, 1e-9));
  }, tags: 'glados');

  glados.Glados(
    glados.any.intInRange(-190, 1400),
    glados.ExploreConfig(numRuns: 200),
  ).test('scale falls as depth behind the plane in focus grows', (r) {
    final a = TunnelProjection.scaleAt(r / 100);
    final b = TunnelProjection.scaleAt((r + 1) / 100);
    expect(b, lessThan(a));
    expect(a, greaterThan(0));
  }, tags: 'glados');

  test('without sway the path runs straight ahead', () {
    TunnelProjection camera(double sway) => TunnelProjection(
      size: tunnelDesignSize,
      cameraZ: 3,
      sway: sway,
    );
    final straight = camera(0);
    for (final z in [3.0, 8.0, 15.0]) {
      final at = straight.project(0, 0, z);
      expect(at.x, closeTo(straight.centerX, 1e-9));
      expect(at.y, closeTo(straight.centerY, 1e-9));
    }
    final full = camera(1).project(0, 0, 10);
    expect((full.x - straight.centerX).abs(), greaterThan(1));
    final half = camera(0.5).project(0, 0, 10);
    expect(half.x, closeTo((full.x + straight.centerX) / 2, 1e-9));
  });
}
