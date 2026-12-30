import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/speech/audio_resampler.dart';

Float32List _tone(double hertz, int rate, int samples) => Float32List.fromList([
  for (var i = 0; i < samples; i++) math.sin(2 * math.pi * hertz * i / rate),
]);

List<double> _resample(Float32List input, int from, int block) {
  final resampler = AudioResampler(from: from, to: 16000);
  final output = <double>[];
  for (var start = 0; start < input.length; start += block) {
    output.addAll(
      resampler.add(
        Float32List.sublistView(
          input,
          start,
          math.min(start + block, input.length),
        ),
      ),
    );
  }
  return output..addAll(resampler.finish());
}

/// The largest sample away from the edges, where the filter sees silence.
double _peak(List<double> samples) => samples
    .sublist(200, samples.length - 200)
    .fold(0, (peak, sample) => math.max(peak, sample.abs()));

void main() {
  for (final rate in [8000, 16000, 44100, 48000]) {
    test('a speech tone at $rate Hz keeps its pitch, level and time', () {
      final output = _resample(_tone(440, rate, rate), rate, 4096);
      expect(output.length, closeTo(16000, 1));
      final expected = _tone(440, 16000, output.length);
      for (var i = 200; i < output.length - 200; i++) {
        expect(output[i], closeTo(expected[i], 0.01), reason: 'sample $i');
      }
    });
  }

  test('sound the output cannot hold is removed, not folded back', () {
    expect(
      _peak(_resample(_tone(12000, 48000, 48000), 48000, 4096)),
      lessThan(0.01),
    );
  });

  test('how the input is cut into blocks changes nothing', () {
    final input = _tone(700, 44100, 9000);
    final whole = _resample(input, 44100, input.length);
    for (final block in [1, 7, 1000]) {
      final parts = _resample(input, 44100, block);
      expect(parts, whole, reason: 'blocks of $block');
    }
  });
}
