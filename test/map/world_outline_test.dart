import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/map/world_outline.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a place is where a Web Mercator map has it, the poles cut off', () {
    expect(worldPoint(0, 0), const Offset(0.5, 0.5));
    expect(worldPoint(0, -180).dx, 0);
    expect(worldPoint(0, 180).dx, 1);
    // Tile 9/286 of zoom 9 begins at 45 degrees north and east, more or less.
    expect(worldPoint(45, 45).dx, 0.625);
    expect(worldPoint(45, 45).dy, closeTo(0.35972, 1e-5));
    expect(worldPoint(-45, 45).dy, closeTo(1 - 0.35972, 1e-5));
    expect(worldPoint(90, 0).dy, closeTo(0, 1e-6));
    expect(worldPoint(-90, 0).dy, closeTo(1, 1e-6));
  });

  test('places are where they are, near ones as one, the short way around', () {
    final [gate, besideIt, tokyo, hawaii, alone] = placesOnMap([
      (latitude: 52.5163, longitude: 13.3777),
      (latitude: 52.51632, longitude: 13.37768),
      (latitude: 35.68, longitude: 139.69),
      (latitude: 21.31, longitude: -157.86),
      (latitude: 21.32, longitude: -157.86),
    ]);
    expect(gate, worldPoint(52.5163, 13.3777));
    expect(besideIt, gate);
    // Eastward over the date line, not back across the whole world.
    expect(hawaii.dx, closeTo(worldPoint(0, -157.86).dx + 1, 1e-9));
    expect(hawaii.dx, greaterThan(tokyo.dx));
    expect(alone, isNot(hawaii));
    expect(placesOnMap(const []), isEmpty);
  });

  test('the world is smaller around toward the poles', () {
    expect(kilometresAround(worldPoint(0, 0)), closeTo(40075, 1));
    expect(kilometresAround(worldPoint(60, 0)), closeTo(40075 / 2, 1));
  });

  test('land is closed and borders are lines, in the order of the file', () {
    final numbers = [
      1, 3, 0, 0, 65535, 0, 0, 65535, // one triangle of land
      1, 2, 0, 0, 65535, 65535, // one border
    ];
    final data = ByteData(numbers.length * 2);
    for (final (i, it) in numbers.indexed) {
      data.setUint16(i * 2, it, Endian.little);
    }
    final outline = WorldOutline.decode(data);
    expect(outline.land.single.bounds, const Rect.fromLTRB(0, 0, 1, 1));
    expect(outline.land.single.path.contains(const Offset(0.2, 0.2)), isTrue);
    expect(outline.land.single.path.contains(const Offset(0.8, 0.8)), isFalse);
    expect(outline.borders.single.path.computeMetrics().single.isClosed, false);
  });

  test('the world that ships has its land and its seas in place', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final outline = await container.read(worldOutlineProvider.future);
    bool isLand(double latitude, double longitude) => outline.land
        .where((it) {
          final at = worldPoint(latitude, longitude);
          return it.bounds.contains(at) && it.path.contains(at);
        })
        .length
        .isOdd;
    for (final (latitude, longitude) in [
      (52.5, 13.4), // Berlin
      (-23.7, 133.9), // Alice Springs
      (-80.0, 0.0), // Antarctica
      (39.7, -105.0), // Denver
      (-42.0, 146.6), // Tasmania
    ]) {
      expect(isLand(latitude, longitude), isTrue, reason: '$latitude');
    }
    for (final (latitude, longitude) in [
      (0.0, -30.0), // Atlantic
      (-30.0, 80.0), // Indian Ocean
      (42.0, 51.0), // Caspian Sea
    ]) {
      expect(isLand(latitude, longitude), isFalse, reason: '$latitude');
    }
    expect(outline.borders, isNotEmpty);
  });
}
