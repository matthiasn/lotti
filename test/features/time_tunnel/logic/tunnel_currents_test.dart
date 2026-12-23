import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_currents.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

final _now = DateTime(2026, 12, 22);

DateTime _back(double weeks) => _now.subtract(
  Duration(microseconds: (weeks * 7 * Duration.microsecondsPerDay).round()),
);

TunnelYear _year(List<TunnelCurrent> currents) => TunnelYear(
  now: _now,
  weeks: const [],
  currents: currents,
  moments: const [],
);

const _blue = Color(0xFF7FA8FF);
const _mint = Color(0xFF62E0B8);

void main() {
  group('tunnelSeed', () {
    test('is the same on every platform', () {
      // Pinned: a current must sit in the same place on every device.
      expect(tunnelSeed('waddle'), 2725161042);
      expect(tunnelSeed('waddle', 1), 3913490363);
      expect(tunnelSeed(''), 372931385);
    });

    test('ids that differ in one character land far apart', () {
      final a = tunnelUnit('project-1');
      final b = tunnelUnit('project-2');
      expect((a - b).abs(), greaterThan(0.01));
      for (final id in ['a', 'waddle', 'sardine-run', '']) {
        for (var salt = 0; salt < 50; salt++) {
          expect(tunnelUnit(id, salt), inInclusiveRange(0, 0.9999999999));
        }
      }
    });
  });

  group('a project', () {
    final path = TunnelCurrentPath.forYear(
      _year([
        TunnelCurrent(
          id: 'waddle',
          name: 'Project Waddle',
          kind: TunnelCurrentKind.project,
          color: _blue,
          home: const Offset(40, -150),
          start: _back(20),
          end: _back(10),
          intensity: [for (var week = 0; week < 52; week++) week / 51],
        ),
      ]),
    )['waddle']!;

    test('is present only while it is alive, easing at both ends', () {
      expect(path.presenceAt(15), 1);
      expect(path.presenceAt(10.1), 1);
      expect(path.presenceAt(9.95), inExclusiveRange(0, 1));
      expect(path.presenceAt(9.8), closeTo(0, 1e-12));
      expect(path.presenceAt(5), 0);
      expect(path.presenceAt(19.9), 1);
      expect(path.presenceAt(20.2), closeTo(0, 1e-12));
      expect(path.presenceAt(30), 0);
    });

    test('lights by the week it is in, between week centres', () {
      expect(path.intensityAt(15.5), closeTo(15 / 51, 1e-12));
      expect(path.intensityAt(16), closeTo(15.5 / 51, 1e-12));
      // Dark outside its life, whatever was recorded.
      expect(path.intensityAt(5), 0);
      expect(path.intensityAt(30), 0);
    });

    test('wanders slowly around its home spot', () {
      for (var tau = 0.0; tau <= 52; tau += 0.5) {
        final spot = path.own(tau);
        expect((spot.dx - 40).abs(), lessThanOrEqualTo(26 * 1.5));
        expect((spot.dy + 150).abs(), lessThanOrEqualTo(26 * 0.8));
        expect(path.positionAt(tau), spot);
      }
      expect(path.joinedAt(15), 0);
    });

    test('is drawn wider and steadier than a person', () {
      expect(path.isPerson, isFalse);
      expect(path.baseWidth, 1.2);
      expect(path.widthGain, 7);
      expect(path.baseOpacity, 0.16);
      expect(path.opacityGainAt(10), 0.8);
      expect(path.contactTaus, isEmpty);
    });
  });

  group('a thread', () {
    const branch = Offset(0, -50);
    TunnelCurrent stream(String id, double from, double to) => TunnelCurrent(
      id: id,
      name: id,
      kind: TunnelCurrentKind.project,
      color: _blue,
      home: const Offset(-95, -200),
      threadId: 'colony',
      branch: branch,
      start: _back(from),
      end: _back(to),
    );
    final paths = TunnelCurrentPath.forYear(
      _year([
        TunnelCurrent(
          id: 'colony',
          name: 'Colony',
          kind: TunnelCurrentKind.thread,
          color: _blue,
          home: const Offset(-95, -150),
          intensity: [
            for (var week = 0; week < 52; week++)
              if (week == 15) 1 else 0,
          ],
        ),
        stream('waddle', 20, 10),
        stream('hop', 31, 30),
        TunnelCurrent(
          id: 'pebble',
          name: 'Pebble',
          kind: TunnelCurrentKind.person,
          color: _mint,
          home: const Offset(90, 120),
          joins: [
            TunnelJoin(hostId: 'waddle', from: _back(18), to: _back(12)),
          ],
        ),
      ]),
    );
    final thread = paths['colony']!;

    test('is there all year, and wide where the time went', () {
      for (final tau in [0.0, 15.5, 30.0, 52.0]) {
        expect(thread.presenceAt(tau), 1);
      }
      expect(thread.intensityAt(15.5), 1);
      expect(thread.intensityAt(30), 0);
      expect(thread.baseWidth, 6);
      expect(thread.baseWidth + thread.widthGain, greaterThan(40));
      // A quiet thread is still a line, with half the light of a stream.
      expect(thread.baseOpacity, paths['waddle']!.baseOpacity / 2);
      expect(thread.opacityGainAt(10), paths['waddle']!.opacityGainAt(10) / 2);
    });

    test('a stream leaves it, runs beside it and merges back', () {
      final waddle = paths['waddle']!;
      expect(waddle.own(10), thread.own(10));
      expect(waddle.own(20), thread.own(20));
      expect(waddle.own(15) - thread.own(15), branch);
      final leaving = (waddle.own(19.2) - thread.own(19.2)).distance;
      expect(leaving, inExclusiveRange(1, 49));
    });

    test('a stream of one week still gets all the way out', () {
      final hop = paths['hop']!;
      expect((hop.own(30.5) - thread.own(30.5)).distance, closeTo(50, 1e-9));
      expect(hop.own(30), thread.own(30));
    });

    test('a person runs beside the stream, not where it would be alone', () {
      final apart = paths['pebble']!.positionAt(15) - paths['waddle']!.own(15);
      expect(apart.distance, inInclusiveRange(13, 23));
    });
  });

  test('a project open on both sides is present all year', () {
    final path = TunnelCurrentPath.forYear(
      _year(const [
        TunnelCurrent(
          id: 'sardine-run',
          name: 'Sardine supply run',
          kind: TunnelCurrentKind.project,
          color: _blue,
          home: Offset(-60, -120),
        ),
      ]),
    )['sardine-run']!;
    expect(path.presenceAt(0), 1);
    expect(path.presenceAt(52), 1);
    // No recorded weeks: alive but without light of its own.
    expect(path.intensityAt(10), 0);
  });

  group('a person', () {
    final paths = TunnelCurrentPath.forYear(
      _year([
        TunnelCurrent(
          id: 'ice-shelf',
          name: 'Ice shelf expedition',
          kind: TunnelCurrentKind.trip,
          color: _blue,
          home: const Offset(-100, 40),
          intensity: List.filled(52, 1),
        ),
        TunnelCurrent(
          id: 'pebble',
          name: 'Pebble',
          kind: TunnelCurrentKind.person,
          color: _mint,
          home: const Offset(90, 130),
          contacts: [_back(40)],
          joins: [
            TunnelJoin(hostId: 'ice-shelf', from: _back(12), to: _back(8)),
            // Neither of these can be followed.
            TunnelJoin(hostId: 'gone', from: _back(30), to: _back(29)),
            TunnelJoin(hostId: 'pebble', from: _back(30), to: _back(29)),
          ],
        ),
      ]),
    );
    final person = paths['pebble']!;
    final host = paths['ice-shelf']!;

    test('lights up around a contact and is dark otherwise', () {
      expect(person.contactTaus, [closeTo(40, 1e-9)]);
      expect(person.intensityAt(40), closeTo(tunnelContactLight, 1e-9));
      expect(person.intensityAt(40.6), closeTo(0.8 / 2.718281828, 1e-6));
      expect(person.intensityAt(45), lessThan(tunnelDarkThreshold));
      expect(person.presenceAt(40), 1);
      expect(person.presenceAt(45), 0);
      // The joins with no host to follow left no light either.
      expect(person.intensityAt(29.5), lessThan(tunnelDarkThreshold));
    });

    test('is lit by the nearest of many contacts', () {
      final many = TunnelCurrentPath.forYear(
        _year([
          TunnelCurrent(
            id: 'pebble',
            name: 'Pebble',
            kind: TunnelCurrentKind.person,
            color: _mint,
            home: const Offset(90, 130),
            contacts: [_back(40), _back(20), _back(19), _back(3)],
          ),
        ]),
      )['pebble']!;
      for (final at in [40.0, 20.0, 19.0, 3.0]) {
        expect(many.intensityAt(at), closeTo(tunnelContactLight, 1e-9));
      }
      expect(many.intensityAt(2.4), closeTo(many.intensityAt(3.6), 1e-9));
      expect(many.intensityAt(19.6), closeTo(many.intensityAt(20.4), 1e-9));
      expect(many.intensityAt(30), lessThan(tunnelDarkThreshold));
      expect(many.intensityAt(50), lessThan(tunnelDarkThreshold));
    });

    test('runs alongside the trip it is part of', () {
      expect(person.joinedAt(10), 1);
      expect(person.intensityAt(10), closeTo(tunnelJoinedLight, 1e-9));
      final gap = (person.positionAt(10) - host.own(10)).distance;
      expect(gap, inInclusiveRange(13, 23));
      // On its own again well outside the shared span.
      expect(person.joinedAt(20), 0);
      expect(person.joinedAt(2), 0);
      expect(person.positionAt(20), person.own(20));
    });

    test('eases over before the shared span and back after it', () {
      final entering = person.joinedAt(12.8);
      final leaving = person.joinedAt(7.2);
      expect(entering, inExclusiveRange(0, 1));
      expect(leaving, inExclusiveRange(0, 1));
      final between = person.positionAt(12.8);
      expect(between, isNot(person.own(12.8)));
      expect((between - host.own(12.8)).distance, greaterThan(23));
    });

    test('is drawn as a thin line that shows only where it is lit', () {
      expect(person.isPerson, isTrue);
      expect(person.baseWidth, 1);
      expect(person.widthGain, 2.6);
      expect(person.baseOpacity, 0);
      expect(person.opacityGainAt(10), 1.1);
    });
  });
}
