import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// Where the traveller is and how the year is stretched: the one listenable
/// the painter, the card layer and the controls repaint from.
///
/// The camera is a single number, [tau]: the weeks back from now at the
/// plane in focus. Travel moves by depth, so a thin week passes in a flick
/// and a deep one takes several swipes. The ticker runs only while a fling
/// decays or the week depths ease to a new mode or mark.
class TunnelMotionController extends ChangeNotifier {
  new({required TickerProvider vsync}) {
    _ticker = vsync.createTicker(_onTick);
  }

  /// Depth travelled per pixel of drag.
  static const double depthPerDragPixel = 0.014;

  /// Depth travelled per pixel of scroll wheel.
  static const double depthPerScrollPixel = 0.006;

  /// Depth travelled per arrow key; Page Up and Page Down go four times
  /// as far.
  static const double depthPerKey = 0.7;

  /// A fling decays with `exp(-flingDecay * t)`.
  static const double flingDecay = 3;

  /// Week depths close this share of the gap per second.
  static const double depthEase = 7;

  static const double _restSpeed = 0.03;
  static const double _maxFrameSeconds = 0.05;

  /// The camera stops this far short of the far end, so the last week still
  /// has something in front of it.
  static const double _farMargin = 0.4;

  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  List<TunnelWeek> _weeks = const [];
  TunnelTimeMode _mode = TunnelTimeMode.memory;
  TunnelDepths _depths = TunnelDepths(const []);
  TunnelDepths _target = TunnelDepths(const []);
  double _tau = 0;
  double _velocity = 0;
  bool _reduceMotion = false;
  bool _dragging = false;
  bool _hasTravelled = false;

  /// Weeks back from now at the plane in focus.
  double get tau => _tau;

  /// The week depths as drawn right now, mid-animation included.
  TunnelDepths get depths => _depths;

  TunnelTimeMode get mode => _mode;

  double get cameraZ => _depths.zOf(_tau);

  /// The furthest back the camera goes: a fixed depth short of the year's
  /// end, so the oldest memories come up close however deep their week is.
  double get maxTau => _depths.tauOf(
    math.max(0, _depths.total - _farMargin * tunnelCalendarWeekDepth),
  );

  /// Where travel stops. A mode switch can bring [maxTau] nearer than the
  /// date in focus; that date then stays reachable until it is left.
  double get _limit => math.max(maxTau, _tau);

  /// Whether the traveller has moved yet; the hint leaves once they have.
  bool get hasTravelled => _hasTravelled;

  /// Where the camera is along the year strip: 1 is now, 0 a year ago.
  double get fraction {
    final total = _depths.total;
    return total <= 0 ? 1 : 1 - cameraZ / total;
  }

  bool get isAnimating => _ticker.isActive;

  /// How fast a fling is carrying the traveller, in depth per second.
  double get speed => _dragging ? 0 : _velocity.abs();

  /// With animations disabled in system settings, travel stops on release
  /// and depth changes apply at once.
  void setReduceMotion({required bool value}) {
    if (_reduceMotion == value) return;
    _reduceMotion = value;
    if (!value) return;
    // A fling that stops takes its dust streaks with it.
    final redraw = speed > 0 || !identical(_depths, _target);
    _velocity = 0;
    _depths = _target;
    if (redraw) notifyListeners();
    _stopIfIdle();
  }

  /// The year to travel through. The first year snaps into place; a later
  /// one, such as after a mark, eases its depths while the date in focus
  /// stays put.
  void setWeeks(List<TunnelWeek> weeks) {
    final first = _weeks.length != weeks.length;
    _weeks = weeks;
    _retarget(snap: first);
  }

  set mode(TunnelTimeMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    _retarget();
  }

  void _retarget({bool snap = false}) {
    _target = TunnelDepths(tunnelWeekDepths(_weeks, _mode));
    if (snap || _reduceMotion) {
      _depths = _target;
      if (snap) _tau = _tau.clamp(0.0, maxTau);
    } else {
      _start();
    }
    notifyListeners();
  }

  /// A wheel, trackpad or key step of [depth]; positive goes back in time.
  void travel(double depth) {
    _velocity = 0;
    _move(depth);
  }

  /// A step of whole [weeks], for assistive technology; positive goes back.
  void stepWeeks(int weeks) {
    _velocity = 0;
    _setTau(_tau + weeks);
  }

  void dragStart() {
    _dragging = true;
    _velocity = 0;
  }

  /// The finger moved [pixels] down the screen.
  void dragBy(double pixels) => _move(pixels * depthPerDragPixel);

  /// The finger left at [pixelsPerSecond]; the travel carries on and decays.
  void dragEnd(double pixelsPerSecond) {
    _dragging = false;
    if (_reduceMotion) return;
    _velocity = pixelsPerSecond * depthPerDragPixel;
    if (_velocity.abs() > _restSpeed) _start();
  }

  /// Jumps to a place along the year strip: 1 is now, 0 a year ago.
  void jumpToFraction(double fraction) {
    _velocity = 0;
    final z = (1 - fraction.clamp(0.0, 1.0)) * _depths.total;
    _setTau(_depths.tauOf(z));
  }

  void _move(double depth) => _setTau(_depths.tauOf(cameraZ + depth));

  void _setTau(double tau) {
    final next = tau.clamp(0.0, _limit);
    if (next == _tau) return;
    _tau = next;
    _hasTravelled = true;
    notifyListeners();
  }

  void _start() {
    if (_ticker.isActive) return;
    _lastTick = Duration.zero;
    _ticker.start();
  }

  void _stopIfIdle() {
    final flinging = !_dragging && _velocity.abs() > _restSpeed;
    if (!flinging && identical(_depths, _target)) _ticker.stop();
  }

  void _onTick(Duration elapsed) {
    final seconds =
        (elapsed - _lastTick).inMicroseconds / Duration.microsecondsPerSecond;
    _lastTick = elapsed;
    advance(math.min(_maxFrameSeconds, seconds));
  }

  /// Advances the fling and the depth animation by [seconds]. The ticker
  /// calls this each frame; tests call it directly.
  @visibleForTesting
  void advance(double seconds) {
    var changed = false;
    if (!identical(_depths, _target)) {
      _depths = _depths.toward(_target, math.min(1, seconds * depthEase));
      changed = true;
    }
    if (!_dragging && _velocity.abs() > _restSpeed) {
      final before = _tau;
      _tau = _depths.tauOf(cameraZ + _velocity * seconds).clamp(0.0, _limit);
      _velocity *= math.exp(-flingDecay * seconds);
      // Stop at an end only when heading out of the year, so a fling can
      // still leave it.
      if ((_tau <= 0 && _velocity < 0) || (_tau >= maxTau && _velocity > 0)) {
        _velocity = 0;
      }
      if (_tau != before) _hasTravelled = true;
      changed = true;
    }
    _stopIfIdle();
    if (changed) notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
