import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/speech/tiny_asr_pauses.dart';
import 'package:tinyasr/tinyasr.dart';

/// [milliseconds] of a tone, or of silence at [level] 0.
List<double> _sound(int milliseconds, double level) => [
  for (var i = 0; i < milliseconds * tinyAsrSampleRate ~/ 1000; i++)
    level * math.sin(i * 0.3),
];

Float32List _shorten(List<double> sound, {int block = 160000}) {
  final pauses = TinyAsrPauses();
  final out = <double>[];
  for (var i = 0; i < sound.length; i += block) {
    out.addAll(
      pauses.add(
        Float32List.fromList(
          sound.sublist(i, math.min(i + block, sound.length)),
        ),
      ),
    );
  }
  out.addAll(pauses.finish());
  return Float32List.fromList(out);
}

int _milliseconds(Float32List sound) =>
    sound.length * 1000 ~/ tinyAsrSampleRate;

void main() {
  test('a long pause becomes 320 ms and the speech around it stays', () {
    final speech = _sound(1000, 0.5);
    final short = _shorten([...speech, ..._sound(2000, 0), ...speech]);
    expect(_milliseconds(short), 2320);
    final expected = Float32List.fromList(speech);
    expect(short.sublist(0, speech.length), expected);
    expect(short.sublist(short.length - speech.length), expected);
  });

  test('a short pause, and speech that is only quiet, are kept', () {
    final sound = [
      ..._sound(1000, 0.5),
      ..._sound(360, 0),
      ..._sound(1000, 0.05),
      ..._sound(1000, 0.5),
    ];
    expect(_shorten(sound), Float32List.fromList(sound));
  });

  test('a pause is found in background noise', () {
    final speech = _sound(1000, 0.5);
    final short = _shorten([...speech, ..._sound(2000, 0.02), ...speech]);
    expect(_milliseconds(short), 2320);
  });

  test('of a long noisy silence whole blocks stay, or nearly nothing: never '
      'a pause the engine loses sentences at', () {
    final speech = _sound(5000, 0.5);
    final kept = [
      for (final seconds in [15, 30, 60, 120])
        _milliseconds(
              _shorten([
                ...speech,
                ..._sound(seconds * 1000, 0.01),
                ...speech,
              ]),
            ) -
            10000,
    ];
    expect(kept.take(2), [320, 320]);
    expect(kept.skip(2), everyElement(greaterThan(10000)));
    // The same before the first word.
    expect(
      _shorten([..._sound(30000, 0.01), ...speech]),
      hasLength(35 * tinyAsrSampleRate),
    );
  });

  test('a pause across blocks is one, and an uneven end is not lost', () {
    final sound = [
      ..._sound(1000, 0.5),
      ..._sound(2000, 0),
      ..._sound(1000, 0.5),
      0.25,
    ];
    final whole = _shorten(sound);
    expect(whole.last, 0.25);
    expect(_shorten(sound, block: 7001).length, whole.length);
    // Less than a frame at a time comes out once there is one.
    expect(_shorten(sound.sublist(0, 16000), block: 100), hasLength(16000));
  });

  test('silence at the very end is let go of when the recording is over', () {
    final pauses = TinyAsrPauses();
    final first = pauses.add(
      Float32List.fromList([..._sound(1000, 0.5), ..._sound(1000, 0)]),
    );
    expect(_milliseconds(first), 1000);
    expect(_milliseconds(pauses.finish()), 320);
  });
}
