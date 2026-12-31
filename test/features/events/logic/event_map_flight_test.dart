import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/logic/event_map_flight.dart';

const ({Offset focus, double span}) _whole = (
  focus: Offset(0.5, 0.5),
  span: 0.01,
);
const double _near = 0.01 / 2.4;

EventMapFlight _over(List<Offset> spots, {double closest = 0}) =>
    EventMapFlight(spots, whole: _whole, closest: closest);

List<EventMapSight> _frames(EventMapFlight flight) => [
  for (var i = 0; i <= flight.seconds * 30; i++) flight.at(i / 30),
];

void main() {
  const spots = [
    Offset(0.498, 0.497),
    Offset(0.499, 0.499),
    Offset(0.499, 0.501),
    Offset(0.504, 0.503),
  ];

  test('comes in from further out, and ends where everything is seen', () {
    final flight = _over(spots);
    expect(flight.at(0), (focus: _whole.focus, span: 0.03, reached: -1.0));
    // Still there while the slide before goes over into it.
    expect(flight.at(0.6), flight.at(0));
    for (final time in [flight.seconds, flight.seconds + 1]) {
      final (:focus, :span, :reached) = flight.at(time);
      expect((focus - _whole.focus).distance, lessThan(1e-9));
      expect(span, closeTo(_whole.span, 1e-9));
      expect(reached, 3);
    }
  });

  test('rests at each stop, close up, in their order', () {
    final frames = _frames(_over(spots));
    for (final (index, spot) in spots.indexed) {
      final there = frames.where(
        (it) =>
            (it.focus - spot).distance < 1e-9 && it.reached == index.toDouble(),
      );
      expect(there.length, greaterThan(5), reason: 'stop $index');
      expect(there.first.span, closeTo(_near, 1e-9));
    }
    final reached = [for (final it in frames) it.reached];
    expect(reached, [...reached]..sort());
  });

  test('neither starts nor stops with a jolt', () {
    for (final some in [
      spots,
      const [Offset(0.5, 0.5)],
      [for (var i = 0; i < 30; i++) Offset(0.49 + i * 7e-4, 0.5)],
    ]) {
      final frames = _frames(_over(some));
      // By how much of what is seen the ground moves in a frame, and grows.
      final speeds = [
        for (var i = 1; i < frames.length; i++)
          (
            (frames[i].focus - frames[i - 1].focus) / frames[i].span,
            math.log(frames[i].span / frames[i - 1].span),
          ),
      ];
      expect(speeds.first, (Offset.zero, 0));
      for (var i = 1; i < speeds.length; i++) {
        final (move, growth) = speeds[i];
        final (moveBefore, growthBefore) = speeds[i - 1];
        expect((move - moveBefore).distance, lessThan(0.025));
        expect((growth - growthBefore).abs(), lessThan(0.025));
      }
    }
  });

  test('goes up on a long way, and stays low on a short one', () {
    double highest(Offset to) =>
        _frames(_over([const Offset(0.5, 0.5), to]))
            .where((it) => it.reached > 0 && it.reached < 1)
            .map((it) => it.span)
            .reduce(math.max);
    expect(highest(const Offset(0.52, 0.5)), greaterThan(_near * 2));
    expect(highest(const Offset(0.501, 0.5)), lessThan(_near * 1.1));
  });

  test('is over in time, however many stops there are', () {
    final many = [
      for (var i = 0; i < 40; i++)
        Offset(0.49 + (i % 7) * 0.003, 0.49 + i * 0.0005),
    ];
    final flight = _over(many);
    expect(flight.seconds, lessThan(13));
    final reached = [for (final it in _frames(flight)) it.reached];
    expect(reached.last, 39);
    expect(reached, [...reached]..sort());
  });

  test('goes there and back, also where it only rests at one end', () {
    final flight = _over([
      for (var i = 0; i < 13; i++) Offset(0.498 + (i % 2) * 0.004, 0.5),
    ]);
    final frames = _frames(flight);
    var ways = 0;
    for (final (index, it) in frames.indexed.skip(1)) {
      const middle = 0.5;
      if (frames[index - 1].focus.dx < middle && it.focus.dx >= middle) ways++;
      expect((it.focus - frames[index - 1].focus).distance, lessThan(0.0008));
    }
    expect(ways, greaterThanOrEqualTo(6));
  });

  test('stops at one place are one, and never too close', () {
    const spot = Offset(0.5, 0.5);
    final frames = _frames(_over([spot, spot, spot], closest: 0.008));
    expect(frames.last.reached, 2);
    expect(frames.every((it) => it.span >= 0.008 - 1e-12), isTrue);
    expect(frames.every((it) => it.focus.isFinite), isTrue);
  });
}
