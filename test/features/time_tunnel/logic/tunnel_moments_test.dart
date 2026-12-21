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
}) => TunnelMoment(
  id: id,
  at: at,
  title: id,
  cue: '',
  weight: 0.5,
  currentId: currentId,
  isSummary: isSummary,
  color: color,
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
        expect(moment.anchor.dx.abs(), lessThanOrEqualTo(102));
        expect(moment.anchor.dy, inInclusiveRange(-228, 205));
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
        expect(moment.anchor.dy, inInclusiveRange(-228, 205));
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
        final half = moment.cardWidth / 2;
        expect(moment.cardWidth, moment.moment.isSummary ? 204 : 170);
        expect(moment.anchor.dx - half, greaterThanOrEqualTo(-195 + 8));
        expect(moment.anchor.dx + half, lessThanOrEqualTo(195 - 8));
      }
    });
  });

  test('a moment turns from a point into a card as it comes near', () {
    expect(tunnelCardNearness(0.2), 0);
    expect(tunnelCardNearness(0.34), 0);
    expect(tunnelCardNearness(0.45), closeTo(0.5, 1e-9));
    expect(tunnelCardNearness(0.56), 1);
    expect(tunnelCardNearness(1), 1);
  });

  group('tunnelCardPlacement', () {
    final depths = TunnelDepths(List.filled(52, 0.75));
    final placed = _place([
      _moment('m', DateTime(2026, 12, 8), currentId: 'waddle'),
    ]).single;
    final z = depths.zOf(placed.tau);

    ({Offset centre, double scale, double opacity, double depth})? at(
      double cameraZ, {
      Size size = tunnelDesignSize,
    }) => tunnelCardPlacement(
      placed,
      TunnelProjection(size: size, cameraZ: cameraZ),
      depths,
    );

    test('in focus the card is full size, opaque and on its anchor', () {
      final card = at(z)!;
      expect(card.scale, 1);
      expect(card.opacity, 1);
      expect(card.depth, 0);
      expect(card.centre.dx, closeTo(195 + placed.anchor.dx, 1e-9));
      expect(card.centre.dy, closeTo(366.6 + placed.anchor.dy, 1e-9));
    });

    test('scales with the screen', () {
      final card = at(z, size: const Size(780, 1560))!;
      expect(card.scale, 2);
    });

    test('is only a point of light while far away', () {
      // Scale 2.4 / (r + 2.4) reaches 0.34 at r of about 4.66.
      expect(at(z - 5), isNull);
      final appearing = at(z - 3)!;
      expect(appearing.opacity, inExclusiveRange(0, 1));
      expect(appearing.scale, closeTo(2.4 / 5.4, 1e-9));
    });

    test('fades out once it has passed, then is gone', () {
      final passing = at(z + 0.36)!;
      expect(passing.depth, closeTo(-0.36, 1e-9));
      expect(passing.opacity, closeTo(0.625, 1e-9));
      expect(passing.scale, greaterThan(1));
      expect(at(z + 0.72), isNull);
      expect(at(z + 3), isNull);
    });

    test('is out of view past the far end', () {
      final far = TunnelDepths(List.filled(52, 3));
      final moment = _place([_moment('m', DateTime(2026, 6))]).single;
      expect(
        tunnelCardPlacement(
          moment,
          TunnelProjection(size: tunnelDesignSize, cameraZ: 0),
          far,
        ),
        isNull,
      );
    });
  });

  group('tunnelFrontCard', () {
    final depths = TunnelDepths(List.filled(52, 0.75));
    final placed = _place([
      _moment('near', DateTime(2026, 12, 15)),
      _moment('middle', DateTime(2026, 12)),
      _moment('far', DateTime(2026, 6)),
    ]);
    TunnelPlacedMoment byId(String id) =>
        placed.singleWhere((p) => p.moment.id == id);

    TunnelPlacedMoment? front(double cameraZ) => tunnelFrontCard(
      placed,
      TunnelProjection(size: tunnelDesignSize, cameraZ: cameraZ),
      depths,
    );

    test('is the card in focus', () {
      for (final id in ['near', 'middle', 'far']) {
        expect(front(depths.zOf(byId(id).tau))?.moment.id, id);
      }
    });

    test('of two cards equally legible, is the nearer', () {
      // From now, both recent cards are fully opaque; "far" is not drawn.
      expect(front(0)?.moment.id, 'near');
    });

    test('the drawn cards are the ones with a placement, in date order', () {
      List<String> drawn(double cameraZ) => [
        for (final card in tunnelDrawnCards(
          placed,
          TunnelProjection(size: tunnelDesignSize, cameraZ: cameraZ),
          depths,
        ))
          card.moment.id,
      ];
      expect(drawn(0), ['near', 'middle']);
      expect(drawn(depths.zOf(byId('far').tau)), ['far']);
      expect(drawn(depths.total), isEmpty);
    });

    test(
      'two cards at one timestamp are both drawn; the first is in front',
      () {
        final twins = _place([
          _moment('first', DateTime(2026, 12, 15)),
          _moment('second', DateTime(2026, 12, 15)),
        ]);
        final projection = TunnelProjection(
          size: tunnelDesignSize,
          cameraZ: depths.zOf(twins.first.tau),
        );
        expect(
          tunnelDrawnCards(twins, projection, depths).map((c) => c.moment.id),
          ['first', 'second'],
        );
        expect(tunnelFrontCard(twins, projection, depths)?.moment.id, 'first');
      },
    );

    test('is none where no card is drawn', () {
      // Far behind the last card: every card has passed the camera.
      expect(front(depths.total), isNull);
      expect(
        tunnelFrontCard(
          const [],
          TunnelProjection(size: tunnelDesignSize, cameraZ: 0),
          depths,
        ),
        isNull,
      );
    });
  });
}
