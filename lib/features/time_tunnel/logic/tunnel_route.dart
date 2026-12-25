import 'dart:math' as math;
import 'dart:ui';

import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_track.dart';
import 'package:lotti/map/world_outline.dart';

/// What the mini map shows of the world: `centre` in the units of [worldPoint],
/// and `span`, the share of the world its shorter side covers.
typedef TunnelMapView = ({Offset centre, double span});

/// A memory on the track whose place is known. `trail` is everywhere it was, in
/// order, and `at` the first of these, where the traveller comes to rest. They can
/// lie outside the world, so that the way there from the one before is the short one,
/// also across the date line. At rest the map shows `span` of the world around
/// `centre`, with the whole trail in it.
typedef TunnelStop = ({
  double step,
  Offset at,
  List<Offset> trail,
  Offset centre,
  double span,
});

/// The memories of a flight on a map: where each was, and what the map shows at
/// any point of the track.
///
/// Everything follows from the traveller's step and pace alone, so the map is
/// never ahead of the tunnel or behind it, whatever moves or stops them.
class TunnelRoute {
  const new _(this.stops);

  /// Null when no place is known. A memory without one is not a stop: the map
  /// passes it on the way between the stops around it. [aspect] is the width of the
  /// map by its height, for a trail to fill it.
  static TunnelRoute? through(
    List<TunnelPlacedMoment> moments,
    TunnelTrack? track, {
    double aspect = 1,
  }) {
    // What was recorded within some 100 m is one place: a phone is no more
    // exact than that indoors.
    final spotByCell = <(int, int), Offset>{};
    final found = <({double step, Offset at, List<Offset> trail})>[];
    for (final TunnelPlacedMoment(:moment) in moments) {
      final step = track?[moment.id]?.step;
      if (step == null || moment.places.isEmpty) continue;
      final trail = <Offset>[];
      for (final Geolocation(:latitude, :longitude) in moment.places) {
        final spot = spotByCell.putIfAbsent(
          ((latitude * 1000).round(), (longitude * 1000).round()),
          () => worldPoint(latitude, longitude),
        );
        final before = trail.lastOrNull ?? found.lastOrNull?.at ?? spot;
        final at = spot.translate((before.dx - spot.dx).roundToDouble(), 0);
        if (trail.lastOrNull != at) trail.add(at);
      }
      found.add((step: step, at: trail.first, trail: trail));
    }
    if (found.isEmpty) return null;

    // How far it is to the nearer of the other places before and after. Many
    // memories in a row can share a place.
    final apart = List.filled(found.length, double.infinity);
    for (final inOrder in [
      found.indexed,
      found.indexed.toList().reversed,
    ]) {
      var last = inOrder.first.$2.at;
      Offset? other;
      for (final (i, (step: _, :at, trail: _)) in inOrder) {
        if (at != last) other = last;
        last = at;
        if (other != null) {
          apart[i] = math.min(apart[i], (other - at).distance);
        }
      }
    }

    return TunnelRoute._([
      for (final (i, (:step, :at, :trail)) in found.indexed)
        _stopOf(step, at, trail, apart[i], aspect),
    ]);
  }

  static TunnelStop _stopOf(
    double step,
    Offset at,
    List<Offset> trail,
    double apart,
    double aspect,
  ) {
    final bounds = trail.fold(
      at & Size.zero,
      (it, place) => it.expandToInclude(place & Size.zero),
    );
    // A map of this kind is stretched toward the poles.
    final kilometre = 1 / kilometresAround(at);
    return (
      step: step,
      at: at,
      trail: trail,
      centre: bounds.center,
      span: math.min(
        _widest,
        [
          _closest * kilometre,
          // A trail is the scale of its own.
          if (trail.length == 1)
            math.min(_besides * apart, _furthest * kilometre),
          _around * bounds.width * math.min(1, 1 / aspect),
          _around * bounds.height * math.min(1, aspect),
        ].reduce(math.max),
      ),
    );
  }

  static const double _equator = 40075;

  /// At rest the nearer of the places before and after is just out of view, so a
  /// flight across a town goes out and in like one across an ocean. No less than
  /// this many kilometres show, and no more.
  static const double _closest = 1;
  static const double _furthest = 8;
  static const double _besides = 1.2;

  /// How much more shows than the trail of a memory needs, however long it is.
  static const double _around = 1.5;

  /// How many kilometres the world is around at the height of [centre] on the map.
  static double kilometresAround(Offset centre) {
    final north = math.pi * (1 - 2 * centre.dy);
    return _equator * 2 / (math.exp(north) + math.exp(-north));
  }

  /// Never quite the whole world, which would show some of it twice.
  static const double _widest = 0.9;

  /// How much further out a long flick goes than its places are apart.
  static const double _spread = 3.2;

  /// How far out a single way goes: so far that at its middle some 1.4 times the
  /// distance between the two places shows.
  static const double _bend = 1.7;

  /// Newest first, as on the track.
  final List<TunnelStop> stops;

  /// Where [step] is among the [stops]: 1.5 is halfway from the second to the
  /// third.
  double indexAt(double step) {
    var from = 0;
    var to = stops.length;
    while (from < to) {
      final middle = (from + to) ~/ 2;
      stops[middle].step > step ? to = middle : from = middle + 1;
    }
    if (from == 0) return 0;
    if (from == stops.length) return from - 1;
    final before = stops[from - 1].step;
    return from - 1 + (step - before) / (stops[from].step - before);
  }

  /// The places before and after [step], the same one at a stop.
  (Offset, Offset) around(double step) {
    final here = indexAt(step);
    return (stops[here.floor()].at, stops[here.ceil()].at);
  }

  /// How many stops to either side count at a [pace] of so many memories a
  /// second. One flight shows the two it is between; a long flick shows a whole
  /// stretch, or the map would jump in and out with every memory.
  static double reachAt(double pace) => 1 + 0.4 * math.max(0, pace - 2);

  /// What the map shows at [step]: a stop up close, the way between two as
  /// [wayAt] has it, and at speed the whole stretch.
  TunnelMapView viewAt(double step, double pace) {
    final near = wayAt(indexAt(step)).view;
    final fast = tunnelSmoothStep((pace - 2) / 3);
    if (fast == 0) return near;
    final wide = _stretchAt(step, pace);
    final span = math.min(
      _widest,
      near.span * math.pow(wide.span / near.span, fast),
    );
    // As the traveller stays in sight only if the map does not move on before
    // it has gone out.
    final moved = (wide.span - near.span).abs() < near.span * 1e-3
        ? fast
        : (span - near.span) / (wide.span - near.span);
    return (
      centre: Offset.lerp(near.centre, wide.centre, moved)!,
      span: span,
    );
  }

  /// The traveller on the way between two stops, at [index] as in [indexAt]:
  /// what the map shows, where they are, which `share` of the way that is, and
  /// how `long` the whole way is to the eye: some 2 in a town, 14 to another
  /// continent.
  ///
  /// Going out, on and in are one movement, as even to the eye at the scale of a
  /// street as at that of an ocean: the path of van Wijk and Nuij, "Smooth and
  /// efficient zooming and panning" (2003). The map leads it a little, so that
  /// the traveller is seen to cross it.
  ({TunnelMapView view, Offset at, double share, double long}) wayAt(
    double index,
  ) {
    final from = stops[index.floor()];
    final to = stops[index.ceil()];
    final t = index - index.floor();
    final far = (to.at - from.at).distance;
    final rest = from.span * math.pow(to.span / from.span, t);
    // The middle of a trail is not where the traveller rests on it. As a share of
    // what shows, or the map would move on before it has gone out for it.
    Offset asideAt(TunnelStop stop) => (stop.centre - stop.at) / stop.span;
    final aside = Offset.lerp(asideAt(from), asideAt(to), t)!;
    if (far == 0) {
      return (
        view: (centre: from.at + aside * rest, span: rest),
        at: from.at,
        share: t,
        long: 0,
      );
    }
    double sinh(double x) => (math.exp(x) - math.exp(-x)) / 2;
    double cosh(double x) => (math.exp(x) + math.exp(-x)) / 2;
    double asinh(double x) => x.sign * math.log(x.abs() + math.sqrt(x * x + 1));
    const bend2 = _bend * _bend;
    final grown = to.span * to.span - from.span * from.span;
    final square = bend2 * bend2 * far * far;
    final start = -asinh((grown + square) / (2 * from.span * bend2 * far));
    final end = -asinh((grown - square) / (2 * to.span * bend2 * far));
    final long = end - start;
    // A long way lingers at its top, where it shows as a whole.
    final linger = 0.55 * tunnelSmoothStep(long / 12);
    final now =
        start + long * (t + linger * math.sin(2 * math.pi * t) / (2 * math.pi));
    final span = from.span * cosh(start) / cosh(now);
    final share =
        (from.span /
                (bend2 * far) *
                (cosh(start) * sinh(now) / cosh(now) - sinh(start)))
            .clamp(0.0, 1.0);
    // At its middle, more or less: what shows at rest is never so much wider at
    // one of the places that the way would only go out or only in.
    final widest = from.span * cosh(start);
    final at = onWay(from.at, to.at, share);
    return (
      view: (
        centre:
            Offset.lerp(
              at,
              (from.at + to.at) / 2,
              (1 - math.pow(rest / span, 3)).clamp(0.0, 1.0) * span / widest,
            )! +
            aside * math.min(rest, span),
        span: math.min(_widest, span),
      ),
      at: at,
      share: share,
      long: long,
    );
  }

  /// The top of the curve from one place to another, which pulls it up.
  static Offset topOf(Offset from, Offset to) =>
      (from + to) / 2 - Offset(0, (to - from).distance / 5);

  /// Where on that curve a [share] of the way is.
  static Offset onWay(Offset from, Offset to, double share) {
    final top = topOf(from, to);
    return Offset.lerp(
      Offset.lerp(from, top, share),
      Offset.lerp(top, to, share),
      share,
    )!;
  }

  /// The stops around [step], the more of them the higher the [pace], and
  /// further out the more they are apart.
  TunnelMapView _stretchAt(double step, double pace) {
    final here = indexAt(step);
    final reach = reachAt(pace);
    var weights = 0.0;
    var centre = Offset.zero;
    var squares = 0.0;
    var zoom = 0.0;
    // Measured from a stop next to it, so that near places stay exact.
    final from = stops[here.round()].at;
    for (
      var i = math.max(0, (here - reach).ceil());
      i <= math.min(stops.length - 1, (here + reach).floor());
      i++
    ) {
      final weight = tunnelSmoothStep(1 - (i - here).abs() / reach);
      final TunnelStop(:at, :span) = stops[i];
      final off = at - from;
      weights += weight;
      centre += off * weight;
      squares += off.distanceSquared * weight;
      zoom += math.log(span) * weight;
    }
    centre /= weights;
    final apart = math.sqrt(
      math.max(0, squares / weights - centre.distanceSquared),
    );
    return (
      centre: from + centre,
      span: math.min(_widest, math.exp(zoom / weights) + _spread * apart),
    );
  }

  /// What the map shows at [step] and [pace] and is about to, for its tiles to be
  /// there in time.
  ///
  /// The way to the next place counts from its start, as it is in view a moment
  /// later, but not for a traveller who stands still on it, nor in a long flick,
  /// which rushes past far out. Where a long way
  /// goes through its scales too fast to look at each, some of them are enough.
  List<TunnelMapView> viewsAround(double step, double pace) {
    final here = indexAt(step);
    final now = viewAt(step, pace);
    if (here == here.roundToDouble() || pace == 0 || pace >= 5) return [now];
    final long = wayAt(here).long;
    final parts = math.max(1, (long / (2 * math.ln2)).ceil());
    return [
      if (long * pace < 10) now,
      wayAt(here.floorToDouble()).view,
      for (var i = 1; i < parts; i++) wayAt(here.floor() + i / parts).view,
      wayAt(here.ceilToDouble()).view,
    ];
  }

  /// How much the traveller is at [stop], 0 to 1. Not at all in fast travel.
  static double lightOf(TunnelStop stop, double step, double pace) =>
      (1 - tunnelSmoothStep((pace - 2) / 3)) *
      tunnelSmoothStep(1 - (stop.step - step).abs());

  /// The places the traveller is at, and how much so, 0 to 1. None while the
  /// memory in focus has no place, and none in fast travel.
  Map<Offset, double> litAt(double step, double pace) {
    final here = indexAt(step);
    final lit = <Offset, double>{};
    for (final i in {here.floor(), here.ceil()}) {
      final light = lightOf(stops[i], step, pace);
      if (light <= 0) continue;
      lit.update(
        stops[i].at,
        (it) => math.min(1, it + light),
        ifAbsent: () => light,
      );
    }
    return lit;
  }
}
