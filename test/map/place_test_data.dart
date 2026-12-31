import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:lotti/map/place_files.dart';

/// Cut from the real files of [PlaceFiles], around the spots the tests ask for:
/// Nuuk, Paris, Hamburg, both sides of some borders, and others.
PlaceData realPlaces() {
  Uint8List read(String name) =>
      File('test/test_data/places/$name').readAsBytesSync();
  return (towns: read('cities.tsv.gz'), borders: read('borders.bin.gz'));
}

/// The towns of [list], in the layout of `cities.tsv`, without any borders.
PlaceData placesOf(String list) => (
  towns: Uint8List.fromList(gzip.encode(utf8.encode(list))),
  borders: Uint8List.fromList(gzip.encode(const [])),
);
