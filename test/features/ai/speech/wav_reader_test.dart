import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/speech/wav_reader.dart';

import 'wav_test_utils.dart';

void main() {
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('wav-reader-test-');
  });
  tearDown(() => directory.delete(recursive: true));

  WavReader open(List<int> bytes) {
    final file = File('${directory.path}/audio.wav')..writeAsBytesSync(bytes);
    final reader = WavReader.open(file.path);
    addTearDown(reader.close);
    return reader;
  }

  test('reads mono samples in blocks until the audio ends', () {
    final reader = open(wavBytes([0, 16384, -32768, 32767, 8192]));
    expect(reader.sampleRate, 16000);
    expect(reader.read(2), [0, 0.5]);
    expect(reader.read(2), [-1, closeTo(1, 0.0001)]);
    expect(reader.read(2), [0.25]);
    expect(reader.read(2), isNull);
  });

  test('mixes channels down to one', () {
    final reader = open(
      wavBytes([16384, 0, -16384, -16384], channels: 2, sampleRate: 48000),
    );
    expect(reader.sampleRate, 48000);
    expect(reader.read(10), [0.25, -0.5]);
  });

  test('skips other chunks, padded to an even length', () {
    final extra = [...'LIST'.codeUnits, 3, 0, 0, 0, 1, 2, 3, 0];
    final reader = open(wavBytes([16384], extraChunk: extra));
    expect(reader.read(10), [0.5]);
  });

  test('reads what is on disk when the header claims more', () {
    final reader = open(wavBytes([16384, 16384], dataSize: 0xFFFFFFFF));
    expect(reader.read(10), [0.5, 0.5]);
    expect(reader.read(10), isNull);
  });

  final valid = wavBytes([1, 2]);
  for (final (name, bytes) in [
    ('an empty file', <int>[]),
    ('another format', List.filled(64, 1)),
    ('no audio chunk', valid.sublist(0, 36)),
    ('a cut-off format', [...valid.sublist(0, 16), 4, 0, 0, 0, 1, 0, 1, 0]),
    (
      'audio before its format',
      [...valid.sublist(0, 12), ...valid.sublist(36)],
    ),
    ('24-bit audio', wavBytes([1], bits: 24)),
    ('float audio', wavBytes([1], encoding: 3)),
    ('no channels', wavBytes([1], channels: 0)),
    ('no sample rate', wavBytes([1], sampleRate: 0)),
  ]) {
    test('refuses $name', () {
      expect(() => open(bytes), throwsFormatException);
    });
  }

  test('blocks are independent of the file buffer', () {
    final reader = open(wavBytes([16384, 8192]));
    final first = reader.read(1)!;
    reader.read(1);
    expect(first, Float32List.fromList([0.5]));
  });
}
