import 'dart:math' as math;

import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// The most memories a ride slows down for.
const int tunnelMaxRideStops = 8;

/// Two stops of a ride are at least this far apart, so each has its moment.
const double _stopSpacing = 2;

/// How much nearer counts when choosing where to land, per unit of depth.
const double _landingPull = 0.2;

double _depthOf(TunnelPlacedMoment placed, TunnelDepths depths, double limit) =>
    placed.depthIn(depths).clamp(0.0, limit);

/// The memory that travel from [from] to [to] should come to rest on, or
/// null when none is within [reach] of [to]. Never one behind the traveller, never
/// one kept quiet, shown or not, and a finished project only where there is no event.
TunnelPlacedMoment? tunnelLanding(
  List<TunnelPlacedMoment> moments,
  TunnelDepths depths, {
  required double from,
  required double to,
  required double limit,
  double reach = 3,
}) {
  final way = to - from;
  TunnelPlacedMoment? best;
  var bestScore = double.negativeInfinity;
  for (final placed in moments) {
    if (placed.isPoint || placed.moment.isQuiet) continue;
    final z = _depthOf(placed, depths, limit);
    if ((z - to).abs() > reach) continue;
    // Well on the way, so a flick is not cut short.
    if (way != 0 && (z - from) / way < 0.4) continue;
    final score =
        tunnelMomentRank(placed.moment) -
        _landingPull * (z - to).abs() -
        (placed.moment.isEvent ? 0 : 100);
    if (score > bestScore) {
      best = placed;
      bestScore = score;
    }
  }
  return best;
}

/// The memories a ride through the year slows down for, newest first: the
/// oldest one, those the owner marked as having mattered, then the strongest
/// of each stretch of the year, so a full year does not bunch up in its last
/// weeks. Only events, and none that is kept quiet, shown or not. [weeks] is how
/// long the year is.
List<TunnelPlacedMoment> tunnelRideStops(
  List<TunnelPlacedMoment> moments,
  TunnelDepths depths, {
  required double limit,
  double? weeks,
}) {
  final events = [
    for (final placed in moments)
      if (placed.moment.isEvent && !placed.isPoint && !placed.moment.isQuiet)
        placed,
  ]..sort((a, b) => a.tau.compareTo(b.tau));
  if (events.isEmpty) return const [];
  final ranked = [...events]
    ..sort((a, b) {
      final byRank = tunnelMomentRank(
        b.moment,
      ).compareTo(tunnelMomentRank(a.moment));
      return byRank != 0 ? byRank : a.tau.compareTo(b.tau);
    });
  final stretch = math.max(
    1,
    (weeks ?? depths.weekCount) / tunnelMaxRideStops,
  );
  final seen = <int>{};
  final candidates = [
    events.last,
    for (final placed in ranked)
      if (placed.moment.mark == TunnelMark.mattered) placed,
    for (final placed in ranked)
      if (seen.add(placed.tau ~/ stretch)) placed,
    ...ranked,
  ];
  final stops = <TunnelPlacedMoment>[];
  for (final placed in candidates) {
    if (stops.length == tunnelMaxRideStops) break;
    final z = _depthOf(placed, depths, limit);
    if (stops.every(
      (stop) => (_depthOf(stop, depths, limit) - z).abs() >= _stopSpacing,
    )) {
      stops.add(placed);
    }
  }
  return stops..sort(
    (a, b) => _depthOf(
      a,
      depths,
      limit,
    ).compareTo(_depthOf(b, depths, limit)),
  );
}

typedef _Leg = ({double from, double to, double seconds, bool drift});

/// A flight the traveller does not steer: where the camera is at each moment
/// of it, as a depth.
class TunnelRide {
  new _(this._legs)
    : seconds = _legs.fold(0, (total, leg) => total + leg.seconds);

  /// Through the year from [from]: a glide to each of [stops], which are
  /// depths from near to far, a slow drift past it, and a longer one past the
  /// last, where the ride ends. It never hurries: however long the way to the
  /// next stop is, the top speed stays below what the eye can follow. A [calm]
  /// ride makes the same stops slower still.
  factory throughYear({
    required double from,
    required List<double> stops,
    bool calm = false,
  }) {
    final legs = <_Leg>[];
    var at = from;
    void go(double to, double seconds, {bool drift = false}) {
      legs.add((from: at, to: to, seconds: seconds, drift: drift));
      at = to;
    }

    for (final (index, stop) in stops.indexed) {
      // Never back over where it sets off, into the year after.
      final before = math.max(from, stop - _drift);
      final distance = (before - at).abs();
      go(before, calm ? 2 + distance / 2 : 1.5 + 0.35 * distance);
      go(stop, index == stops.length - 1 ? 3.5 : 2.4, drift: true);
    }
    return TunnelRide._(legs);
  }

  /// How far the camera drifts while it holds on a memory.
  static const double _drift = 0.16;

  final List<_Leg> _legs;
  final double seconds;

  double depthAt(double elapsed) {
    var left = elapsed;
    for (final leg in _legs) {
      if (left < leg.seconds) {
        final t = math.max(0, left / leg.seconds).toDouble();
        final share = leg.drift ? t : tunnelSmoothStep(t);
        return leg.from + (leg.to - leg.from) * share;
      }
      left -= leg.seconds;
    }
    return _legs.last.to;
  }
}
