import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/map/borders.dart';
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

  test('at a pole, every direction is near', () {
    final camp = Cities.parse('=Antarctica\nCamp\t-89.90\t100.00\t1\n');
    expect(camp.near(-89.9, -80)?.name, 'Camp');
    expect(camp.near(-89.5, 100)?.name, 'Camp');
    expect(camp.near(-89, 100), isNull);
  });

  group('placeAt', () {
    // Cut from the files of PlaceFiles, around the spots below.
    List<int> read(String name) =>
        File('test/test_data/places/$name').readAsBytesSync();
    final all = Cities.parse(
      utf8.decode(gzip.decode(read('cities.tsv.gz'))),
    );
    final borders = Borders.decode(
      Uint8List.fromList(read('borders.bin.gz')),
    );
    String? placeAt(double latitude, double longitude) {
      final place = all.placeAt(latitude, longitude, borders);
      return place == null
          ? null
          : '${place.town?.name}, ${place.region}, ${place.country}';
    }

    test('a spot next to a border is on its own side of it', () {
      // San Ysidro, north of the fence, and Tijuana, south of it.
      expect(
        placeAt(32.5440, -117.0300),
        endsWith('California, United States'),
      );
      expect(placeAt(32.5380, -117.0300), 'Tijuana, Baja California, Mexico');
      // Two towns that have grown together.
      expect(
        placeAt(47.6600, 9.1750),
        'Konstanz, Baden-Württemberg, Germany',
      );
      expect(placeAt(47.6500, 9.1750), 'Kreuzlingen, Thurgau, Switzerland');
      // The part of Italy that Switzerland is all around.
      expect(placeAt(45.9720, 8.9700), endsWith('Lombardy, Italy'));
      expect(placeAt(41.9022, 12.4533), endsWith('Vatican City'));
    });

    test('a spot far from any town still has its country and region', () {
      expect(placeAt(26, 3), 'null, In Salah, Algeria');
      expect(placeAt(72, -40), endsWith('Greenland'));
      expect(placeAt(-80, 20), 'null, , Antarctica');
    });

    test('the open sea is in no country', () {
      expect(placeAt(0, -30), isNull);
    });
  });

  test('a town across the date line is as near as any other', () {
    final island = Cities.parse('=Fiji\nIceport\t-16.80\t-179.95\t20\n');
    expect(island.near(-16.8, 179.95)?.name, 'Iceport');
  });
}
