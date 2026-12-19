import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/features/tts/engine/wav_writer.dart';

void main() {
  group('wavHeader', () {
    test('a stream of unknown length says 0xFFFFFFFF for both lengths and '
        'otherwise matches the header of a whole clip', () {
      final streamed = wavHeader(24000);
      final whole = wavHeader(24000, dataBytes: 480);
      final bd = ByteData.sublistView(streamed);

      expect(streamed.length, 44);
      expect(bd.getUint32(4, Endian.little), 0xFFFFFFFF);
      expect(bd.getUint32(40, Endian.little), 0xFFFFFFFF);
      expect(ByteData.sublistView(whole).getUint32(4, Endian.little), 36 + 480);
      expect(ByteData.sublistView(whole).getUint32(40, Endian.little), 480);
      // Everything but the two length fields is the same header.
      expect(streamed.sublist(8, 40), whole.sublist(8, 40));
      expect(bd.getUint32(24, Endian.little), 24000);
    });
  });

  group('encodePcm16', () {
    test('writes 2 little-endian bytes per sample, with no header, as the '
        'samples that follow a streamed header', () {
      final pcm = encodePcm16([0, 1, -1]);
      expect(pcm, hasLength(6));
      final data = ByteData.sublistView(pcm);
      expect(data.getInt16(0, Endian.little), 0);
      expect(data.getInt16(2, Endian.little), 32767);
      expect(data.getInt16(4, Endian.little), -32767);
      expect(encodeWavBytes([0, 1, -1], 44100).sublist(44), pcm);
    });
  });

  group('encodeWavBytes', () {
    test('writes a 44-byte header plus 2 bytes per sample', () {
      final bytes = encodeWavBytes([0, 0, 0], 44100);
      expect(bytes.length, 44 + 3 * 2);
    });

    test('emits a valid RIFF/WAVE/fmt/data header for the sample rate', () {
      final bytes = encodeWavBytes([0, 0], 44100);
      final bd = ByteData.sublistView(bytes);

      String tag(int start) =>
          String.fromCharCodes(bytes.sublist(start, start + 4));
      expect(tag(0), 'RIFF');
      expect(bd.getUint32(4, Endian.little), 36 + 4); // chunk size
      expect(tag(8), 'WAVE');
      expect(tag(12), 'fmt ');
      expect(bd.getUint16(20, Endian.little), 1); // PCM
      expect(bd.getUint16(22, Endian.little), 1); // mono
      expect(bd.getUint32(24, Endian.little), 44100); // sample rate
      expect(bd.getUint32(28, Endian.little), 44100 * 2); // byte rate
      expect(bd.getUint16(32, Endian.little), 2); // block align
      expect(bd.getUint16(34, Endian.little), 16); // bits per sample
      expect(tag(36), 'data');
      expect(bd.getUint32(40, Endian.little), 4); // data size
    });

    test('quantizes and clamps samples to signed 16-bit', () {
      final bytes = encodeWavBytes([0, 1, -1, 2, -2], 16000);
      final bd = ByteData.sublistView(bytes);
      int sampleAt(int i) => bd.getInt16(44 + i * 2, Endian.little);

      expect(sampleAt(0), 0);
      expect(sampleAt(1), 32767); // 1.0
      expect(sampleAt(2), -32767); // -1.0
      expect(sampleAt(3), 32767); // clamped from 2.0
      expect(sampleAt(4), -32767); // clamped from -2.0
    });
  });

  group('properties', () {
    // Samples from well outside [-1, 1] in steps of 1/10000.
    final sample = glados.any.intInRange(-20000, 20001).map((i) => i / 10000);

    glados.Glados2(
      glados.any.listWithLengthInRange(0, 200, sample),
      glados.any.choose([8000, 16000, 24000, 44100]),
      glados.ExploreConfig(numRuns: 150),
    ).test(
      'header sizes agree and samples round-trip within one step',
      (samples, sampleRate) {
        final bytes = encodeWavBytes(samples, sampleRate);
        final data = ByteData.sublistView(bytes);

        expect(bytes, hasLength(44 + 2 * samples.length));
        expect(data.getUint32(4, Endian.little), bytes.length - 8);
        expect(data.getUint32(24, Endian.little), sampleRate);
        expect(data.getUint32(28, Endian.little), sampleRate * 2);
        expect(data.getUint32(40, Endian.little), 2 * samples.length);

        for (final (i, s) in samples.indexed) {
          final decoded = data.getInt16(44 + 2 * i, Endian.little) / 32767;
          expect(
            (decoded - s.clamp(-1.0, 1.0)).abs(),
            lessThanOrEqualTo(1 / 32767),
          );
        }
      },
      tags: 'glados',
    );
  });
}
