import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_track.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// Twenty-four memories, and what the prototype of the design computes for them.
const List<double> _weeks = [
  0.2, 0.6, 1.1, 1.4, 2, 2.2, 5, 5.5, 6, 12, 12.3, 13, //
  20, 34, 35, 35.2, 35.4, 36, 40, 44, 45, 46, 50, 51.5,
];
const List<double> _ranks = [
  0, 0.5, 0.9, 0, 0.4, 1, 0.3, 0, 0.7, 0.9, 0.2, 0.6, //
  1, 0.5, 0, 0.8, 0.3, 0.9, 0.4, 0.6, 1, 0.1, 0.7, 0.95,
];
const List<double> _steps = [
  0, 1, 2, 3, 4, 5, 6.126, 7.126, 8.126, 9.476, 10.476, 11.476, //
  12.896, 14.596, 15.596, 16.596, 17.596, 18.596, 19.806, 21.016, 22.016, //
  23.016, 24.226, 25.261,
];
const List<int> _levels = [
  0, 1, 2, 0, 0, 7, 1, 0, 0, 2, 0, 1, //
  3, 1, 0, 1, 0, 2, 0, 1, 4, 0, 0, 3,
];

TunnelTrackMemory _memory(double tau, double rank, {bool isNow = false}) =>
    (id: '$tau', tau: tau, rank: rank, isNow: isNow);

final _track = TunnelTrack([
  for (final (i, tau) in _weeks.indexed) _memory(tau, _ranks[i]),
]);

/// 0.75 deep each.
final _depths = TunnelDepths(List.filled(52, 0.75));

/// A made-up life of [count] memories, bunched and spread, strong and weak.
TunnelTrack _life(int count, {int seed = 3}) {
  final random = math.Random(seed);
  var tau = 0.0;
  return TunnelTrack([
    for (var i = 0; i < count; i++)
      _memory(
        tau += random.nextDouble() * random.nextDouble() * 4,
        random.nextDouble(),
      ),
  ]);
}

TunnelPlacedMoment _placed(
  String id,
  DateTime at, {
  bool isSaid = false,
  bool isLight = false,
  bool isCrowded = false,
  bool isSummary = false,
  TunnelCurrentKind? kind,
  TunnelMark mark = TunnelMark.none,
}) => TunnelPlacedMoment(
  moment: TunnelMoment(
    id: id,
    at: at,
    title: id,
    cue: '',
    weight: 0.6,
    mark: mark,
    isLight: isLight,
    isSummary: isSummary,
    summaryKind: kind,
    checkIn: isSaid
        ? const TunnelCheckIn(kind: TunnelCheckInKind.day, name: '', path: '')
        : null,
  ),
  tau: DateTime(2026, 12, 22).difference(at).inHours / 168,
  anchor: Offset.zero,
  color: const Color(0xFFFFFFFF),
  isCrowded: isCrowded,
);

void main() {
  group('the reference of the design', () {
    test('one memory is one step, and quiet weeks a little more', () {
      for (final (i, it) in _track.steps.indexed) {
        expect(it.step, closeTo(_steps[i], 1e-9), reason: 'memory $i');
      }
      expect(_track.end, closeTo(25.261, 1e-9));
    });

    test('the strongest of every stretch have the higher levels', () {
      expect([for (final it in _track.steps) it.level], _levels);
    });

    test('the depth between two memories is smooth', () {
      for (final (step, depth) in [
        (0.5, 0.2958),
        (3.25, 1.1520),
        (8.5, 5.4450),
        (12.5, 13.1235),
        (20.1, 30.8007),
      ]) {
        expect(
          _track.depthAt(step, _depths),
          closeTo(depth, 1e-4),
          reason: 'step $step',
        );
      }
    });

    for (final (from, pixels, index, decay) in [
      (0.0, 200, 1, 1.923),
      (0.0, 600, 3, 1.923),
      (0.0, 1500, 8, 1.775),
      (0.0, 3000, 15, 1.738),
      (0.0, 6000, 22, 1.899),
      (10.0, -800, 5, 1.538),
      (10.0, -3000, 0, 2.885),
      (5.0, 60, 5, 6.0),
    ]) {
      test('a flick from $from at $pixels pixels a second lands', () {
        final landing = _track.landing(from, pixels / 104);
        expect(landing.at.id, _track.steps[index].id);
        expect(landing.decay, closeTo(decay, 1e-3));
      });
    }

    test('at eight memories a second the strongest come up close', () {
      expect(
        [for (var level = 0; level <= 7; level++) tunnelUpClose(level, 8)],
        [0, 0, closeTo(0.5, 1e-9), 1, 1, 1, 1, 1],
      );
      expect(tunnelUpClose(0, 0), 1);
    });
  });

  test('the depth never turns back, and is exact at every memory', () {
    final track = _life(400);
    final depths = TunnelDepths([
      // Some weeks hold nothing and have no depth at all.
      for (var i = 0; i < 420; i++)
        if (i % 5 == 0) 0 else 0.2 + (i % 7) * 0.4,
    ]);
    for (final it in track.steps) {
      expect(track.depthAt(it.step, depths), closeTo(depths.zOf(it.tau), 1e-9));
    }
    var last = 0.0;
    for (var step = -0.4; step < track.end + 0.4; step += 0.03) {
      final z = track.depthAt(step, depths);
      expect(z, greaterThanOrEqualTo(last - 1e-9), reason: 'step $step');
      last = z;
    }
    expect(last, lessThanOrEqualTo(depths.total));
  });

  test('the step at a depth is the way back', () {
    for (var step = 0.0; step < _track.end; step += 0.37) {
      expect(
        _track.stepAt(_track.depthAt(step, _depths), _depths),
        closeTo(step, 1e-6),
      );
    }
  });

  test('of two alike the newer one has the higher level', () {
    final track = TunnelTrack([for (var i = 0; i < 4; i++) _memory(i * .1, 1)]);
    expect([for (final it in track.steps) it.level], [7, 0, 1, 0]);
  });

  test('more than half of the way up close come at most three in a second', () {
    // A limit for people sensitive to flashing, so at every speed.
    for (final seed in [1, 2, 3]) {
      final track = _life(3000, seed: seed);
      for (var pace = 0.5; pace <= tunnelMaxPace; pace += 0.5) {
        final close = [
          for (final it in track.steps)
            if (tunnelUpClose(it.level, pace) > 0.5) it.step,
        ];
        for (var i = 3; i < close.length; i++) {
          expect(
            close[i] - close[i - 3],
            greaterThanOrEqualTo(pace),
            reason: 'at $pace memories a second',
          );
        }
      }
    }
  });

  group('a flick', () {
    test('goes at most twenty-four steps', () {
      final track = _life(200);
      final landing = track.landing(50, 1000);
      expect(landing.at.step, inInclusiveRange(70, 77));
    });

    test('beyond the first entry stays there', () {
      final landing = _track.landing(_track.end, 30);
      expect(landing.at.id, _track.steps.last.id);
      expect(landing.decay, 6);
    });

    test('goes to the nearest memory where none is near its target', () {
      // From one end of a pair far apart to the other.
      final track = TunnelTrack([_memory(1, 0), _memory(30, 0)]);
      expect(track.landing(0, 1).at.tau, 30);
    });

    test('never lands on how things are with someone now', () {
      final track = TunnelTrack([
        _memory(0, 5, isNow: true),
        for (var i = 1; i < 10; i++) _memory(i * 0.5, 0.1),
      ]);
      expect(track.landing(6, -30).at.tau, 0.5);
      expect(track.landing(1, -30).at.tau, 0.5);
      // Slowly it can be reached.
      expect(track.landing(0.3, -0.2).at.tau, 0);
      // Nothing newer is left, so not one that is older either.
      expect(track.landing(0, -10).at.tau, 0);
      expect(
        TunnelTrack([_memory(0, 5, isNow: true)]).landing(0, -30).at.tau,
        0,
      );
    });
  });

  test('knows its memories by place, by week and by id', () {
    expect(_track.nearestIndex(-3), 0);
    expect(_track.nearestIndex(99), 23);
    expect(_track.nearestIndex(5.5), 5);
    expect(_track.nearestIndex(5.6), 6);
    // Of two as near, the newer one.
    expect(_track.nearest(0.5).tau, 0.2);
    expect(_track.indexAtWeek(12), 9);
    expect(_track.indexAtWeek(12.1), 10);
    expect(_track['35.2']?.level, 1);
    expect(_track['none'], isNull);
  });

  test(
    'a flight to a memory takes longer the further it is, up to a limit',
    () {
      expect(tunnelFlightSeconds(1), closeTo(0.64, 1e-9));
      expect(tunnelFlightSeconds(-1), closeTo(0.64, 1e-9));
      expect(tunnelFlightSeconds(50), 1.7);
    },
  );

  group('the memories of a flight', () {
    final day = DateTime(2026, 6, 3);
    List<String> stops(
      List<TunnelPlacedMoment> placed, {
      bool isNarrowed = false,
    }) => [
      for (final it in TunnelTrack.through(
        tunnelFlightMoments(placed, isNarrowed: isNarrowed),
      ).steps)
        it.id,
    ];

    test('are also those there is no room for beside others', () {
      expect(
        stops([
          _placed('regatta', day.add(const Duration(hours: 9))),
          _placed('supper', day, isCrowded: true),
        ]),
        ['regatta', 'supper'],
      );
    });

    test('are not what is kept quiet, nor what stays a light', () {
      expect(
        stops([
          _placed('hushed', day, mark: TunnelMark.quiet),
          _placed('hard talk', day, isSaid: true, isLight: true),
          _placed('words', day, isSaid: true),
        ]),
        ['words'],
      );
    });

    test('are not the words of the day of an event, unless it is narrowed', () {
      final placed = [
        _placed('words', day.add(const Duration(hours: 20)), isSaid: true),
        _placed('regatta', day.add(const Duration(hours: 9))),
        _placed('before', day.subtract(const Duration(hours: 2)), isSaid: true),
      ];
      expect(stops(placed), ['regatta', 'before']);
      expect(stops(placed, isNarrowed: true), ['words', 'regatta', 'before']);
      // Both can still be opened.
      expect(
        tunnelFlightMoments(placed, isNarrowed: false).first.isPoint,
        isTrue,
      );
    });

    test(
      'count for what they weigh, but words and how things are now do not',
      () {
        final track = TunnelTrack.through([
          _placed(
            'pebble',
            DateTime(2026, 12, 22),
            isSummary: true,
            kind: TunnelCurrentKind.person,
          ),
          _placed('regatta', day),
          _placed('rebuild', day, isSummary: true),
          _placed('words', day, isSaid: true),
        ]);
        expect([for (final it in track.steps) it.rank], [0, 0.6, 0.6, 0]);
        expect(
          [for (final it in track.steps) it.isNow],
          [
            isTrue,
            isFalse,
            isFalse,
            isFalse,
          ],
        );
      },
    );
  });
}
