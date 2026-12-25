import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where a place is on a Web Mercator map of the world: 0 to 1 from the date line
/// eastward, and from the top down. The poles are cut off, as on every such map.
Offset worldPoint(double latitude, double longitude) {
  const most = 85.0511;
  final sine = math.sin(latitude.clamp(-most, most) * math.pi / 180);
  return Offset(
    longitude / 360 + 0.5,
    0.5 - math.log((1 + sine) / (1 - sine)) / (4 * math.pi),
  );
}

/// The coastlines and borders of the world, from the app's own assets: a map that
/// asks no server, so nobody learns which part of it is looked at.
///
/// `tool/world_outline/build_world_outline.py` writes the file and says how it is
/// laid out. All paths are in the units of [worldPoint].
class WorldOutline {
  factory decode(ByteData data) {
    var at = 0;
    int next() {
      final value = data.getUint16(at, Endian.little);
      at += 2;
      return value;
    }

    List<WorldLine> lines({required bool closed}) => [
      for (var left = next(); left > 0; left--)
        _line(
          [
            for (var points = next(); points > 0; points--)
              Offset(next() / 65535, next() / 65535),
          ],
          closed: closed,
        ),
    ];

    return WorldOutline._(
      land: lines(closed: true),
      borders: lines(closed: false),
    );
  }

  const new _({required this.land, required this.borders});

  static WorldLine _line(List<Offset> points, {required bool closed}) {
    final path = Path()..addPolygon(points, closed);
    return (path: path, bounds: path.getBounds());
  }

  final List<WorldLine> land;
  final List<WorldLine> borders;
}

typedef WorldLine = ({Path path, Rect bounds});

/// Read once, when a map first needs it.
final worldOutlineProvider = FutureProvider<WorldOutline>(
  (ref) async => WorldOutline.decode(
    await rootBundle.load('assets/map/world_outline.lines'),
  ),
);
