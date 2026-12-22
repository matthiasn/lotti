import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

import '../test_utils.dart';

const _white = Color(0xFFFFFFFF);

TunnelWeek _week(double level, [double? value]) => TunnelWeek(
  weight: 1,
  unmarkedWeight: 1,
  goalLevel: level,
  goalValue: value,
);

TunnelScene _scene(List<TunnelWeek> weeks) => TunnelScene(
  TunnelYear(
    now: penguinTunnelNow,
    weeks: weeks,
    currents: const [],
    moments: const [],
  ),
  freeMomentColor: _white,
);

void main() {
  group('TunnelScene', () {
    final scene = TunnelScene(penguinTunnelYear(), freeMomentColor: _white);

    test('resolves a path per current and places every moment', () {
      expect(scene.weekCount, 52);
      expect(scene.isEmpty, isFalse);
      expect(scene.paths.keys, scene.year.currents.map((c) => c.id));
      expect(scene.moments, hasLength(scene.year.moments.length));
      for (var i = 1; i < scene.moments.length; i++) {
        expect(
          scene.moments[i].tau,
          greaterThanOrEqualTo(scene.moments[i - 1].tau),
        );
      }
    });

    test('lists the first day of each month inside the year', () {
      final starts = scene.monthStarts;
      expect(starts.first.date, DateTime(2026, 12));
      expect(starts.first.tau, closeTo(3, 1e-9));
      expect(starts.last.date, DateTime(2026));
      expect(starts, hasLength(12));
      for (final start in starts) {
        expect(start.date.day, 1);
        expect(start.tau, inExclusiveRange(0, 52));
      }
    });

    test('a month that starts today has not begun yet', () {
      final scene = TunnelScene(
        TunnelYear(
          now: DateTime(2026, 12),
          weeks: List.filled(8, _week(0.5)),
          currents: const [],
          moments: const [],
        ),
        freeMomentColor: _white,
      );
      expect(scene.monthStarts.map((start) => start.date), [
        DateTime(2026, 11),
      ]);
      expect(scene.isEmpty, isTrue);
    });

    test('holds the same dust on every visit', () {
      expect(TunnelScene.motes, hasLength(tunnelMoteCount));
      expect(TunnelScene.motes, same(TunnelScene.motes));
      // The first values of the fixed sequence.
      final first = TunnelScene.motes.first;
      expect(first.x, closeTo((4778829 / 2147483647 * 2 - 1) * 300, 1e-6));
      for (final mote in TunnelScene.motes) {
        expect(mote.x.abs(), lessThanOrEqualTo(300));
        expect(mote.y.abs(), lessThanOrEqualTo(460));
        expect(mote.z, inInclusiveRange(-4, 46));
        expect(mote.size, inInclusiveRange(0.4, 1.4));
        expect(mote.threshold, inInclusiveRange(0, 1));
      }
    });
  });

  group('the scene goal', () {
    test('holds the same strands on every visit, all on the wall', () {
      expect(TunnelScene.strands, hasLength(tunnelStrandCount));
      for (final strand in TunnelScene.strands) {
        expect(strand.z, inInclusiveRange(0, tunnelStrandPeriod));
        expect(strand.angle, inInclusiveRange(0, 2 * math.pi));
        expect(strand.inset, inInclusiveRange(0.72, 1));
        expect(strand.light, inInclusiveRange(0.25, 1));
      }
      expect(TunnelScene.strands.first.angle, closeTo(0.1743, 1e-3));
    });

    test('the aurora is soft, varied and joins up around the wall', () {
      var darkest = 1.0;
      var brightest = 0.0;
      for (var z = 0.0; z < 40; z += 0.5) {
        for (var angle = 0.0; angle < 6.28; angle += 0.1) {
          final light = tunnelAurora(angle, z);
          expect(light, inInclusiveRange(0, 1));
          expect((tunnelAurora(angle + 0.02, z) - light).abs(), lessThan(0.1));
          darkest = math.min(darkest, light);
          brightest = math.max(brightest, light);
        }
        expect(
          tunnelAurora(2 * math.pi, z),
          closeTo(tunnelAurora(0, z), 1e-9),
        );
      }
      expect(darkest, lessThan(0.05));
      expect(brightest, greaterThan(0.8));
    });

    group('the tracked time', () {
      TunnelScene sceneOf(Map<DateTime, Map<String?, int>> days) => TunnelScene(
        TunnelYear(
          now: penguinTunnelNow,
          weeks: List.filled(3, _week(0.5)),
          currents: [
            for (final id in ['colony', 'kitchen', 'choir'])
              TunnelCurrent(
                id: id,
                name: id,
                kind: TunnelCurrentKind.thread,
                color: _white,
                home: Offset.zero,
              ),
          ],
          moments: const [],
          daySeconds: days,
        ),
        freeMomentColor: _white,
      );
      List<(String?, int)> plain(List<TunnelTime> times) => [
        for (final time in times) (time.category?.id, time.seconds),
      ];
      final monday = DateTime(2026, 12, 21);
      final tuesday = DateTime(2026, 12, 15);

      test('of a day is all its categories, the most first', () {
        final scene = sceneOf({
          monday: {'colony': 60, null: 40, 'choir': 7200, 'hidden': 30},
        });
        expect(plain(scene.timeOn(monday)), [
          ('choir', 7200),
          // A category that does not show counts with the time without one.
          (null, 70),
          ('colony', 60),
        ]);
        expect(scene.timeOn(tuesday), isEmpty);
      });

      test('of a week adds its days, always in the same order', () {
        final scene = sceneOf({
          monday: {'choir': 500, 'colony': 10},
          // The first day of the newest week, and the last of the one before.
          tuesday: {'colony': 20, null: 5},
          DateTime(2026, 12, 14): {'kitchen': 9, 'colony': 8},
          // Outside of the year.
          DateTime(2025): {'colony': 1},
          DateTime(2026, 12, 22): {'colony': 1},
        });
        expect(scene.weekTimes.map(plain), [
          [('colony', 30), ('choir', 500), (null, 5)],
          [('colony', 8), ('kitchen', 9)],
          isEmpty,
        ]);
      });
    });

    test('eases between the centres of neighbouring weeks', () {
      final scene = _scene([_week(0.2, 4000), _week(0.8, 9000), _week(0.4)]);
      expect(scene.levelAt(0), 0.2);
      expect(scene.levelAt(0.5), 0.2);
      expect(scene.levelAt(1), closeTo(0.5, 1e-12));
      expect(scene.levelAt(1.5), closeTo(0.8, 1e-12));
      expect(scene.levelAt(0.75), closeTo(0.2 + 0.6 * 0.15625, 1e-12));
      expect(scene.levelAt(99), closeTo(0.4, 1e-3));
    });

    test('reads the plain value of the week in focus', () {
      final scene = _scene([_week(0.2, 4000), _week(0.8, 9000), _week(0.4)]);
      expect(scene.goalValueAt(0.9), 4000);
      expect(scene.goalValueAt(1), 9000);
      expect(scene.goalValueAt(2.5), isNull);
      expect(scene.goalValueAt(-1), 4000);
      expect(scene.goalValueAt(40), isNull);
    });

    test('copes with a year of one week or none', () {
      expect(_scene([_week(0.7, 5)]).levelAt(0.3), 0.7);
      expect(_scene([]).levelAt(1), 0);
      expect(_scene([]).goalValueAt(1), isNull);
      expect(_scene([]).monthStarts, isEmpty);
    });
  });

  group('smoothTunnelRun', () {
    test('softens a kink and keeps the ends where they are', () {
      final points = [
        Offset.zero,
        const Offset(10, 0),
        const Offset(20, 40),
        const Offset(30, 0),
        const Offset(40, 0),
      ];
      smoothTunnelRun(points);
      expect(points.first, Offset.zero);
      expect(points.last, const Offset(40, 0));
      expect(points[2].dy, inExclusiveRange(0, 40));
      expect(points[1].dy, greaterThan(0));
      expect(points[3].dy, greaterThan(0));
    });

    test('leaves a straight run and a run too short to smooth alone', () {
      final straight = [for (var i = 0; i < 6; i++) Offset(i * 10, i * 5)];
      smoothTunnelRun(straight);
      expect(straight, [for (var i = 0; i < 6; i++) Offset(i * 10, i * 5)]);
      final short = [Offset.zero, const Offset(3, 9)];
      smoothTunnelRun(short);
      expect(short, [Offset.zero, const Offset(3, 9)]);
    });
  });

  test('tunnelRunNormal is square to the run', () {
    final across = [Offset.zero, const Offset(10, 0), const Offset(20, 0)];
    expect(tunnelRunNormal(across, 1), const Offset(0, 1));
    expect(tunnelRunNormal(across, 0), const Offset(0, 1));
    expect(tunnelRunNormal(across, 2), const Offset(0, 1));
    final down = [Offset.zero, const Offset(0, 10)];
    expect(tunnelRunNormal(down, 0), const Offset(-1, 0));
    // Points on top of each other still give a usable normal.
    expect(
      tunnelRunNormal(const [Offset(5, 5), Offset(5, 5)], 0),
      const Offset(0, 1),
    );
  });
}
