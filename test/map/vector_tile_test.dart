import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/map/vector_tile.dart';

import 'vector_tile_bytes.dart';

void main() {
  /// The left half of a tile that is 100 wide.
  final leftHalf = [
    ...tileMove(0, 0),
    ...tileLines([(50, 0), (0, 100), (-50, 0)]),
    ...tileClose,
  ];
  final across = [
    ...tileMove(0, 50),
    ...tileLines([(100, 0)]),
  ];

  test('water and parks are areas, in shares of the tile', () {
    final tile = VectorTile.decode(
      vectorTileBytes({
        'ocean': [(tags: {}, geometry: leftHalf)],
        'land': [
          (tags: {'kind': 'park'}, geometry: leftHalf),
          (tags: {'kind': 'industrial'}, geometry: across),
        ],
      }, extent: 100),
    );
    for (final kind in [VectorTileKind.water, VectorTileKind.green]) {
      final path = tile.paths[kind]!;
      expect(path.getBounds(), const Rect.fromLTRB(0, 0, 0.5, 1));
      expect(path.contains(const Offset(0.4, 0.9)), isTrue);
      expect(path.contains(const Offset(0.6, 0.9)), isFalse);
      expect(path.computeMetrics().single.isClosed, isTrue);
    }
  });

  test(
    'streets and rails go by how large they are, the smallest not at all',
    () {
      final tile = VectorTile.decode(
        vectorTileBytes({
          'streets': [
            for (final kind in [
              'motorway', 'tertiary', 'residential', 'rail', 'footway', //
            ])
              (tags: {'surface': 'asphalt', 'kind': kind}, geometry: across),
          ],
          // The same kinds in a layer the map does not draw.
          'bridges': [
            (tags: {'kind': 'motorway'}, geometry: across),
          ],
        }, extent: 100),
      );
      for (final kind in [
        VectorTileKind.mainRoad,
        VectorTileKind.road,
        VectorTileKind.minorRoad,
        VectorTileKind.rail,
      ]) {
        final line = tile.paths[kind]!.computeMetrics().single;
        expect(line.length, closeTo(1, 1e-6), reason: '$kind');
        expect(line.getTangentForOffset(0)!.position, const Offset(0, 0.5));
      }
      expect(tile.paths[VectorTileKind.water]!.getBounds(), Rect.zero);
    },
  );

  test('names come with the largest place first', () {
    final tile = VectorTile.decode(
      vectorTileBytes({
        'place_labels': [
          (
            tags: {'kind': 'quarter', 'name': 'Hansaviertel'},
            geometry: tileMove(1024, 2048),
          ),
          (
            tags: {'kind': 'capital', 'name': 'Köln am Südpol'},
            geometry: tileMove(4096, -1024),
          ),
          (tags: {'kind': 'farm', 'name': 'Hof'}, geometry: tileMove(1, 1)),
          (tags: {'kind': 'city'}, geometry: tileMove(1, 1)),
        ],
      }),
    );
    expect(tile.labels, [
      (at: const Offset(1, -0.25), name: 'Köln am Südpol', rank: 0),
      (at: const Offset(0.25, 0.5), name: 'Hansaviertel', rank: 6),
    ]);
  });

  group('the name of a street', () {
    List<VectorTileStreet> streets(
      List<({String kind, String? name, List<int> geometry})> ways,
    ) => VectorTile.decode(
      vectorTileBytes({
        'street_labels': [
          for (final (:kind, :name, :geometry) in ways)
            (tags: {'kind': kind, 'name': ?name}, geometry: geometry),
        ],
      }, extent: 100),
    ).streets;
    List<int> way((int, int) from, List<(int, int)> steps) => [
      ...tileMove(from.$1, from.$2),
      ...tileLines(steps),
    ];

    test('comes with the kind of street, where the map draws it', () {
      final geometry = way((0, 50), [(40, 0)]);
      expect(
        streets([
          (kind: 'primary', name: 'Unter den Linden', geometry: geometry),
          (kind: 'residential', name: 'Taubenstraße', geometry: geometry),
          (kind: 'residential', name: null, geometry: geometry),
          (kind: 'footway', name: 'Lindentunnel', geometry: geometry),
          (kind: 'rail', name: 'Stadtbahn', geometry: geometry),
          (kind: 'primary', name: 'Nowhere', geometry: tileMove(5, 5)),
        ]),
        [
          for (final (name, kind) in [
            ('Unter den Linden', VectorTileKind.mainRoad),
            ('Taubenstraße', VectorTileKind.minorRoad),
          ])
            (
              from: const Offset(0, 0.5),
              to: const Offset(0.4, 0.5),
              name: name,
              kind: kind,
            ),
        ],
      );
    });

    test('runs along the longest stretch without a turn', () {
      final street = streets([
        (
          kind: 'primary',
          name: 'Ring',
          // A little way east, a long one south with a slight bend, and west.
          geometry: way((10, 10), [(20, 0), (0, 30), (2, 30), (-25, 0)]),
        ),
      ]).single;
      expect(street.from, const Offset(0.3, 0.1));
      expect(street.to, const Offset(0.32, 0.7));
    });

    test(
      'takes the pieces of a street in one line as one, however they run, and '
      'not those around the corner',
      () {
        final all = streets([
          (kind: 'primary', name: 'A', geometry: way((20, 50), [(20, 0)])),
          // The other way, on behind a crossing.
          (kind: 'primary', name: 'A', geometry: way((60, 50), [(-17, 0)])),
          (kind: 'primary', name: 'A', geometry: way((60, 50), [(30, 0)])),
          (kind: 'primary', name: 'A', geometry: way((90, 50), [(5, 40)])),
          (kind: 'primary', name: 'B', geometry: way((0, 50), [(20, 0)])),
        ]);
        expect(
          (all.first.from, all.first.to),
          (const Offset(0.2, 0.5), const Offset(0.9, 0.5)),
        );
        expect(
          (all[3].from, all[3].to),
          (const Offset(0.9, 0.5), const Offset(0.95, 0.9)),
        );
        expect(
          (all.last.from, all.last.to),
          (const Offset(0, 0.5), const Offset(0.2, 0.5)),
        );
      },
    );
  });

  test('a street that goes on behind a gap is not named in the gap', () {
    final streets = VectorTile.decode(
      vectorTileBytes({
        'street_labels': [
          // The last one leads on from the first, whatever their order.
          for (final (x, long) in [(10, 10), (42, 10), (30, 5), (20, 10)])
            (
              tags: {'kind': 'primary', 'name': 'A'},
              geometry: [
                ...tileMove(x, 50),
                ...tileLines([(long, 0)]),
              ],
            ),
        ],
      }, extent: 100),
    ).streets;
    expect(
      [for (final (:from, :to, name: _, kind: _) in streets) (from.dx, to.dx)],
      [(0.1, 0.35), (0.42, 0.52), (0.1, 0.35), (0.1, 0.35)],
    );
  });

  test(
    'the lanes of a street are one, and a street of the same name beside it is '
    'another',
    () {
      for (final (aside, end) in [(5, 0.6), (20, 0.4)]) {
        final street = VectorTile.decode(
          vectorTileBytes({
            'street_labels': [
              for (final (x, y) in [(200, 500), (400, 500 + aside)])
                (
                  tags: {'kind': 'primary', 'name': 'A'},
                  geometry: [
                    ...tileMove(x, y),
                    ...tileLines([(200, 0)]),
                  ],
                ),
            ],
          }, extent: 1000),
        ).streets.first;
        expect(street.to.dx, end, reason: '$aside');
      }
    },
  );

  test('something without a place costs no more than itself', () {
    final tile = VectorTile.decode(
      vectorTileBytes({
        'place_labels': [
          (tags: {'kind': 'city', 'name': 'Nowhere'}, geometry: []),
          (tags: {'kind': 'city', 'name': 'Berlin'}, geometry: tileMove(1, 1)),
        ],
        'street_labels': [
          (
            tags: {'kind': 'primary', 'name': 'Lost'},
            geometry: tileLines([(9, 9)]),
          ),
        ],
      }),
    );
    expect(tile.labels.single.name, 'Berlin');
    expect(tile.streets, isEmpty);
  });

  test('a tile of the open sea can be empty', () {
    final tile = VectorTile.decode(Uint8List(0));
    expect(tile.labels, isEmpty);
    expect(
      tile.paths.values.map((it) => it.getBounds()),
      everyElement(Rect.zero),
    );
  });

  test('what is no tile is an error, not an endless loop', () {
    // A page of a hotel's network, and a tile that was cut off.
    expect(
      () => VectorTile.decode(Uint8List.fromList('<html>'.codeUnits)),
      throwsA(anything),
    );
    expect(
      () => VectorTile.decode(Uint8List.fromList([1 << 3 | 3])),
      throwsFormatException,
    );
    final whole = vectorTileBytes({
      'ocean': [(tags: {}, geometry: leftHalf)],
    });
    expect(
      () => VectorTile.decode(whole.sublist(0, whole.length - 3)),
      throwsA(anything),
    );
  });
}
