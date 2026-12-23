import 'dart:math' as math;
import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// A 32-bit FNV-1a hash of [id] and [salt]. `String.hashCode` differs
/// between platforms; a current must sit in the same place on every device.
int tunnelSeed(String id, [int salt = 0]) {
  var hash = 0x811c9dc5 ^ salt;
  for (final unit in id.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
  }
  // One avalanche round, so ids that differ in the last character still
  // land far apart.
  hash ^= hash >> 16;
  hash = (hash * 0x45d9f3b) & 0xffffffff;
  hash ^= hash >> 16;
  return hash;
}

/// A number in [0, 1) derived from [id] and [salt].
double tunnelUnit(String id, [int salt = 0]) =>
    tunnelSeed(id, salt) / 0x100000000;

/// A person's light at a contact, and while part of a running project.
const double tunnelContactLight = 0.8;
const double tunnelJoinedLight = 0.62;

/// Below this a current is dark and not drawn.
const double tunnelDarkThreshold = 0.006;

/// A current's name shows while its light in focus is above this.
const double tunnelNameThreshold = 0.07;

/// How long a stream takes to leave its thread and to merge back.
const double _branchWeeks = 1.6;

const double _contactSpreadWeeks = 0.6;
const double _joinEaseWeeks = 1.6;
const double _rampWeeks = 0.3;
const double _rampLead = 0.2;

/// Where a join from [far] to [near] weeks back is at its full weight. It eases
/// in within the 52 weeks it began in: those after them were there before it was
/// read, and nothing in them may move.
double _easedIn(double near, double far) {
  final seam = ((far / tunnelWeekCount).ceil() - 1) * tunnelWeekCount;
  return seam <= 0 ? near : math.max(near, seam + _joinEaseWeeks);
}

class _ResolvedJoin {
  new({
    required this.host,
    required this.near,
    required this.far,
    required this.strength,
    required this.offset,
  });

  final TunnelCurrentPath host;

  /// Weeks back at the end and at the start of the shared span.
  final double near;
  final double far;
  final double strength;

  /// Where the person runs relative to the host, 13 to 23 units away.
  final Offset offset;

  double weightAt(double tau) =>
      strength *
      tunnelSmoothStep((tau - near + _joinEaseWeeks) / _joinEaseWeeks) *
      tunnelSmoothStep((far + _joinEaseWeeks - tau) / _joinEaseWeeks);
}

/// Where one current runs and how brightly, at any point of the year.
class TunnelCurrentPath {
  new _(this.current, TunnelYear year)
    : _amplitude = 12 + 14 * tunnelUnit(current.id, 1),
      _phaseA = 2 * math.pi * tunnelUnit(current.id, 2),
      _phaseB = 2 * math.pi * tunnelUnit(current.id, 3),
      _near = current.end == null
          ? double.negativeInfinity
          : year.weeksBack(current.end!),
      _far = current.start == null
          ? double.infinity
          : year.weeksBack(current.start!),
      contactTaus = [
        for (final contact in current.contacts) year.weeksBack(contact),
      ]..sort();

  /// The paths of every current of [year], by id. People are resolved
  /// against the projects and trips they joined.
  static Map<String, TunnelCurrentPath> forYear(TunnelYear year) {
    final paths = {
      for (final current in year.currents)
        current.id: TunnelCurrentPath._(current, year),
    };
    for (final path in paths.values) {
      path._thread = paths[path.current.threadId];
      var index = 0;
      for (final join in path.current.joins) {
        final host = paths[join.hostId];
        if (host == null || identical(host, path)) continue;
        final distance = 13 + 10 * tunnelUnit(path.current.id, 4 + index);
        final angle =
            (tunnelUnit(path.current.id, 40 + index) - 0.5) * math.pi / 2;
        path._joins.add(
          _ResolvedJoin(
            host: host,
            near: _easedIn(year.weeksBack(join.to), year.weeksBack(join.from)),
            far: year.weeksBack(join.from),
            strength: join.strength,
            offset: Offset(
              distance * math.cos(angle),
              distance * math.sin(angle),
            ),
          ),
        );
        index++;
      }
    }
    return paths;
  }

  final TunnelCurrent current;
  final double _amplitude;
  final double _phaseA;
  final double _phaseB;
  final double _near;
  final double _far;
  final List<_ResolvedJoin> _joins = [];
  TunnelCurrentPath? _thread;

  /// Weeks back of each contact; people only.
  final List<double> contactTaus;

  bool get isPerson => current.kind == TunnelCurrentKind.person;
  bool get isThread => current.kind == TunnelCurrentKind.thread;

  /// Ribbon width in design units is `baseWidth + widthGain * v`.
  double get baseWidth => switch (current.kind) {
    TunnelCurrentKind.thread => 6,
    TunnelCurrentKind.person => 1,
    _ => 1.2,
  };
  double get widthGain => switch (current.kind) {
    TunnelCurrentKind.thread => 44,
    TunnelCurrentKind.person => 2.6,
    _ => 7,
  };

  /// Ribbon opacity is `baseOpacity * presence + opacityGain * v`.
  /// A thread has half the light of a stream.
  double get baseOpacity => switch (current.kind) {
    TunnelCurrentKind.thread => 0.08,
    TunnelCurrentKind.person => 0,
    _ => 0.16,
  };
  double opacityGainAt(double tau) => switch (current.kind) {
    TunnelCurrentKind.thread => 0.4 * _yearLight(tau),
    TunnelCurrentKind.person => 1.1,
    _ => 0.8,
  };

  /// How strong a thread is at [tau], eased from one year into the next.
  double _yearLight(double tau) {
    final years = current.yearLight;
    double of(int year) => years[year.clamp(0, years.length - 1)];
    final edge = (tau / tunnelWeekCount).round();
    final past = tau - edge * tunnelWeekCount;
    if (past.abs() >= 0.5) return of(tau ~/ tunnelWeekCount);
    final before = of(edge - 1);
    return before + (of(edge) - before) * tunnelSmoothStep(past + 0.5);
  }

  /// Where the current runs on its own: a slow wander around its home spot. A
  /// stream follows its thread instead, beside it while it is alive and on it
  /// where it begins and ends.
  Offset own(double tau) {
    final thread = _thread;
    if (thread == null) return _wander(tau);
    return thread.own(tau) + current.branch * _branchedAt(tau);
  }

  /// How far a stream has left its thread at [tau], 0 to 1.
  double _branchedAt(double tau) {
    // A short one still gets all the way out.
    final ease = math.min(_branchWeeks, (_far - _near) / 2);
    if (ease <= 0) return 0;
    return tunnelSmoothStep((tau - _near) / ease) *
        tunnelSmoothStep((_far - tau) / ease);
  }

  Offset _wander(double tau) => Offset(
    current.home.dx +
        _amplitude * math.sin(tau * 0.23 + _phaseA) +
        _amplitude * 0.5 * math.sin(tau * 0.61 + _phaseB),
    current.home.dy + _amplitude * 0.8 * math.cos(tau * 0.19 + _phaseB),
  );

  /// How far the current has moved over to a host at [tau], 0 to 1.
  double joinedAt(double tau) {
    var joined = 0.0;
    for (final join in _joins) {
      joined = math.max(joined, join.weightAt(tau));
    }
    return joined;
  }

  /// Where the current runs at [tau]: its own path, pulled alongside any
  /// project or trip the person is part of.
  Offset positionAt(double tau) {
    var position = own(tau);
    for (final join in _joins) {
      final weight = join.weightAt(tau);
      if (weight <= 0) continue;
      position = Offset.lerp(
        position,
        join.host.own(tau) + join.offset,
        weight,
      )!;
    }
    return position;
  }

  /// Whether the thing is alive at [tau], easing in and out at its ends;
  /// 0 to 1. A person is present wherever their current is lit.
  double presenceAt(double tau) {
    if (isThread) return math.min(1, _yearLight(tau) / tunnelFaintThread);
    if (isPerson) return intensityAt(tau) > tunnelDarkThreshold ? 1 : 0;
    return tunnelSmoothStep((tau - _near + _rampLead) / _rampWeeks) *
        tunnelSmoothStep((_far + _rampLead - tau) / _rampWeeks);
  }

  /// The light of the current at [tau], 0 to 1.
  double intensityAt(double tau) {
    if (!isPerson) return _weekValue(tau) * presenceAt(tau);
    var light = 0.0;
    // The nearest one on either side is the brightest here.
    final next = lowerBound(contactTaus, tau);
    for (
      var i = math.max(0, next - 1);
      i <= next && i < contactTaus.length;
      i++
    ) {
      final d = (tau - contactTaus[i]) / _contactSpreadWeeks;
      light = math.max(light, tunnelContactLight * math.exp(-d * d));
    }
    for (final join in _joins) {
      light = math.max(light, tunnelJoinedLight * join.weightAt(tau));
    }
    return light;
  }

  /// The weekly value at [tau], interpolated between week centres.
  double _weekValue(double tau) {
    final values = current.intensity;
    if (values.isEmpty) return 0;
    final u = (tau - 0.5).clamp(0.0, values.length - 1.0);
    final i = math.min(values.length - 1, u.floor());
    final next = math.min(values.length - 1, i + 1);
    return values[i] + (values[next] - values[i]) * (u - i);
  }
}
