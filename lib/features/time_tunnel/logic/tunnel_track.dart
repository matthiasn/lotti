import 'dart:math' as math;

import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/utils/date_utils_extension.dart';

/// The fastest a flick carries, in memories per second.
const double tunnelMaxPace = 46;

/// The highest level a memory can have.
const int tunnelMaxLevel = 7;

/// How far a flick goes, in memories, for each memory per second of its speed.
const double _reachPerPace = 1 / 1.9;

/// A flick that would go no further than this settles on the nearest memory.
const double _settleReach = 0.45;

/// How fast travel slows down that settles on the memory next to it.
const double tunnelSettleDecay = 6;

/// Whether a flick of [pace] memories per second is too slow to go anywhere.
bool tunnelSettles(double pace) => (pace * _reachPerPace).abs() < _settleReach;

/// A memory this near is where the flick starts, not where it goes.
const double _leastWay = 0.12;

/// How much nearer counts when a flick chooses among the memories near its
/// target, for each step.
const double _landingPull = 0.25;

/// A memory the flight can stop at.
typedef TunnelTrackMemory = ({
  String id,

  /// Weeks back from now.
  double tau,
  double rank,

  /// Whether it is how things are with someone now, which a long flick does
  /// not stop at.
  bool isNow,
});

/// A memory on the track.
///
/// `step` is where it lies: about one for each memory, and a little more where
/// quiet weeks are between two. `level` is how fast the flight can be for it to
/// still come up close; see [tunnelUpClose].
typedef TunnelStep = ({
  String id,
  double tau,
  double rank,
  bool isNow,
  double step,
  int level,
});

/// Where a flick comes to rest, and how fast it slows down on the way there.
typedef TunnelLanding = ({TunnelStep at, double decay});

/// The way from memory to memory, through all years read so far.
///
/// The traveller's place on it is one number of steps. A full month takes as
/// many of them as it has memories, however deep or thin its weeks are.
class TunnelTrack {
  /// [memories] are the ones to stop at, newest first.
  factory(List<TunnelTrackMemory> memories) {
    final places = <double>[];
    for (final (i, it) in memories.indexed) {
      final weeks = i == 0 ? 0.0 : it.tau - memories[i - 1].tau;
      final quiet = (0.07 * (weeks - 1)).clamp(0.0, 0.7);
      places.add(i == 0 ? 0 : places.last + 1 + quiet);
    }
    final levels = _levels(memories, places);
    return TunnelTrack._([
      for (final (i, it) in memories.indexed)
        (
          id: it.id,
          tau: it.tau,
          rank: it.rank,
          isNow: it.isNow,
          step: places[i],
          level: levels[i],
        ),
    ]);
  }

  /// The way through [moments], newest first: every one that shows as a card.
  factory through(List<TunnelPlacedMoment> moments) => TunnelTrack([
    for (final TunnelPlacedMoment(:moment, :tau, :isPoint) in moments)
      if (!isPoint)
        (
          id: moment.id,
          tau: tau,
          rank: moment.checkIn != null || moment.isPerson
              ? 0
              : tunnelMomentRank(moment),
          isNow: moment.isPerson,
        ),
  ]);

  new _(this.steps);

  /// Newest first.
  final List<TunnelStep> steps;

  late final Map<String, int> _indexes = {
    for (final (i, it) in steps.indexed) it.id: i,
  };

  /// The memory [id], when the flight can stop at it.
  TunnelStep? operator [](String id) => switch (_indexes[id]) {
    final index? => steps[index],
    null => null,
  };

  /// The same way, on which the memories in sight of [step] keep the level they
  /// had on [before]: a card must not jump aside because an older year arrived.
  TunnelTrack keepingLevels(TunnelTrack before, double step) => TunnelTrack._([
    for (final it in steps)
      switch ((it.step - step).abs() < _inSight ? before[it.id] : null) {
        final was? => (
          id: it.id,
          tau: it.tau,
          rank: it.rank,
          isNow: it.isNow,
          step: it.step,
          level: was.level,
        ),
        null => it,
      },
  ]);

  /// Further away than this many steps, no memory shows.
  static const double _inSight = 4;

  /// The last step, which is the oldest memory.
  double get end => steps.last.step;

  /// The strongest of each block of 2 steps have level 1, the strongest of
  /// those in each block of 4 level 2, and so on.
  static List<int> _levels(
    List<TunnelTrackMemory> memories,
    List<double> places,
  ) {
    final levels = List.filled(memories.length, 0);
    var left = Iterable<int>.generate(memories.length);
    for (var level = 1; level <= tunnelMaxLevel; level++) {
      final strongest = <int, int>{};
      for (final i in left) {
        final block = places[i] ~/ (1 << level);
        final best = strongest[block];
        // Of two alike the newer one, which comes first.
        if (best == null || memories[i].rank > memories[best].rank) {
          strongest[block] = i;
        }
      }
      left = strongest.values.toList();
      for (final i in left) {
        levels[i] = level;
      }
    }
    return levels;
  }

  /// How many memories are nearer to now than [step].
  int indexFrom(double step) => _first((it) => it.step >= step);

  /// The memory nearest in time to [tau] weeks back; of two as near, the older
  /// one.
  TunnelStep nearestToWeek(double tau) => steps.reduce(
    (a, b) => (b.tau - tau).abs() <= (a.tau - tau).abs() ? b : a,
  );

  /// How many memories are more recent than [tau] weeks back.
  int indexAtWeek(double tau) => _first((it) => it.tau >= tau);

  /// The first memory that [holds] is true for, and for all behind it.
  int _first(bool Function(TunnelStep it) holds) {
    var from = 0;
    var to = steps.length;
    while (from < to) {
      final middle = (from + to) ~/ 2;
      holds(steps[middle]) ? to = middle : from = middle + 1;
    }
    return from;
  }

  /// The place of the memory nearest to [step] in [steps]; of two as near, the
  /// newer one.
  int nearestIndex(double step) {
    final after = indexFrom(step);
    if (after == 0) return 0;
    if (after == steps.length) return after - 1;
    final before = steps[after - 1];
    return step - before.step <= steps[after].step - step ? after - 1 : after;
  }

  TunnelStep nearest(double step) => steps[nearestIndex(step)];

  /// How deep the camera is at [step]: exactly at a memory's date where it is
  /// the one in focus, on a smooth curve between two, and never turning back.
  double depthAt(double step, TunnelDepths depths) {
    final last = steps.length - 1;
    if (last == 0) return depths.zOf(steps.first.tau);
    double z(int i) => depths.zOf(steps[i].tau);
    double slope(int i) =>
        (z(i + 1) - z(i)) / (steps[i + 1].step - steps[i].step);
    // Even where the flight comes to a memory quickly and leaves it slowly.
    double slopeAt(int i) {
      if (i == 0) return slope(0);
      if (i == last) return slope(last - 1);
      final (before, after) = (slope(i - 1), slope(i));
      return before <= 0 || after <= 0
          ? 0
          : 2 * before * after / (before + after);
    }

    final double at;
    if (step <= 0) {
      at = z(0) + step * slopeAt(0);
    } else if (step >= end) {
      at = z(last) + (step - end) * slopeAt(last);
    } else {
      final i = indexFrom(step) - 1;
      final way = steps[i + 1].step - steps[i].step;
      final u = (step - steps[i].step) / way;
      final (u2, u3) = (u * u, u * u * u);
      at =
          (2 * u3 - 3 * u2 + 1) * z(i) +
          (u3 - 2 * u2 + u) * way * slopeAt(i) +
          (3 * u2 - 2 * u3) * z(i + 1) +
          (u3 - u2) * way * slopeAt(i + 1);
    }
    return at.clamp(0.0, depths.total);
  }

  /// The step at depth [z]: the other way round than [depthAt].
  double stepAt(double z, TunnelDepths depths) {
    var from = 0.0;
    var to = end;
    for (var i = 0; i < 40; i++) {
      final middle = (from + to) / 2;
      depthAt(middle, depths) < z ? from = middle : to = middle;
    }
    return (from + to) / 2;
  }

  /// Where a flick of [pace] memories per second comes to rest, from [step] on.
  ///
  /// It goes as far as it was thrown. There it chooses the strongest memory
  /// close by, the more freely the further it goes.
  TunnelLanding landing(double step, double pace) {
    final speed = pace.clamp(-tunnelMaxPace, tunnelMaxPace);
    final way = speed * _reachPerPace;
    if (tunnelSettles(pace)) {
      return (at: nearest(step), decay: tunnelSettleDecay);
    }
    final to = step + way;
    final room = math.min(2.5, 0.3 * way.abs());
    TunnelStep? strongest;
    TunnelStep? closest;
    double off(TunnelStep it) => (it.step - to).abs();
    double score(TunnelStep it) => it.rank - _landingPull * off(it);
    for (final it in steps) {
      if (it.isNow || (it.step - step) * way.sign <= _leastWay) continue;
      if (closest == null || off(it) < off(closest)) closest = it;
      if (off(it) > room) continue;
      if (strongest == null || score(it) > score(strongest)) strongest = it;
    }
    final at =
        strongest ??
        closest ??
        (way > 0
            ? steps.last
            : steps.firstWhere(
                (it) => !it.isNow && it.step - step <= _leastWay,
                orElse: () => steps.first,
              ));
    final distance = at.step - step;
    return (
      at: at,
      decay: speed.abs() > 0.5 && distance * speed > 0
          ? (speed / distance).clamp(1.5, 7)
          : tunnelSettleDecay,
    );
  }
}

/// How far a memory of [level] comes up close, 0 to 1, at a [pace] of so many
/// memories per second. The others stream past at the sides.
///
/// At a steady pace more than half of the way come at most three in any second.
/// `TunnelCloseLimit` sees to it while the pace changes.
double tunnelUpClose(int level, double pace) => tunnelSmoothStep(
  level - math.log(math.max(pace, 0.01) / 2) / math.ln2 + 0.5,
);

/// A flight to the memory `to`: how far it was when that began, and how long it
/// takes or how fast it slows down on the way there.
typedef TunnelLeg = ({
  TunnelStep to,
  double distance,
  double? decay,
  double? seconds,
});

/// The share of the way that is left on [leg] after [time] seconds.
double tunnelLegLeft(TunnelLeg leg, double time) => leg.decay == null
    ? 1 - tunnelSmoothStep(time / leg.seconds!)
    : math.exp(-leg.decay! * time);

/// How long the flight to a memory [steps] away takes, in seconds.
double tunnelFlightSeconds(double steps) =>
    math.min(1.7, 0.55 + 0.09 * steps.abs());

/// The [placed] memories of the tunnel for a flight from one to the next.
///
/// Each of them has a card, however many there are of the same days: they come
/// one after the other. What was said on the day of an event belongs to it and
/// stays a point of light, unless the tunnel [isNarrowed] and both are few.
List<TunnelPlacedMoment> tunnelFlightMoments(
  List<TunnelPlacedMoment> placed, {
  required bool isNarrowed,
}) {
  final days = {
    if (!isNarrowed)
      for (final TunnelPlacedMoment(:moment) in placed)
        if (moment.isEvent && !moment.staysLight) moment.at.dayAtMidnight,
  };
  return [
    for (final it in placed)
      it.crowded(
        isCrowded:
            it.moment.checkIn != null &&
            days.contains(it.moment.at.dayAtMidnight),
      ),
  ];
}
