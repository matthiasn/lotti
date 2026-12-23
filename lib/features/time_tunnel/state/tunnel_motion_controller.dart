import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_ride.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_years.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// Where the traveller is and how the year is stretched: the one listenable
/// the painter, the card layer and the controls repaint from.
///
/// The camera is a single number, [tau]: the weeks back from now at the
/// plane in focus. Travel moves by depth, so a thin week passes in a flick
/// and a deep one takes several swipes. A flick comes to rest on a memory,
/// and [play] flies the whole year by itself. The ticker runs only while
/// something moves.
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

  /// A fling decays with `exp(-flingDecay * t)`, or slower when a memory it
  /// lands on is further than the top speed would carry it.
  static const double flingDecay = 3;

  /// The fastest a flick carries, in depth per second, and the fastest on a
  /// calm ride.
  static const double maxFlingSpeed = 26;
  static const double maxCalmFlingSpeed = 9;

  /// Week depths close this share of the gap per second.
  static const double depthEase = 7;

  static const double _restSpeed = 0.03;

  /// Memories a ride does not stop at leave and return at this pace.
  static const double _othersEase = 4;

  /// How quickly the speed of a drag, a wheel or a key is forgotten.
  static const double _pushDecay = 5;

  /// On a ride only the slow drift past a memory is slow.
  static const double _rideSlowSpeed = 0.5;

  /// Travel counts as fast from the first of these speeds until it is down
  /// to the second.
  static const double _fastSpeed = 4;
  static const double _slowSpeed = 1.5;

  /// A slow release, and a ride that is stopped, settle on a memory at most
  /// this far away.
  static const double _settleReach = 0.6;
  static const double _maxFrameSeconds = 0.05;

  /// The camera stops this far short of the far end, so the last week still
  /// has something in front of it.
  static const double _farMargin = 0.4;

  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  List<TunnelWeek> _weeks = const [];
  List<double> _edges = const [0];
  TunnelTimeMode _mode = TunnelTimeMode.memory;
  TunnelDepths _depths = TunnelDepths(const []);
  TunnelDepths _target = TunnelDepths(const []);
  double _tau = 0;
  double _velocity = 0;
  double _decay = flingDecay;

  /// The date a fling comes to rest on.
  double _landing = 0;
  bool _reduceMotion = false;
  bool _hasTravelled = false;
  List<TunnelPlacedMoment> _moments = const [];
  TunnelRide? _ride;
  double _rideTime = 0;
  VoidCallback? _onRideEnd;
  Set<String> _stops = const {};
  double _others = 1;
  double _rideSpeed = 0;
  double _push = 0;
  double _heading = 1;
  bool _isFast = false;
  bool _calm = false;
  double _sway = 1;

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

  /// The year the traveller is in, from its last day to its first, in weeks back
  /// from now. The strip shows it, and a ride goes through it.
  ({double near, double far}) get year => _yearAt(_tau);

  ({double near, double far}) _yearAt(double tau) {
    final loaded = _weeks.length.toDouble();
    for (var i = 1; i < _edges.length; i++) {
      if (tau >= _edges[i] && i < _edges.length - 1 && _edges[i] < loaded) {
        continue;
      }
      return (near: _edges[i - 1], far: math.min(_edges[i], loaded));
    }
    return (near: 0, far: loaded);
  }

  /// Where the camera is along the strip of its year: 1 is the last day, 0 the
  /// first.
  double get fraction {
    final (:near, :far) = year;
    final from = _depths.zOf(near);
    final deep = _depths.zOf(far) - from;
    return deep <= 0 ? 1 : 1 - (cameraZ - from) / deep;
  }

  bool get isAnimating => _ticker.isActive;

  /// How fast the traveller moves, in depth per second, whatever moves them.
  /// 0 with animations disabled.
  double get speed => _ride != null ? _rideSpeed : _velocity.abs() + _push;

  /// The speed the dust shows. A ride has no streaks, nor has calm travel.
  double get streakSpeed => _calm || isRiding ? 0 : speed;

  /// Whether travel is too fast to read by. It has to slow down well below
  /// the speed that made it fast, so words do not flicker.
  bool get isFast => _isFast;

  /// 1 while travelling back in time, -1 toward now.
  double get heading => _heading;

  /// On a ride, the memories it stops at, and in fast travel the one it lands
  /// on: the others are points of light meanwhile, so nothing flashes past.
  /// They ease away and back.
  TunnelFocus? get focus =>
      _others == 1 ? null : (ids: _stops, others: _others);

  /// Whether [play] is flying.
  bool get isRiding => _ride != null;

  /// Whether there is a memory to stop at, in any year read so far.
  bool get hasStops => _moments.any(_isStop);

  /// Whether there is one for [play], in the year the traveller is in.
  bool get canPlay {
    final (:near, :far) = year;
    return _moments.any((m) => m.tau >= near && m.tau <= far && _isStop(m));
  }

  static bool _isStop(TunnelPlacedMoment it) =>
      it.moment.isEvent && !it.isPoint && !it.moment.isQuiet;

  /// How much of the path's meander shows; none of it on a calm ride.
  double get sway => _sway;

  bool get calm => _calm;

  /// A gentler way to travel: no streaks, a straight path, slower flicks and
  /// an even ride.
  set calm(bool value) {
    if (_calm == value) return;
    _calm = value;
    if (_reduceMotion) {
      _sway = value ? 0 : 1;
    } else {
      _start();
    }
    notifyListeners();
  }

  /// Whether animations are disabled in system settings.
  bool get reduceMotion => _reduceMotion;

  /// With animations disabled in system settings, travel stops on release
  /// and depth changes apply at once.
  void setReduceMotion({required bool value}) {
    if (_reduceMotion == value) return;
    _reduceMotion = value;
    if (!value) return;
    // A fling that stops takes its dust streaks with it.
    final redraw =
        isRiding ||
        _others != 1 ||
        speed > 0 ||
        !identical(_depths, _target) ||
        _sway != _swayTarget;
    _ride = null;
    _halt();
    _depths = _target;
    _sway = _swayTarget;
    _others = 1;
    if (redraw) notifyListeners();
    _stopIfIdle();
  }

  /// The weeks to travel through. The first ones snap into place; later ones,
  /// such as after a mark, ease their depths while the date in focus stays put,
  /// and an older year goes on behind them.
  /// [moments] are the memories travel can come to rest on, and [edges] where
  /// the years begin and end; see `tunnelYearEdges`.
  void setWeeks(
    List<TunnelWeek> weeks, {
    List<TunnelPlacedMoment> moments = const [],
    List<double>? edges,
  }) {
    final first = _weeks.isEmpty || weeks.length < _weeks.length;
    _weeks = weeks;
    _edges = edges ?? [0, weeks.length.toDouble()];
    _moments = moments;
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
      // An older year can be gone to at once; what was there eases over.
      _depths = _depths.toward(_target, 0);
      _start();
    }
    notifyListeners();
  }

  /// A wheel, trackpad or key step of [depth]; positive goes back in time.
  void travel(double depth) {
    final wasRiding = isRiding;
    _ride = null;
    _velocity = 0;
    _move(depth);
    if (wasRiding) notifyListeners();
  }

  /// A step of whole [weeks], for assistive technology; positive goes back.
  void stepWeeks(int weeks) {
    _halt();
    _setTau(_tau + weeks);
  }

  void dragStart() => _halt();

  /// The finger moved [pixels] down the screen.
  void dragBy(double pixels) => _move(pixels * depthPerDragPixel);

  /// The finger left at [pixelsPerSecond]; the travel carries on, slows down
  /// and comes to rest on a memory where there is one.
  void dragEnd(double pixelsPerSecond) {
    if (_reduceMotion) return;
    final speed = (pixelsPerSecond * depthPerDragPixel).clamp(
      -_maxSpeed,
      _maxSpeed,
    );
    final z = cameraZ;
    final limit = _depths.zOf(_limit);
    final reach = speed / flingDecay;
    if (reach.abs() < _settleReach) {
      _settle();
      return;
    }
    final to = (z + reach).clamp(0.0, limit);
    // Now is a place of its own to come to rest at.
    final landing = to <= 0
        ? null
        : tunnelLanding(_moments, _depths, from: z, to: to, limit: limit);
    _stops = {?landing?.moment.id};
    _glide(landing?.depthIn(_depths).clamp(0.0, limit) ?? to);
  }

  /// Comes to rest on the memory next to the camera, if there is one.
  void _settle() {
    final z = cameraZ;
    final limit = _depths.zOf(_limit);
    final near = tunnelLanding(
      _moments,
      _depths,
      from: z,
      to: z,
      limit: limit,
      reach: _settleReach,
    );
    if (near != null) _glide(near.depthIn(_depths).clamp(0.0, limit));
  }

  /// Sets off so that the slowing travel ends at depth [z].
  void _glide(double z) {
    // From here the speed is the one of the glide alone.
    _push = 0;
    _landing = _depths.tauOf(z);
    final distance = z - cameraZ;
    _velocity = (distance * flingDecay).clamp(-_maxSpeed, _maxSpeed);
    _decay = distance == 0 ? flingDecay : _velocity / distance;
    if (_velocity.abs() > _restSpeed) {
      _heading = _velocity.sign;
      _start();
    } else {
      _velocity = 0;
    }
    notifyListeners();
  }

  /// Flies through the year the traveller is in, from here to its oldest memory,
  /// slowing down for the ones that mattered most; from its last day when the
  /// oldest is where it stands.
  /// [onEnd] runs when it gets there, not when the traveller takes over; the
  /// ride then rests there until something else moves the camera.
  void play({required VoidCallback onEnd}) {
    final year = this.year;
    final limit = _yearEnd(_target, year);
    final all = _stopsIn(year, _target);
    if (all.isEmpty) return;
    _halt();
    // From here on, or once more from now when the oldest is behind.
    final ahead = [
      for (final placed in all)
        if (_isAhead(placed, _target, limit)) placed,
    ];
    if (ahead.isEmpty) _tau = tunnelJustInside(year.near);
    final stops = ahead.isEmpty ? all : ahead;
    _stops = {for (final placed in stops) placed.moment.id};
    _onRideEnd = onEnd;
    _ride = TunnelRide.throughYear(
      from: _target.zOf(_tau),
      stops: [
        for (final placed in stops) placed.depthIn(_target).clamp(0.0, limit),
      ],
      calm: _calm,
    );
    _rideTime = 0;
    _hasTravelled = true;
    _start();
    notifyListeners();
  }

  /// The traveller takes over: a ride ends where it is, on the memory next to
  /// it if there is one.
  void stopRide() {
    if (_ride == null) return;
    _halt();
    _settle();
    notifyListeners();
  }

  /// Everything stands still, such as while a memory is read.
  void stop() {
    if (!isRiding && speed == 0) return;
    _halt();
    notifyListeners();
  }

  /// Whether [placed] is further back than the traveller, not right here.
  bool _isAhead(TunnelPlacedMoment placed, TunnelDepths depths, double limit) =>
      placed.depthIn(depths).clamp(0.0, limit) > depths.zOf(_tau) + 0.05;

  /// How deep into [year] the camera goes: a little short of its first day.
  double _yearEnd(TunnelDepths depths, ({double near, double far}) year) =>
      math.max(0, depths.zOf(year.far) - _farMargin * tunnelCalendarWeekDepth);

  List<TunnelPlacedMoment> _stopsIn(
    ({double near, double far}) year,
    TunnelDepths depths,
  ) => tunnelRideStops(
    [
      for (final placed in _moments)
        if (placed.tau >= year.near && placed.tau <= year.far) placed,
    ],
    depths,
    limit: _yearEnd(depths, year),
    weeks: year.far - year.near,
  );

  TunnelPlacedMoment? _nextIn(({double near, double far}) year) => _stopsIn(
    year,
    _depths,
  ).where((it) => _isAhead(it, _depths, _yearEnd(_depths, year))).firstOrNull;

  /// Whether a ride would start over: the oldest memory of the year is reached.
  bool get isYearOver => _nextIn(year) == null;

  /// The next memory further back that [play] would stop at, in this year or in
  /// one before it. Null past the last one.
  TunnelPlacedMoment? get nextStop {
    for (var it = year; ; it = _yearAt(it.far)) {
      if (_nextIn(it) case final next?) return next;
      if (it.far >= _weeks.length) return null;
    }
  }

  /// Goes to [placed] at once, or to now without one.
  void jumpTo(TunnelPlacedMoment? placed) {
    _halt();
    _others = 1;
    _setTau(placed == null ? 0 : _depths.tauOf(placed.depthIn(_depths)));
  }

  /// Goes to [weeks] back from now at once.
  void jumpToWeek(double weeks) {
    _halt();
    _others = 1;
    _setTau(weeks);
  }

  void _halt() {
    _ride = null;
    _onRideEnd = null;
    _rideSpeed = 0;
    _velocity = 0;
    _push = 0;
    _updateFast();
  }

  /// Takes in that the traveller moved [depth] by hand, so [speed] follows
  /// every way to travel.
  void _pushed(double depth) {
    if (_reduceMotion || depth == 0) return;
    // The stops of a ride that is over mean nothing to a new movement.
    if (_others == 1) _stops = const {};
    _push = math.min(maxFlingSpeed, _push + _pushDecay * depth.abs());
    _heading = depth.sign;
    _updateFast();
    _start();
  }

  void _updateFast() => _isFast = _ride != null
      ? speed > _rideSlowSpeed
      : speed > (_isFast ? _slowSpeed : _fastSpeed);

  /// Jumps to a place along the strip of the year the traveller is in: 1 is its
  /// last day, 0 its first. It stays in that year.
  void jumpToFraction(double fraction) {
    _halt();
    final (:near, :far) = year;
    final from = _depths.zOf(near);
    final deep = _depths.zOf(far) - from;
    final tau = _depths.tauOf(from + (1 - fraction.clamp(0.0, 1.0)) * deep);
    _setTau(tau.clamp(near, math.max(near, far - 0.01)));
  }

  void _move(double depth) {
    final z = cameraZ;
    final tau = _depths.tauOf(z + depth).clamp(0.0, _limit);
    _pushed(_depths.zOf(tau) - z);
    _setTau(tau);
  }

  void _setTau(double tau) {
    final next = tau.clamp(0.0, _limit);
    if (next == _tau) return;
    _tau = next;
    _hasTravelled = true;
    notifyListeners();
  }

  double get _maxSpeed => _calm ? maxCalmFlingSpeed : maxFlingSpeed;

  double get _othersTarget => isRiding || _isFast ? 0 : 1;

  double get _swayTarget => _calm ? 0 : 1;

  void _start() {
    if (_ticker.isActive) return;
    _lastTick = Duration.zero;
    _ticker.start();
  }

  void _stopIfIdle() {
    final moving = _ride != null || _velocity != 0 || _push != 0;
    if (moving || _sway != _swayTarget || !identical(_depths, _target)) return;
    if (_others != _othersTarget) return;
    _ticker.stop();
  }

  void _onTick(Duration elapsed) {
    final seconds =
        (elapsed - _lastTick).inMicroseconds / Duration.microsecondsPerSecond;
    _lastTick = elapsed;
    advance(math.min(_maxFrameSeconds, seconds));
  }

  /// Advances everything that moves by [seconds]. The ticker
  /// calls this each frame; tests call it directly.
  @visibleForTesting
  void advance(double seconds) {
    var changed = false;
    if (!identical(_depths, _target)) {
      _depths = _depths.toward(_target, math.min(1, seconds * depthEase));
      changed = true;
    }
    if (_sway != _swayTarget) {
      final gap = _swayTarget - _sway;
      _sway = gap.abs() < 0.001
          ? _swayTarget
          : _sway + gap * math.min(1, seconds * depthEase);
      changed = true;
    }
    if (_others != _othersTarget) {
      final gap = _othersTarget - _others;
      _others = gap.abs() < 0.001
          ? _othersTarget
          : _others + gap * math.min(1, seconds * _othersEase);
      changed = true;
    }
    if (_ride case final ride?) {
      _rideTime += seconds;
      final before = _target.zOf(_tau);
      final z = ride.depthAt(_rideTime);
      _tau = _target.tauOf(z).clamp(0.0, _limit);
      if (seconds > 0) _rideSpeed = (z - before).abs() / seconds;
      if (z != before) _heading = (z - before).sign;
      if (_rideTime >= ride.seconds) {
        final onEnd = _onRideEnd;
        _onRideEnd = null;
        onEnd?.call();
      }
      changed = true;
    } else if (_velocity != 0) {
      final before = _tau;
      // The exact distance of this frame, so a flick lands on the same spot
      // at any frame rate.
      final left = math.exp(-_decay * seconds);
      final distance = _velocity * (1 - left) / _decay;
      _tau = _depths.tauOf(cameraZ + distance).clamp(0.0, _limit);
      _velocity *= left;
      if (_velocity.abs() <= _restSpeed) {
        _velocity = 0;
        // Exactly there, unless the depths have changed on the way.
        if ((_depths.zOf(_landing) - cameraZ).abs() < _restSpeed) {
          _tau = _landing;
        }
      }
      if (_tau != before) _hasTravelled = true;
      changed = true;
    }
    if (_push != 0) {
      _push *= math.exp(-_pushDecay * seconds);
      if (_push <= _restSpeed) _push = 0;
      changed = true;
    }
    _updateFast();
    _stopIfIdle();
    if (changed) notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
