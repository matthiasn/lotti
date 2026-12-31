import 'dart:math' as math;
import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:lotti/map/world_outline.dart';

/// What of the map is seen in the middle of a flight, and how far it has come:
/// at 2.5 half way from the third stop to the fourth, and at -1 to none yet.
typedef EventMapSight = ({Offset focus, double span, double reached});

/// The flight of a camera over the stops of an event. It comes in from further
/// out, goes along the way from stop to stop with a rest at each, and ends where
/// all of them are seen.
///
/// Between two sights it takes the smoothest way there is, by van Wijk and Nuij
/// ("Smooth and efficient zooming and panning", 2003): for a long way it goes up
/// first, so that the ground never rushes by.
class EventMapFlight {
  /// Over [spots], in the units of [worldPoint]. The [whole] is the sight of all
  /// of them, and closer than the [closest] span it never goes.
  new(this.spots, {required this.whole, required double closest}) {
    final near = math.max(closest, whole.span / _closeUp);
    final stops = _visited();
    var from = (
      focus: whole.focus,
      span: whole.span * _farOut,
      reached: -1.0,
    );
    var last = 0;
    for (final (index, stop) in stops.indexed) {
      final to = (focus: spots[stop], span: near, reached: stop.toDouble());
      _legs.add(
        index == 0
            ? _Leg(from, to)
            : _Leg(from, to, onWay: _onWay, distance: _between(last, stop)),
      );
      from = to;
      last = stop;
    }
    _legs.add(
      _Leg(from, (
        focus: whole.focus,
        span: whole.span,
        reached: spots.length - 1.0,
      )),
    );
    final rests = _rest * (_legs.length - 1);
    final flown = _legs.map((leg) => leg.seconds).sum;
    _pace = math.min(1, (_mostSeconds - rests) / flown);
    seconds = _start + flown * _pace + rests;
  }

  final List<Offset> spots;
  final ({Offset focus, double span}) whole;
  final List<_Leg> _legs = [];
  late final double _pace;

  /// From the first moment to where [whole] is seen.
  late final double seconds;

  static const _farOut = 3.0;
  static const _closeUp = 2.4;

  /// It stands while the slide before goes over into this one.
  static const _start = 0.7;
  static const _rest = 0.25;
  static const _mostSeconds = 12.0;
  static const _mostStops = 7;

  /// Which of [spots] it rests at. Those at one place are one, and of very many
  /// some have to do.
  List<int> _visited() {
    final all = [
      for (final (index, spot) in spots.indexed)
        // The last of those that follow each other: all of them are reached there.
        if (index == spots.length - 1 || spots[index + 1] != spot) index,
    ];
    if (all.length <= _mostStops) return all;
    return [
      for (var i = 0; i < _mostStops; i++)
        all[(i * (all.length - 1) / (_mostStops - 1)).round()],
    ];
  }

  /// How far it is from one of [spots] to another by way of those between them,
  /// which can be a long way round to the same place.
  double _between(int from, int to) => [
    for (var i = from; i < to; i++) (spots[i + 1] - spots[i]).distance,
  ].sum;

  /// Where on the way through all [spots] one is who has [reached] so far.
  Offset _onWay(double reached) {
    final before = reached.floor().clamp(0, spots.length - 1);
    if (before == spots.length - 1) return spots.last;
    return onWayOf(spots[before], spots[before + 1], reached - before);
  }

  EventMapSight at(double time) {
    var left = time - _start;
    for (final leg in _legs) {
      final flown = leg.seconds * _pace;
      if (left < flown) return leg.at(_eased(math.max(0, left / flown)));
      left -= flown;
      if (left < _rest) return leg.to;
      left -= _rest;
    }
    return _legs.last.to;
  }

  /// Starts and stops with neither a jerk nor a jolt.
  static double _eased(double x) => x * x * x * (x * (6 * x - 15) + 10);
}

class _Leg {
  new(this.from, this.to, {this.onWay, double? distance})
    : _distance = distance ?? (to.focus - from.focus).distance {
    final way = _distance;
    final (before, after) = (from.span, to.span);
    if (way < math.min(before, after) * 1e-3) {
      _length = (math.log(after / before) / _curve).abs();
      return;
    }
    const square = _curve * _curve;
    double bend(double span, double sign) {
      final b =
          (after * after -
              before * before +
              sign * square * square * way * way) /
          (2 * span * square * way);
      return math.log(math.sqrt(b * b + 1) - b);
    }

    _bend = bend(before, 1);
    _length = (bend(after, -1) - _bend!) / _curve;
  }

  final EventMapSight from;
  final EventMapSight to;

  /// Where one is by how far one has come, if not straight on.
  final Offset Function(double reached)? onWay;

  /// How much it goes up rather than along: what most people like best.
  static const double _curve = math.sqrt2;

  double? _bend;
  late final double _length;
  final double _distance;

  double get seconds => _length == 0 ? 0 : (_length * 0.8).clamp(0.8, 1.9);

  EventMapSight at(double share) {
    final s = share * _length;
    final double done;
    final double span;
    if (_bend case final bend?) {
      double cosh(double x) => (math.exp(x) + math.exp(-x)) / 2;
      double sinh(double x) => (math.exp(x) - math.exp(-x)) / 2;
      final here = _curve * s + bend;
      span = from.span * cosh(bend) / cosh(here);
      done =
          from.span /
          (_curve * _curve * _distance) *
          (cosh(bend) * sinh(here) / cosh(here) - sinh(bend));
    } else {
      done = share;
      span = from.span * math.pow(to.span / from.span, share);
    }
    final reached = lerpDouble(from.reached, to.reached, done.clamp(0, 1))!;
    return (
      focus: onWay?.call(reached) ?? Offset.lerp(from.focus, to.focus, done)!,
      span: span,
      reached: reached,
    );
  }
}
