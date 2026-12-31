import 'dart:io' show gzip;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;

/// The number of a square degree, by its south-west corner.
int mapSquare(int south, int west) => south * 360 + west % 360;

/// The land borders between the countries of the world, exact to some 20 m, and
/// between their regions, to some 200 m. From Overture Maps and OpenStreetMap,
/// ODbL; built by `tool/cities/`, which says how the file is laid out.
///
/// A region is known by its number, the place of its block in the list of
/// towns.
class Borders {
  factory decode(Uint8List file) {
    final bytes = gzip.decode(file);
    var at = 0;
    int next() {
      var value = 0;
      for (var shift = 0; ; shift += 7) {
        final byte = bytes[at++];
        value |= (byte & 127) << shift;
        if (byte < 128) return value;
      }
    }

    int step() {
      final value = next();
      return value.isEven ? value >> 1 : -(value >> 1) - 1;
    }

    final lines = <int, List<_Line>>{};
    while (at < bytes.length) {
      final scale = next();
      for (var left = next(); left > 0; left--) {
        final sides = (next(), next());
        final points = Float64List(next() * 2);
        var (x, y) = (0, 0);
        for (var i = 0; i < points.length; i += 2) {
          points[i] = (x += step()) / scale;
          points[i + 1] = (y += step()) / scale;
        }
        // In short pieces, for only the ones on the way to be looked at.
        for (var from = 0; from + 2 < points.length; from += _pieceLength) {
          final line = _Line(
            Float64List.sublistView(
              points,
              from,
              math.min(from + _pieceLength + 2, points.length),
            ),
            left: sides.$1,
            right: sides.$2,
          );
          for (var y = line.south.floor(); y <= line.north; y++) {
            for (var x = line.west.floor(); x <= line.east; x++) {
              (lines[mapSquare(y, x)] ??= []).add(line);
            }
          }
        }
      }
    }
    return Borders._(lines);
  }

  const new _(this._lines);

  static const _pieceLength = 64;

  /// By each square degree they touch.
  final Map<int, List<_Line>> _lines;

  /// The region at a spot, on the way there from another one that is in
  /// [region]: the one behind the last border on that way.
  int regionAt(
    double latitude,
    double longitude, {
    required double fromLatitude,
    required double fromLongitude,
    required int region,
  }) {
    // Across the date line, the way starts beyond 180 degrees.
    final eastward = (longitude - fromLongitude + 540) % 360 - 180;
    final (x, y) = (longitude - eastward, fromLatitude);
    final (dx, dy) = (eastward, latitude - fromLatitude);
    final (west, east) = (math.min(x, longitude), math.max(x, longitude));
    final (south, north) = (math.min(y, latitude), math.max(y, latitude));
    var last = -1.0;
    var found = region;
    for (var row = south.floor(); row <= north; row++) {
      for (var column = west.floor(); column <= east; column++) {
        for (final line in _lines[mapSquare(row, column)] ?? const <_Line>[]) {
          if (line.west > east ||
              line.east < west ||
              line.south > north ||
              line.north < south) {
            continue;
          }
          final points = line.points;
          double sideOf(int i) =>
              dx * (points[i + 1] - y) - dy * (points[i] - x);
          var side = sideOf(0);
          for (var i = 2; i < points.length; i += 2) {
            final before = side;
            side = sideOf(i);
            if ((before >= 0) == (side >= 0)) continue;
            final (ax, ay) = (points[i - 2], points[i - 1]);
            final (bx, by) = (points[i] - ax, points[i + 1] - ay);
            final share = before / (before - side);
            final done =
                ((ax + share * bx - x) * dx + (ay + share * by - y) * dy) /
                (dx * dx + dy * dy);
            if (done < 0 || done > 1 || done <= last) continue;
            last = done;
            final isLeft = bx * (latitude - ay) - by * (longitude - ax) > 0;
            found = isLeft ? line.left : line.right;
          }
        }
      }
    }
    return found;
  }
}

/// Part of a border: longitude and latitude in turn, and the region on each
/// side of it.
class _Line {
  new(this.points, {required this.left, required this.right}) {
    for (var i = 0; i < points.length; i += 2) {
      west = math.min(west, points[i]);
      east = math.max(east, points[i]);
      south = math.min(south, points[i + 1]);
      north = math.max(north, points[i + 1]);
    }
  }

  final Float64List points;
  final int left;
  final int right;
  double west = 180;
  double east = -180;
  double south = 90;
  double north = -90;
}

/// The borders as stored, for whoever decodes them on another isolate.
Future<Uint8List> loadBordersSource() async {
  final data = await rootBundle.load('assets/map/borders.bin.gz');
  return Uint8List.sublistView(data);
}
