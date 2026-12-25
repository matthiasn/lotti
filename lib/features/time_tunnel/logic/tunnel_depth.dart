import 'dart:math' as math;
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// Depth of a week that holds as much as the average one of its year.
const double tunnelCalendarWeekDepth = 0.75;

/// A routine week with nothing in it.
const double tunnelBaseWeekWeight = 0.18;

/// No week is deeper than this, however much happened in it.
const double tunnelMaxWeekWeight = 3.6;

/// Added to a week while a trip is under way.
const double tunnelTripWeekBonus = 0.25;

/// The room each moment marked "This one mattered" adds to its week.
const double tunnelMatteredBonus = 1.2;

double tunnelSmoothStep(double x) {
  final t = x.clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

/// [value] a [share] nearer to [target], and there once nobody sees more.
double tunnelEased(double value, double target, double share) {
  final gap = target - value;
  return gap.abs() < 0.001 ? target : value + gap * math.min(1, share);
}

/// What the owner's "This one mattered" adds to the rank of a memory: more
/// than all the rest together can, so it always comes first.
const double _matteredRank = 3;

/// Which memory comes first where only one can: what it weighs, and a little
/// more with a photo, which lands faster than words. How much the owner liked
/// it counts for twice its light, so a loved evening is not outdone by a photo.
double tunnelMomentRank(TunnelMoment moment) =>
    moment.weight +
    2 * (moment.glow - tunnelUnratedGlow) +
    moment.edge +
    (moment.photoPath == null ? 0 : 0.3) +
    (moment.mark == TunnelMark.mattered ? _matteredRank : 0);

/// The weight of a week from the weights of its moments.
///
/// The heaviest counts in full and each further one half as much as the one
/// before, so a week of routine never outgrows one that held something new.
/// A mark is the owner's own word and always counts in full.
double tunnelWeekWeight({
  required Iterable<double> momentWeights,
  required bool tripUnderWay,
  int matteredCount = 0,
}) {
  var weight = tunnelBaseWeekWeight + matteredCount * tunnelMatteredBonus;
  var share = 1.0;
  for (final w in momentWeights.sorted((a, b) => b.compareTo(a))) {
    weight += w * share;
    share /= 2;
  }
  if (tripUnderWay) weight += tunnelTripWeekBonus;
  return math.min(tunnelMaxWeekWeight, weight);
}

/// Depth of each week by its weight. With no marks, every year spans the same
/// total depth; a mark makes its year longer by what it adds. Every year has
/// its own scale, so an older one changes nothing in those after it.
List<double> tunnelWeekDepths(List<TunnelWeek> weeks) => [
  for (final year in weeks.slices(tunnelWeekCount)) ..._yearDepths(year),
];

List<double> _yearDepths(List<TunnelWeek> weeks) {
  var unmarked = 0.0;
  for (final week in weeks) {
    unmarked += week.unmarkedWeight;
  }
  if (unmarked <= 0) return List.filled(weeks.length, tunnelCalendarWeekDepth);
  final scale = weeks.length * tunnelCalendarWeekDepth / unmarked;
  return [for (final week in weeks) week.weight * scale];
}

/// The depth of every week boundary: `boundaries[i]` is where week `i`
/// starts, `boundaries.last` the far end of the year.
class TunnelDepths {
  new(List<double> weekDepths)
    : boundaries = Float64List(weekDepths.length + 1) {
    for (var i = 0; i < weekDepths.length; i++) {
      boundaries[i + 1] = boundaries[i] + weekDepths[i];
    }
  }

  new _(this.boundaries);

  final Float64List boundaries;

  int get weekCount => boundaries.length - 1;

  double get total => boundaries[weekCount];

  /// Depth at [tau] weeks back: whole weeks plus a linear share of the
  /// current one.
  double zOf(double tau) {
    final n = weekCount;
    if (n == 0) return 0;
    final t = tau.clamp(0.0, n.toDouble());
    final i = math.min(n - 1, t.floor());
    return boundaries[i] + (t - i) * (boundaries[i + 1] - boundaries[i]);
  }

  /// The inverse of [zOf], by binary search over the week boundaries.
  double tauOf(double z) {
    final n = weekCount;
    if (n == 0) return 0;
    final depth = z.clamp(0.0, total);
    var lo = 0;
    var hi = n - 1;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (depth <= boundaries[mid + 1]) {
        hi = mid;
      } else {
        lo = mid + 1;
      }
    }
    final span = boundaries[lo + 1] - boundaries[lo];
    return span <= 0 ? lo.toDouble() : lo + (depth - boundaries[lo]) / span;
  }

  /// These depths moved the fraction [k] of the way toward [target]. Returns
  /// [target] itself once every boundary is within [epsilon] of it. Weeks that
  /// only [target] has are as deep as there from the start.
  TunnelDepths toward(
    TunnelDepths target,
    double k, {
    double epsilon = 1e-4,
  }) {
    if (target.weekCount < weekCount || weekCount == 0) return target;
    final next = Float64List(target.boundaries.length);
    var moving = false;
    for (var i = 1; i < next.length; i++) {
      if (i > weekCount) {
        next[i] = next[i - 1] + target.boundaries[i] - target.boundaries[i - 1];
        continue;
      }
      final delta = target.boundaries[i] - boundaries[i];
      if (delta.abs() > epsilon) {
        next[i] = boundaries[i] + delta * k.clamp(0.0, 1.0);
        moving = true;
      } else {
        next[i] = target.boundaries[i];
      }
    }
    return moving ? TunnelDepths._(next) : target;
  }
}
