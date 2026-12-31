import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/widgets/map/map_ground.dart';
import 'package:lotti/widgets/map/map_tiles.dart';

import '../../map/vector_tile_bytes.dart';
import '../../mocks/mocks.dart';

/// A street on the map: `from` and `to` in shares of the one tile in view.
typedef _Street = ({String name, String kind, Offset from, Offset to});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const size = Size.square(400);
  // The middle of a tile that just fills the map.
  const tile = (z: 14, x: 8800, y: 5373);
  const view = (
    centre: Offset((8800 + 0.5) / 16384, (5373 + 0.5) / 16384),
    span: 1 / 16384,
  );

  /// The names on a map with these [streets]: where their middle is, how they are
  /// turned, and how wide they are.
  Future<List<({Offset at, double angle, double wide})>> namesOf(
    List<_Street> streets, {
    List<Rect> taken = const [],
    MapView view = view,
  }) async {
    (int, int) units(Offset at) =>
        ((at.dx * 4096).round(), (at.dy * 4096).round());
    final tiles = MapTiles(
      (_) async => vectorTileBytes({
        'street_labels': [
          for (final (:name, :kind, :from, :to) in streets)
            if ((units(from), units(to)) case ((final x, final y), final end))
              (
                tags: {'kind': kind, 'name': name},
                geometry: [
                  ...tileMove(x, y),
                  ...tileLines([(end.$1 - x, end.$2 - y)]),
                ],
              ),
        ],
      }),
      MockDomainLogger(),
    );
    addTearDown(tiles.dispose);
    await tiles.want([tile], by: 'map');
    final names = <({Offset at, double angle, double wide})>[];
    var at = Offset.zero;
    var angle = 0.0;
    expect(
      (Canvas canvas) {
        // The matcher does not take a canvas that stays empty.
        canvas.drawColor(const Color(0xFF000000), BlendMode.src);
        MapGround(
          tiles: tiles,
          outline: null,
          textScaler: TextScaler.noScaling,
        ).paintNames(canvas, size, view, taken: taken);
      },
      paints..everything((method, arguments) {
        switch (method) {
          case #translate:
            at = Offset(arguments[0] as double, arguments[1] as double);
          case #rotate:
            angle = arguments[0] as double;
          case #drawParagraph:
            final corner = arguments[1] as Offset;
            names.add((at: at, angle: angle, wide: -2 * corner.dx));
        }
        return true;
      }),
    );
    return names;
  }

  _Street street(
    Offset from,
    Offset to, {
    String name = 'Allee',
    String kind = 'primary',
  }) => (name: name, kind: kind, from: from, to: to);

  test('a way ends where one is who has not come to its end yet', () {
    const trail = [Offset(10, 100), Offset(110, 100), Offset(110, 300)];
    (Rect, int) painted(double reached) {
      var way = Rect.zero;
      final dots = <Offset>{};
      expect(
        (Canvas canvas) => MapGround(
          tiles: MapTiles((_) async => Uint8List(0), MockDomainLogger()),
          outline: null,
          textScaler: TextScaler.noScaling,
        ).paintTrail(canvas, trail, reached: reached),
        paints..everything((method, arguments) {
          if (method == #drawPath) way = (arguments[0] as Path).getBounds();
          if (method == #drawCircle) dots.add(arguments[0] as Offset);
          return true;
        }),
      );
      return (way, dots.length);
    }

    final (start, first) = painted(0);
    expect((start.width, first), (0.0, 1));
    final (half, one) = painted(0.5);
    expect((half.right, one), (60, 1));
    final (more, two) = painted(1.5);
    expect(more.right, greaterThanOrEqualTo(110));
    expect((more.bottom, two), (180, 2));
    final (whole, all) = painted(double.infinity);
    expect((whole.bottom, all), (300, 3));
  });

  group('the name of a street', () {
    test(
      'is on the middle of it and runs along it, never upside down',
      () async {
        for (final (from, to, angle) in [
          (const Offset(0.1, 0.5), const Offset(0.9, 0.5), 0.0),
          (const Offset(0.9, 0.5), const Offset(0.1, 0.5), 0.0),
          (const Offset(0.1, 0.1), const Offset(0.9, 0.9), math.pi / 4),
          (const Offset(0.1, 0.9), const Offset(0.9, 0.1), -math.pi / 4),
          (const Offset(0.9, 0.1), const Offset(0.1, 0.9), -math.pi / 4),
        ]) {
          final name = (await namesOf([street(from, to)])).single;
          expect(name.at, offsetMoreOrLessEquals(const Offset(200, 200)));
          expect(name.angle, closeTo(angle, 1e-3), reason: '$from to $to');
        }
      },
    );

    test('is there once, though the street comes in two', () async {
      final names = await namesOf([
        street(const Offset(0.1, 0.2), const Offset(0.9, 0.2)),
        street(const Offset(0.1, 0.8), const Offset(0.9, 0.8)),
      ]);
      expect(names, hasLength(1));
    });

    test('is left out where the street is shorter than it', () async {
      final wide = (await namesOf([
        street(const Offset(0.1, 0.5), const Offset(0.9, 0.5)),
      ])).single.wide;
      for (final (share, isThere) in [(0.95, false), (1.05, true)]) {
        final long = wide * share / size.width;
        final names = await namesOf([
          street(const Offset(0.3, 0.5), Offset(0.3 + long, 0.5)),
        ]);
        expect(names, hasLength(isThere ? 1 : 0), reason: '$share');
      }
    });

    test('goes elsewhere on the street when a dot is in its way', () async {
      final dot = Rect.fromCircle(center: const Offset(200, 200), radius: 24);
      final name = (await namesOf(
        [
          street(const Offset(0.05, 0.5), const Offset(0.95, 0.5)),
        ],
        taken: [dot],
      )).single;
      expect(name.at.dy, closeTo(200, 0.1));
      expect((name.at.dx - 200).abs(), greaterThan(24 + name.wide / 2));
    });

    test('of a main road has the room before that of a side street', () async {
      final side = street(
        const Offset(0.5, 0.05),
        const Offset(0.5, 0.95),
        name: 'Gasse',
        kind: 'residential',
      );
      final main = street(const Offset(0.3, 0.5), const Offset(0.7, 0.5));
      final names = await namesOf([side, main]);
      expect(names.first.at, offsetMoreOrLessEquals(const Offset(200, 200)));
      expect(names.first.angle, closeTo(0, 1e-3));
      // The other one is still there, clear of it.
      expect(names, hasLength(2));
      expect((names.last.at.dy - 200).abs(), greaterThan(names.last.wide / 2));
    });

    test('stays on its spot of the street while the map moves', () async {
      final streets = [
        street(const Offset(0.05, 0.5), const Offset(0.95, 0.5)),
      ];
      final before = (await namesOf(streets)).single.at;
      final after = (await namesOf(
        streets,
        view: (
          centre: view.centre + const Offset(0.1 / 16384, 0),
          span: view.span,
        ),
      )).single.at;
      expect(
        after - before,
        offsetMoreOrLessEquals(const Offset(-40, 0), epsilon: 0.1),
      );
    });
  });
}
