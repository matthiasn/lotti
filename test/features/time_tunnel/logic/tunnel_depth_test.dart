import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

TunnelWeek _week(double weight, [double? unmarked]) => TunnelWeek(
  weight: weight,
  unmarkedWeight: unmarked ?? weight,
  goalLevel: 0.5,
  goalValue: null,
);

/// Week weights in hundredths, across the whole range a week can take.
final glados.Generator<List<int>> _anyWeights = glados.any
    .listWithLengthInRange(
      1,
      60,
      glados.any.intInRange(18, 361),
    );

void main() {
  test('tunnelSmoothStep eases from 0 to 1 and clamps outside', () {
    expect(tunnelSmoothStep(-3), 0);
    expect(tunnelSmoothStep(0), 0);
    expect(tunnelSmoothStep(0.5), 0.5);
    expect(tunnelSmoothStep(0.25), closeTo(0.15625, 1e-12));
    expect(tunnelSmoothStep(1), 1);
    expect(tunnelSmoothStep(9), 1);
  });

  test('a mark ranks before all else, and a photo before words', () {
    TunnelMoment moment(
      double weight, {
      TunnelMark? mark,
      String? photo,
      double glow = tunnelUnratedGlow,
      double edge = 0,
    }) => TunnelMoment(
      id: 'm',
      at: DateTime(2026),
      title: 'm',
      cue: '',
      weight: weight,
      photoPath: photo,
      glow: glow,
      edge: edge,
      mark: mark ?? TunnelMark.none,
    );
    expect(tunnelMomentRank(moment(0.5)), 0.5);
    // Loved, it comes before one with a photo; disliked, after its equals.
    expect(
      tunnelMomentRank(moment(0.5, glow: 1)),
      greaterThan(tunnelMomentRank(moment(0.5, photo: '/a.jpg'))),
    );
    expect(tunnelMomentRank(moment(0.5, glow: 0.6)), lessThan(0.5));
    expect(tunnelMomentRank(moment(0.5, edge: 0.1)), greaterThan(0.5));
    expect(
      tunnelMomentRank(moment(0.5, photo: '/a.jpg')),
      greaterThan(tunnelMomentRank(moment(0.7))),
    );
    // The least with a mark comes before the most without.
    expect(
      tunnelMomentRank(moment(0.2, glow: 0.5, mark: TunnelMark.mattered)),
      greaterThan(
        tunnelMomentRank(moment(1, glow: 1, edge: 0.19, photo: '/a.jpg')),
      ),
    );
    // Being kept quiet changes nothing in the order.
    expect(tunnelMomentRank(moment(0.5, mark: TunnelMark.quiet)), 0.5);
  });

  test('a week weighs its moments, a trip bonus, and never above the cap', () {
    expect(tunnelWeekWeight(momentWeights: [], tripUnderWay: false), 0.18);
    // The heaviest in full, each further one half as much as the one before,
    // in whatever order they come.
    for (final weights in [
      [1.0, 0.6, 0.2],
      [0.2, 1.0, 0.6],
    ]) {
      expect(
        tunnelWeekWeight(momentWeights: weights, tripUnderWay: false),
        closeTo(0.18 + 1 + 0.3 + 0.05, 1e-12),
      );
    }
    expect(
      tunnelWeekWeight(momentWeights: [0.5], tripUnderWay: true),
      closeTo(0.93, 1e-12),
    );
    // Marks are not halved.
    expect(
      tunnelWeekWeight(
        momentWeights: [0.5, 0.5],
        tripUnderWay: false,
        matteredCount: 2,
      ),
      closeTo(0.18 + 0.75 + 2.4, 1e-12),
    );
    expect(
      tunnelWeekWeight(
        momentWeights: [1, 1, 1],
        tripUnderWay: true,
        matteredCount: 2,
      ),
      3.6,
    );
  });

  group('tunnelWeekDepths', () {
    test('calendar time gives every week the same depth', () {
      expect(
        tunnelWeekDepths([_week(0.18), _week(3.6)], TunnelTimeMode.calendar),
        [0.75, 0.75],
      );
    });

    test('memory time shares the same total by weight', () {
      final depths = tunnelWeekDepths([
        _week(1),
        _week(3),
      ], TunnelTimeMode.memory);
      expect(depths[0], closeTo(0.375, 1e-12));
      expect(depths[1], closeTo(1.125, 1e-12));
    });

    test('a mark stretches its own week and leaves the others alone', () {
      final plain = tunnelWeekDepths([
        _week(1),
        _week(3),
      ], TunnelTimeMode.memory);
      final marked = tunnelWeekDepths([
        _week(2.2, 1),
        _week(3),
      ], TunnelTimeMode.memory);
      expect(marked[1], plain[1]);
      expect(marked[0], closeTo(plain[0] * 2.2, 1e-12));
    });

    test('weightless weeks fall back to calendar depth', () {
      expect(tunnelWeekDepths([_week(0), _week(0)], TunnelTimeMode.memory), [
        0.75,
        0.75,
      ]);
    });
  });

  group('TunnelDepths', () {
    final depths = TunnelDepths([0.5, 1.5, 1]);

    test('boundaries accumulate the week depths', () {
      expect(depths.boundaries, [0, 0.5, 2, 3]);
      expect(depths.weekCount, 3);
      expect(depths.total, 3);
    });

    test('zOf interpolates inside a week and clamps to the year', () {
      expect(depths.zOf(0), 0);
      expect(depths.zOf(0.5), 0.25);
      expect(depths.zOf(1.5), 1.25);
      expect(depths.zOf(3), 3);
      expect(depths.zOf(-2), 0);
      expect(depths.zOf(99), 3);
    });

    test('tauOf inverts zOf and clamps to the year', () {
      expect(depths.tauOf(0.25), 0.5);
      expect(depths.tauOf(1.25), 1.5);
      expect(depths.tauOf(2.5), 2.5);
      expect(depths.tauOf(-1), 0);
      expect(depths.tauOf(99), 3);
    });

    test('a week with no depth maps back to its start', () {
      final flat = TunnelDepths([0, 0, 1]);
      expect(flat.tauOf(0), 0);
      expect(flat.zOf(1.5), 0);
    });

    test('an empty year has no depth', () {
      final empty = TunnelDepths([]);
      expect(empty.total, 0);
      expect(empty.zOf(4), 0);
      expect(empty.tauOf(4), 0);
    });

    test('toward moves each boundary a share of the way', () {
      final target = TunnelDepths([1.5, 1.5, 1]);
      final half = depths.toward(target, 0.5);
      expect(half.boundaries, [0, 1, 2.5, 3.5]);
      // A step factor above 1 never overshoots.
      expect(depths.toward(target, 7).boundaries, target.boundaries);
    });

    test('toward returns the target itself once it has arrived', () {
      final target = TunnelDepths([0.5, 1.5, 1.00001]);
      expect(depths.toward(target, 0.5), same(target));
      // A shorter year cannot be eased into.
      final shorter = TunnelDepths([1, 1]);
      expect(depths.toward(shorter, 0.5), same(shorter));
    });

    test('toward puts an older year behind without a jump', () {
      final longer = TunnelDepths([1.5, 1.5, 1, 3, 2]);
      final next = depths.toward(longer, 0.5);
      expect(next.weekCount, 5);
      for (var i = 0; i <= 3; i++) {
        expect(
          next.boundaries[i],
          closeTo((depths.boundaries[i] + longer.boundaries[i]) / 2, 1e-9),
        );
      }
      // What was not there before is as deep as it will be, from the start.
      expect(next.boundaries[4] - next.boundaries[3], closeTo(3, 1e-9));
      expect(next.boundaries[5] - next.boundaries[4], closeTo(2, 1e-9));
    });
  });

  group('properties', () {
    glados.Glados2(
      _anyWeights,
      glados.any.intInRange(0, 1001),
      glados.ExploreConfig(numRuns: 200),
    ).test('z and tau are inverses in memory time', (weights, step) {
      final weeks = [for (final w in weights) _week(w / 100)];
      final depths = TunnelDepths(
        tunnelWeekDepths(weeks, TunnelTimeMode.memory),
      );
      final tau = weeks.length * step / 1000;
      expect(depths.tauOf(depths.zOf(tau)), closeTo(tau, 1e-9));
      final z = depths.total * step / 1000;
      expect(depths.zOf(depths.tauOf(z)), closeTo(z, 1e-9));
    }, tags: 'glados');

    glados.Glados(
      _anyWeights,
      glados.ExploreConfig(numRuns: 200),
    ).test('depth never decreases going back in time', (weights) {
      final weeks = [for (final w in weights) _week(w / 100)];
      for (final mode in TunnelTimeMode.values) {
        final depths = TunnelDepths(tunnelWeekDepths(weeks, mode));
        var previous = depths.zOf(0);
        for (var i = 1; i <= weeks.length * 4; i++) {
          final z = depths.zOf(i / 4);
          expect(z, greaterThanOrEqualTo(previous));
          previous = z;
        }
        for (var i = 1; i < depths.boundaries.length; i++) {
          expect(depths.boundaries[i], greaterThan(depths.boundaries[i - 1]));
        }
      }
    }, tags: 'glados');

    glados.Glados(
      _anyWeights,
      glados.ExploreConfig(numRuns: 200),
    ).test('with no marks both modes span the same total depth', (weights) {
      final weeks = [for (final w in weights) _week(w / 100)];
      final memory = TunnelDepths(
        tunnelWeekDepths(weeks, TunnelTimeMode.memory),
      );
      final calendar = TunnelDepths(
        tunnelWeekDepths(weeks, TunnelTimeMode.calendar),
      );
      expect(memory.total, closeTo(calendar.total, 1e-9));
      expect(calendar.total, closeTo(weeks.length * 0.75, 1e-9));
    }, tags: 'glados');

    glados.Glados2(
      _anyWeights,
      glados.any.intInRange(0, 1000),
      glados.ExploreConfig(numRuns: 200),
    ).test('a mark makes memory time longer by what it adds', (weights, pick) {
      final plain = [for (final w in weights) _week(w / 100)];
      final index = pick % plain.length;
      final marked = [
        for (var i = 0; i < plain.length; i++)
          if (i == index)
            _week(plain[i].weight + tunnelMatteredBonus, plain[i].weight)
          else
            plain[i],
      ];
      final before = tunnelWeekDepths(plain, TunnelTimeMode.memory);
      final after = tunnelWeekDepths(marked, TunnelTimeMode.memory);
      for (var i = 0; i < plain.length; i++) {
        if (i == index) {
          expect(after[i], greaterThan(before[i]));
        } else {
          expect(after[i], closeTo(before[i], 1e-12));
        }
      }
    }, tags: 'glados');
  });
}
