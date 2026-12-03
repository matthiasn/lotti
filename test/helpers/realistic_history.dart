import 'dart:async';
import 'dart:math';

import 'package:lotti/classes/vector_clock.dart';

/// One entity written and synced by three hosts along a history that can
/// happen, then delivered everywhere in random orders (#5239).
///
/// Hand-picked vector clocks are easy to get wrong in a way no history
/// produces; generating the histories is what made the bugs of #5230 and
/// #5243 show. The hosts here:
///
/// - spend host-global counters, so other entities' writes leave gaps;
/// - read wall clocks that disagree by minutes;
/// - build each write on the row they hold, and receive the versions sent
///   so far in any order.
///
/// At the end every host, and a device that saw only the first version
/// ([fresh]), receives every version in its own random order. A merge that
/// converges leaves all of them with the same row.
class RealisticHistory<V> {
  RealisticHistory(this.rnd);

  static const hosts = ['A', 'B', 'C'];

  /// A device that held only the first version until the end.
  static const fresh = 'fresh';

  /// Every host, then [fresh]: the devices whose rows must agree.
  static const List<String> devices = [...hosts, fresh];

  static final epoch = DateTime.utc(2026, 3, 15, 12);

  static const _skewMinutes = {'A': 0, 'B': -7, 'C': 5};

  final Random rnd;

  /// The versions written so far, in the order they were written.
  final sent = <V>[];

  final Map<String, int> _counters = {for (final h in hosts) h: 1};
  int _tick = 0;

  /// [host]'s wall clock for the next step. Each step is three minutes on,
  /// and the hosts' clocks disagree by up to twelve, so a write can be
  /// stamped before the one it builds on.
  DateTime nextNow(String host) {
    _tick++;
    return epoch.add(Duration(minutes: _tick * 3 + _skewMinutes[host]!));
  }

  /// [previous] with [host]'s next counter. Counters are per host, not per
  /// entity: other writes spend some.
  VectorClock nextClock(String host, VectorClock? previous) {
    _counters[host] = _counters[host]! + 1 + rnd.nextInt(2);
    return VectorClock({...?previous?.vclock, host: _counters[host]!});
  }

  /// A fresh random label. Sequential labels would make content order follow
  /// causality, and a merge that breaks ties by content would then pass by
  /// accident.
  String label() => rnd.nextInt(1 << 30).toRadixString(36);

  /// Plays 4 to 13 random steps — a host writes ([write] returns the version
  /// it sends, or null when the host has nothing to write) or receives a
  /// version sent so far — and then delivers every sent version to every
  /// device in [devices], each in its own random order.
  Future<void> play({
    required FutureOr<V?> Function(String host, DateTime now) write,
    required FutureOr<void> Function(String device, V version) receive,
  }) async {
    final steps = 4 + rnd.nextInt(10);
    for (var step = 0; step < steps; step++) {
      final host = hosts[rnd.nextInt(hosts.length)];
      if (sent.isEmpty || rnd.nextInt(3) > 0) {
        final version = await write(host, nextNow(host));
        if (version != null) sent.add(version);
      } else {
        await receive(host, sent[rnd.nextInt(sent.length)]);
      }
    }
    for (final device in devices) {
      for (final version in [...sent]..shuffle(rnd)) {
        await receive(device, version);
      }
    }
  }
}
