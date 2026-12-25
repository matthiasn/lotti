import 'dart:convert';
import 'dart:typed_data';

/// Something on a vector tile. `geometry` is in the commands of the format,
/// which [tileMove], [tileLines] and [tileClose] write.
typedef TileFeature = ({Map<String, String> tags, List<int> geometry});

/// A vector tile with these layers, as the server writes it.
Uint8List vectorTileBytes(
  Map<String, List<TileFeature>> layers, {
  int extent = 4096,
}) => Uint8List.fromList([
  for (final MapEntry(key: name, value: features) in layers.entries)
    ..._bytes(3, _layer(name, features, extent)),
]);

List<int> tileMove(int x, int y) => [1 << 3 | 1, _zigzag(x), _zigzag(y)];

/// Lines on by each of [steps].
List<int> tileLines(List<(int, int)> steps) => [
  steps.length << 3 | 2,
  for (final (x, y) in steps) ...[_zigzag(x), _zigzag(y)],
];

const List<int> tileClose = [1 << 3 | 7];

int _zigzag(int value) => value < 0 ? -2 * value - 1 : 2 * value;

List<int> _varint(int value) =>
    value < 0x80 ? [value] : [value & 0x7f | 0x80, ..._varint(value >> 7)];

List<int> _bytes(int field, List<int> bytes) => [
  ..._varint(field << 3 | 2),
  ..._varint(bytes.length),
  ...bytes,
];

List<int> _number(int field, int value) => [
  ..._varint(field << 3),
  ..._varint(value),
];

List<int> _layer(String name, List<TileFeature> features, int extent) {
  final keys = <String>{for (final it in features) ...it.tags.keys}.toList();
  final values = <String>{
    for (final it in features) ...it.tags.values,
  }.toList();
  return [
    ..._number(15, 2),
    ..._bytes(1, utf8.encode(name)),
    for (final (:tags, :geometry) in features)
      ..._bytes(2, [
        ..._number(1, 7),
        // What a later version of the format may add.
        ..._bytes(9, [1, 2, 3]),
        ..._bytes(2, [
          for (final MapEntry(:key, :value) in tags.entries) ...[
            ..._varint(keys.indexOf(key)),
            ..._varint(values.indexOf(value)),
          ],
        ]),
        ..._bytes(4, [for (final it in geometry) ..._varint(it)]),
      ]),
    for (final key in keys) ..._bytes(3, utf8.encode(key)),
    for (final value in values) ..._bytes(4, _bytes(1, utf8.encode(value))),
    // A value that is a number, which no text of ours is.
    ..._bytes(4, [3 << 3 | 1, 0, 0, 0, 0, 0, 0, 0, 0]),
    ..._bytes(4, [2 << 3 | 5, 0, 0, 0, 0]),
    ..._number(5, extent),
  ];
}
