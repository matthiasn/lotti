import 'dart:math' as math;
import 'dart:ui';

import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_track.dart';

/// How many memories may come more than half of the way up close in any second.
///
/// This is a limit for people sensitive to flashing, not a matter of taste: do
/// not raise it.
const int tunnelMostClose = 3;

/// Counts the memories that come up close, and holds back the one that would be
/// too many.
///
/// [tunnelUpClose] alone keeps to [tunnelMostClose] at a steady pace. While a
/// flight speeds up, slows down or turns around it does not, so this looks at
/// what really happened. A memory that is held back stays at half of the way
/// until there is room for it.
class TunnelCloseLimit {
  /// How quickly one ahead makes way, and how quickly one that was held back
  /// comes up close after all, per second.
  static const double _asideEase = 12;
  static const double _releaseEase = 6;

  double _time = 0;

  /// When each of the last second came up close.
  final List<double> _times = [];

  /// Whether the memory in focus is one of them, and how far it is held back.
  bool _isCounted = false;
  double _held = 0;

  /// The same for the ones beside it.
  double _besideHeld = 0;

  /// Whether another one has to wait.
  bool get isFull => _times.length >= tunnelMostClose;

  /// Whether time still changes anything.
  bool get isBusy => _times.isNotEmpty || isHolding;

  /// Whether a memory is held back, or comes up close after all.
  bool get isHolding => _held != 0 || _besideHeld != 0;

  /// Takes in that the focus went from one memory of [track] to another, by
  /// index, in [seconds], and is at [pace] now.
  void advance(
    TunnelTrack track, {
    required int from,
    required int to,
    required double pace,
    required double seconds,
  }) {
    _time += seconds;
    _times.removeWhere((time) => _time - time > 1);
    final way = (to - from).sign;
    for (var i = from; i != to; i += way) {
      _isCounted = false;
      _held = _besideHeld;
      _count(track.steps[i + way], pace);
    }
    _held = math.max(0, _held - _releaseEase * seconds);
    _count(track.steps[to], pace);
    final aside = _asideEase * seconds;
    _besideHeld = (_besideHeld + (isFull ? aside : -aside)).clamp(0.0, 1.0);
  }

  void _count(TunnelStep focused, double pace) {
    final isClose = _atMost(_held, tunnelUpClose(focused.level, pace)) > 0.5;
    // One that fell back, as the flight got faster, comes a second time.
    _isCounted = _isCounted && isClose;
    if (_isCounted) return;
    if (isFull) {
      _held = 1;
    } else if (isClose) {
      _isCounted = true;
      _times.add(_time);
    }
  }

  /// How far [it] comes up close at [pace], 0 to 1, for a traveller at [step].
  double closeness(
    TunnelStep it, {
    required bool isFocused,
    required double step,
    required double pace,
  }) {
    final close = tunnelUpClose(it.level, pace);
    if (isFocused) return _atMost(_held, close);
    // The next one is a whole step away or more. It is held back by the time
    // it comes in focus, half of that further on.
    final off = (step - it.step).abs();
    return _atMost(_besideHeld * tunnelSmoothStep((1 - off) / 0.5), close);
  }

  static double _atMost(double held, double close) =>
      math.min(lerpDouble(1, 0.5, held)!, close);
}
