import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:collection/collection.dart';

/// What of a vector tile a small map draws, least important first.
enum VectorTileKind { green, water, minorRoad, rail, road, mainRoad }

/// A name on a vector tile. The lower its `rank`, the larger the place.
typedef VectorTileLabel = ({Offset at, String name, int rank});

/// The name of a street, and the longest stretch of it that is about straight, for
/// the name to run along.
typedef VectorTileStreet = ({
  Offset from,
  Offset to,
  String name,
  VectorTileKind kind,
});

/// A tile of OpenStreetMap's vector map in the Shortbread schema, reduced to what
/// a small map shows of it. All geometry is in shares of the tile, 0 to 1.
class VectorTile {
  factory decode(Uint8List bytes) {
    final paths = {for (final kind in VectorTileKind.values) kind: Path()};
    final labels = <VectorTileLabel>[];
    final streets = <VectorTileStreet>[];
    final tile = _Reader(bytes);
    while (tile.next()) {
      tile.field == 3
          ? _layer(tile.bytes(), paths, labels, streets)
          : tile.skip();
    }
    labels.sort((a, b) => a.rank.compareTo(b.rank));
    return VectorTile._(paths, labels, _joined(streets));
  }

  const new _(this.paths, this.labels, this.streets);

  final Map<VectorTileKind, Path> paths;
  final List<VectorTileLabel> labels;
  final List<VectorTileStreet> streets;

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
    'streets' ||
    'street_labels' when _mainRoads.contains(kind) => VectorTileKind.mainRoad,
    'streets' ||
    'street_labels' when _roads.contains(kind) => VectorTileKind.road,
    'streets' ||
    'street_labels' when _minorRoads.contains(kind) => VectorTileKind.minorRoad,
    'streets' when _rails.contains(kind) => VectorTileKind.rail,
    _ => null,
  };

  static void _layer(
    Uint8List bytes,
    Map<VectorTileKind, Path> paths,
    List<VectorTileLabel> labels,
    List<VectorTileStreet> streets,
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
          'ocean', 'water_polygons', 'land', 'streets', 'street_labels', //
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
      final text = tags['name'];
      if (isLabels) {
        final rank = _places.indexOf(kind);
        final at = _trace(geometry, extent).lastOrNull?.last;
        if (rank >= 0 && text != null && at != null) {
          labels.add((at: at, name: text, rank: rank));
        }
      } else if (_kindOf(name, kind) case final kind?) {
        if (name != 'street_labels') {
          _trace(geometry, extent, paths[kind]);
        } else if (text != null) {
          final (from, to) = _straightest(_trace(geometry, extent));
          if (from != to) {
            streets.add((from: from, to: to, name: text, kind: kind));
          }
        }
      }
    }
  }

  /// The [streets] with each stretch as long as those of the same name that go on
  /// from it in line make it: a street comes in pieces, often from one crossing to the next.
  static List<VectorTileStreet> _joined(List<VectorTileStreet> streets) {
    final byName = groupBy(streets, (it) => it.name);
    return [
      for (final street in streets) _inLineWith(street, byName[street.name]!),
    ];
  }

  static VectorTileStreet _inLineWith(
    VectorTileStreet street,
    List<VectorTileStreet> pieces,
  ) {
    final (:from, :to, :name, :kind) = street;
    final on = (to - from) / (to - from).distance;
    double along(Offset at) => on.dx * (at - from).dx + on.dy * (at - from).dy;
    bool isInLine(Offset at) =>
        (on.dx * (at - from).dy - on.dy * (at - from).dx).abs() <= _inLine;
    final others = [
      for (final piece in pieces)
        if (isInLine(piece.from) && isInLine(piece.to))
          if (along(piece.from) < along(piece.to))
            (piece.from, piece.to)
          else
            (piece.to, piece.from),
    ];
    var (first, last) = (from, to);
    // Not across a gap: there is no street to name in it.
    for (var grows = true; grows;) {
      grows = false;
      for (final (start, end) in others) {
        if (along(start) > along(last) + _crossing ||
            along(end) < along(first) - _crossing) {
          continue;
        }
        if (along(start) < along(first)) (first, grows) = (start, true);
        if (along(end) > along(last)) (last, grows) = (end, true);
      }
    }
    return (from: first, to: last, name: name, kind: kind);
  }

  /// How far aside the lanes of a street are, or it bends, as a share of the tile.
  static const _inLine = 0.01;

  /// Two pieces of a street at a crossing are closer than this, which is much shorter
  /// than a name.
  static const _crossing = 0.05;

  /// The ends of the longest stretch of [lines] that is about straight.
  static (Offset, Offset) _straightest(List<List<Offset>> lines) {
    var longest = (Offset.zero, Offset.zero);
    for (final line in lines) {
      var from = line.first;
      var before = from;
      for (final at in line.skip(1)) {
        final way = before - from;
        final on = at - before;
        // It turns by more than some 10 degrees.
        if ((way.dx * on.dy - way.dy * on.dx).abs() >
            (way.dx * on.dx + way.dy * on.dy) * 0.2) {
          from = before;
        }
        if ((at - from).distanceSquared >
            (longest.$2 - longest.$1).distanceSquared) {
          longest = (from, at);
        }
        before = at;
      }
    }
    return longest;
  }

  /// Adds the lines and rings of [geometry] to [path]. Returns their points.
  static List<List<Offset>> _trace(
    _Reader geometry,
    int extent, [
    Path? path,
  ]) {
    final lines = <List<Offset>>[];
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
            final at = Offset(x / extent, y / extent);
            if (verb == 1) {
              path?.moveTo(at.dx, at.dy);
              lines.add([at]);
            } else {
              path?.lineTo(at.dx, at.dy);
              lines.lastOrNull?.add(at);
            }
          }
      }
    }
    return lines;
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
