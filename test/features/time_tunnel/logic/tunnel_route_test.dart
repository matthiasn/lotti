import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_route.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_track.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/map/world_outline.dart';

typedef _Spot = (double latitude, double longitude);

const _Spot _cape = (-33.92, 18.42);
const _Spot _hobart = (-42.88, 147.33);
const _Spot _brandenburgGate = (52.5163, 13.3777);
const _Spot _alexanderplatz = (52.5219, 13.4132);
const _Spot _ushuaia = (-54.8, -68.3);

/// A flight past one memory for each of [spots], newest first and a step apart.
/// Null has no known place.
TunnelRoute? _route(List<_Spot?> spots) => _trails([
  for (final spot in spots) [?spot],
]);

/// The same past memories that were at more than one place each.
TunnelRoute? _trails(List<List<_Spot>> trails, {double aspect = 1}) {
  final moments = [
    for (final (i, trail) in trails.indexed)
      TunnelPlacedMoment(
        moment: TunnelMoment(
          id: '$i',
          at: DateTime(2026, 12).subtract(Duration(days: i)),
          title: 'Memory $i',
          cue: '',
          weight: 1,
          places: [
            for (final (latitude, longitude) in trail)
              Geolocation(
                createdAt: DateTime(2026),
                latitude: latitude,
                longitude: longitude,
                geohashString: '',
              ),
          ],
        ),
        tau: i / 7,
        anchor: Offset.zero,
        color: Color(0xFF000000 + i),
      ),
  ];
  return TunnelRoute.through(
    moments,
    TunnelTrack.through(moments),
    aspect: aspect,
  );
}

Offset _pointOf(_Spot spot) => worldPoint(spot.$1, spot.$2);

/// Whether a map of this [aspect] has [at] on it at [view].
bool _shows(TunnelMapView view, Offset at, {double aspect = 1}) =>
    Rect.fromCenter(
      center: view.centre,
      width: view.span * math.max(1, aspect),
      height: view.span * math.max(1, 1 / aspect),
    ).contains(at);

double _kilometres(_Spot spot, TunnelMapView view) =>
    view.span * 40075 * _cosine(spot.$1);

double _cosine(double latitude) {
  // How much a map of this kind stretches there, measured on the map itself.
  final up = worldPoint(latitude + 0.01, 0).dy;
  final down = worldPoint(latitude - 0.01, 0).dy;
  return 0.02 / 360 / (down - up);
}

void main() {
  test('there is none while no place is known', () {
    expect(_route([null, null]), isNull);
    expect(TunnelRoute.through(const [], null), isNull);
  });

  test('a memory the flight does not stop at is not on the map', () {
    final placed = [
      for (final mark in [TunnelMark.none, TunnelMark.quiet])
        TunnelPlacedMoment(
          moment: TunnelMoment(
            id: mark.name,
            at: DateTime(2026, 12),
            title: 'Memory',
            cue: '',
            weight: 1,
            mark: mark,
            places: [
              Geolocation(
                createdAt: DateTime(2026),
                latitude: mark == TunnelMark.quiet ? 10 : 20,
                longitude: 30,
                geohashString: '',
              ),
            ],
          ),
          tau: 0,
          anchor: Offset.zero,
          color: const Color(0xFF000000),
        ),
    ];
    final route = TunnelRoute.through(placed, TunnelTrack.through(placed))!;
    expect(route.stops.single.at, worldPoint(20, 30));
  });

  test('at rest the place of the memory is up close, in the middle', () {
    final route = _route([_cape, _hobart, _ushuaia])!;
    for (final (i, spot) in [_cape, _hobart].indexed) {
      final view = route.viewAt(i.toDouble(), 0);
      expect((view.centre - _pointOf(spot)).distance, lessThan(1e-9));
      expect(_kilometres(spot, view), closeTo(8, 0.1));
      expect(route.litAt(i.toDouble(), 0), {route.stops[i].at: 1.0});
    }
  });

  test('on the way it goes out until both places show, and in again', () {
    final route = _route([_cape, _hobart])!;
    final spans = [
      for (var i = 0; i <= 20; i++) route.viewAt(i / 20, 0).span,
    ];
    for (var i = 1; i <= 20; i++) {
      expect(
        spans[i],
        i <= 10 ? greaterThan(spans[i - 1]) : lessThan(spans[i - 1]),
      );
    }
    final halfway = route.viewAt(0.5, 0);
    expect(_shows(halfway, _pointOf(_cape)), isTrue);
    expect(_shows(halfway, _pointOf(_hobart)), isTrue);
    expect(halfway.span, greaterThan(8 * spans.first));
  });

  test('two places in one town are gone out and in for too', () {
    final route = _route([_brandenburgGate, _alexanderplatz])!;
    final rest = route.viewAt(0, 0);
    // They are 2.5 km apart.
    expect(_kilometres(_brandenburgGate, rest), closeTo(3, 0.1));
    expect(_shows(rest, _pointOf(_alexanderplatz)), isFalse);
    final halfway = route.viewAt(0.5, 0);
    expect(_shows(halfway, _pointOf(_brandenburgGate)), isTrue);
    expect(_shows(halfway, _pointOf(_alexanderplatz)), isTrue);
    expect(halfway.span, greaterThan(1.5 * rest.span));
  });

  test('two places around the corner show no less than a kilometre', () {
    final route = _route([_brandenburgGate, (52.5186, 13.3762)])!;
    expect(_kilometres(_brandenburgGate, route.viewAt(0, 0)), closeTo(1, 0.01));
  });

  test('memories of one place leave the map and its mark where they are', () {
    // The second is the same place, as exactly as a phone knows it.
    final route = _route([_cape, (-33.92004, 18.42003), _hobart])!;
    expect(route.stops[1].at, route.stops[0].at);
    final rest = route.viewAt(0, 0);
    for (final step in [0.25, 0.5, 0.75, 1.0]) {
      final view = route.viewAt(step, 0);
      expect(view.centre, offsetMoreOrLessEquals(rest.centre, epsilon: 1e-9));
      expect(view.span, closeTo(rest.span, 1e-7));
      expect(route.litAt(step, 0).values.single, closeTo(1, 1e-9));
    }
  });

  test('each of many memories at one place shows as much as the nearer of the '
      'others lets it', () {
    const near = (52.5243, 13.4105); // Hackescher Markt, by Alexanderplatz
    final route = _route([
      _brandenburgGate,
      for (var i = 0; i < 3; i++) _alexanderplatz,
      near,
      near,
    ])!;
    final [first, a, b, c, d, e] = [for (final it in route.stops) it.span];
    expect([b, c], [a, a]);
    expect(e, d);
    expect(first, greaterThan(2 * a));
  });

  test(
    'who stands still on the way asks for no place they may never reach',
    () {
      final route = _route([_brandenburgGate, null, _cape])!;
      expect(route.viewsAround(1, 0), [route.viewAt(1, 0)]);
      expect(route.viewsAround(1, 0.5).length, greaterThan(1));
    },
  );

  test('a memory without a place is passed between those around it, and '
      'nothing is marked for it', () {
    final route = _route([_cape, null, _hobart])!;
    expect(route.stops, hasLength(2));
    final view = route.viewAt(1, 0);
    expect(_shows(view, _pointOf(_cape)), isTrue);
    expect(_shows(view, _pointOf(_hobart)), isTrue);
    expect(route.litAt(1, 0), isEmpty);
    expect(route.litAt(2, 0).keys.single, route.stops[1].at);
  });

  test('before the first known place and after the last the map stays', () {
    final route = _route([null, null, _cape, null, null])!;
    for (final step in [-0.3, 0.0, 1.0, 2.0, 3.0, 4.4]) {
      expect(route.viewAt(step, 0), route.viewAt(2, 0));
    }
    expect(route.litAt(0, 0), isEmpty);
    expect(route.litAt(4, 0), isEmpty);
  });

  test('the way across the date line is the short one', () {
    const fiji = (-17.8, 178.0);
    const samoa = (-13.8, -172.1);
    final route = _route([fiji, samoa, fiji])!;
    expect(
      (route.stops[1].at - route.stops[0].at).dx,
      closeTo(9.9 / 360, 1e-9),
    );
    expect(route.stops[2].at, route.stops[0].at);
    expect(route.viewAt(0.5, 0).span, lessThan(0.2));
  });

  test('a fast flick shows the whole stretch and does not pump', () {
    final route = _route([
      for (var i = 0; i < 30; i++) ...[_cape, _ushuaia],
    ])!;
    final spans = [
      for (var i = 0; i <= 40; i++) route.viewAt(20 + i / 8, 30).span,
    ];
    final least = spans.reduce((a, b) => a < b ? a : b);
    final most = spans.reduce((a, b) => a > b ? a : b);
    expect(most / least, lessThan(1.05));
    expect(least, greaterThan(5 * route.viewAt(20, 0).span));
    // No place lights up as it is rushed past.
    expect(route.litAt(20, 30), isEmpty);
  });

  test('the next place is asked for from the start of the way', () {
    final route = _route([_brandenburgGate, _alexanderplatz])!;
    expect(route.viewsAround(0, 0), [route.viewAt(0, 0)]);
    final views = route.viewsAround(0.1, 3);
    // They are in one town, so what is in view on the way counts too.
    expect(views, contains(route.viewAt(0.1, 3)));
    expect(views, contains(route.viewAt(0, 0)));
    expect(
      views.any(
        (it) =>
            it.span == route.stops[1].span &&
            _shows(it, _pointOf(_alexanderplatz)),
      ),
      isTrue,
    );
  });

  test('a long flick asks for what it shows, not for what it passes', () {
    final route = _route([_brandenburgGate, _alexanderplatz])!;
    expect(route.viewsAround(0.4, 12), [route.viewAt(0.4, 12)]);
  });

  test('a long way asks for some of its scales while it rushes through them, '
      'and for what is in view when it slows down', () {
    final route = _route([_brandenburgGate, _cape])!;
    final views = route.viewsAround(0.4, 1.5);
    expect(views, isNot(contains(route.viewAt(0.4, 1.5))));
    expect(views.first, route.wayAt(0).view);
    expect(views.last, route.wayAt(1).view);
    expect(views.length, lessThan(16));
    // The same ones all the way, so none is asked for in vain.
    expect(route.viewsAround(0.7, 1.5), views);
    for (var i = 1; i < views.length; i++) {
      final scales = (math.log(views[i].span / views[i - 1].span) / math.ln2)
          .abs();
      expect(scales, lessThan(3.5));
    }
    expect(
      route.viewsAround(0.9, 0.3),
      contains(route.viewAt(0.9, 0.3)),
    );
  });

  test('the way is as even to the eye across an ocean as across a town', () {
    for (final (from, to) in [
      (_brandenburgGate, _alexanderplatz),
      (_brandenburgGate, _cape),
    ]) {
      final route = _route([from, to])!;
      final steps = <double>[];
      var before = route.wayAt(0).view;
      for (var i = 1; i <= 100; i++) {
        final view = route.wayAt(i / 100).view;
        // What moves on the screen, by zooming and by moving on.
        final zoomed = math.log(view.span / before.span).abs();
        final moved = (view.centre - before.centre).distance / view.span;
        steps.add(zoomed + moved);
        before = view;
      }
      final most = steps.reduce(math.max);
      final mean = steps.reduce((a, b) => a + b) / steps.length;
      expect(most, lessThan(2.5 * mean));
    }
  });

  test('the traveller is in view all the way, ahead of them more than behind, '
      'and in the middle where they rest', () {
    for (final to in [_alexanderplatz, _cape, _hobart]) {
      final route = _route([_brandenburgGate, to])!;
      var before = -1.0;
      for (var i = 0; i < 100; i++) {
        final (:view, :at, :share, long: _) = route.wayAt(i / 100);
        expect(_shows(view, at), isTrue, reason: '$i to $to');
        expect(share, greaterThan(before));
        before = share;
      }
      for (final index in [0.0, 1.0]) {
        final (:view, :at, share: _, long: _) = route.wayAt(index);
        expect((view.centre - at).distance / view.span, lessThan(1e-6));
      }
      final (:view, :at, share: _, long: _) = route.wayAt(0.25);
      final ahead = route.stops[1].at - at;
      final lead = view.centre - at;
      expect(ahead.dx * lead.dx + ahead.dy * lead.dy, greaterThan(0));
    }
  });

  test('the map never jumps, at any place and pace', () {
    final route = _route([
      _cape, _cape, null, _hobart, _ushuaia, null, null, _cape, _hobart, //
    ])!;
    for (final pace in [0.0, 1.5, 4.0, 20.0]) {
      var before = route.viewAt(-0.5, pace);
      for (var step = -0.5; step < 9; step += 0.002) {
        final view = route.viewAt(step, pace);
        expect(view.span, inInclusiveRange(0, 0.9));
        expect((view.centre - before.centre).distance, lessThan(0.01));
        expect((view.span - before.span).abs(), lessThan(0.02));
        before = view;
      }
    }
  });

  group('a memory that was at several places', () {
    const walk = [
      _brandenburgGate,
      (52.5096, 13.3759), // Potsdamer Platz
      _alexanderplatz,
    ];

    test('has all of them on the map at rest, in order, and no more room than '
        'they need', () {
      // As a phone and a desktop have it, and one that is upright.
      for (final aspect in [2.85, 1.18, 1.0, 0.4]) {
        final route = _trails([walk], aspect: aspect)!;
        final stop = route.stops.single;
        expect(stop.trail, walk.map(_pointOf));
        expect(stop.at, stop.trail.first);
        final view = route.viewAt(0, 0);
        for (final at in stop.trail) {
          expect(_shows(view, at, aspect: aspect), isTrue);
        }
        final needed = Rect.fromPoints(
          _pointOf(walk[1]),
          _pointOf(walk[2]),
        ).expandToInclude(_pointOf(walk[0]) & Size.zero);
        final width = view.span * math.max(1, aspect);
        final height = view.span * math.max(1, 1 / aspect);
        expect(
          math.max(needed.width / width, needed.height / height),
          closeTo(1 / 1.5, 1e-6),
        );
      }
    });

    test('shows them however far they are apart', () {
      final route = _trails([
        [_brandenburgGate, _cape],
      ])!;
      final view = route.viewAt(0, 0);
      expect(_shows(view, _pointOf(_brandenburgGate)), isTrue);
      expect(_shows(view, _pointOf(_cape)), isTrue);
    });

    test('has a place it stayed at once, and one it came back to twice', () {
      final route = _trails([
        [
          _brandenburgGate,
          (52.51632, 13.37772),
          _alexanderplatz,
          _brandenburgGate,
        ],
      ])!;
      final [first, second, third] = route.stops.single.trail;
      expect(second, _pointOf(_alexanderplatz));
      expect(third, first);
    });

    test('goes the short way across the date line', () {
      final [fiji, samoa] = _trails([
        [(-17.8, 178), (-13.8, -172.1)],
      ])!.stops.single.trail;
      expect((samoa - fiji).dx, closeTo(9.9 / 360, 1e-9));
    });

    test('is flown to and from without a jump, with the traveller in view', () {
      for (final aspect in [2.85, 1.0]) {
        for (final trails in [
          [
            walk,
            [_cape],
          ],
          [
            walk,
            [_alexanderplatz],
          ],
          [
            walk,
            [_brandenburgGate],
          ],
          // From about the same place, but one of them went much further.
          [
            [_brandenburgGate],
            [_brandenburgGate, _cape],
          ],
          [
            [_brandenburgGate, _cape],
            [(52.5186, 13.3762)],
          ],
          [
            [_brandenburgGate, _hobart],
            [_alexanderplatz, _ushuaia],
          ],
          [
            [_hobart, _cape],
            walk,
          ],
          [
            walk.reversed.toList(),
            [walk[1], _brandenburgGate],
          ],
        ]) {
          final route = _trails(trails, aspect: aspect)!;
          var before = route.wayAt(0).view;
          for (var i = 0; i <= 1000; i++) {
            final (:view, :at, share: _, long: _) = route.wayAt(i / 1000);
            expect(
              _shows(view, at, aspect: aspect),
              isTrue,
              reason: '$i of $trails at $aspect',
            );
            final moved = (view.centre - before.centre).distance / view.span;
            expect(moved, lessThan(0.1), reason: '$i of $trails at $aspect');
            before = view;
          }
          expect(before.centre, route.stops.last.centre);
          expect(before.span, closeTo(route.stops.last.span, 1e-9));
        }
      }
    });

    test('has none of them lit in fast travel, nor a memory away', () {
      final route = _trails([
        walk,
        <_Spot>[],
        [_cape],
      ])!;
      final stop = route.stops.first;
      expect(TunnelRoute.lightOf(stop, 0, 0), 1);
      expect(TunnelRoute.lightOf(stop, 0, 5), 0);
      expect(TunnelRoute.lightOf(stop, 1, 0), 0);
    });
  });
}
