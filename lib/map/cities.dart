import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/map/borders.dart';

typedef City = ({
  String name,
  int regionNumber,
  String region,
  String country,
  double latitude,
  double longitude,
  int thousands,
});

/// Where a spot is. The town is null where none of the region is near.
typedef CityPlace = ({City? town, String region, String country});

/// The radius of the smallest town, in metres.
const smallestTown = 1000.0;

extension CityReach on City {
  /// How far the town goes from its middle, in metres. The list has no bounds,
  /// so this is the circle its people fill at 3,000 to the square kilometre:
  /// 14 km for Hamburg, 1.4 km for Nuuk.
  double get radius =>
      math.max(smallestTown, math.sqrt(thousands * 1e9 / (3000 * math.pi)));
}

/// The towns of the world with 1,000 people or more, each with its country and
/// the state, province or region it is in, to name a place without a network.
/// From GeoNames, CC BY 4.0; built by `tool/cities/`.
class Cities {
  factory parse(String source) {
    final cities = <City>[];
    var country = '';
    var region = '';
    final regions = <({String region, String country})>[];
    for (final line in source.split('\n')) {
      if (line.startsWith('=')) {
        country = line.substring(1);
        region = '';
      } else if (line.startsWith('+')) {
        region = line.substring(1);
        regions.add((region: region, country: country));
      } else if (line.isNotEmpty) {
        final [name, latitude, longitude, thousands] = line.split('\t');
        cities.add((
          name: name,
          regionNumber: regions.length - 1,
          region: region,
          country: country,
          latitude: double.parse(latitude),
          longitude: double.parse(longitude),
          thousands: int.parse(thousands),
        ));
      }
    }
    return Cities._(
      cities.groupListsBy(
        (city) => mapSquare(city.latitude.floor(), city.longitude.floor()),
      ),
      regions,
    );
  }

  const new _(this._cities, this._regions);

  /// By the square degree they are in, for only the ones around a spot to be
  /// looked at. The ones without a name are spots far from any town.
  final Map<int, List<City>> _cities;
  final List<({String region, String country})> _regions;

  /// The town somebody at this spot would say they are in, or null when there
  /// is none within reach.
  ///
  /// A large town draws from further away than a small one, so a spot in
  /// Hamburg's west is in Hamburg, not in the suburb next to it.
  City? near(double latitude, double longitude) =>
      _townOf(_within(latitude, longitude));

  static City? _townOf(Iterable<_CityAway> cities) => maxBy(
    cities.where((it) => it.city.name.isNotEmpty),
    (it) => math.sqrt(it.city.thousands) / math.pow(it.km + 5, 2),
  )?.city;

  /// Where a spot is, or null far out at sea.
  ///
  /// The closest town alone would get it wrong next to a border, so the
  /// [borders] on the way from there are followed.
  CityPlace? placeAt(double latitude, double longitude, Borders borders) {
    final cities = _within(latitude, longitude).toList();
    final closest = minBy(cities, (it) => it.km)?.city;
    if (closest == null) return null;
    final number = borders.regionAt(
      latitude,
      longitude,
      fromLatitude: closest.latitude,
      fromLongitude: closest.longitude,
      region: closest.regionNumber,
    );
    final (:region, :country) = _regions[number];
    return (
      town: _townOf(cities.where((it) => it.city.regionNumber == number)),
      region: region,
      country: country,
    );
  }

  Iterable<_CityAway> _within(double latitude, double longitude) sync* {
    const reachKm = 50.0;
    const kmPerDegree = 111.2;
    final shrink = math.cos(latitude * math.pi / 180);
    const reach = reachKm / kmPerDegree;
    // Next to a pole, all the way around.
    final wide = math.min(reach / shrink, 180);
    for (var y = (latitude - reach).floor(); y <= latitude + reach; y++) {
      for (var x = (longitude - wide).floor(); x <= longitude + wide; x++) {
        for (final city in _cities[mapSquare(y, x)] ?? const <City>[]) {
          final north = (city.latitude - latitude) * kmPerDegree;
          final turn = (city.longitude - longitude + 540) % 360 - 180;
          final east = turn * kmPerDegree * shrink;
          final km = math.sqrt(north * north + east * east);
          if (km <= reachKm) yield (city: city, km: km);
        }
      }
    }
  }
}

typedef _CityAway = ({City city, double km});

/// The list as text, for whoever parses it on another isolate.
Future<String> loadCitiesSource() async {
  final data = await rootBundle.load('assets/map/cities.tsv.gz');
  return compute(unpackCities, Uint8List.sublistView(data));
}

String unpackCities(Uint8List file) => utf8.decode(gzip.decode(file));

final citiesSourceProvider = Provider<Future<String> Function()>(
  (ref) => loadCitiesSource,
  name: 'citiesSourceProvider',
);
