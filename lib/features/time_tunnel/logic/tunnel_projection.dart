import 'dart:math' as math;
import 'dart:ui';

/// The eye sits this far in front of the plane in focus.
const double tunnelEyeDistance = 2.4;

/// Everything has faded out by this depth behind the plane in focus.
const double tunnelFarDepth = 14;

/// Nothing is drawn nearer than this depth in front of the plane in focus.
const double tunnelNearDepth = -0.8 * tunnelEyeDistance;

/// The design frame every position is given in.
const Size tunnelDesignSize = Size(390, 780);

/// The path runs into the distance a little above the middle of the screen.
const double tunnelCenterShare = 0.47;

/// The path meanders, so the far end swings gently instead of sitting dead
/// ahead.
double tunnelBendX(double z) => 120 * math.sin(0.21 * z + 1.0);

double tunnelBendY(double z) => 60 * math.sin(0.16 * z + 2.2);

/// How visible something is at depth [r] behind the plane in focus, 0 to 1.
/// Dust and contact beads use this; currents and cards clear the view sooner
/// once they have passed.
double tunnelFade(double r) => r >= 0
    ? math.pow(math.max(0, 1 - r / tunnelFarDepth), 1.4).toDouble()
    : math.max(0, 1 + r / (0.75 * tunnelEyeDistance));

double tunnelCurrentFade(double r) =>
    r >= 0 ? tunnelFade(r) : math.max(0, 1 + r / (0.5 * tunnelEyeDistance));

double tunnelCardFade(double r) =>
    r >= 0 ? tunnelFade(r) : math.max(0, 1 + r / (0.3 * tunnelEyeDistance));

/// Depths relative to the plane in focus at which a current is sampled,
/// spaced so each step looks about the same size on screen.
final List<double> tunnelSampleDepths = () {
  final samples = <double>[];
  for (
    var q = tunnelNearDepth + tunnelEyeDistance;
    q < tunnelFarDepth + tunnelEyeDistance;
    q *= 1.06
  ) {
    samples.add(q - tunnelEyeDistance);
  }
  samples.add(tunnelFarDepth);
  return List<double>.unmodifiable(samples);
}();

/// A design-frame point on screen, with the scale it is drawn at.
typedef TunnelPoint = ({double x, double y, double scale});

/// Maps design-frame positions at a depth to the screen, for a camera whose
/// plane in focus sits at [cameraZ].
class TunnelProjection {
  new({required this.size, required this.cameraZ, this.sway = 1})
    : centerX = size.width / 2,
      centerY = size.height * tunnelCenterShare,
      unitX = _unitX(size),
      unitY = size.height / tunnelDesignSize.height,
      wallSpread = _wallSpread(size),
      _bendX = tunnelBendX(cameraZ),
      _bendY = tunnelBendY(cameraZ);

  final Size size;
  final double cameraZ;

  /// How much of the path's meander shows: 1 all of it, 0 a straight path.
  final double sway;
  final double centerX;
  final double centerY;

  /// Screen pixels per design unit. On a window wider than the design frame
  /// the height sets both, so nothing is stretched sideways.
  final double unitX;
  final double unitY;

  /// How many design frames wide the screen is, at least 1: the walls and
  /// the dust reach out this far.
  final double wallSpread;

  /// Currents and moments use part of the extra width, so on a wide window
  /// they spread out but still read as one scene.
  double get spread => 1 + (wallSpread - 1) * 0.45;

  final double _bendX;
  final double _bendY;

  static double _unitX(Size size) => math.min(
    size.width / tunnelDesignSize.width,
    size.height / tunnelDesignSize.height,
  );

  static double _wallSpread(Size size) {
    final frame = tunnelDesignSize.width * _unitX(size);
    return frame <= 0 ? 1 : size.width / frame;
  }

  /// Screen scale at depth [r] behind the plane in focus; 1 in focus.
  static double scaleAt(double r) =>
      tunnelEyeDistance / (r + tunnelEyeDistance);

  TunnelPoint project(double x, double y, double z) =>
      _project(x * spread, y, z);

  /// Like [project], for the walls and the dust, which fill the whole width.
  TunnelPoint projectWall(double x, double y, double z) =>
      _project(x * wallSpread, y, z);

  TunnelPoint _project(double x, double y, double z) {
    final s = scaleAt(z - cameraZ);
    return (
      x: centerX + (x + (tunnelBendX(z) - _bendX) * sway) * s * unitX,
      y: centerY + (y + (tunnelBendY(z) - _bendY) * sway) * s * unitY,
      scale: s,
    );
  }
}
