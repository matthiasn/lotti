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
