import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/logic/photo_way.dart';
import 'package:lotti/features/events/logic/photo_window.dart';

const _box = Size(360, 640);
const _aspect = 1.5;

/// The left of the photo, as wide as the box is.
final Rect _from = partInBox(
  wholePhoto,
  aspect: _aspect,
  box: _box,
  alignment: Alignment.centerLeft,
);

PhotoWay _way(Rect to, {Rect bounds = wholePhoto}) => PhotoWay(
  from: _from,
  to: to,
  bounds: bounds,
  aspect: _aspect,
  box: _box,
);

Iterable<double> _frames(PhotoWay way) sync* {
  for (var time = 0.0; time <= way.seconds; time += 1 / 30) {
    yield time;
  }
}

void main() {
  const clock = Rect.fromLTWH(0.7, 0.1, 0.12, 0.2);

  test('goes from the whole photo to a detail and back', () {
    final way = _way(clock);
    // It stands while the slide before goes over into it, for 14 frames.
    expect(way.at(0), _from);
    expect(way.at(14 / 30), _from);
    expect(way.closeness(14 / 30), 0);
    expect(way.closeness(way.seconds / 2), 1);
    expect(isWindowIn(clock, way.at(way.seconds / 2)), isTrue);
    expect(way.at(way.seconds / 2).width, lessThan(_from.width * 0.7));
    expect(way.at(way.seconds), _from);
    expect(way.closeness(way.seconds), 0);
  });

  test('keeps its shape, stays on the photo and never jumps', () {
    for (final (to, bounds) in [
      (clock, wholePhoto),
      (const Rect.fromLTWH(0.05, 0.6, 0.9, 0.2), wholePhoto),
      (
        const Rect.fromLTWH(0.1, 0.2, 0.2, 0.2),
        const Rect.fromLTWH(0, 0, 0.5, 1),
      ),
    ]) {
      final way = _way(to, bounds: bounds);
      Rect? before;
      for (final time in _frames(way)) {
        final now = way.at(time);
        expect(
          now.width * _aspect / now.height,
          closeTo(_box.aspectRatio, 1e-6),
        );
        expect(isWindowIn(now, bounds), isTrue, reason: '$now at $time');
        if (before != null) {
          expect((now.center - before.center).distance, lessThan(0.05));
          expect(now.width / before.width, inInclusiveRange(0.94, 1.06));
        }
        before = now;
      }
    }
  });

  test('moves past a detail that is wider than the box, to see all of it', () {
    const banner = Rect.fromLTWH(0.05, 0.6, 0.9, 0.2);
    final way = _way(banner);
    final seen = _frames(way).where((it) => way.closeness(it) > 0.999);
    final all = seen.map(way.at).reduce((a, b) => a.expandToInclude(b));
    expect(isWindowIn(banner, all), isTrue);
    expect(way.seconds, greaterThan(_way(clock).seconds));
  });
}
