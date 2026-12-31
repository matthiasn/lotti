import 'dart:math' as math;
import 'dart:typed_data';

import 'package:lotti/logic/video/h264_encoder.dart';
import 'package:lotti/logic/video/mp4_file.dart';

/// A slide of a video as pixels: red, green, blue and how opaque, which the
/// other three are multiplied by.
///
/// The `back` is as high as the video and can be wider: then it moves past, and
/// all of it is seen. The `words` stand still over it.
typedef VideoSlide = ({
  Uint8List back,
  int backWidth,
  Uint8List? words,
  int frames,
  bool isLeftwards,
});

const videoFramesPerSecond = 30;

/// How many frames two slides fade into each other for.
const videoFade = 14;

/// How many frames a video of slides has that are each up for [frames].
int videoLength(Iterable<int> frames) =>
    frames.fold(0, (sum, it) => sum + it) - videoFade * (frames.length - 1);

/// Frames for which a slide stands before and after it moves.
const _rest = 10;

const _sharp = 22;
const _good = 25;
const _fading = 29;

/// How far a slide whose back is [spare] pixels too wide has moved in one of its
/// [frames]. Always an even number, which the encoder can follow exactly.
int videoOffset(int frame, int frames, int spare) {
  final way = ((frame - _rest) / math.max(1, frames - 1 - 2 * _rest)).clamp(
    0.0,
    1.0,
  );
  final eased = way * way * (3 - 2 * way);
  return (eased * spare / 2).round() * 2;
}

/// How much of the next slide there is in a [frame] of the fade into it.
double videoShare(int frame) => (frame + 1) / (videoFade + 1);

/// How much there is of the words of two slides at a [share] of the next one.
/// Those that leave are gone before the others come, so that they are never one
/// over the other.
({double leaving, double coming}) videoWords(double share) => (
  leaving: math.max(0, 1 - 2 * share),
  coming: math.max(0, 2 * share - 1),
);

/// Encodes a [slide] up to where the [next] one is all there is to see. The
/// [index] is which one it is.
List<VideoSample> encodeSlide(
  VideoSlide slide,
  VideoSlide? next, {
  required int index,
  required int width,
  required int height,
}) {
  final encoder = H264Encoder(width, height);
  final shown = _Slide(slide, width, height);
  final coming = next == null ? null : _Slide(next, width, height);
  final first = index == 0 ? 0 : videoFade;
  final fadesAt = slide.frames - videoFade;
  final frame = YuvPicture(width, height);
  final other = YuvPicture(width, height);
  final samples = <VideoSample>[];
  for (var i = first; i < slide.frames; i++) {
    shown.drawInto(frame, i);
    final fade = i - fadesAt;
    final isFading = coming != null && fade >= 0;
    if (isFading) {
      coming.drawInto(other, fade);
      final share = videoShare(fade);
      _blend(frame, other, (share * 256).round());
      final (:leaving, coming: arriving) = videoWords(share);
      shown.drawWords(frame, leaving);
      coming.drawWords(frame, arriving);
    } else {
      shown.drawWords(frame, 1);
    }
    if (samples.isEmpty) {
      samples.add((
        nal: encoder.encodeWhole(frame, quantizer: _sharp, id: index & 1),
        isWhole: true,
      ));
    } else {
      samples.add((
        nal: encoder.encodeNext(
          frame,
          quantizer: isFading ? _fading : _good,
          motions: {
            shown.motionAt(i),
            0,
            if (isFading) coming.motionAt(fade),
          }.toList(),
        ),
        isWhole: false,
      ));
    }
  }
  return samples;
}

/// The encoded slides as one file.
Uint8List slideVideo(
  List<VideoSample> samples, {
  required int width,
  required int height,
}) {
  final encoder = H264Encoder(width, height);
  return mp4Of(
    samples,
    width: width,
    height: height,
    framesPerSecond: videoFramesPerSecond,
    sequence: encoder.sequence,
    pictures: encoder.pictures,
  );
}

void _blend(YuvPicture into, YuvPicture other, int share) {
  for (final (a, b) in [
    (into.y, other.y),
    (into.u, other.u),
    (into.v, other.v),
  ]) {
    final rest = 256 - share;
    for (var i = 0; i < a.length; i++) {
      a[i] = (a[i] * rest + b[i] * share + 128) >> 8;
    }
  }
}

/// A slide in the colours of video.
class _Slide {
  new(this.slide, this.width, this.height)
    : _back = _Layer(slide.back, slide.backWidth, height),
      _words = slide.words == null ? null : _Layer(slide.words!, width, height);

  final VideoSlide slide;
  final int width;
  final int height;
  final _Layer _back;
  final _Layer? _words;

  int _offset(int frame) {
    final spare = (slide.backWidth - width) & ~1;
    final moved = videoOffset(frame, slide.frames, spare);
    return slide.isLeftwards ? spare - moved : moved;
  }

  int motionAt(int frame) => _offset(frame) - _offset(frame - 1);

  void drawInto(YuvPicture picture, int frame) {
    final offset = _offset(frame);
    _copy(
      _back.y,
      slide.backWidth,
      offset,
      picture.y,
      picture.stride,
      width,
      height,
      picture.rows * 16,
    );
    for (final (from, to) in [(_back.u, picture.u), (_back.v, picture.v)]) {
      _copy(
        from,
        _back.chromaWidth,
        offset >> 1,
        to,
        picture.chromaStride,
        width >> 1,
        height >> 1,
        picture.rows * 8,
      );
    }
  }

  void drawWords(YuvPicture picture, double strength) {
    if (strength > 0) {
      _words?.drawOver(picture, (strength * 256).round());
    }
  }

  /// What a picture has beyond [width] and [height], up to whole macroblocks, is
  /// cut off again by the player. It costs least as more of the same.
  static void _copy(
    Uint8List from,
    int fromStride,
    int offset,
    Uint8List to,
    int toStride,
    int width,
    int height,
    int rows,
  ) {
    for (var line = 0; line < rows; line++) {
      final source = math.min(line, height - 1) * fromStride + offset;
      final start = line * toStride;
      to
        ..setRange(start, start + width, from, source)
        ..fillRange(start + width, start + toStride, from[source + width - 1]);
    }
  }
}

class _Layer {
  new(Uint8List pixels, this.width, this.height)
    : chromaWidth = width >> 1,
      y = Uint8List(width * height),
      u = Uint8List((width >> 1) * (height >> 1)),
      v = Uint8List((width >> 1) * (height >> 1)),
      _alpha = Uint8List(width * height) {
    for (var i = 0, at = 0; i < y.length; i++, at += 4) {
      final alpha = pixels[at + 3];
      if (alpha == 0) continue;
      // The brightness of HD video, from 16 to 235.
      y[i] =
          (pixels[at] * 11966 +
              pixels[at + 1] * 40254 +
              pixels[at + 2] * 4064 +
              alpha * 4112 +
              32768) >>
          16;
      _alpha[i] = alpha;
    }
    for (var line = 0; line < height >> 1; line++) {
      for (var i = 0; i < chromaWidth; i++) {
        final at = (line * 2 * width + i * 2) * 4;
        final below = at + width * 4;
        final red =
            pixels[at] + pixels[at + 4] + pixels[below] + pixels[below + 4];
        final green =
            pixels[at + 1] +
            pixels[at + 5] +
            pixels[below + 1] +
            pixels[below + 5];
        final blue =
            pixels[at + 2] +
            pixels[at + 6] +
            pixels[below + 2] +
            pixels[below + 6];
        final alpha =
            pixels[at + 3] +
            pixels[at + 7] +
            pixels[below + 3] +
            pixels[below + 7];
        if (alpha == 0) continue;
        final place = line * chromaWidth + i;
        u[place] =
            (red * -6596 -
                green * 22189 +
                blue * 28784 +
                alpha * 32897 +
                131072) >>
            18;
        v[place] =
            (red * 28784 -
                green * 26145 -
                blue * 2639 +
                alpha * 32897 +
                131072) >>
            18;
      }
    }
  }

  final int width;
  final int height;
  final int chromaWidth;
  final Uint8List y;
  final Uint8List u;
  final Uint8List v;
  final Uint8List _alpha;

  /// Where there is anything at all, by line.
  late final List<({int from, int to})?> _lines = [
    for (var line = 0; line < height; line++)
      () {
        var from = 0;
        final start = line * width;
        while (from < width && _alpha[start + from] == 0) {
          from++;
        }
        if (from == width) return null;
        var to = width;
        while (_alpha[start + to - 1] == 0) {
          to--;
        }
        return (from: from, to: to);
      }(),
  ];

  /// Draws it with [strength] of 256.
  void drawOver(YuvPicture picture, int strength) {
    for (var line = 0; line < height; line++) {
      final span = _lines[line];
      if (span == null) continue;
      final from = line * width;
      final to = line * picture.stride;
      for (var i = span.from; i < span.to; i++) {
        final alpha = _alpha[from + i] * strength >> 8;
        if (alpha == 0) continue;
        picture.y[to + i] =
            (y[from + i] * strength >> 8) +
            (picture.y[to + i] * (255 - alpha) + 127) ~/ 255;
      }
      if (line.isOdd) continue;
      final chromaFrom = (line >> 1) * chromaWidth;
      final chromaTo = (line >> 1) * picture.chromaStride;
      for (
        var i = span.from >> 1;
        i < math.min(chromaWidth, (span.to >> 1) + 1);
        i++
      ) {
        final at = from + i * 2;
        final alpha =
            (_alpha[at] +
                    _alpha[at + 1] +
                    _alpha[at + width] +
                    _alpha[at + width + 1] +
                    2) *
                strength >>
            10;
        if (alpha == 0) continue;
        picture.u[chromaTo + i] =
            (u[chromaFrom + i] * strength >> 8) +
            (picture.u[chromaTo + i] * (255 - alpha) + 127) ~/ 255;
        picture.v[chromaTo + i] =
            (v[chromaFrom + i] * strength >> 8) +
            (picture.v[chromaTo + i] * (255 - alpha) + 127) ~/ 255;
      }
    }
  }
}
