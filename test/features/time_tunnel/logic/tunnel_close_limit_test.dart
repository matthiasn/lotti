import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_close_limit.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_flight.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_track.dart';

void main() {
  // All alike and one step apart.
  final track = TunnelTrack([
    for (var i = 0; i < 9; i++)
      (id: 'm$i', tau: i * 1.0, rank: 0.5, isNow: false),
  ]);
  late TunnelCloseLimit limit;
  setUp(() => limit = TunnelCloseLimit());

  /// The traveller is at [step] after [seconds].
  void go(double step, {double seconds = 0.1, double pace = 0}) =>
      limit.advance(track, step: step, pace: pace, seconds: seconds);

  /// How far the memory [index] is up close for a traveller at [step], or who
  /// is there.
  double upClose(int index, {double? step, double pace = 0}) {
    final it = track.steps[index];
    return limit.closeness(it, step: step ?? it.step, pace: pace) *
        tunnelCloseShare((step ?? it.step) - it.step);
  }

  test('holds the fourth in a second back, and then lets it come', () {
    for (final it in track.steps.take(3)) {
      go(it.step);
    }
    expect(upClose(2), 1);
    expect(limit.isFull, isTrue);
    final fourth = track.steps[3].step;
    go(fourth);
    expect(upClose(3), 0.5);

    // The first of them was 0.3 seconds ago.
    go(fourth, seconds: 0.6);
    expect(upClose(3), 0.5);
    go(fourth, seconds: 0.15);
    expect(upClose(3), inExclusiveRange(0.5, 1));
    go(fourth, seconds: 0.3);
    expect(upClose(3), 1);
  });

  test('the one ahead waits at half of the way before it is in focus, without '
      'a jump', () {
    // Also right after three jumps, and before the next frame.
    for (var i = 0; i < 3; i++) {
      go(track.steps[i].step, seconds: 0);
    }
    final from = track.steps[2].step;
    final way = track.steps[3].step - from;
    var before = upClose(3, step: from);
    for (var share = 0.0; share <= 1; share += 0.01) {
      final now = upClose(3, step: from + way * share);
      expect(now, lessThanOrEqualTo(0.5 + 1e-9), reason: '$share of the way');
      expect((now - before).abs(), lessThan(0.05));
      before = now;
      go(from + way * share, seconds: 0.005);
      expect(upClose(3, step: from + way * share), closeTo(now, 1e-9));
    }
    expect(before, closeTo(0.5, 1e-9));
  });

  test('one that is come back to counts, though it never was in focus', () {
    // To and fro between two memories, not quite as far as the next one.
    final from = track.steps[2].step;
    final way = track.steps[3].step - from;
    for (var i = 0; i < 3; i++) {
      go(from + way * 0.05);
      go(from + way * 0.45);
    }
    expect(limit.isFull, isTrue);
  });

  test('one that streams by at the side does not count', () {
    final low = track.steps.firstWhere((it) => it.level == 0);
    // Too fast for all but the strongest.
    go(low.step, pace: 40);
    expect(limit.isBusy, isFalse);
    expect(limit.closeness(low, step: low.step, pace: 40), 0);
  });

  test('one that falls back and comes again counts twice', () {
    final low = track.steps.firstWhere((it) => it.level == 0);
    for (var i = 0; i < 3; i++) {
      go(low.step);
      go(low.step, pace: 40);
    }
    expect(limit.isFull, isTrue);
    go(low.step);
    expect(limit.closeness(low, step: low.step, pace: 0), 0.5);
  });

  test('is done once a second has passed', () {
    for (var i = 0; i < 4; i++) {
      go(track.steps[i].step);
    }
    expect(limit.isHolding, isTrue);
    expect(limit.isBusy, isTrue);
    for (var i = 0; i < 30; i++) {
      go(track.steps[3].step);
    }
    expect(limit.isHolding, isFalse);
    expect(limit.isBusy, isFalse);
  });
}
