import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/map/cities.dart';

void main() {
  final cities = Cities.parse(File('assets/map/cities.tsv').readAsStringSync());

  String? at(double latitude, double longitude) {
    final city = cities.near(latitude, longitude);
    return city == null ? null : '${city.name}, ${city.country}';
  }

  test('a spot is named by the town it is in', () {
    expect(at(64.175, -51.735), 'Nuuk, Greenland');
    expect(at(29.979, 31.134), 'Giza, Egypt');
    expect(at(-22.949, -43.157), 'Rio de Janeiro, Brazil');
  });

  test('a large town wins over the small one beside it, within reason', () {
    // Blankenese and Altona are Hamburg, Potsdam is not Berlin.
    expect(at(53.557, 9.809), 'Hamburg, Germany');
    expect(at(53.55, 9.935), 'Hamburg, Germany');
    expect(at(52.400, 13.050), 'Potsdam, Germany');
  });

  test('a town reaches as far as its people need', () {
    double km(double latitude, double longitude) =>
        cities.near(latitude, longitude)!.radius / 1000;

    expect(km(53.55, 9.99), closeTo(14, 1));
    expect(km(64.175, -51.735), closeTo(1.4, 0.2));
    final village = Cities.parse('=Fiji\nIceport\t-16.80\t179.95\t1\n');
    expect(village.near(-16.8, 179.95)!.radius, 1000);
  });

  test('the open sea is near no town', () {
    expect(at(0, -30), isNull);
  });

  test('a town across the date line is as near as any other', () {
    final island = Cities.parse('=Fiji\nIceport\t-16.80\t-179.95\t20\n');
    expect(island.near(-16.8, 179.95)?.name, 'Iceport');
  });
}
