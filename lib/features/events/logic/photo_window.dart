import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// A window on a photo, from 0 to 1 of its width and of its height. It is about
/// the photo and not about the page, so it stays right on any page and in any
/// format.
const wholePhoto = Rect.fromLTWH(0, 0, 1, 1);

/// No side of a window is shorter than this.
const leastPhotoWindow = 0.2;

/// How many pixels of a photo there have to be over the width of a slide, which
/// has 1080: closer than that it is only blurred.
const _leastPixels = 720;

/// [window] inside of [bounds], and no smaller than can be seen. With
/// [pixels], the size of the photo, it is no smaller than is still sharp.
Rect clampedWindow(Rect window, {Rect bounds = wholePhoto, Size? pixels}) {
  var width = math.max(leastPhotoWindow, window.width);
  var height = math.max(leastPhotoWindow, window.height);
  if (pixels != null) {
    final across = math.max(
      width * pixels.width,
      height * pixels.height * 9 / 16,
    );
    final grown = math.max(1, _leastPixels / across);
    width *= grown;
    height *= grown;
  }
  return movedInto(
    Rect.fromCenter(center: window.center, width: width, height: height),
    bounds,
  );
}

/// [rect] moved, and where it is too large cut, to be inside of [bounds].
Rect movedInto(Rect rect, Rect bounds) {
  final width = math.min(rect.width, bounds.width);
  final height = math.min(rect.height, bounds.height);
  return Rect.fromLTWH(
    (rect.center.dx - width / 2).clamp(bounds.left, bounds.right - width),
    (rect.center.dy - height / 2).clamp(bounds.top, bounds.bottom - height),
    width,
    height,
  );
}

/// What of [part] fills a [box] of another shape, of a photo that is [aspect]
/// times as wide as high.
Rect partInBox(
  Rect part, {
  required double aspect,
  required Size box,
  Alignment alignment = Alignment.center,
}) {
  final shape = box.aspectRatio / aspect;
  final width = math.min(part.width, part.height * shape);
  return alignment.inscribe(Size(width, width / shape), part);
}

/// All of [window] and what is around it, in the shape of a [box]. Null where
/// the photo, inside of [bounds], does not go on far enough for that.
Rect? windowInBox(
  Rect window, {
  required double aspect,
  required Size box,
  Rect bounds = wholePhoto,
}) {
  final shape = box.aspectRatio / aspect;
  final width = math.max(window.width, window.height * shape);
  final height = width / shape;
  if (width > bounds.width + 1e-9 || height > bounds.height + 1e-9) return null;
  return movedInto(
    Rect.fromCenter(center: window.center, width: width, height: height),
    bounds,
  );
}

/// Whether [inner] is in [outer], but for a rounding error.
bool isWindowIn(Rect inner, Rect outer) {
  final wider = outer.inflate(1e-6);
  return inner.left >= wider.left &&
      inner.top >= wider.top &&
      inner.right <= wider.right &&
      inner.bottom <= wider.bottom;
}
