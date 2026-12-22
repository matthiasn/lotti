import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_currents.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

final _now = DateTime(2026, 12, 22);
const _blue = Color(0xFF7FA8FF);
const _pink = Color(0xFFF27DB5);
const _white = Color(0xFFFFFFFF);

TunnelWeek _week() => const TunnelWeek(
  weight: 1,
  unmarkedWeight: 1,
  goalLevel: 0.5,
  goalValue: null,
);

TunnelMoment _moment(
  String id,
  DateTime at, {
  String? currentId,
  bool isSummary = false,
  Color? color,
  String? photoPath,
}) => TunnelMoment(
  id: id,
  at: at,
  title: id,
  cue: '',
  weight: 0.5,
  currentId: currentId,
  isSummary: isSummary,
  color: color,
  photoPath: photoPath,
);

List<TunnelPlacedMoment> _place(List<TunnelMoment> moments) {
  final year = TunnelYear(
    now: _now,
    weeks: List.filled(52, _week()),
    currents: const [
      TunnelCurrent(
        id: 'waddle',
        name: 'Project Waddle',
        kind: TunnelCurrentKind.project,
        color: _blue,
        home: Offset(40, -150),
      ),
    ],
    moments: moments,
  );
  return placeTunnelMoments(
    year,
    TunnelCurrentPath.forYear(year),
    freeColor: _white,
  );
}

void main() {
  group('placeTunnelMoments', () {
    test('orders newest first and drops what lies outside the year', () {
      final placed = _place([
        _moment('old', DateTime(2026, 3)),
        _moment('b', DateTime(2026, 11)),
        _moment('a', DateTime(2026, 11)),
        _moment('new', DateTime(2026, 12, 20)),
        _moment('future', DateTime(2027)),
        _moment('ancient', DateTime(2025, 6)),
      ]);
      expect(placed.map((p) => p.moment.id), ['new', 'a', 'b', 'old']);
      expect(placed.first.tau, closeTo(2 / 7, 1e-9));
    });

    test('a free moment floats on its own, tinted by its category', () {
      final placed = _place([
        _moment('plain', DateTime(2026, 11)),
        _moment('tinted', DateTime(2026, 10), color: _pink),
        _moment('lost', DateTime(2026, 9), currentId: 'gone'),
      ]);
      expect(placed[0].color, _white);
      expect(placed[1].color, _pink);
      for (final moment in placed) {
        expect(moment.current, isNull);
        expect(moment.threadEnd, isNull);
        expect(moment.anchor.dx.abs(), lessThanOrEqualTo(95));
        expect(moment.anchor.dy, inInclusiveRange(-217, 232));
      }
      // The same id lands in the same place on every visit.
      expect(
        _place([_moment('plain', DateTime(2026, 11))]).single.anchor,
        placed[0].anchor,
      );
    });

    test('moments on a current hang beside it on alternating sides', () {
      final placed = _place([
        _moment('first', DateTime(2026, 11, 20), currentId: 'waddle'),
        _moment('second', DateTime(2026, 11, 10), currentId: 'waddle'),
      ]);
      for (final moment in placed) {
        expect(moment.current!.id, 'waddle');
        expect(moment.color, _blue);
        expect(moment.threadEnd, isNotNull);
        expect(moment.anchor.dy, inInclusiveRange(-217, 232));
      }
      // One to the right of the line, the next to the left.
      expect(placed[0].anchor.dx, greaterThan(placed[0].threadEnd!.dx));
      expect(placed[1].anchor.dx, lessThan(placed[1].threadEnd!.dx));
    });

    test('a summary card is wider and stays inside the frame', () {
      final placed = _place([
        for (var i = 0; i < 7; i++)
          _moment(
            'summary$i',
            DateTime(2026, 11, 20 - i),
            currentId: 'waddle',
            isSummary: i.isEven,
          ),
      ]);
      for (final moment in placed) {
        final half = moment.cardSize.width / 2;
        expect(moment.cardSize.width, moment.moment.isSummary ? 212 : 184);
        expect(moment.anchor.dx - half, greaterThanOrEqualTo(-195 + 8));
        expect(moment.anchor.dx + half, lessThanOrEqualTo(195 - 8));
      }
    });
  });

  test('a card with a photo has room for it', () {
    final placed = _place([
      _moment('plain', DateTime(2026, 11)),
      _moment('photo', DateTime(2026, 10), photoPath: '/a.jpg'),
    ]);
    expect(placed.map((p) => p.cardSize), [
      tunnelCardSize,
      tunnelPhotoCardSize,
    ]);
  });

  test('memories of one day are kept apart, so every one gets its turn', () {
    // Regression: two cards at one time and place cover each other for
    // good, since neither passes before the other.
    for (final (day, away) in [
      (DateTime(2026, 11, 20), 1),
      (DateTime(2026, 1, 5), -1),
      // The last day of the year, where the camera stops short of the end.
      (DateTime(2025, 12, 23, 12), -1),
    ]) {
      for (final currentId in [null, 'waddle']) {
        for (final (mode, week) in [('calendar', 0.75), ('memory', 2.0)]) {
          final depths = TunnelDepths(List.filled(52, week));
          for (var trial = 0; trial < 5; trial++) {
            final placed = _place([
              for (var i = 0; i < 7; i++)
                _moment(
                  'm$trial-$i',
                  day.add(Duration(hours: i)),
                  currentId: currentId,
                  photoPath: '/a.jpg',
                ),
            ]);
            // What does not fit moves away from the nearer end of the year.
            expect(placed.map((p) => p.shift.sign), contains(away));
            for (final size in const [
              Size(390, 844),
              Size(375, 667),
              Size(1280, 800),
            ]) {
              final best = <String, double>{};
              for (var z = 0.0; z <= depths.total - 0.3; z += 0.05) {
                final layout = tunnelLayout(
                  placed,
                  TunnelProjection(size: size, cameraZ: z),
                  depths,
                );
                for (final MapEntry(:key, :value) in layout.entries) {
                  best[key] = math.max(best[key] ?? 0, value.opacity);
                }
              }
              expect(best, hasLength(7));
              for (final MapEntry(:key, :value) in best.entries) {
                expect(
                  value,
                  greaterThan(0.95),
                  reason: '$key on $currentId in $mode time at $size',
                );
              }
            }
          }
        }
      }
    }
  });

  test('a day with more memories than fit still places every one', () {
    List<TunnelPlacedMoment> day(int count) => _place([
      for (var i = 0; i < count; i++)
        _moment('m$i', DateTime(2026, 11, 20), photoPath: '/a.jpg'),
    ]);
    // Forty photos of one day: each has a place of its own.
    final forty = day(40);
    expect(forty.map((p) => (p.shift, p.anchor)).toSet(), hasLength(40));
    // Past half a year of steps the rest share a spot, but none is dropped.
    final many = day(120);
    expect(many, hasLength(120));
    expect(many.map((p) => p.shift).reduce(math.max), 26 * 0.75);
  });

  test('a moment turns from a point into a card as it comes near', () {
    expect(tunnelCardNearness(0.2), 0);
    expect(tunnelCardNearness(0.44), 0);
    expect(tunnelCardNearness(0.51), closeTo(0.5, 1e-9));
    expect(tunnelCardNearness(0.58), closeTo(1, 1e-9));
    expect(tunnelCardNearness(1), 1);
  });

  final depths = TunnelDepths(List.filled(52, 0.75));

  group('tunnelLayout', () {
    final placed = _place([
      _moment('m', DateTime(2026, 12, 8), currentId: 'waddle'),
    ]);
    final z = depths.zOf(placed.single.tau);

    TunnelPlacement? at(double cameraZ, {Size size = tunnelDesignSize}) =>
        tunnelLayout(
          placed,
          TunnelProjection(size: size, cameraZ: cameraZ),
          depths,
        )['m'];

    test('in focus the card is full size and opaque', () {
      final card = at(z)!;
      expect(card.scale, 1);
      expect(card.card, 1);
      expect(card.opacity, 1);
      expect(card.depth, 0);
      expect(tunnelIsCard(card), isTrue);
    });

    test('scales with the screen', () {
      expect(at(z, size: const Size(780, 1560))!.scale, 2);
    });

    test('is only a point of light, at its own place, while far away', () {
      final far = at(z - 5)!;
      expect(far.card, 0);
      expect(tunnelIsCard(far), isFalse);
      final q = TunnelProjection(
        size: tunnelDesignSize,
        cameraZ: z - 5,
      ).project(placed.single.anchor.dx, placed.single.anchor.dy, z);
      expect(far.centre, Offset(q.x, q.y));
      final appearing = at(z - 2.4)!;
      expect(appearing.opacity, inExclusiveRange(0, 1));
      expect(appearing.card, inExclusiveRange(0, 1));
    });

    test('leaves quickly once it has passed', () {
      expect(at(z + 0.1)!.opacity, 1);
      expect(at(z + 0.5)!.opacity, inExclusiveRange(0, 1));
      expect(at(z + 0.75), isNull);
    });

    test('is out of view past the far end', () {
      expect(
        tunnelLayout(
          _place([_moment('m', DateTime(2026, 6))]),
          TunnelProjection(size: tunnelDesignSize, cameraZ: 0),
          TunnelDepths(List.filled(52, 3)),
        ),
        isEmpty,
      );
    });

    test('keeps a card whole between the controls until it passes', () {
      const phone = Size(390, 844);
      for (final id in ['a', 'b', 'c', 'd', 'e', 'f', 'g']) {
        final moments = _place([
          _moment(id, DateTime(2026, 12), photoPath: '/a.jpg'),
        ]);
        final card = tunnelLayout(
          moments,
          TunnelProjection(
            size: phone,
            cameraZ: depths.zOf(moments.single.tau) - 0.2,
          ),
          depths,
        )[id]!;
        final rect = Rect.fromCenter(
          center: card.centre,
          width: tunnelPhotoCardSize.width * card.scale,
          height: tunnelPhotoCardSize.height * card.scale,
        );
        expect(rect.left, greaterThanOrEqualTo(10 - 1e-9));
        expect(rect.right, lessThanOrEqualTo(380 + 1e-9));
        expect(rect.top, greaterThanOrEqualTo(tunnelTopBand - 1e-9));
        expect(rect.bottom, lessThanOrEqualTo(844 - tunnelBottomBand + 1e-9));
      }
    });

    test('even a tiny screen has room for the card', () {
      for (final size in const [Size(120, 80), Size(60, 500), Size.zero]) {
        final card = at(z, size: size)!;
        final half = tunnelCardSize.height * card.scale / 2;
        expect(card.centre.dy - half, greaterThanOrEqualTo(0));
        expect(card.centre.dy + half, lessThanOrEqualTo(size.height));
      }
    });

    test('a card under a nearer one waits as a point until it has gone', () {
      final pair = [
        for (final (id, tau) in [('near', 2.0), ('behind', 2.6)])
          TunnelPlacedMoment(
            moment: _moment(id, DateTime(2026, 12, 8)),
            tau: tau,
            anchor: Offset.zero,
            color: _pink,
          ),
      ];
      Map<String, TunnelPlacement> from(double cameraZ) => tunnelLayout(
        pair,
        TunnelProjection(size: tunnelDesignSize, cameraZ: cameraZ),
        depths,
      );
      final near = depths.zOf(2);
      final before = from(near);
      expect(before['near']!.opacity, 1);
      expect(tunnelIsCard(before['behind']), isFalse);
      expect(before['behind']!.card, 0);

      final after = from(near + 0.73);
      expect(after['near'], isNull);
      expect(after['behind']!.opacity, greaterThan(0.5));

      // Travelling through the hand-over, no card jumps.
      var previous = before;
      for (var step = 1; step <= 300; step++) {
        final now = from(near + step * 0.0025);
        for (final id in ['near', 'behind']) {
          expect(
            ((now[id]?.opacity ?? 0) - (previous[id]?.opacity ?? 0)).abs(),
            lessThan(0.05),
            reason: '$id at step $step',
          );
        }
        previous = now;
      }
    });
  });

  test('overlap counts from nothing to a tenth of the covered card', () {
    const card = Rect.fromLTWH(0, 0, 10, 10);
    expect(tunnelOverlap(card, const Rect.fromLTWH(20, 0, 10, 10)), 0);
    expect(tunnelOverlap(card, const Rect.fromLTWH(9.5, 0, 10, 10)), 0.5);
    expect(tunnelOverlap(card, const Rect.fromLTWH(5, 0, 10, 10)), 1);
    expect(tunnelOverlap(Rect.zero, card), 0);
    // What lies under a card is dark until the card is nearly gone.
    const over = Rect.fromLTWH(5, 0, 10, 10);
    expect(tunnelFree(card, over, 1), 0);
    expect(tunnelFree(card, over, 0.4), 0);
    expect(tunnelFree(card, over, 0.2), 0.5);
    expect(tunnelFree(card, over, 0), 1);
  });

  group('tunnelFrontCard', () {
    TunnelPlacedMoment card(String id, double tau, double y) =>
        TunnelPlacedMoment(
          moment: _moment(id, DateTime(2026, 12)),
          tau: tau,
          anchor: Offset(0, y),
          color: _pink,
        );
    final moments = [
      card('near', 1, -140),
      card('middle', 3, 120),
      card('twin', 3, -10),
      card('far', 29, 0),
    ];
    Map<String, TunnelPlacement> layout(double tau) => tunnelLayout(
      moments,
      TunnelProjection(size: tunnelDesignSize, cameraZ: depths.zOf(tau)),
      depths,
    );
    List<String> drawn(double tau) => [
      for (final placed in tunnelDrawnCards(moments, layout(tau)))
        placed.moment.id,
    ];

    test('of the cards drawn, is the most legible, then the nearer', () {
      expect(drawn(0.5), ['near', 'middle', 'twin']);
      expect(tunnelFrontCard(moments, layout(0.5))?.moment.id, 'near');
      expect(drawn(3), ['middle', 'twin']);
      expect(tunnelFrontCard(moments, layout(3))?.moment.id, 'middle');
      expect(tunnelFrontCard(moments, layout(29))?.moment.id, 'far');
    });

    test('is none where no card is drawn', () {
      expect(drawn(52), isEmpty);
      expect(tunnelFrontCard(moments, layout(52)), isNull);
      expect(tunnelFrontCard(const [], const {}), isNull);
    });
  });
}
