import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:material_ui/material_ui.dart';

/// Where on a day its reader is. All by the ids of entries.
class DayMapFocus {
  const new({
    this.inView = const {},
    this.isWhole = false,
    this.isHeld = false,
    this.selected,
    this.current,
  });

  /// The entries on the screen, and whether the map shows the whole day all the same.
  final Set<String> inView;
  final bool isWhole;

  /// The map was moved by hand, and stays there.
  final bool isHeld;

  /// The one that was picked. It goes before those in view.
  final String? selected;

  /// The one the day flight is at: the one that was picked, or the first in view.
  final String? current;

  /// The entry the dot, the hour and the row are lit for. None on the whole day until
  /// one is picked.
  String? get here => selected ?? (isWhole ? null : current);

  /// The same place in the list, with nothing picked and the map let go unless said.
  DayMapFocus put({String? selected, bool isHeld = false}) => DayMapFocus(
    inView: inView,
    isWhole: isWhole,
    isHeld: isHeld,
    selected: selected,
    current: selected ?? current,
  );
}

/// An entry with a place, `at` in the units of [worldPoint].
typedef DayMapStop = ({String id, Offset at});

/// Whether both have a place, and the same dot on the map.
bool isSameDayMapPlace(DayLogEntry one, DayLogEntry other) =>
    switch ((one.place, other.place)) {
      (final a?, final b?) =>
        mapCell(a.latitude, a.longitude) == mapCell(b.latitude, b.longitude),
      _ => false,
    };

List<DayMapStop> dayMapStops(List<DayLogEntry> entries) {
  final placed = [
    for (final entry in entries)
      if (entry.place case final place?) (id: entry.id, place: place),
  ];
  final spots = placesOnMap([
    for (final (id: _, :place) in placed)
      (latitude: place.latitude, longitude: place.longitude),
  ]);
  return [for (final (i, at) in spots.indexed) (id: placed[i].id, at: at)];
}

/// What a map of this [size] shows to have all the [places] in it, the closer the
/// nearer they are to each other.
MapView mapViewOf(Iterable<Offset> places, Size size) {
  var bounds = places.first & Size.zero;
  for (final place in places) {
    bounds = bounds.expandToInclude(place & Size.zero);
  }
  const margin = 1.5;
  // Closer up than this many kilometres a street alone tells nobody where it is.
  const least = 1.2;
  final shorter = size.shortestSide;
  return (
    centre: bounds.center,
    span: math.min(
      _widest,
      math.max(
        least / kilometresAround(bounds.center),
        margin *
            math.max(
              bounds.width * shorter / size.width,
              bounds.height * shorter / size.height,
            ),
      ),
    ),
  );
}

/// Never quite the whole world, which would show some of it twice.
const double _widest = 0.9;

/// As close as it can be moved by hand, in kilometres: the tiles end at level 14, and
/// closer up they are only a blur.
const double _closest = 0.2;

/// What a `DayMap` shows, on its way to where it should be: as if on a spring, so it
/// sets off and arrives softly and can be sent elsewhere at any time.
class DayMapCamera extends ChangeNotifier {
  static const double _pull = 5;

  /// How much further out than what is left of its way it goes, and how many times
  /// what it shows it moves by in a second: a long way goes out, on and in.
  static const double _lead = 1.3;
  static const double _most = 2.4;

  /// How much faster it gets in a second, or a long way would begin with a jerk.
  static const double _push = 7;

  /// The same for how it zooms: e times as wide, so many times a second.
  static const double _mostZoom = 6;
  static const double _pushZoom = 18;

  MapView _target = (centre: const Offset(0.5, 0.5), span: _widest);
  Offset _centre = const Offset(0.5, 0.5);
  Offset _speed = Offset.zero;
  double _zoom = math.log(_widest);
  double _zoomSpeed = 0;
  Offset? _lit;

  /// The last place that was lit, from where the light sets off to the next.
  Offset? _last;
  final Map<Offset, double> _lights = {};
  Set<int>? _legs;
  Offset? _from;
  Offset _to = Offset.zero;

  /// How far the map had to go when the light set off from there.
  double _way = 0;

  MapView get target => _target;
  MapView get view => (centre: _centre, span: math.exp(_zoom));

  /// How fast it goes to the eye: 1 is one doubling, or one width of it, in a second.
  double get pace => _zoomSpeed.abs() / math.ln2 + _speed.distance / view.span;

  /// How much what can only be read at rest shows, 0 to 1.
  double get rest => (1 - pace * 2).clamp(0, 1);

  /// Where it is on the line from the one place that was lit to the next, while it
  /// goes there with the map.
  Offset? get traveller {
    final from = _from;
    if (from == null) return null;
    final to = _to;
    final done = (1 - (_centre - _target.centre).distance / _way).clamp(
      0,
      1,
    );
    return onWayOf(from, to, done.toDouble());
  }

  /// Whether the way from the stop at [index] to the next is that to or from where it
  /// is, or on which it is. All of them are while it is nowhere.
  bool isOnLeg(int index) => _legs?.contains(index) ?? true;

  /// How much the place [at] is lit, 0 to 1.
  double lightOf(Offset at) => _lights[at] ?? 0;

  /// Goes to what [focus] is about and lights the entry it is at. An entry alone is so
  /// much [lower] than the middle, in heights of the map, and so much [aside] of it, in
  /// widths. Nothing it goes to is in the
  /// uppermost [top] of it, where the buttons are, nor in the [bottom].
  void aim(
    List<DayMapStop> stops,
    DayMapFocus? focus,
    Size size, {
    double lower = 0,
    double aside = 0,
    double top = 0,
    double bottom = 0,
  }) {
    if (stops.isEmpty) return;
    final selected = focus?.selected;
    final isWhole = focus == null || focus.isWhole && selected == null;
    final seen = {
      for (final stop in stops)
        if (selected == null
            ? focus?.inView.contains(stop.id) ?? false
            : selected == stop.id)
          stop.at,
    };
    final before = _lit;
    final from = traveller ?? _last;
    final here = focus?.here;
    _lit = stops.firstWhereOrNull((it) => it.id == here)?.at;
    _last = isWhole ? null : _lit ?? _last;
    if (_lit == null) _from = null;
    _legs = _legsOf(stops, seen, isWhole: isWhole);
    // Without a place in view it stays where it is.
    if (seen.isEmpty && !isWhole || (focus?.isHeld ?? false)) return;
    final free = Size(size.width, math.max(1, size.height - top - bottom));
    final view = mapViewOf(
      isWhole ? [for (final stop in stops) stop.at] : seen,
      free,
    );
    // The same scale on all of the map, with the free part of it around the middle.
    final scale = size.shortestSide / free.shortestSide;
    if (isWhole || seen.length > 1) {
      final span = math.min(_widest, view.span * scale);
      _target = (
        centre:
            view.centre -
            Offset(0, (top - bottom) / 2 * span / size.shortestSide),
        span: span,
      );
    } else {
      final span = _spanWithNext(
        stops,
        seen.single,
        view.span,
        size,
        lower,
        aside,
        top,
      );
      _target = (
        centre:
            view.centre -
            Offset(aside * size.width, lower * size.height) *
                (span / size.shortestSide),
        span: span,
      );
    }
    if (before == _lit && _from != null) return;
    _way = (_centre - _target.centre).distance;
    _to = _lit ?? _to;
    _from = _lit != null && from != _lit && _way > 0 ? from : null;
  }

  /// To and from the place that is lit, or between the two it is somewhere between.
  Set<int>? _legsOf(
    List<DayMapStop> stops,
    Set<Offset> seen, {
    required bool isWhole,
  }) {
    if (isWhole) return null;
    bool isLeg(int i) => stops[i].at != stops[i + 1].at;
    final legs = {
      for (var i = 0; i < stops.length - 1; i++)
        if (isLeg(i) &&
            (_lit == null
                ? seen.length == 2 &&
                      seen.containsAll([stops[i].at, stops[i + 1].at])
                : stops[i].at == _lit || stops[i + 1].at == _lit))
          i,
    };
    return legs.isEmpty ? null : legs;
  }

  /// Wide enough to have the places before and after [at] on the map as well, but for
  /// one so far off that [at] itself could not be made out.
  double _spanWithNext(
    List<DayMapStop> stops,
    Offset at,
    double least,
    Size size,
    double lower,
    double aside,
    double top,
  ) {
    // A wide map has room for more around what it is at.
    final most = 4 * math.max<double>(1, size.aspectRatio);
    const margin = 0.15;
    final ways = [
      for (final (i, stop) in stops.indexed)
        if (i > 0 && (stop.at == at) != (stops[i - 1].at == at))
          (stop.at == at ? stops[i - 1].at : stop.at) - at,
    ];
    final spans = [
      for (final way in ways)
        size.shortestSide *
            math.max(
              way.dx.abs() /
                  (size.width * (0.5 - margin + (way.dx < 0 ? aside : -aside))),
              way.dy.abs() /
                  (way.dy < 0
                      ? size.height * (0.5 + lower) -
                            top -
                            TapTargets.minimum / 2
                      : size.height * (0.5 - lower - margin)),
            ),
    ];
    final near = spans.where((it) => it <= most * least);
    return math.max(least, near.maxOrNull ?? least);
  }

  /// Moves the place that was at [spot] of the [held] view to [at], so many [levels]
  /// closer up, at once.
  void hold(MapView held, Offset spot, Offset at, double levels, Size size) {
    final span = (held.span / math.pow(2, levels)).clamp(
      _closest / kilometresAround(held.centre),
      _widest,
    );
    final middle = size.center(Offset.zero);
    final centre =
        held.centre +
        (spot - middle) * (held.span / size.shortestSide) -
        (at - middle) * (span / size.shortestSide);
    _target = (
      centre: Offset(centre.dx, centre.dy.clamp(0, 1)),
      span: span,
    );
    jump();
  }

  void jump() {
    _centre = _target.centre;
    _zoom = math.log(_target.span);
    _speed = Offset.zero;
    _zoomSpeed = 0;
    _from = null;
    _lights
      ..clear()
      ..addAll({?_lit: 1});
    notifyListeners();
  }

  /// Lets [seconds] pass. Returns whether it is still on its way.
  bool follow(double seconds) {
    // A spring that is damped just enough not to swing, solved exactly, so it does
    // not depend on the frame rate.
    final rest = math.exp(-_pull * seconds);
    final off = _centre - _target.centre;
    final span = view.span;
    final goal = math.log(
      math.max(_target.span, math.min(_widest, _lead * off.distance)),
    );
    final zoomOff = _zoom - goal;
    final zoomPush = (_zoomSpeed + zoomOff * _pull) * seconds;
    final zoomFastest = math.min(
      _mostZoom,
      _zoomSpeed.abs() + _pushZoom * seconds,
    );
    final zoomed = goal + (zoomOff + zoomPush) * rest - _zoom;
    _zoomSpeed = (_zoomSpeed - zoomPush * _pull) * rest;
    if (zoomed.abs() > zoomFastest * seconds) {
      _zoomSpeed = zoomed.sign * zoomFastest;
      _zoom += _zoomSpeed * seconds;
    } else {
      _zoom += zoomed;
    }

    final fastest =
        span * math.min(_most, _speed.distance / span + _push * seconds);
    final push = (_speed + off * _pull) * seconds;
    var next = _target.centre + (off + push) * rest;
    _speed = (_speed - push * _pull) * rest;
    final moved = next - _centre;
    if (moved.distance > fastest * seconds) {
      _speed = moved * (fastest / moved.distance);
      next = _centre + _speed * seconds;
    }
    _centre = next;

    var isLighting = false;
    for (final at in {..._lights.keys, ?_lit}) {
      final end = _lit == at ? 1.0 : 0.0;
      final light = end + (lightOf(at) - end) * math.exp(-9 * seconds);
      if ((light - end).abs() > 0.01) {
        isLighting = true;
        _lights[at] = light;
      } else if (end == 0) {
        _lights.remove(at);
      } else {
        _lights[at] = 1;
      }
    }

    final isOnTheWay =
        isLighting ||
        pace > 0.01 ||
        (_centre - _target.centre).distance > _target.span * 1e-3 ||
        (_zoom - math.log(_target.span)).abs() > 1e-3;
    if (!isOnTheWay) {
      _centre = _target.centre;
      _zoom = math.log(_target.span);
      _speed = Offset.zero;
      _zoomSpeed = 0;
      _from = null;
    }
    notifyListeners();
    return isOnTheWay;
  }
}
