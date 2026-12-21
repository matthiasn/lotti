import 'dart:math' as math;
import 'dart:ui';

import 'package:lotti/features/time_tunnel/logic/tunnel_currents.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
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
const int tunnelMoteCount = 420;

/// Everything about a year that does not change while travelling: where each
/// current runs, where each moment floats, the dust and the month starts.
/// Built once per [TunnelYear]; the painter and the card layer read it every
/// frame.
class TunnelScene {
  new(this.year, {required Color freeMomentColor})
    : paths = TunnelCurrentPath.forYear(year) {
    moments = placeTunnelMoments(year, paths, freeColor: freeMomentColor);
    monthStarts = _monthStarts(year);
  }

  final TunnelYear year;
  final Map<String, TunnelCurrentPath> paths;

  /// Newest first.
  late final List<TunnelPlacedMoment> moments;

  /// The first day of each month inside the year, as weeks back from now.
  late final List<({double tau, DateTime date})> monthStarts;

  /// The same dust on every device and visit: a fixed seed, not the clock.
  static final List<TunnelMote> motes = _motes();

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

  static List<TunnelMote> _motes() {
    // Park–Miller, as in the sketch: plain arithmetic, so the dust is the
    // same on every platform.
    var seed = 99;
    double next() {
      seed = seed * 48271 % 2147483647;
      return seed / 2147483647;
    }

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
