import 'dart:math' as math;
import 'dart:typed_data';

/// Changes the sample rate of mono audio given block by block.
///
/// A windowed-sinc filter that cuts off below half the lower of the two
/// rates, so sound above what the output can hold is removed instead of
/// folding back into the speech.
class AudioResampler {
  factory({required int from, required int to}) {
    final divisor = from.gcd(to);
    final up = to ~/ divisor;
    final down = from ~/ divisor;
    // How far the filter reaches to each side, in input samples.
    final reach = (_zeroCrossings * math.max(1, down / up)).ceil();
    return AudioResampler._(
      up,
      down,
      reach,
      [
        for (var phase = 0; phase < up; phase++)
          _filter(phase / up, reach, math.min(1, up / down)),
      ],
    );
  }

  new _(this._up, this._down, this._reach, this._filters)
    : _pending = Float32List(_reach);

  static const _zeroCrossings = 16;

  final int _up;
  final int _down;
  final int _reach;

  /// One filter for each fraction of an input sample an output can fall on.
  final List<Float32List> _filters;

  /// Input still needed, starting [_reach] samples before the next output's.
  Float32List _pending;

  /// The next output's position past `_pending[_reach]`, in 1/[_up] samples.
  int _position = 0;

  static Float32List _filter(double offset, int reach, double cutoff) {
    final weights = Float32List(reach * 2);
    var sum = 0.0;
    for (var i = 0; i < weights.length; i++) {
      final distance = i - reach + 1 - offset;
      final x = distance * cutoff * math.pi;
      final sinc = x == 0 ? 1.0 : math.sin(x) / x;
      final window = 0.5 + 0.5 * math.cos(math.pi * distance / reach);
      sum += weights[i] = sinc * window;
    }
    for (var i = 0; i < weights.length; i++) {
      weights[i] /= sum;
    }
    return weights;
  }

  /// Takes the next block and returns the output it completes.
  Float32List add(Float32List samples) {
    final input = Float32List(_pending.length + samples.length)
      ..setAll(0, _pending)
      ..setAll(_pending.length, samples);
    final output = <double>[];
    while (true) {
      final center = _reach + _position ~/ _up;
      if (center + _reach >= input.length) break;
      final filter = _filters[_position % _up];
      final first = center - _reach + 1;
      var value = 0.0;
      for (var i = 0; i < filter.length; i++) {
        value += filter[i] * input[first + i];
      }
      output.add(value);
      _position += _down;
    }
    final used = math.min(_position ~/ _up, input.length - _reach);
    _position -= used * _up;
    _pending = Float32List.sublistView(input, used);
    return Float32List.fromList(output);
  }

  /// The output still held back when no more input follows.
  Float32List finish() => add(Float32List(_reach));
}
