import 'dart:ui';

import 'package:lotti/features/time_tunnel/logic/tunnel_currents.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// Card width in design units at the plane in focus.
const double tunnelCardWidth = 170;
const double tunnelSummaryCardWidth = 204;

/// Radius of the point of light a far moment shows as.
const double tunnelPointRadius = 10;
const double tunnelSummaryPointRadius = 15;

/// Below this screen scale a moment is only a point of light.
const double tunnelCardAppearScale = 0.34;

/// The scale range over which the point hands over to the card.
const double tunnelCardAppearRange = 0.22;

/// Where successive moments on one current sit relative to it: alternating
/// sides, 60 to 100 units away, so a trip reads as a cluster around its line.
const List<Offset> _besideCurrent = [
  Offset(64, -60),
  Offset(-58, 66),
  Offset(72, 54),
  Offset(-66, -58),
  Offset(12, -98),
  Offset(-8, 100),
];

const double _cardMargin = 8;
const double _cardTop = -228;
const double _cardBottom = 205;

/// A moment with its place in the scene.
class TunnelPlacedMoment {
  const new({
    required this.moment,
    required this.tau,
    required this.anchor,
    required this.color,
    this.threadEnd,
    this.current,
  });

  final TunnelMoment moment;

  /// Weeks back from now.
  final double tau;

  /// Centre of the point of light and of the card, in design units.
  final Offset anchor;

  /// Where the thread meets the current. Null for a free-floating moment.
  final Offset? threadEnd;
  final TunnelCurrent? current;
  final Color color;

  double get cardWidth =>
      moment.isSummary ? tunnelSummaryCardWidth : tunnelCardWidth;
}

/// Places every moment of [year] that falls inside it, newest first.
/// [freeColor] tints a moment that hangs on no current.
List<TunnelPlacedMoment> placeTunnelMoments(
  TunnelYear year,
  Map<String, TunnelCurrentPath> paths, {
  required Color freeColor,
}) {
  final moments = [...year.moments]
    ..sort((a, b) {
      final byDate = b.at.compareTo(a.at);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
  final perCurrent = <String, int>{};
  final placed = <TunnelPlacedMoment>[];
  for (final moment in moments) {
    final tau = year.weeksBack(moment.at);
    if (tau < 0 || tau > year.weeks.length) continue;
    final halfWidth =
        (moment.isSummary ? tunnelSummaryCardWidth : tunnelCardWidth) / 2;
    final reach = tunnelDesignSize.width / 2 - halfWidth - _cardMargin;
    final path = moment.currentId == null ? null : paths[moment.currentId];
    if (path == null) {
      placed.add(
        TunnelPlacedMoment(
          moment: moment,
          tau: tau,
          color: moment.color ?? freeColor,
          anchor: Offset(
            (tunnelUnit(moment.id, 11) * 2 - 1) * reach,
            _cardTop + tunnelUnit(moment.id, 12) * (_cardBottom - _cardTop),
          ),
        ),
      );
      continue;
    }
    final index = perCurrent.update(
      path.current.id,
      (count) => count + 1,
      ifAbsent: () => 0,
    );
    final onCurrent = path.positionAt(tau);
    final beside = onCurrent + _besideCurrent[index % _besideCurrent.length];
    placed.add(
      TunnelPlacedMoment(
        moment: moment,
        tau: tau,
        current: path.current,
        color: path.current.color,
        threadEnd: onCurrent,
        anchor: Offset(
          beside.dx.clamp(-reach, reach),
          beside.dy.clamp(_cardTop, _cardBottom),
        ),
      ),
    );
  }
  return placed;
}

/// How far a moment has turned from a point of light into its card at
/// [screenScale]: 0 below 0.34, 1 above 0.56.
double tunnelCardNearness(double screenScale) => tunnelSmoothStep(
  (screenScale - tunnelCardAppearScale) / tunnelCardAppearRange,
);

/// The cards drawn right now, in the order of [moments].
List<TunnelPlacedMoment> tunnelDrawnCards(
  List<TunnelPlacedMoment> moments,
  TunnelProjection projection,
  TunnelDepths depths,
) => [
  for (final placed in moments)
    if (tunnelCardPlacement(placed, projection, depths) != null) placed,
];

/// The card to open from the keyboard: of the cards drawn right now, the
/// most legible one, and of two alike the nearer. Null when none is drawn.
TunnelPlacedMoment? tunnelFrontCard(
  List<TunnelPlacedMoment> moments,
  TunnelProjection projection,
  TunnelDepths depths,
) {
  TunnelPlacedMoment? front;
  var best = (opacity: 0.0, depth: double.infinity);
  for (final placed in moments) {
    final placement = tunnelCardPlacement(placed, projection, depths);
    if (placement == null) continue;
    if (placement.opacity > best.opacity ||
        (placement.opacity == best.opacity && placement.depth < best.depth)) {
      front = placed;
      best = (opacity: placement.opacity, depth: placement.depth);
    }
  }
  return front;
}

/// Where a card is drawn, or null while its moment is out of view or still
/// only a point of light.
({Offset centre, double scale, double opacity, double depth})?
tunnelCardPlacement(
  TunnelPlacedMoment placed,
  TunnelProjection projection,
  TunnelDepths depths,
) {
  final z = depths.zOf(placed.tau);
  final r = z - projection.cameraZ;
  final fade = tunnelCardFade(r);
  if (r > tunnelFarDepth || fade <= 0.01) return null;
  final q = projection.project(placed.anchor.dx, placed.anchor.dy, z);
  final scale = q.scale * projection.unitX;
  final nearness = tunnelCardNearness(scale);
  if (nearness <= 0.01) return null;
  return (
    centre: Offset(q.x, q.y),
    scale: scale,
    opacity: (fade * 1.25).clamp(0.0, 1.0) * nearness,
    depth: r,
  );
}
