import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_ride.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// A year of 52 weeks, each one deep, so weeks back and depth are the same.
final TunnelDepths _depths = TunnelDepths(List.filled(52, 1));
const double _limit = 51.7;

TunnelPlacedMoment _memory(
  String id,
  double z, {
  double weight = 0.5,
  String? photo,
  TunnelMark mark = TunnelMark.none,
  bool isSummary = false,
}) => TunnelPlacedMoment(
  moment: TunnelMoment(
    id: id,
    at: DateTime(2026, 12, 22).subtract(Duration(hours: (z * 168).round())),
    title: id,
    cue: '',
    weight: weight,
    photoPath: photo,
    mark: mark,
    isSummary: isSummary,
  ),
  tau: z,
  anchor: Offset.zero,
  color: const Color(0xFFFFFFFF),
);

void main() {
  group('tunnelLanding', () {
    String? land(
      List<TunnelPlacedMoment> moments, {
      double from = 0,
      double to = 10,
    }) => tunnelLanding(
      moments,
      _depths,
      from: from,
      to: to,
      limit: _limit,
    )?.moment.id;

    test('is the strongest memory near where travel would stop', () {
      expect(
        land([
          _memory('weak', 10),
          _memory('strong', 11.5, weight: 1),
          _memory('far', 14, weight: 5),
        ]),
        'strong',
      );
      // Of two alike, the one that bends the travel least.
      expect(land([_memory('near', 10.5), _memory('further', 8)]), 'near');
      expect(land([_memory('far', 14)]), isNull);
      expect(land(const []), isNull);
    });

    test('is a finished project only where there is no event', () {
      final project = _memory('project', 10, isSummary: true, weight: 5);
      expect(land([project, _memory('event', 12.5, weight: 0.2)]), 'event');
      expect(land([project]), 'project');
    });

    test('is never a quiet memory', () {
      final quiet = _memory('quiet', 10, weight: 5, mark: TunnelMark.quiet);
      expect(land([quiet]), isNull);
      expect(land([quiet, _memory('other', 12)]), 'other');
    });

    test('is never behind the traveller, nor right in front of them', () {
      final moments = [_memory('here', 20.1), _memory('behind', 19)];
      expect(land(moments, from: 20, to: 21), isNull);
      expect(land(moments, from: 20, to: 18.8), 'behind');
      // Standing still, either side will do.
      expect(land([_memory('behind', 19)], from: 20, to: 20), 'behind');
    });

    test('can be a memory beyond the last place the camera reaches', () {
      expect(land([_memory('oldest', 51.9)], from: 40, to: _limit), 'oldest');
    });
  });

  group('tunnelRideStops', () {
    List<String> stops(List<TunnelPlacedMoment> moments) => [
      for (final stop in tunnelRideStops(moments, _depths, limit: _limit))
        stop.moment.id,
    ];

    test('are the strongest memories, newest first, with room between', () {
      expect(
        stops([
          _memory('b', 20, weight: 1),
          _memory('close', 19.5),
          _memory('a', 3),
        ]),
        ['a', 'b'],
      );
      expect(stops(const []), isEmpty);
    });

    test('never are a finished project or a quiet memory', () {
      expect(
        stops([
          _memory('project', 5, isSummary: true, weight: 5),
          _memory('quiet', 10, weight: 5, mark: TunnelMark.quiet),
          _memory('event', 15, weight: 0.2),
        ]),
        ['event'],
      );
    });

    test('hold the oldest and one of each quarter, however weak', () {
      final moments = [
        // Sixteen strong memories in the newest quarter alone.
        for (var i = 0; i < 16; i++) _memory('new$i', 0.2 + i * 0.8, weight: 1),
        _memory('spring', 20, weight: 0.2),
        _memory('winter', 30, weight: 0.2),
        _memory('older', 45, weight: 0.3),
        _memory('oldest', 50, weight: 0.2),
      ];
      final chosen = stops(moments);
      expect(chosen, hasLength(lessThanOrEqualTo(tunnelMaxRideStops)));
      expect(chosen, containsAll(['spring', 'winter', 'oldest']));
      expect(chosen.last, 'oldest');
    });

    test('are at most twelve', () {
      expect(
        stops([for (var i = 0; i < 40; i++) _memory('m$i', i * 1.25)]),
        hasLength(tunnelMaxRideStops),
      );
    });
  });

  group('TunnelRide', () {
    const stops = [3.0, 10.0, 24.0, 38.7];

    test('passes every stop slowly and ends at now', () {
      for (final calm in [false, true]) {
        final ride = TunnelRide.throughYear(from: 0, stops: stops, calm: calm);
        const frame = 1 / 60;
        final slowAt = <double, double>{for (final stop in stops) stop: 0};
        var before = ride.depthAt(0);
        expect(before, 0);
        for (var t = frame; t <= ride.seconds; t += frame) {
          final z = ride.depthAt(t);
          final speed = (z - before).abs() / frame;
          // No jump anywhere: a calm ride never even hurries.
          expect(speed, lessThan(calm ? 9 : 25));
          for (final stop in stops) {
            if ((z - stop).abs() < 0.2 && speed < 0.5) {
              slowAt[stop] = slowAt[stop]! + frame;
            }
          }
          before = z;
        }
        expect(ride.depthAt(ride.seconds), 0);
        expect(ride.depthAt(ride.seconds + 5), 0);
        // Long enough to read a title, longest on the oldest.
        expect(slowAt.values, everyElement(greaterThan(1)));
        expect(slowAt[38.7], greaterThan(2));
      }
    });

    test('a full year takes about half a minute, calm rather longer', () {
      final full = [for (var i = 0; i < 12; i++) 2 + i * 3.3];
      final ride = TunnelRide.throughYear(from: 0, stops: full);
      expect(ride.seconds, inInclusiveRange(24, 34));
      final calm = TunnelRide.throughYear(from: 0, stops: full, calm: true);
      expect(calm.seconds, inInclusiveRange(ride.seconds + 5, 60));
    });

    test('home goes straight back to now from anywhere', () {
      final ride = TunnelRide.home(from: 30);
      expect(ride.depthAt(0), 30);
      expect(ride.depthAt(ride.seconds / 2), closeTo(15, 1e-9));
      expect(ride.depthAt(ride.seconds), 0);
      expect(ride.seconds, lessThan(4));
      expect(
        TunnelRide.home(from: 30, calm: true).seconds,
        greaterThan(ride.seconds),
      );
    });
  });
}
