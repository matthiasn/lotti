import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_close_limit.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_flight.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_rest.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_ride.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_track.dart';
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
///
/// With a [track] travel moves by memory instead: one step of the thumb is one
/// memory, and [tau], [cameraZ] and [speed] follow from where it is on the way.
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

  /// On a [track]: how much of a drag, and how much of a wheel or a trackpad,
  /// goes from one memory to the next.
  static const double dragPixelsPerStep = 104;
  static const double scrollPixelsPerStep = 208;

  /// How far a drag goes beyond the newest and the oldest memory.
  static const double _overscroll = 0.4;

  /// The wheel is at rest after so many seconds without a turn. From this share
  /// of a step on it goes on to the next memory, so that one notch is enough.
  static const double _wheelRest = 0.17;
  static const double _wheelStep = 0.2;

  /// How quickly [pace] follows the speed, per second, and when it is over.
  static const double _paceEase = 9;
  static const double _restPace = 0.05;

  /// On a [track], travel counts as fast from the first of these paces until it
  /// is down to the second, in memories per second.
  static const double _fastPace = 3;
  static const double _slowPace = 1.5;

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
  TunnelTrack? _track;
  double _step = 0;
  double _stepBefore = 0;
  double _pace = 0;
  double _trackSpeed = 0;
  double _dragPixels = dragPixelsPerStep;

  /// Seconds until the wheel counts as at rest; 0 when it is.
  double _wheel = 0;

  TunnelLeg? _flight;
  double _flightTime = 0;

  /// The way from memory to memory. Null where travel moves by depth.
  TunnelTrack? get track => _track;

  /// Where the traveller is on the [track].
  double get step => _step;

  /// How many memories pass in a second, evened out. 0 without a [track].
  double get pace => _pace;

  final TunnelCloseLimit _closeLimit = TunnelCloseLimit();

  /// How far [it] comes up close right now, 0 to 1.
  double closenessOf(TunnelStep it) => _closeLimit.closeness(
    it,
    step: _step,
    pace: _pace,
  );

  /// How much of the flight shows: 0 at rest on a memory, 1 on the way.
  double get away => _away;
  double _away = 0;

  /// The memory in focus. Null without a [track].
  TunnelStep? get focused => _track?.nearest(_step);

  /// Where the memory in focus rests once the flight has stopped. The view that
  /// shows it there sets this; without one the flight just stops.
  TunnelRestSlots? rest;

  /// Called for each memory that comes up close in focus on the way, not for the
  /// one a jump leads to.
  ValueChanged<TunnelStep>? onPass;
  String? _passedId;

  /// How much of the [track] read so far is further back than the traveller.
  double get stepsAhead => switch (_track) {
    final track? => track.end - _step,
    null => 0,
  };

  /// Weeks back from now at the plane in focus.
  double get tau => _tau;

  /// The week depths as drawn right now, mid-animation included.
  TunnelDepths get depths => _depths;

  double get cameraZ => _depths.zOf(_tau);

  /// The furthest back the camera goes: a fixed depth short of the year's
  /// end, so the oldest memories come up close however deep their week is.
  double get maxTau => _depths.tauOf(
    math.max(0, _depths.total - _farMargin * tunnelCalendarWeekDepth),
  );

  /// Where travel stops. A mark taken off can bring [maxTau] nearer than
  /// the date in focus; that date then stays reachable until it is left.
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
  double get speed => _ride != null
      ? _rideSpeed
      : _track != null
      ? (_reduceMotion ? 0 : _trackSpeed)
      : _velocity.abs() + _push;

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
      _others == 1 || _track != null ? null : (ids: _stops, others: _others);

  /// Which of [moments], newest first, a frame has to look at; see
  /// [tunnelMomentsInSight]. On a [track] also the ones that are close by in
  /// steps, however many weeks away.
  (int, int) inSight(List<TunnelPlacedMoment> moments) {
    final (from, to) = tunnelMomentsInSight(moments, _depths, cameraZ);
    final track = _track;
    if (track == null) return (from, to);
    final newest = track.indexFrom(_step - tunnelFlightBehind);
    final oldest = track.indexFrom(_step + tunnelFlightAhead) - 1;
    if (newest > oldest) return (from, to);
    return (
      math.min(from, tunnelMomentsBefore(moments, track.steps[newest].tau)),
      math.max(
        to,
        // Several can be of the same moment.
        tunnelMomentsBefore(moments, track.steps[oldest].tau + 1e-6),
      ),
    );
  }

  /// Where [moments] are drawn right now, by id.
  Map<String, TunnelPlacement> layoutOf(
    List<TunnelPlacedMoment> moments,
    TunnelProjection projection,
  ) => switch (_track) {
    final track? => tunnelFlightLayout(
      moments,
      projection,
      _depths,
      track: track,
      step: _step,
      closeness: closenessOf,
      rest: rest,
      away: _away,
    ),
    null => tunnelLayout(moments, projection, _depths, focus: focus),
  };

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
        _flight != null ||
        _wheel != 0 ||
        !identical(_depths, _target) ||
        _sway != _swayTarget;
    _ride = null;
    _halt();
    _depths = _target;
    _sway = _swayTarget;
    _others = 1;
    if (_track case final track?) _put(track.nearest(_step));
    if (redraw) notifyListeners();
    _stopIfIdle();
  }

  /// The weeks to travel through. The first ones snap into place; later ones,
  /// such as after a mark, ease their depths while the date in focus stays put,
  /// and an older year goes on behind them.
  /// [moments] are the memories travel can come to rest on, and [edges] where
  /// the years begin and end; see `tunnelYearEdges`.
  /// With a [track] travel goes along it. When it changes, the traveller stays
  /// at the same memory, and a flight under way goes on to its own.
  void setWeeks(
    List<TunnelWeek> weeks, {
    List<TunnelPlacedMoment> moments = const [],
    List<double>? edges,
    TunnelTrack? track,
  }) {
    final first = _weeks.isEmpty || weeks.length < _weeks.length;
    _weeks = weeks;
    _edges = edges ?? [0, weeks.length.toDouble()];
    _moments = moments;
    _rebase(track == null || track.steps.isEmpty ? null : track);
    _retarget(snap: first);
  }

  void _retarget({bool snap = false}) {
    _target = TunnelDepths(tunnelWeekDepths(_weeks));
    if (snap || _reduceMotion) {
      _depths = _target;
      if (snap) _tau = _tau.clamp(0.0, maxTau);
    } else {
      // An older year can be gone to at once; what was there eases over.
      _depths = _depths.toward(_target, 0);
      _start();
    }
    _followTrack();
    notifyListeners();
  }

  /// Takes [track], and the traveller to where they were on the one before.
  void _rebase(TunnelTrack? track) {
    final before = _track;
    _track = track;
    if (track == null) {
      _flight = null;
      _wheel = _pace = _trackSpeed = _away = 0;
      return;
    }
    final here = before?.nearest(_step);
    final was = _step;
    _step = switch (here == null ? null : track[here.id]) {
      final still? => still.step + _step - here!.step,
      null => track.nearestToWeek(_tau).step,
    };
    _stepBefore += _step - was;
    if (before != null) _track = track.keepingLevels(before, _step);
    if (here != null && track[here.id] == null) {
      // Another memory shows now. It counts like one that was flown to.
      _closeLimit.advance(_track!, step: _step, pace: _pace, seconds: 0);
      _start();
    }
    _passedId = track.nearest(_step).id;
    final flight = _flight;
    if (flight == null) return;
    final to = track[flight.to.id];
    final left = tunnelLegLeft(flight, _flightTime);
    _flight = to == null || left == 0
        ? null
        : (
            to: to,
            distance: (to.step - _step) / left,
            decay: flight.decay,
            seconds: flight.seconds,
          );
    if (_flight == null) _settle();
  }

  /// The newest memory from [tau] weeks back on, or else the oldest.
  TunnelStep _atWeek(TunnelTrack track, double tau) =>
      track.steps[math.min(track.indexAtWeek(tau), track.steps.length - 1)];

  /// The date and the depth follow from the place on the track.
  void _followTrack() {
    final track = _track;
    if (track == null || _ride != null) return;
    final near = track.nearest(_step);
    _tau = near.step == _step
        ? near.tau
        : _depths.tauOf(track.depthAt(_step, _depths));
  }

  /// Is at [at] at once.
  void _put(TunnelStep at) {
    _flight = null;
    _wheel = 0;
    if (at.step != _step) _hasTravelled = true;
    _pace = _trackSpeed = 0;
    _step = _stepBefore = at.step;
    _closeLimit.advance(_track!, step: _step, pace: 0, seconds: 0);
    _away = _awayTarget;
    _passedId = at.id;
    _start();
    _updateFast();
    _followTrack();
  }

  void _jumpToStep(TunnelStep at) {
    _halt();
    _put(at);
    notifyListeners();
  }

  /// Flies to [to]: slowing down by [decay], or without one in the time the way
  /// there takes. Who is not to be flown is there at once.
  void _flyTo(TunnelStep to, {double? decay}) {
    final distance = to.step - _step;
    if (_reduceMotion || _calm || distance == 0) {
      _jumpToStep(to);
      return;
    }
    _wheel = 0;
    _flight = (
      to: to,
      distance: distance,
      decay: decay,
      seconds: decay == null ? tunnelFlightSeconds(distance) : null,
    );
    _flightTime = 0;
    _hasTravelled = true;
    _heading = distance.sign;
    _start();
    notifyListeners();
  }

  /// Flies to the memory [id].
  void flyTo(String id) {
    if (_track?[id] case final to?) _flyTo(to);
  }

  /// Flies to the newest memory from [weeks] back on. Returns whether there is
  /// one yet: the year may not have been read.
  bool flyToWeek(double weeks) {
    final track = _track;
    if (track == null || track.steps.last.tau < weeks) return false;
    _flyTo(_atWeek(track, weeks));
    return true;
  }

  void _pass(TunnelTrack track) {
    final near = track.nearest(_step);
    if (near.id == _passedId) return;
    final close = closenessOf(near) * tunnelCloseShare(_step - near.step);
    _passedId = close > 0.5 ? near.id : null;
    if (_passedId != null) onPass?.call(near);
  }

  /// Goes [count] memories back in time, or toward now where it is negative: on
  /// from the one that is flown to.
  void _goBy(TunnelTrack track, int count) {
    final at = _flight == null
        ? track.nearestIndex(_step)
        : track.nearestIndex(_flight!.to.step);
    _flyTo(track.steps[(at + count).clamp(0, track.steps.length - 1)]);
  }

  /// The finger or the wheel moved [steps] along [track].
  void _moveAlong(TunnelTrack track, double steps) {
    final to = (_step + steps).clamp(-_overscroll, track.end + _overscroll);
    if (to == _step) return;
    _heading = (to - _step).sign;
    _step = to;
    _hasTravelled = true;
    _followTrack();
    _start();
    notifyListeners();
  }

  /// The finger left at [pace] memories per second.
  void _release(TunnelTrack track, double pace) {
    final landing = track.landing(_step, pace);
    if (!_calm && !_reduceMotion) {
      _flyTo(landing.at, decay: landing.decay);
    } else if (tunnelSettles(pace)) {
      _jumpToStep(landing.at);
    } else {
      _goBy(track, pace.sign.toInt());
    }
  }

  /// The wheel is at rest: on to the memory it was turned toward.
  void _wheelRested(TunnelTrack track) {
    final near = track.nearestIndex(_step);
    final off = (_step - track.steps[near].step) * _heading;
    final last = track.steps.length - 1;
    final to = off > _wheelStep ? near + _heading.toInt() : near;
    _flyTo(track.steps[to.clamp(0, last)], decay: tunnelSettleDecay);
  }

  /// A turn of the wheel by [pixels]; positive goes back in time.
  void scrollBy(double pixels) {
    final track = _track;
    if (track == null) {
      travel(pixels * depthPerScrollPixel);
      return;
    }
    _halt();
    _wheel = _wheelRest;
    _moveAlong(track, pixels / scrollPixelsPerStep);
  }

  /// [count] presses of an arrow key; positive goes back in time.
  void press(int count) => switch (_track) {
    // One that is held down must not make the memories flash where each is
    // there at once: it stays where it is.
    final track? when (_calm || _reduceMotion) && _closeLimit.isFull =>
      _jumpToStep(track.nearest(_step)),
    final track? => _goBy(track, count),
    null => travel(count * depthPerKey),
  };

  /// A wheel, trackpad or key step of [depth]; positive goes back in time.
  void travel(double depth) {
    final wasRiding = isRiding;
    _ride = null;
    _velocity = 0;
    _move(depth);
    if (wasRiding) notifyListeners();
  }

  /// A step of whole [weeks], for assistive technology; positive goes back. On
  /// a [track] it is a step to the next memory.
  void stepWeeks(int weeks) {
    if (_track case final track?) {
      _goBy(track, weeks.sign);
      return;
    }
    _halt();
    _setTau(_tau + weeks);
  }

  void dragStart({bool isTrackpad = false}) {
    _halt();
    _dragPixels = isTrackpad ? scrollPixelsPerStep : dragPixelsPerStep;
  }

  /// The finger moved [pixels] down the screen.
  void dragBy(double pixels) => switch (_track) {
    final track? => _moveAlong(track, pixels / _dragPixels),
    null => _move(pixels * depthPerDragPixel),
  };

  /// The finger left at [pixelsPerSecond]; the travel carries on, slows down
  /// and comes to rest on a memory where there is one.
  void dragEnd(double pixelsPerSecond) {
    if (_track case final track?) {
      _release(track, pixelsPerSecond / _dragPixels);
      return;
    }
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
    if (_track case final track?) {
      _flyTo(track.nearest(_step), decay: tunnelSettleDecay);
      return;
    }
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

  /// Everything stands still, such as while a memory is read. On a [track] it
  /// comes to rest on the memory next to it.
  void stop() {
    if (!isRiding && speed == 0 && _flight == null && _wheel == 0) return;
    _halt();
    if (_track != null) _settle();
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
  /// one before it. Null past the last one. On a [track] it is the next memory.
  TunnelPlacedMoment? get nextStop {
    if (_track case final track?) {
      final next = track.nearestIndex(_step) + 1;
      if (next == track.steps.length) return null;
      final id = track.steps[next].id;
      return _moments.firstWhere((it) => it.moment.id == id);
    }
    for (var it = year; ; it = _yearAt(it.far)) {
      if (_nextIn(it) case final next?) return next;
      if (it.far >= _weeks.length) return null;
    }
  }

  /// Goes to [placed] at once, or to now without one.
  void jumpTo(TunnelPlacedMoment? placed) {
    if (_track case final track?) {
      _jumpToStep(
        placed == null
            ? track.steps.first
            : track[placed.moment.id] ?? _atWeek(track, placed.tau),
      );
      return;
    }
    _halt();
    _others = 1;
    _setTau(placed == null ? 0 : _depths.tauOf(placed.depthIn(_depths)));
  }

  /// Goes to [weeks] back from now at once; on a [track] to the newest memory
  /// from there on.
  void jumpToWeek(double weeks) {
    if (_track case final track?) {
      _jumpToStep(_atWeek(track, weeks));
      return;
    }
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
    _flight = null;
    _wheel = 0;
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
      : _track != null
      ? _pace > (_isFast ? _slowPace : _fastPace)
      : speed > (_isFast ? _slowSpeed : _fastSpeed);

  /// Jumps to a place along the strip of the year the traveller is in: 1 is its
  /// last day, 0 its first. It stays in that year.
  void jumpToFraction(double fraction) {
    final (:near, :far) = year;
    final from = _depths.zOf(near);
    final deep = _depths.zOf(far) - from;
    final tau = _depths.tauOf(from + (1 - fraction.clamp(0.0, 1.0)) * deep);
    if (_track case final track?) {
      // The memory next to that place, of the same year.
      final ofYear = track.steps.where((it) => it.tau >= near && it.tau <= far);
      if (ofYear.isNotEmpty) {
        _jumpToStep(
          ofYear.reduce(
            (a, b) => (b.tau - tau).abs() < (a.tau - tau).abs() ? b : a,
          ),
        );
      }
      return;
    }
    _halt();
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

  double get _othersTarget => _track == null && (isRiding || _isFast) ? 0 : 1;

  double get _awayTarget => switch (focused) {
    // The large card comes once there is room for one more up close.
    final _? when _closeLimit.isHolding => 1,
    final at? => tunnelAway((_step - at.step).abs(), _pace),
    null => 0,
  };

  double get _swayTarget => _calm ? 0 : 1;

  void _start() {
    if (_ticker.isActive) return;
    _lastTick = Duration.zero;
    _ticker.start();
  }

  void _stopIfIdle() {
    final moving = _ride != null || _velocity != 0 || _push != 0;
    if (_flight != null || _wheel != 0 || _pace != 0) return;
    if (_track != null && _closeLimit.isBusy) return;
    if (_away != _awayTarget) return;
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
      _sway = tunnelEased(_sway, _swayTarget, seconds * depthEase);
      changed = true;
    }
    if (_others != _othersTarget) {
      _others = tunnelEased(_others, _othersTarget, seconds * _othersEase);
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
    if (_track case final track?) {
      final busy = _advanceAlong(track, seconds);
      changed = changed || busy;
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

  /// Moves on along [track] for a frame, and takes in how fast that was.
  /// Returns whether anything is in motion.
  bool _advanceAlong(TunnelTrack track, double seconds) {
    if (_ride != null) {
      _step = track.stepAt(cameraZ, _depths);
    } else if (_flight case final flight?) {
      _flightTime += seconds;
      final left = flight.distance * tunnelLegLeft(flight, _flightTime);
      final isThere = flight.seconds == null
          ? left.abs() < 0.004
          : _flightTime >= flight.seconds!;
      _step = isThere ? flight.to.step : flight.to.step - left;
      if (isThere) _flight = null;
    } else if (_wheel > 0) {
      _wheel = math.max(0, _wheel - seconds);
      if (_wheel == 0) _wheelRested(track);
    }
    final before = cameraZ;
    _followTrack();
    if (seconds <= 0) return true;
    final speed = (_step - _stepBefore).abs() / seconds;
    _trackSpeed = _stepBefore == _step
        ? 0
        : (track.depthAt(_step, _depths) - track.depthAt(_stepBefore, _depths))
                  .abs() /
              seconds;
    _stepBefore = _step;
    final wasMoving = _pace != 0;
    _pace += (speed - _pace) * math.min(1, _paceEase * seconds);
    if (speed == 0 && _pace < _restPace) _pace = 0;
    final wasHolding = _closeLimit.isHolding;
    _closeLimit.advance(
      track,
      step: _step,
      pace: _pace,
      seconds: seconds,
    );
    _pass(track);
    final wasAway = _away;
    _away = tunnelEased(_away, _awayTarget, _paceEase * seconds);
    return wasMoving ||
        wasHolding ||
        _pace != 0 ||
        cameraZ != before ||
        _away != wasAway;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
