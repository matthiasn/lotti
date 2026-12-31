import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:lotti/features/events/logic/photo_window.dart';

/// The way from all of a photo to a detail of it, a while there, and back.
class PhotoWay {
  /// Starts and ends with [from], a part in the shape of the [box] it is shown
  /// in. [to] is seen whole. Where the photo does not go on far enough around
  /// it for that, it is moved past instead.
  new({
    required this.from,
    required Rect to,
    required Rect bounds,
    required double aspect,
    required Size box,
  }) {
    final Size(:width, :height) =
        (windowInBox(to, aspect: aspect, box: box, bounds: bounds) ??
                partInBox(bounds, aspect: aspect, box: box))
            .size;
    final past = Offset(
      math.max(0, to.width - width) / 2,
      math.max(0, to.height - height) / 2,
    );
    Rect around(Offset centre) => movedInto(
      Rect.fromCenter(center: centre, width: width, height: height),
      bounds,
    );
    _close = around(to.center - past);
    _closeEnd = around(to.center + past);
  }

  final Rect from;

  /// As close as it gets, first and last.
  late final Rect _close;
  late final Rect _closeEnd;

  /// All of it is seen first, for longer than the slide before takes to go.
  static const _before = 0.9;
  static const _move = 1.5;
  static const _after = 0.2;
  double get _there => _close == _closeEnd ? 1.8 : 3;

  double get seconds => _before + _move + _there + _move + _after;

  /// 0 with all of it, 1 at the detail.
  double closeness(double time) {
    const arrived = _before + _move;
    return time < arrived + _there / 2
        ? _eased((time - _before) / _move)
        : 1 - _eased((time - arrived - _there) / _move);
  }

  /// What of the photo is seen after [time] seconds.
  Rect at(double time) {
    final near = closeness(time);
    final to = Rect.lerp(
      _close,
      _closeEnd,
      _eased((time - _before - _move) / _there),
    )!;
    if ((to.width - from.width).abs() < 1e-6) return Rect.lerp(from, to, near)!;
    // Closer by the same factor in the same time, and straight at the detail.
    final width = from.width * math.pow(to.width / from.width, near);
    return Rect.lerp(
      from,
      to,
      (width - from.width) / (to.width - from.width),
    )!;
  }

  static double _eased(double time) {
    final t = time.clamp(0.0, 1.0);
    return t * t * t * (t * (6 * t - 15) + 10);
  }
}
