import 'dart:math' as math;
import 'dart:ui';

import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_track.dart';

/// A card comes out of its point of light this many steps before the traveller
/// gets there, and is gone this many after.
const double tunnelFlightAhead = 2.3;
const double tunnelFlightBehind = 1;

/// How long before its card a memory leaves the place of its point of light.
const double _appearing = 0.7;

/// How far away, in depth, a card appears.
const double _appearDepth = 7;

/// Within this depth a card that comes up close takes its place.
const double _settleDepth = 2.6;

/// A photo up close has passed after this many steps.
const double _passing = 0.55;

/// How far beside the path a card that comes up close starts, and how far
/// beside it one flies past, in design units.
const double _closeSide = 62;
const double _farSide = 118;
const double _sideScale = 0.72;

/// How far above the path they fly, one after the other.
const List<double> _heights = [-215, -150, -190, -120];

/// How far a memory is up close, 0 to 1, that the traveller is [u] steps past,
/// or not yet at when that is negative: it settles in its place, and fades as
/// it passes.
double tunnelCloseShare(double u) => u > 0
    ? 1 - tunnelSmoothStep(u / _passing)
    : tunnelSmoothStep(
        1 - _appearDepth * math.pow(-u / tunnelFlightAhead, 1.5) / _settleDepth,
      );

/// Where every moment is drawn while flying from memory to memory, by id: the
/// counterpart of [tunnelLayout].
///
/// The traveller is at [step] of [track]. A memory is small and far first, then
/// up close, then past. When it goes fast only the strongest come up close, as
/// far as [closeness] says. The others stream past at the sides. What the
/// flight does not stop at stays a point of light.
Map<String, TunnelPlacement> tunnelFlightLayout(
  List<TunnelPlacedMoment> moments,
  TunnelProjection projection,
  TunnelDepths depths, {
  required TunnelTrack track,
  required double step,
  required double Function(TunnelStep it) closeness,
}) {
  final layout = <String, TunnelPlacement>{};
  for (final placed in moments) {
    final far = _asPoint(placed, projection, depths);
    final at = switch (track[placed.moment.id]) {
      final it? => _onItsWay(
        placed,
        projection,
        far,
        isLeft: track.nearestIndex(it.step).isEven,
        height: _heights[track.nearestIndex(it.step) % _heights.length],
        u: step - it.step,
        near: closeness(it),
      ),
      null => far,
    };
    if (at != null) layout[placed.moment.id] = at;
  }
  return layout;
}

/// The point of light at the memory's own place; null once it has passed.
TunnelPlacement? _asPoint(
  TunnelPlacedMoment placed,
  TunnelProjection projection,
  TunnelDepths depths,
) {
  // From beyond the far end it comes out of the dark.
  final r = math.min(
    tunnelFarDepth,
    placed.depthIn(depths) - projection.cameraZ,
  );
  if (r < 0 && tunnelCardFade(r) <= 0.01) return null;
  final q = projection.project(
    placed.anchor.dx,
    placed.anchor.dy,
    projection.cameraZ + r,
  );
  return (
    centre: Offset(q.x, q.y),
    scale: q.scale * projection.unitX,
    card: 0,
    opacity: 0,
    depth: r,
    takeover: 0,
  );
}

/// Where a memory the traveller is [u] steps past, or not yet at when that is
/// negative, is drawn: from [far], its point of light, over one of two paths,
/// [near] of the way up close and else at the side.
TunnelPlacement? _onItsWay(
  TunnelPlacedMoment placed,
  TunnelProjection projection,
  TunnelPlacement? far, {
  required bool isLeft,
  required double height,
  required double u,
  required double near,
}) {
  if (u > tunnelFlightBehind) return null;
  if (u < -tunnelFlightAhead) return far;
  final ahead = math.max(0, -u) / tunnelFlightAhead;
  final side = isLeft ? -1.0 : 1.0;
  final size = placed.cardSize;
  final appears = tunnelSmoothStep((u + tunnelFlightAhead) / _appearing);

  final r = _appearDepth * math.pow(ahead, 1.5);
  final q = projection.project(
    side * _closeSide,
    height * 0.7,
    projection.cameraZ + r,
  );
  final full =
      tunnelTakeoverScale(projection, placed.moment) * projection.unitX;
  final middle = tunnelTakeoverCentre(projection);
  final settled = tunnelCloseShare(math.min(0, u));
  final scale = lerpDouble(q.scale * projection.unitX, full, settled)!;
  // It grows inside its place, not past its edges.
  final roomX = math.max<double>(0, (full - scale) * size.width / 2);
  final roomY = math.max<double>(0, (full - scale) * size.height / 2);
  final on = Offset.lerp(Offset(q.x, q.y), middle, settled)!;
  final past = (math.max(0, u) / _passing).clamp(0.0, 1.0);
  final close = (
    centre: Offset(
      on.dx.clamp(middle.dx - roomX, middle.dx + roomX),
      on.dy.clamp(middle.dy - roomY, middle.dy + roomY),
    ),
    scale: scale * (1 + 0.5 * past * past),
    opacity: placed.moment.photoPath != null
        ? appears * tunnelCloseShare(math.max(0, u))
        // Words come and go in a shorter time, so they never cross words.
        : tunnelSmoothStep((u + 0.62) / 0.26) *
              (1 - tunnelSmoothStep(u / 0.34)),
  );

  final beside = projection.project(
    side * _farSide,
    height,
    projection.cameraZ +
        (u < 0 ? _appearDepth * math.pow(ahead, 1.3) : -1.5 * u),
  );
  final opacity = lerpDouble(
    appears * (1 - tunnelSmoothStep((u - 0.35) / 0.6)),
    close.opacity,
    near,
  )!;
  var centre = Offset.lerp(Offset(beside.x, beside.y), close.centre, near)!;
  var shown = lerpDouble(
    beside.scale * projection.unitX * _sideScale,
    close.scale,
    near,
  )!;
  var depth = -u;
  if (far != null && u < 0) {
    centre = Offset.lerp(far.centre, centre, appears)!;
    shown = lerpDouble(far.scale, shown, appears)!;
    depth = lerpDouble(far.depth, depth, appears)!;
  }
  return (
    centre: centre,
    scale: shown,
    // Its light goes out as the card comes, and does not come back.
    card: u < 0 ? opacity : 1,
    opacity: opacity,
    depth: depth,
    takeover: near * tunnelCloseShare(u),
  );
}
