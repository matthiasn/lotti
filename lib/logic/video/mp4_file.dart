import 'dart:convert';
import 'dart:typed_data';

/// One picture of a video. A player can start at one that `isWhole`.
typedef VideoSample = ({Uint8List nal, bool isWhole});

/// An MP4 file with one silent H.264 track, whose head comes first so that it
/// plays while it is still loading.
Uint8List mp4Of(
  List<VideoSample> samples, {
  required int width,
  required int height,
  required int framesPerSecond,
  required Uint8List sequence,
  required Uint8List pictures,
}) {
  // Of a second, for all durations in the file.
  final scale = framesPerSecond * 1000;
  final duration = samples.length * 1000;
  final type = _box('ftyp', [
    ...ascii.encode('isom'),
    ..._u32(512),
    ...ascii.encode('isomiso2avc1mp41'),
  ]);
  Uint8List head(int dataAt) => _box('moov', [
    ..._full('mvhd', 0, 0, [
      ..._u32(0),
      ..._u32(0),
      ..._u32(scale),
      ..._u32(duration),
      ..._u32(0x10000),
      ..._u16(0x100),
      ...List.filled(10, 0),
      ..._matrix,
      ...List.filled(24, 0),
      ..._u32(2),
    ]),
    ..._box('trak', [
      ..._full('tkhd', 0, 3, [
        ..._u32(0),
        ..._u32(0),
        ..._u32(1),
        ..._u32(0),
        ..._u32(duration),
        ...List.filled(16, 0),
        ..._matrix,
        ..._u32(width << 16),
        ..._u32(height << 16),
      ]),
      ..._box('mdia', [
        ..._full('mdhd', 0, 0, [
          ..._u32(0),
          ..._u32(0),
          ..._u32(scale),
          ..._u32(duration),
          // The language is not known.
          ..._u16(0x55C4),
          ..._u16(0),
        ]),
        ..._full('hdlr', 0, 0, [
          ..._u32(0),
          ...ascii.encode('vide'),
          ...List.filled(12, 0),
          ...ascii.encode('Video'),
          0,
        ]),
        ..._box('minf', [
          ..._full('vmhd', 0, 1, List.filled(8, 0)),
          ..._box(
            'dinf',
            _full('dref', 0, 0, [
              ..._u32(1),
              ..._full('url ', 0, 1, const []),
            ]),
          ),
          ..._box('stbl', [
            ..._full('stsd', 0, 0, [
              ..._u32(1),
              ..._look(width, height, sequence, pictures),
            ]),
            ..._full('stts', 0, 0, [
              ..._u32(1),
              ..._u32(samples.length),
              ..._u32(1000),
            ]),
            ..._full('stss', 0, 0, [
              ..._u32(samples.where((it) => it.isWhole).length),
              for (final (index, sample) in samples.indexed)
                if (sample.isWhole) ..._u32(index + 1),
            ]),
            ..._full('stsc', 0, 0, [
              ..._u32(1),
              ..._u32(1),
              ..._u32(samples.length),
              ..._u32(1),
            ]),
            ..._full('stsz', 0, 0, [
              ..._u32(0),
              ..._u32(samples.length),
              for (final sample in samples) ..._u32(sample.nal.length + 4),
            ]),
            ..._full('stco', 0, 0, [..._u32(1), ..._u32(dataAt)]),
          ]),
        ]),
      ]),
    ]),
  ]);

  final dataAt = type.length + head(0).length + 8;
  final file = BytesBuilder(copy: false)
    ..add(type)
    ..add(head(dataAt));
  final size = samples.fold(8, (sum, it) => sum + it.nal.length + 4);
  file
    ..add(_u32(size))
    ..add(ascii.encode('mdat'));
  for (final (:nal, isWhole: _) in samples) {
    file
      ..add(_u32(nal.length))
      ..add(nal);
  }
  return file.takeBytes();
}

/// What the pictures are coded as, and their colours: those of HD video.
Uint8List _look(
  int width,
  int height,
  Uint8List sequence,
  Uint8List pictures,
) => _box('avc1', [
  ...List.filled(6, 0),
  ..._u16(1),
  ...List.filled(16, 0),
  ..._u16(width),
  ..._u16(height),
  ..._u32(0x480000),
  ..._u32(0x480000),
  ..._u32(0),
  ..._u16(1),
  ...List.filled(32, 0),
  ..._u16(24),
  ..._u16(0xFFFF),
  ..._box('avcC', [
    1,
    ...sequence.sublist(1, 4),
    0xFF,
    0xE1,
    ..._u16(sequence.length),
    ...sequence,
    1,
    ..._u16(pictures.length),
    ...pictures,
  ]),
  ..._box('colr', [
    ...ascii.encode('nclx'),
    ..._u16(1),
    ..._u16(1),
    ..._u16(1),
    0,
  ]),
]);

final List<int> _matrix = [
  for (final value in const [0x10000, 0, 0, 0, 0x10000, 0, 0, 0, 0x40000000])
    ..._u32(value),
];

Uint8List _box(String type, List<int> body) => Uint8List.fromList([
  ..._u32(body.length + 8),
  ...ascii.encode(type),
  ...body,
]);

Uint8List _full(String type, int version, int flags, List<int> body) =>
    _box(type, [..._u32(version << 24 | flags), ...body]);

List<int> _u16(int value) => [value >> 8 & 0xFF, value & 0xFF];
List<int> _u32(int value) => [..._u16(value >> 16), ..._u16(value)];
