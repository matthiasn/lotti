import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_ride.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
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
  TunnelCheckIn? checkIn,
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
    checkIn: checkIn,
  ),
  tau: z,
  anchor: Offset.zero,
  color: const Color(0xFFFFFFFF),
);

/// One that is kept quiet, and shown all the same.
TunnelPlacedMoment _shown(double tau) => TunnelPlacedMoment(
  moment: TunnelMoment(
    id: 'shown',
    at: DateTime(2026, 8),
    title: '',
    cue: '',
    weight: 3,
    mark: TunnelMark.quiet,
    showsQuiet: true,
  ),
  tau: tau,
  anchor: Offset.zero,
  color: const Color(0xFFFFFFFF),
);

const _checkIn = TunnelCheckIn(
  kind: TunnelCheckInKind.goal,
  name: 'Ice journal',
  path: '/goals/details/coach/entries/said',
  summary: 'The choir stayed on.',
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

    test('is a check-in only where there is no event', () {
      final said = _memory('said', 10, weight: 5, checkIn: _checkIn);
      expect(land([said, _memory('event', 11.5, weight: 0.1)]), 'event');
      expect(land([said]), 'said');
    });

    test('is never a quiet memory', () {
      final quiet = _memory('quiet', 10, weight: 5, mark: TunnelMark.quiet);
      expect(land([quiet]), isNull);
      expect(land([quiet, _memory('other', 12)]), 'other');
      // Nor while it is shown again.
      expect(land([_shown(10)]), isNull);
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

    test('never are a quiet memory that shows again', () {
      final quiet = _memory('quiet', 20, mark: TunnelMark.quiet);
      final shown = _shown(20);
      expect(quiet.isPoint, isTrue);
      expect(shown.isPoint, isFalse);
      expect(
        [
          for (final it in tunnelRideStops(
            [_memory('other', 10), shown],
            _depths,
            limit: _limit,
          ))
            it.moment.id,
        ],
        ['other'],
      );
    });

    test('are as many in a year, however many years are behind it', () {
      final years = TunnelDepths(List.filled(520, 1));
      final memories = [
        for (var week = 1.0; week < 52; week += 2) _memory('m$week', week),
      ];
      List<String> stops(TunnelDepths depths) => [
        for (final it in tunnelRideStops(
          memories,
          depths,
          limit: _limit,
          weeks: 52,
        ))
          it.moment.id,
      ];
      expect(stops(years), stops(_depths));
    });

    test('never are a check-in, whatever it says', () {
      expect(
        stops([
          _memory('event', 5),
          _memory('said', 20, checkIn: _checkIn, mark: TunnelMark.mattered),
        ]),
        ['event'],
      );
    });

    test('hold the oldest and one of each stretch, however weak', () {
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

    test('hold every memory the owner said mattered, before the stronger', () {
      final chosen = stops([
        for (var i = 0; i < 40; i++) _memory('m$i', i * 1.25, weight: 3),
        for (final z in [2.6, 5.4, 8.1])
          _memory('mattered$z', z, mark: TunnelMark.mattered, weight: 0.2),
      ]);
      expect(
        chosen,
        containsAll(['mattered2.6', 'mattered5.4', 'mattered8.1']),
      );
    });

    test('are never one without room for a card', () {
      final crowded = TunnelPlacedMoment(
        moment: _memory('crowded', 10, weight: 5).moment,
        tau: 10,
        anchor: Offset.zero,
        color: const Color(0xFFFFFFFF),
        isCrowded: true,
      );
      expect(stops([crowded, _memory('card', 12, weight: 0.2)]), ['card']);
    });

    test('are at most eight', () {
      expect(tunnelMaxRideStops, 8);
      expect(
        stops([for (var i = 0; i < 40; i++) _memory('m$i', i * 1.25)]),
        hasLength(tunnelMaxRideStops),
      );
    });
  });

  group('TunnelRide', () {
    const stops = [3.0, 10.0, 24.0, 38.7];

    /// The top speed and the hardest start or brake of [ride].
    ({double speed, double push}) hurry(TunnelRide ride) {
      const frame = 1 / 60;
      var speed = 0.0;
      var push = 0.0;
      var last = 0.0;
      for (var t = frame; t <= ride.seconds; t += frame) {
        final now = (ride.depthAt(t) - ride.depthAt(t - frame)).abs() / frame;
        if (now > speed) speed = now;
        final change = (now - last).abs() / frame;
        if (change > push) push = change;
        last = now;
      }
      return (speed: speed, push: push);
    }

    test('passes every stop slowly and ends on the oldest', () {
      for (final calm in [false, true]) {
        final ride = TunnelRide.throughYear(from: 0, stops: stops, calm: calm);
        const frame = 1 / 60;
        final slowAt = <double, double>{for (final stop in stops) stop: 0};
        var before = ride.depthAt(0);
        expect(before, 0);
        for (var t = frame; t <= ride.seconds; t += frame) {
          final z = ride.depthAt(t);
          final speed = (z - before).abs() / frame;
          for (final stop in stops) {
            if ((z - stop).abs() < 0.2 && speed < 0.5) {
              slowAt[stop] = slowAt[stop]! + frame;
            }
          }
          before = z;
        }
        expect(ride.depthAt(ride.seconds), 38.7);
        expect(ride.depthAt(ride.seconds + 5), 38.7);
        // Long enough to look at a photo and read the words, longest on the
        // oldest.
        expect(slowAt.values, everyElement(greaterThan(2.4)));
        expect(slowAt[38.7], greaterThan(3.5));
      }
    });

    test('never hurries, however far apart the stops are', () {
      // Regression: the way home went at 16, and each start and stop was a
      // jolt.
      for (final apart in [2.0, 5.0, 15.0, 40.0]) {
        final far = [for (var i = 1; i <= 8; i++) i * apart];
        final ride = hurry(TunnelRide.throughYear(from: 0, stops: far));
        expect(ride.speed, lessThan(4.3));
        expect(ride.push, lessThan(4));
        final calm = hurry(
          TunnelRide.throughYear(from: 0, stops: far, calm: true),
        );
        expect(calm.speed, lessThan(ride.speed));
        expect(calm.push, lessThan(4));
      }
    });

    test('never goes back over where it sets off', () {
      // What is before that is the year after.
      final ride = TunnelRide.throughYear(from: 24, stops: [24.05, 38]);
      for (var t = 0.0; t <= ride.seconds; t += 1 / 60) {
        expect(ride.depthAt(t), greaterThanOrEqualTo(24));
      }
      expect(ride.depthAt(ride.seconds), 38);
    });

    test('a full year takes about three quarters of a minute, calm rather '
        'longer', () {
      final full = [for (var i = 1; i <= 8; i++) i * 4.8];
      final ride = TunnelRide.throughYear(from: 0, stops: full);
      expect(ride.seconds, inInclusiveRange(40, 50));
      final calm = TunnelRide.throughYear(from: 0, stops: full, calm: true);
      expect(calm.seconds, inInclusiveRange(ride.seconds + 5, 65));
    });
  });
}
