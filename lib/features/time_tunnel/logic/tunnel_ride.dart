import 'dart:math' as math;

import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';

/// The most memories a ride slows down for.
const int tunnelMaxRideStops = 12;

/// Two stops of a ride are at least this far apart, so each has its moment.
const double _stopSpacing = 1.2;

/// How much nearer counts when choosing where to land, per unit of depth.
const double _landingPull = 0.2;

double _depthOf(TunnelPlacedMoment placed, TunnelDepths depths, double limit) =>
    placed.depthIn(depths).clamp(0.0, limit);

/// The memory that travel from [from] to [to] should come to rest on, or
/// null when none is within [reach] of [to]. Never one behind the traveller, never one
/// kept quiet, and a finished project only where there is no event.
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
    if (placed.moment.isQuiet) continue;
    final z = _depthOf(placed, depths, limit);
    if ((z - to).abs() > reach) continue;
    // Well on the way, so a flick is not cut short.
    if (way != 0 && (z - from) / way < 0.4) continue;
    final score =
        tunnelMomentRank(placed.moment) -
        _landingPull * (z - to).abs() -
        (placed.moment.isSummary ? 100 : 0);
    if (score > bestScore) {
      best = placed;
      bestScore = score;
    }
  }
  return best;
}

/// The memories a ride through the year slows down for, newest first: the
/// oldest one, the strongest of each quarter, then the strongest that are
/// left. Only events: a finished project is not a memory to stop at.
List<TunnelPlacedMoment> tunnelRideStops(
  List<TunnelPlacedMoment> moments,
  TunnelDepths depths, {
  required double limit,
}) {
  final events = [
    for (final placed in moments)
      if (!placed.moment.isSummary && !placed.moment.isQuiet) placed,
  ]..sort((a, b) => a.tau.compareTo(b.tau));
  if (events.isEmpty) return const [];
  final ranked = [...events]
    ..sort((a, b) {
      final byRank = tunnelMomentRank(
        b.moment,
      ).compareTo(tunnelMomentRank(a.moment));
      return byRank != 0 ? byRank : a.tau.compareTo(b.tau);
    });
  final quarter = math.max(1, depths.weekCount / 4);
  final seen = <int>{};
  final candidates = [
    events.last,
    for (final placed in ranked)
      if (seen.add(placed.tau ~/ quarter)) placed,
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

  /// Through the year from [from]: a rush to each of [stops], which are
  /// depths from near to far, a slow drift past it, a longer one past the
  /// last, and home to now. A [calm] ride makes the same stops at a gentle,
  /// even pace.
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

    // Fewer stops can each take a little longer.
    final hold = (14 / math.max(1, stops.length)).clamp(1.1, 1.6);
    for (final (index, stop) in stops.indexed) {
      final before = math.max(0, stop - _drift).toDouble();
      final distance = (before - at).abs();
      go(before, calm ? 0.8 + distance / 2 : 0.6 + 0.12 * distance);
      go(stop, index == stops.length - 1 ? 2.2 : hold, drift: true);
    }
    go(0, _homeSeconds(at, calm: calm));
    return TunnelRide._(legs);
  }

  /// Straight back to now.
  factory home({required double from, bool calm = false}) => TunnelRide._([
    (from: from, to: 0, seconds: _homeSeconds(from, calm: calm), drift: false),
  ]);

  static double _homeSeconds(double from, {required bool calm}) =>
      calm ? 1 + from / 5 : 1.4 + 0.06 * from;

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
