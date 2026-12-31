import 'dart:convert';
import 'dart:typed_data';

/// The boxes of an MP4 file, or of one of its boxes.
List<(String, Uint8List)> mp4Boxes(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  final boxes = <(String, Uint8List)>[];
  for (var at = 0; at < bytes.length;) {
    final size = data.getUint32(at);
    boxes.add((
      latin1.decode(bytes.sublist(at + 4, at + 8)),
      Uint8List.sublistView(bytes, at + 8, at + size),
    ));
    at += size;
  }
  return boxes;
}

Uint8List mp4Box(Uint8List bytes, List<String> path) => path.fold(
  bytes,
  (inner, type) => mp4Boxes(inner).firstWhere((box) => box.$1 == type).$2,
);

typedef Mp4Video = ({
  int width,
  int height,
  double seconds,
  List<Uint8List> samples,

  /// The numbers of the pictures a player can start from, counted from one.
  List<int> whole,
});

Mp4Video readMp4(Uint8List file) {
  ByteData box(List<String> path) => ByteData.sublistView(mp4Box(file, path));
  const table = ['moov', 'trak', 'mdia', 'minf', 'stbl'];
  final track = box(['moov', 'trak', 'tkhd']);
  final head = box(['moov', 'mvhd']);
  final sizes = box([...table, 'stsz']);
  final chunks = box([...table, 'stco']);
  final whole = box([...table, 'stss']);
  final samples = <Uint8List>[];
  // All of them lie one after the other.
  var at = chunks.getUint32(8);
  final data = ByteData.sublistView(file);
  for (var i = 0; i < sizes.getUint32(8); i++) {
    final size = sizes.getUint32(12 + 4 * i);
    if (data.getUint32(at) != size - 4) throw StateError('no unit at $at');
    samples.add(Uint8List.sublistView(file, at + 4, at + size));
    at += size;
  }
  return (
    width: track.getUint32(track.lengthInBytes - 8) >> 16,
    height: track.getUint32(track.lengthInBytes - 4) >> 16,
    seconds: head.getUint32(16) / head.getUint32(12),
    samples: samples,
    whole: [
      for (var i = 0; i < whole.getUint32(4); i++) whole.getUint32(8 + 4 * i),
    ],
  );
}
