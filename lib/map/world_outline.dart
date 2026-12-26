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

/// What a map shows of the world: `centre` in the units of [worldPoint], and `span`,
/// the share of the world its shorter side covers.
typedef MapView = ({Offset centre, double span});

/// How many kilometres the world is around at the height of [centre] on the map,
/// which stretches it toward the poles.
double kilometresAround(Offset centre) {
  final north = math.pi * (1 - 2 * centre.dy);
  return 40075 * 2 / (math.exp(north) + math.exp(-north));
}

/// What is in the same cell is at one place on a map.
(int, int) mapCell(double latitude, double longitude) =>
    ((latitude * 1000).round(), (longitude * 1000).round());

/// Where each of the [places] is, in the units of [worldPoint].
///
/// What was recorded within some 100 m is one place: a phone is no more exact than
/// that indoors. A place can lie outside the world, so that the way there from the
/// one before is the short one, also across the date line.
List<Offset> placesOnMap(
  Iterable<({double latitude, double longitude})> places,
) {
  final spotByCell = <(int, int), Offset>{};
  final found = <Offset>[];
  for (final (:latitude, :longitude) in places) {
    final spot = spotByCell.putIfAbsent(
      mapCell(latitude, longitude),
      () => worldPoint(latitude, longitude),
    );
    final turns = found.isEmpty
        ? 0.0
        : (found.last.dx - spot.dx).roundToDouble();
    found.add(spot.translate(turns, 0));
  }
  return found;
}

/// The top of the curve from one place to another, which pulls it up.
Offset topOfWay(Offset from, Offset to) =>
    (from + to) / 2 - Offset(0, (to - from).distance / 5);

/// Where on that line one is who has [done] so much of the way, 0 to 1.
Offset onWayOf(Offset from, Offset to, double done) {
  final top = topOfWay(from, to);
  return Offset.lerp(
    Offset.lerp(from, top, done),
    Offset.lerp(top, to, done),
    done,
  )!;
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
