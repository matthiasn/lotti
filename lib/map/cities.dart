import 'dart:math' as math;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef City = ({
  String name,
  String country,
  double latitude,
  double longitude,
  int thousands,
});

/// The towns of the world with 15,000 people or more, to name a place without
/// a network. From GeoNames, CC BY 4.0; built by `tool/cities/`.
class Cities {
  factory parse(String source) {
    final cities = <City>[];
    var country = '';
    for (final line in source.split('\n')) {
      if (line.startsWith('=')) {
        country = line.substring(1);
      } else if (line.isNotEmpty) {
        final [name, latitude, longitude, thousands] = line.split('\t');
        cities.add((
          name: name,
          country: country,
          latitude: double.parse(latitude),
          longitude: double.parse(longitude),
          thousands: int.parse(thousands),
        ));
      }
    }
    return Cities._(cities);
  }

  const new _(this._cities);

  final List<City> _cities;

  /// The town somebody at this spot would say they are in, or null when there
  /// is none within reach.
  ///
  /// A large town draws from further away than a small one, so a spot in
  /// Hamburg's west is in Hamburg, not in the suburb next to it.
  City? near(double latitude, double longitude) {
    const reachKm = 50.0;
    const kmPerDegree = 111.2;
    final shrink = math.cos(latitude * math.pi / 180);
    City? best;
    var strongest = 0.0;
    for (final city in _cities) {
      final north = (city.latitude - latitude) * kmPerDegree;
      if (north.abs() > reachKm) continue;
      final turn = (city.longitude - longitude + 540) % 360 - 180;
      final east = turn * kmPerDegree * shrink;
      final squared = north * north + east * east;
      if (squared > reachKm * reachKm) continue;
      final pull =
          math.sqrt(city.thousands) / math.pow(math.sqrt(squared) + 5, 2);
      if (pull > strongest) (best, strongest) = (city, pull);
    }
    return best;
  }
}

/// The list as text, for whoever parses it on another isolate.
final citiesSourceProvider = Provider<Future<String> Function()>(
  (ref) =>
      () => rootBundle.loadString('assets/map/cities.tsv', cache: false),
  name: 'citiesSourceProvider',
);
