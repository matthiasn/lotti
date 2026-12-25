import 'dart:math' as math;
import 'dart:ui';

import 'package:lotti/features/time_tunnel/logic/tunnel_flight.dart';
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
/// what is drawn. A memory that is held back stays at half of the way until
/// there is room for it.
class TunnelCloseLimit {
  /// How quickly one that was held back comes up close after all, per second.
  static const double _releaseEase = 6;

  double _time = 0;

  /// When each of the last second came up close.
  final List<double> _times = [];

  /// The memories that would be more than half of the way up close now, by id,
  /// and how far each is held back: 1 has not been counted yet.
  Map<String, double> _close = {};

  /// Whether another one has to wait.
  bool get isFull => _times.length >= tunnelMostClose;

  /// Whether time still changes anything. One that was held back comes up close
  /// in much less than the second it counts.
  bool get isBusy => _times.isNotEmpty;

  /// Whether a memory is held back, or comes up close after all.
  bool get isHolding => _close.values.any((held) => held > 0);

  /// Takes in that the traveller is at [step] of [track] after [seconds], and
  /// goes at [pace].
  void advance(
    TunnelTrack track, {
    required double step,
    required double pace,
    required double seconds,
  }) {
    _time += seconds;
    _times.removeWhere((time) => _time - time > 1);
    final near = track.nearestIndex(step);
    final before = _close;
    _close = {
      // They are a whole step apart: the next one may be up close already, and
      // the one before it has faded by now.
      for (final it in track.steps.skip(near).take(2))
        if (tunnelUpClose(it.level, pace) * tunnelCloseShare(step - it.step) >
            0.5)
          it.id: _heldAfter(before[it.id], seconds),
    };
  }

  /// How far a memory is held back after [seconds] that was [held] before, or
  /// null for one that comes up close just now.
  double _heldAfter(double? held, double seconds) {
    if (held == null || held == 1) {
      if (isFull) return 1;
      _times.add(_time);
    }
    return math.max(0, (held ?? 0) - _releaseEase * seconds);
  }

  /// How far [it] comes up close at [pace], 0 to 1, for a traveller at [step].
  double closeness(
    TunnelStep it, {
    required double step,
    required double pace,
  }) {
    final close = tunnelUpClose(it.level, pace);
    final held = _close[it.id] ?? (isFull ? 1.0 : 0.0);
    final share = tunnelCloseShare(step - it.step);
    // Together with where it is on its way, that is just half.
    return share <= 0.5
        ? close
        : math.min(close, lerpDouble(1, 0.5 / share, held)!);
  }
}
