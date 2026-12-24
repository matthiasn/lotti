import 'dart:math' as math;
import 'dart:ui';

import 'package:lotti/features/time_tunnel/logic/tunnel_currents.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_track.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_years.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// One mote of dust at a fixed place in the tunnel.
typedef TunnelMote = ({
  double x,
  double y,
  double z,
  double size,
  double threshold,
});

/// The number of motes the scene holds.
const int tunnelMoteCount = 900;

/// One strand of light along the wall: where it sits on the round, where it
/// starts and how long it runs, how bright it is, and how far in from the
/// wall, as a share of the wall's radius.
typedef TunnelStrand = ({
  double angle,
  double z,
  double length,
  double light,
  double inset,
});

const int tunnelStrandCount = 420;

/// The strands repeat after this depth, so a year of any length has walls.
const double tunnelStrandPeriod = 40;

/// The walls, in design units around the path: just outside the screen at
/// the plane in focus.
const Size tunnelWallRadius = Size(235, 440);

/// The aurora on the walls at [angle] and depth [z], 0 to 1: curtains that
/// hang in the tunnel, so they stream past while travelling.
double tunnelAurora(double angle, double z) {
  final sway = 1.1 * math.sin(0.31 * z);
  final folds =
      0.5 + 0.5 * math.sin(2 * angle + 0.42 * z + sway) * math.cos(0.23 * z);
  final fine = 0.5 + 0.5 * math.sin(5 * angle - 0.6 * z + 2 * sway);
  final light = folds * folds * (0.55 + 0.45 * fine);
  return light.clamp(0.0, 1.0);
}

/// The time tracked in one category. Null is time without one that shows.
typedef TunnelTime = ({TunnelCurrent? category, int seconds});

/// Everything about the years that have been read that does not change while travelling: where each
/// current runs, where each moment floats, the dust and the month starts.
/// Built once per [TunnelYear]; the painter and the card layer read it every
/// frame.
class TunnelScene {
  /// With [isFlight] the memories take their places for a flight from one to
  /// the next, also through a tunnel that [isNarrowed]; see
  /// [tunnelFlightMoments].
  new(
    this.year, {
    required Color freeMomentColor,
    bool isFlight = false,
    bool isNarrowed = false,
  }) : paths = TunnelCurrentPath.forYear(year) {
    final placed = placeTunnelMoments(year, paths, freeColor: freeMomentColor);
    moments = isFlight
        ? tunnelFlightMoments(placed, isNarrowed: isNarrowed)
        : placed;
    monthStarts = _monthStarts(year);
    weekTimes = _weekTimes();
  }

  final TunnelYear year;
  final Map<String, TunnelCurrentPath> paths;

  /// Newest first.
  late final List<TunnelPlacedMoment> moments;

  /// The first day of each month inside the year, as weeks back from now.
  late final List<({double tau, DateTime date})> monthStarts;

  /// Where its years begin and end; see [tunnelYearEdges].
  late final List<double> yearEdges = tunnelYearEdges(year);

  late final Map<String, TunnelCurrent> _categories = {
    for (final category in year.categories) category.id: category,
  };

  /// The category [id] tracked time went to, when it shows.
  TunnelCurrent? categoryOf(String? id) => _categories[id];

  /// Where the tracked time of each week went.
  late final List<List<TunnelTime>> weekTimes;

  /// The same dust on every device and visit: a fixed seed, not the clock.
  static final List<TunnelMote> motes = _motes();

  /// The fine strands of light that run along the walls.
  static final List<TunnelStrand> strands = _strands();

  int get weekCount => year.weeks.length;

  bool get isEmpty => year.currents.isEmpty && year.moments.isEmpty;

  /// The scene goal's level at [tau], 0 to 1, eased between week centres.
  double levelAt(double tau) {
    final weeks = year.weeks;
    if (weeks.isEmpty) return 0;
    if (weeks.length == 1) return weeks.first.goalLevel;
    final u = (tau - 0.5).clamp(0.0, weeks.length - 1.001);
    final i = u.floor();
    final f = tunnelSmoothStep(u - i);
    final from = weeks[i].goalLevel;
    return from + (weeks[i + 1].goalLevel - from) * f;
  }

  /// The plain goal value of the week in focus at [tau]; null without a
  /// reading.
  double? goalValueAt(double tau) {
    final weeks = year.weeks;
    if (weeks.isEmpty) return null;
    return weeks[tau.floor().clamp(0, weeks.length - 1)].goalValue;
  }

  /// Where the time of [day] went, the most first.
  List<TunnelTime> timeOn(DateTime day) =>
      _byCategory([?year.daySeconds[day]])
        ..sort((a, b) => b.seconds.compareTo(a.seconds));

  /// The categories keep one order in every week, so a bar can be compared
  /// with the next.
  List<List<TunnelTime>> _weekTimes() {
    final days = List.generate(weekCount, (_) => <Map<String?, int>>[]);
    for (final MapEntry(key: day, value: seconds) in year.daySeconds.entries) {
      final noon = DateTime(day.year, day.month, day.day, 12);
      final week = year.weeksBack(noon).floor();
      if (week >= 0 && week < weekCount) days[week].add(seconds);
    }
    return days.map(_byCategory).toList();
  }

  /// The sums of [days] in the order of the threads, the busiest of the year
  /// first, and last what belongs to no category that shows.
  List<TunnelTime> _byCategory(List<Map<String?, int>> days) {
    final sums = <TunnelCurrent?, int>{};
    for (final day in days) {
      for (final MapEntry(key: id, value: seconds) in day.entries) {
        final category = categoryOf(id);
        sums[category] = (sums[category] ?? 0) + seconds;
      }
    }
    return [
      for (final category in [...year.categories, null])
        if (sums[category] case final seconds? when seconds > 0)
          (category: category, seconds: seconds),
    ];
  }

  static List<({double tau, DateTime date})> _monthStarts(TunnelYear year) {
    final starts = <({double tau, DateTime date})>[];
    var month = DateTime(year.now.year, year.now.month);
    while (true) {
      final tau = year.weeksBack(month);
      if (tau >= year.weeks.length) break;
      if (tau > 0) starts.add((tau: tau, date: month));
      month = DateTime(month.year, month.month - 1);
    }
    return starts;
  }

  /// Park–Miller, as in the sketch: plain arithmetic, so the dust and the
  /// strands are the same on every platform.
  static double Function() _random(int start) {
    var seed = start;
    return () {
      seed = seed * 48271 % 2147483647;
      return seed / 2147483647;
    };
  }

  static List<TunnelStrand> _strands() {
    final next = _random(1234);
    return List.generate(
      tunnelStrandCount,
      (_) => (
        angle: next() * 2 * math.pi,
        z: next() * tunnelStrandPeriod,
        length: 1.5 + 5 * next(),
        light: 0.25 + 0.75 * next() * next(),
        inset: 0.72 + 0.28 * next(),
      ),
    );
  }

  static List<TunnelMote> _motes() {
    final next = _random(99);

    return List.generate(tunnelMoteCount, (_) {
      final x = (next() * 2 - 1) * 300;
      final y = (next() * 2 - 1) * 460;
      final z = next() * 50 - 4;
      final size = 0.4 + next();
      final threshold = next();
      return (x: x, y: y, z: z, size: size, threshold: threshold);
    });
  }
}

/// The ribbon a current is drawn as: its centre line, smoothed three times
/// with a 1-2-1 filter so bends stay soft where weeks are thin.
void smoothTunnelRun(List<Offset> points) {
  if (points.length < 3) return;
  for (var pass = 0; pass < 3; pass++) {
    var previous = points.first;
    for (var i = 1; i < points.length - 1; i++) {
      final current = points[i];
      points[i] = Offset(
        (previous.dx + 2 * current.dx + points[i + 1].dx) / 4,
        (previous.dy + 2 * current.dy + points[i + 1].dy) / 4,
      );
      previous = current;
    }
  }
}

/// The unit normal of the run at [index], from its neighbours.
Offset tunnelRunNormal(List<Offset> points, int index) {
  final a = points[math.max(0, index - 1)];
  final b = points[math.min(points.length - 1, index + 1)];
  final tangent = b - a;
  final length = tangent.distance;
  if (length == 0) return const Offset(0, 1);
  return Offset(-tangent.dy / length, tangent.dx / length);
}
