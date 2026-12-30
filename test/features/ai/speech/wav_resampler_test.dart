import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/speech/wav_reader.dart';
import 'package:lotti/features/ai/speech/wav_resampler.dart';

import 'wav_test_utils.dart';

void main() {
  late Directory directory;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('wav-resampler-test-');
    addTearDown(() => directory.deleteSync(recursive: true));
  });

  test('stereo 48 kHz becomes mono 16 kHz with the same sound and '
      'length', () async {
    const seconds = 2.5;
    final input = File('${directory.path}/in.wav')
      ..writeAsBytesSync(
        wavBytes(
          [
            for (var i = 0; i < seconds * 48000; i++)
              for (var channel = 0; channel < 2; channel++)
                (math.sin(2 * math.pi * 440 * i / 48000) * 16384).round(),
          ],
          sampleRate: 48000,
          channels: 2,
        ),
      );
    final output = '${directory.path}/out.wav';
    await shrinkWav(inputPath: input.path, outputPath: output);

    final wav = WavReader.open(output);
    addTearDown(wav.close);
    expect(wav.sampleRate, 16000);
    expect(wav.remaining.inMilliseconds, closeTo(2500, 2));
    final samples = wav.read(100000)!;
    // Away from the ends, which fade into silence.
    for (var i = 1000; i < 39000; i += 7) {
      expect(
        samples[i],
        closeTo(math.sin(2 * math.pi * 440 * i / 16000) / 2, 0.01),
        reason: 'sample $i',
      );
    }
    expect(File(output).lengthSync() * 5, lessThan(input.lengthSync()));
  });

  test('what is not a WAV fails', () async {
    final input = File('${directory.path}/in.wav')..writeAsStringSync('m4a');
    await expectLater(
      shrinkWav(inputPath: input.path, outputPath: '${directory.path}/out'),
      throwsFormatException,
    );
  });
}
