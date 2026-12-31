import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/map/borders.dart';

/// Lines of `left, right, then longitude and latitude in turn`, in whole
/// degrees, as `tool/cities/build_cities.py` packs them.
Uint8List _pack(List<List<int>> lines) {
  final out = <int>[];
  void put(int number) {
    var value = number;
    while (value > 127) {
      out.add(value & 127 | 128);
      value >>= 7;
    }
    out.add(value);
  }

  put(1);
  put(lines.length);
  for (final [left, right, ...points] in lines) {
    put(left);
    put(right);
    put(points.length ~/ 2);
    for (var i = 0; i < points.length; i++) {
      final step = points[i] - (i < 2 ? 0 : points[i - 2]);
      put(step >= 0 ? step * 2 : -step * 2 - 1);
    }
  }
  return Uint8List.fromList(gzip.encode(out));
}

void main() {
  // Two borders from south to north: region 0, then 1 from 10° E, then 2 from
  // 20° E, which bends to 30° E at the equator.
  final borders = Borders.decode(
    _pack([
      [0, 1, 10, -40, 10, 40],
      [1, 2, 20, -40, 30, 0, 20, 40],
    ]),
  );

  int walk((double, double) from, (double, double) to, int region) =>
      borders.regionAt(
        to.$1,
        to.$2,
        fromLatitude: from.$1,
        fromLongitude: from.$2,
        region: region,
      );

  test('without a border on the way, it is the region one comes from', () {
    expect(walk((5, 2), (-5, 8), 0), 0);
    expect(walk((5, 2), (5, 2), 0), 0);
    expect(walk((30, 12), (-30, 12), 1), 1);
  });

  test('it is the region behind the last border on the way', () {
    expect(walk((0, 5), (0, 15), 0), 1);
    expect(walk((0, 15), (0, 5), 1), 0);
    expect(walk((0, 5), (0, 35), 0), 2);
    expect(walk((0, 35), (0, 5), 2), 0);
  });

  test('a border beyond the spot, or behind the start, does not count', () {
    expect(walk((0, 12), (0, 28), 1), 1);
    expect(walk((0, 28), (0, 12), 1), 1);
  });

  test('out of a region and back in is the same region again', () {
    expect(walk((30, 25), (-30, 25), 2), 2);
  });

  test('the way can lead across the date line', () {
    final fiji = Borders.decode(
      _pack([
        [3, 4, -179, -40, -179, 40],
      ]),
    );
    int across(double from, double to, int region) => fiji.regionAt(
      0,
      to,
      fromLatitude: 0,
      fromLongitude: from,
      region: region,
    );
    expect(across(179, -178, 3), 4);
    expect(across(179, -179.5, 3), 3);
  });

  test('the app has the borders with it', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final source = await loadBordersSource();
    expect(source, File('assets/map/borders.bin.gz').readAsBytesSync());
    rootBundle.evict('assets/map/borders.bin.gz');
  });
}
