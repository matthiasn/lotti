import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/logic/photo_window.dart';

Matcher _near(Rect rect) => isA<Rect>()
    .having((it) => it.left, 'left', closeTo(rect.left, 1e-6))
    .having((it) => it.top, 'top', closeTo(rect.top, 1e-6))
    .having((it) => it.right, 'right', closeTo(rect.right, 1e-6))
    .having((it) => it.bottom, 'bottom', closeTo(rect.bottom, 1e-6));

void main() {
  group('a window', () {
    test('stays on the photo, as large as it is', () {
      expect(
        clampedWindow(const Rect.fromLTWH(0.8, -0.3, 0.4, 0.5)),
        _near(const Rect.fromLTWH(0.6, 0, 0.4, 0.5)),
      );
    });

    test('is never too small to see, nor larger than the photo', () {
      expect(
        clampedWindow(const Rect.fromLTWH(0.5, 0.5, 0, 0)),
        _near(const Rect.fromLTWH(0.4, 0.4, 0.2, 0.2)),
      );
      expect(clampedWindow(const Rect.fromLTWH(-1, -1, 4, 4)), wholePhoto);
    });

    test('stays in what is left of a photo that is cropped', () {
      const crop = Rect.fromLTWH(0.5, 0.5, 0.4, 0.3);
      expect(
        clampedWindow(const Rect.fromLTWH(0, 0, 0.3, 0.9), bounds: crop),
        _near(const Rect.fromLTWH(0.5, 0.5, 0.3, 0.3)),
      );
    });

    test('goes no closer than the photo is sharp', () {
      const window = Rect.fromLTWH(0.4, 0.4, 0.2, 0.2);
      // Of 4000 pixels a fifth is enough.
      expect(
        clampedWindow(window, pixels: const Size(4000, 3000)),
        _near(window),
      );
      final small = clampedWindow(window, pixels: const Size(1440, 1080));
      expect(small.width * 1440, closeTo(720, 1e-6));
      expect(small.center, within(distance: 1e-6, from: window.center));
    });
  });

  test(
    'a part fills a box of another shape from the side it is aligned to',
    () {
      // Half of a photo twice as wide as high is a square.
      const half = Rect.fromLTWH(0.5, 0, 0.5, 1);
      expect(
        partInBox(half, aspect: 2, box: const Size(10, 10)),
        _near(half),
      );
      expect(
        partInBox(
          half,
          aspect: 2,
          box: const Size(10, 20),
          alignment: Alignment.centerRight,
        ),
        _near(const Rect.fromLTWH(0.75, 0, 0.25, 1)),
      );
      expect(
        partInBox(
          half,
          aspect: 2,
          box: const Size(20, 10),
          alignment: Alignment.topCenter,
        ),
        _near(const Rect.fromLTWH(0.5, 0, 0.5, 0.5)),
      );
    },
  );

  group('in a box of another shape', () {
    const window = Rect.fromLTWH(0.6, 0.1, 0.2, 0.2);

    test('all of a window is seen, with what is around it', () {
      final shown = windowInBox(window, aspect: 1, box: const Size(10, 20))!;
      expect(shown.size.aspectRatio, closeTo(0.5, 1e-6));
      expect(isWindowIn(window, shown), isTrue);
      expect(isWindowIn(shown, wholePhoto), isTrue);
    });

    test('nothing is seen that is cut off', () {
      const crop = Rect.fromLTWH(0.5, 0, 0.5, 0.5);
      final shown = windowInBox(
        window,
        aspect: 1,
        box: const Size(10, 20),
        bounds: crop,
      )!;
      expect(isWindowIn(shown, crop), isTrue);
    });

    test('one that is too long for it does not fit', () {
      expect(
        windowInBox(
          const Rect.fromLTWH(0, 0.4, 0.9, 0.2),
          aspect: 1.5,
          box: const Size(9, 16),
        ),
        isNull,
      );
    });
  });
}
