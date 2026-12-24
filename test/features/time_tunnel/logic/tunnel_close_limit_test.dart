import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_close_limit.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_track.dart';

void main() {
  // All alike and one step apart.
  final track = TunnelTrack([
    for (var i = 0; i < 9; i++)
      (id: 'm$i', tau: i * 1.0, rank: 0.5, isNow: false),
  ]);
  late TunnelCloseLimit limit;
  setUp(() => limit = TunnelCloseLimit());

  /// The focus goes to the memory [to] in [seconds].
  void go(int from, int to, {double seconds = 0.1, double pace = 0}) =>
      limit.advance(track, from: from, to: to, pace: pace, seconds: seconds);

  double closeness(int index, {double? step, double pace = 0}) =>
      limit.closeness(
        track.steps[index],
        isFocused: step == null,
        step: step ?? track.steps[index].step,
        pace: pace,
      );

  test('holds the fourth in a second back, and then lets it come', () {
    go(0, 0);
    go(0, 1);
    go(1, 2);
    expect(closeness(2), 1);
    expect(limit.isFull, isTrue);
    go(2, 3);
    expect(closeness(3), 0.5);

    // The first of them was 0.3 seconds ago.
    go(3, 3, seconds: 0.6);
    expect(closeness(3), 0.5);
    go(3, 3, seconds: 0.2);
    expect(closeness(3), greaterThan(0.5));
    go(3, 3, seconds: 0.3);
    expect(closeness(3), 1);
  });

  test('the next one makes way before it comes in focus, without a jump', () {
    go(0, 0);
    go(0, 2);
    var before = closeness(3, step: track.steps[2].step);
    expect(before, 1, reason: 'a whole step away');
    final from = track.steps[2].step;
    final half = (track.steps[3].step - from) / 2;
    for (var i = 1; i <= 20; i++) {
      go(2, 2, seconds: 0.02);
      final now = closeness(3, step: from + half * i / 20);
      expect(before - now, inInclusiveRange(0, 0.1));
      before = now;
    }
    go(2, 3, seconds: 0);
    expect(closeness(3), closeTo(before, 0.01));
    expect(closeness(3), 0.5);
  });

  test('one that streams by at the side does not count', () {
    final low = track.steps.indexWhere((it) => it.level == 0);
    final high = track.steps.indexWhere((it) => it.level == 7);
    // Too fast for all but the strongest.
    go(high, low, pace: 40);
    expect(limit.isFull, isFalse);
    expect(closeness(low, pace: 40), 0);
  });

  test('one that falls back and comes again counts twice', () {
    final low = track.steps.indexWhere((it) => it.level == 0);
    for (var i = 0; i < 3; i++) {
      go(low, low);
      go(low, low, pace: 40);
    }
    expect(limit.isFull, isTrue);
    go(low, low);
    expect(closeness(low), 0.5);
  });

  test('is done once a second has passed', () {
    go(0, 4);
    expect(limit.isHolding, isTrue);
    expect(limit.isBusy, isTrue);
    for (var i = 0; i < 30; i++) {
      go(4, 4);
    }
    expect(limit.isHolding, isFalse);
    expect(limit.isBusy, isFalse);
  });
}
