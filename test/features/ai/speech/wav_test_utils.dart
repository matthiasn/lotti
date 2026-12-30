import 'dart:typed_data';

/// A WAV file of interleaved 16-bit [samples]. The header fields can be set
/// to values that do not match, for tests of what a reader refuses.
Uint8List wavBytes(
  List<int> samples, {
  int sampleRate = 16000,
  int channels = 1,
  int bits = 16,
  int encoding = 1,
  int? dataSize,
  List<int> extraChunk = const [],
}) {
  List<int> uint32(int value) =>
      (ByteData(4)..setUint32(0, value, Endian.little)).buffer.asUint8List();
  List<int> uint16(int value) =>
      (ByteData(2)..setUint16(0, value, Endian.little)).buffer.asUint8List();
  final data = Int16List.fromList(samples).buffer.asUint8List();
  return Uint8List.fromList([
    ...'RIFF'.codeUnits,
    ...uint32(36 + extraChunk.length + data.length),
    ...'WAVEfmt '.codeUnits,
    ...uint32(16),
    ...uint16(encoding),
    ...uint16(channels),
    ...uint32(sampleRate),
    ...uint32(sampleRate * channels * 2),
    ...uint16(channels * 2),
    ...uint16(bits),
    ...extraChunk,
    ...'data'.codeUnits,
    ...uint32(dataSize ?? data.length),
    ...data,
  ]);
}
