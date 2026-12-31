import 'dart:math' as math;
import 'dart:typed_data';

import 'package:tinyasr/tinyasr.dart';

/// Shortens the pauses of a recording given block by block.
///
/// Most TinyASR packs cannot hear where a sentence ends, and read on through
/// a pause as one piece. After a pause of a second or two they may leave out
/// the sentences before it, without a sign that anything is missing. With
/// short pauses they keep everything.
///
/// Only the middle of a pause goes: [_kept] of it stays on either side, and
/// sound counts as a pause only when it is far below the speech around it, or
/// is close to the recording's background noise. In a silence that lasts for
/// blocks the speech is forgotten, and whole blocks of noise go on as they are:
/// the engine takes a pause that long for the end of a sentence itself.
class TinyAsrPauses {
  /// A stretch of sound judged as one, 40 ms.
  static const int _frame = tinyAsrSampleRate ~/ 25;

  /// Frames kept at each end of a pause, 160 ms.
  static const _kept = 4;

  /// Frames of quiet that make a pause, 400 ms.
  static const _shortest = 10;

  /// How loud the speech lately was.
  double _loud = 0;

  /// Samples of the last block that did not fill a frame.
  Float32List _rest = Float32List(0);

  /// The first frames of the quiet that goes on now.
  final List<Float32List> _start = [];

  /// The last [_kept] frames of a quiet longer than [_start] holds.
  final List<Float32List> _end = [];

  /// What of [samples], and of the sound held back before, can go on.
  Float32List add(Float32List samples) {
    final sound = Float32List(_rest.length + samples.length)
      ..setAll(0, _rest)
      ..setAll(_rest.length, samples);
    final frames = [
      for (var i = 0; i + _frame <= sound.length; i += _frame)
        Float32List.sublistView(sound, i, i + _frame),
    ];
    _rest = sound.sublist(frames.length * _frame);
    if (frames.isEmpty) return Float32List(0);

    final levels = frames.map(_level).toList();
    final quiet = _quietBelow(levels);
    final out = <Float32List>[];
    for (final (index, frame) in frames.indexed) {
      if (levels[index] < quiet) {
        _hold(frame);
      } else {
        _release(out);
        out.add(frame);
      }
    }
    return _join(out);
  }

  /// The sound still held back, once the recording is over.
  Float32List finish() {
    final out = <Float32List>[];
    _release(out);
    out.add(_rest);
    _rest = Float32List(0);
    return _join(out);
  }

  /// The level below which one of the frames with these [levels] is a pause:
  /// 34 dB below the speech, or, in a noisy recording, twice its background
  /// but never less than 20 dB below the speech.
  double _quietBelow(List<double> levels) {
    final sorted = [...levels]..sort();
    final loud = sorted[sorted.length * 9 ~/ 10];
    final background = sorted[sorted.length ~/ 10];
    _loud = math.max(loud, _loud / 2);
    return math.max(_loud * 0.02, math.min(_loud * 0.1, background * 2));
  }

  void _hold(Float32List frame) {
    if (_start.length < _shortest) {
      _start.add(frame);
      return;
    }
    _end.add(frame);
    if (_end.length > _kept) _end.removeAt(0);
  }

  void _release(List<Float32List> out) {
    if (_start.length < _shortest) {
      out.addAll(_start);
    } else {
      final held = [..._start, ..._end];
      out
        ..addAll(held.take(_kept))
        ..addAll(held.skip(held.length - _kept));
    }
    _start.clear();
    _end.clear();
  }

  static double _level(Float32List frame) {
    var sum = 0.0;
    for (final sample in frame) {
      sum += sample * sample;
    }
    return math.sqrt(sum / frame.length);
  }

  static Float32List _join(List<Float32List> parts) {
    final joined = Float32List(
      parts.fold(0, (length, part) => length + part.length),
    );
    var at = 0;
    for (final part in parts) {
      joined.setAll(at, part);
      at += part.length;
    }
    return joined;
  }
}
