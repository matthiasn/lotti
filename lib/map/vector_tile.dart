import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

/// What of a vector tile a small map draws, least important first.
enum VectorTileKind { green, water, minorRoad, rail, road, mainRoad }

/// A name on a vector tile. The lower its `rank`, the larger the place.
typedef VectorTileLabel = ({Offset at, String name, int rank});

/// A tile of OpenStreetMap's vector map in the Shortbread schema, reduced to what
/// a small map shows of it. All geometry is in shares of the tile, 0 to 1.
class VectorTile {
  factory decode(Uint8List bytes) {
    final paths = {for (final kind in VectorTileKind.values) kind: Path()};
    final labels = <VectorTileLabel>[];
    final tile = _Reader(bytes);
    while (tile.next()) {
      tile.field == 3 ? _layer(tile.bytes(), paths, labels) : tile.skip();
    }
    labels.sort((a, b) => a.rank.compareTo(b.rank));
    return VectorTile._(paths, labels);
  }

  const new _(this.paths, this.labels);

  final Map<VectorTileKind, Path> paths;
  final List<VectorTileLabel> labels;

  static const _green = {
    'park', 'forest', 'grass', 'garden', 'grassland', 'meadow', 'scrub', //
    'cemetery', 'allotments', 'recreation_ground', 'village_green', 'heath',
  };
  static const _mainRoads = {'motorway', 'trunk', 'primary'};
  static const _roads = {'secondary', 'tertiary'};
  static const _minorRoads = {'residential', 'unclassified', 'living_street'};
  static const _rails = {'rail', 'light_rail'};
  static const _places = [
    'capital', 'state_capital', 'city', 'town', 'village', 'suburb', //
    'quarter', 'neighbourhood',
  ];

  static VectorTileKind? _kindOf(String layer, String kind) => switch (layer) {
    'ocean' || 'water_polygons' => VectorTileKind.water,
    'land' when _green.contains(kind) => VectorTileKind.green,
    'streets' when _mainRoads.contains(kind) => VectorTileKind.mainRoad,
    'streets' when _roads.contains(kind) => VectorTileKind.road,
    'streets' when _minorRoads.contains(kind) => VectorTileKind.minorRoad,
    'streets' when _rails.contains(kind) => VectorTileKind.rail,
    _ => null,
  };

  static void _layer(
    Uint8List bytes,
    Map<VectorTileKind, Path> paths,
    List<VectorTileLabel> labels,
  ) {
    var name = '';
    var extent = 4096;
    final features = <Uint8List>[];
    final keys = <String>[];
    final values = <String?>[];
    final layer = _Reader(bytes);
    while (layer.next()) {
      switch (layer.field) {
        case 1:
          name = utf8.decode(layer.bytes());
        case 2:
          features.add(layer.bytes());
        case 3:
          keys.add(utf8.decode(layer.bytes()));
        case 4:
          String? text;
          final value = _Reader(layer.bytes());
          while (value.next()) {
            value.field == 1 ? text = utf8.decode(value.bytes()) : value.skip();
          }
          values.add(text);
        case 5:
          extent = layer.varint();
        default:
          layer.skip();
      }
    }
    final isLabels = name == 'place_labels';
    if (!isLabels &&
        !const {
          'ocean', 'water_polygons', 'land', 'streets', //
        }.contains(name)) {
      return;
    }
    for (final bytes in features) {
      final tags = <String, String?>{};
      var geometry = _Reader(Uint8List(0));
      final feature = _Reader(bytes);
      while (feature.next()) {
        switch (feature.field) {
          case 2:
            final pairs = _Reader(feature.bytes());
            while (pairs.hasMore) {
              tags[keys[pairs.varint()]] = values[pairs.varint()];
            }
          case 4:
            geometry = _Reader(feature.bytes());
          default:
            feature.skip();
        }
      }
      final kind = tags['kind'] ?? '';
      if (isLabels) {
        final rank = _places.indexOf(kind);
        final path = _trace(geometry, extent, null);
        final text = tags['name'];
        if (rank >= 0 && text != null) {
          labels.add((at: path, name: text, rank: rank));
        }
      } else if (_kindOf(name, kind) case final kind?) {
        _trace(geometry, extent, paths[kind]);
      }
    }
  }

  /// Adds the lines and rings of [geometry] to [path]. Returns its last point.
  static Offset _trace(_Reader geometry, int extent, Path? path) {
    var x = 0;
    var y = 0;
    while (geometry.hasMore) {
      final command = geometry.varint();
      final count = command >> 3;
      switch (command & 7) {
        case 7:
          path?.close();
        case final verb:
          for (var i = 0; i < count; i++) {
            x += geometry.signed();
            y += geometry.signed();
            verb == 1
                ? path?.moveTo(x / extent, y / extent)
                : path?.lineTo(x / extent, y / extent);
          }
      }
    }
    return Offset(x / extent, y / extent);
  }
}

/// Reads the wire format of protocol buffers.
class _Reader {
  new(this._bytes);

  final Uint8List _bytes;
  int _at = 0;
  int _wire = 0;
  int field = 0;

  bool get hasMore => _at < _bytes.length;

  bool next() {
    if (!hasMore) return false;
    final tag = varint();
    field = tag >> 3;
    _wire = tag & 7;
    return true;
  }

  int varint() {
    var value = 0;
    for (var shift = 0; ; shift += 7) {
      final byte = _bytes[_at++];
      value |= (byte & 0x7f) << shift;
      if (byte < 0x80) return value;
    }
  }

  int signed() {
    final value = varint();
    return (value >> 1) ^ -(value & 1);
  }

  Uint8List bytes() {
    final length = varint();
    return Uint8List.sublistView(_bytes, _at, _at += length);
  }

  void skip() {
    switch (_wire) {
      case 0:
        varint();
      case 1:
        _at += 8;
      case 2:
        bytes();
      case 5:
        _at += 4;
      default:
        throw FormatException('Unknown wire type $_wire');
    }
  }
}
