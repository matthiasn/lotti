import 'dart:isolate';
import 'dart:typed_data';

import 'package:lotti/features/ai/speech/audio_resampler.dart';
import 'package:lotti/features/ai/speech/wav_reader.dart';
import 'package:lotti/features/ai/speech/wav_writer.dart';
import 'package:tinyasr/tinyasr.dart' show tinyAsrSampleRate;

/// Writes the WAV at [inputPath] to [outputPath] as the mono 16 kHz speech
/// recognition works on, a third of the size of a 48 kHz one or less. Runs in
/// a worker isolate and block by block, so its length costs no memory.
Future<void> shrinkWav({
  required String inputPath,
  required String outputPath,
}) => Isolate.run(() => _shrink(inputPath, outputPath));

void _shrink(String inputPath, String outputPath) {
  final wav = WavReader.open(inputPath);
  try {
    final output = WavWriter(
      outputPath,
      sampleRate: tinyAsrSampleRate,
      channels: 1,
    );
    try {
      final resampler = AudioResampler(
        from: wav.sampleRate,
        to: tinyAsrSampleRate,
      );
      for (
        var block = wav.read(wav.sampleRate);
        block != null;
        block = wav.read(wav.sampleRate)
      ) {
        output.add(_pcm16(resampler.add(block)));
      }
      output.add(_pcm16(resampler.finish()));
    } finally {
      output.close();
    }
  } finally {
    wav.close();
  }
}

Uint8List _pcm16(Float32List samples) {
  final data = ByteData(samples.length * 2);
  for (var i = 0; i < samples.length; i++) {
    final value = (samples[i] * 32768).round().clamp(-32768, 32767);
    data.setInt16(i * 2, value, Endian.little);
  }
  return data.buffer.asUint8List();
}
