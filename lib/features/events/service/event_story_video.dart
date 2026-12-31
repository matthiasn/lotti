import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/logic/video/mp4_file.dart';
import 'package:lotti/logic/video/slide_video.dart';
import 'package:lotti/utils/platform.dart';

/// Draws a page as large as it is shared.
typedef EventPageDrawer = Future<ui.Image> Function(EventSummaryPage page);

/// Pixels of a video to a unit of a slide.
const eventSlideScale = 3.0;

/// For how many frames a slide is up, with the two it shares with its neighbours.
int storyFrames(EventSummaryPage slide) =>
    (slide.seconds * videoFramesPerSecond).round();

/// How long the video of [slides] is.
Duration storyLength(Iterable<EventSummaryPage> slides) => Duration(
  milliseconds:
      videoLength(slides.map(storyFrames)) * 1000 ~/ videoFramesPerSecond,
);

/// Pixels on their way to an isolate.
typedef _Layers = ({
  TransferableTypedData back,
  int backWidth,
  TransferableTypedData? words,
});

/// The [slides] as one video, or null once [isCancelled] says nobody wants it any
/// more.
///
/// Each is drawn once, and then encoded apart from the others, as many at a time
/// as the device has room for. [onProgress] is told how much is done, from 0 to 1.
Future<Uint8List?> eventStoryVideo(
  List<EventSummaryPage> slides, {
  required EventPageDrawer draw,
  void Function(double done)? onProgress,
  bool Function()? isCancelled,
}) async {
  // A slide is some 25 MB, and each of them holds two.
  final most = math.max(
    1,
    math.min(Platform.numberOfProcessors - 1, isMobile ? 2 : 4),
  );
  final parts = List<List<VideoSample>?>.filled(slides.length, null);
  final running = <Future<void>>{};
  var size = ui.Size.zero;
  var done = 0;

  Future<_Drawn> drawn(EventSummaryPage slide) async {
    final back = await draw(slide.back);
    final front = slide.front;
    final words = front == null ? null : await draw(front);
    try {
      size = ui.Size(
        (words ?? back).width.toDouble(),
        back.height.toDouble(),
      );
      return (
        back: await _pixels(back),
        backWidth: back.width,
        words: words == null ? null : await _pixels(words),
      );
    } finally {
      back.dispose();
      words?.dispose();
    }
  }

  var next = await drawn(slides.first);
  for (var i = 0; i < slides.length; i++) {
    final now = next;
    final isLast = i == slides.length - 1;
    if (!isLast) next = await drawn(slides[i + 1]);
    while (running.length >= most) {
      await Future.any(running);
    }
    if (isCancelled?.call() ?? false) return null;
    late final Future<void> job;
    job =
        _encode(
              _sent(now),
              slides[i],
              isLast ? null : _sent(next),
              isLast ? null : slides[i + 1],
              index: i,
              width: size.width.toInt(),
              height: size.height.toInt(),
            )
            .then((part) {
              parts[i] = part;
              onProgress?.call(++done / slides.length);
            })
            .whenComplete(() => running.remove(job));
    running.add(job);
  }
  await Future.wait(running.toList());
  if (isCancelled?.call() ?? false) return null;
  return slideVideo(
    [for (final part in parts) ...part!],
    width: size.width.toInt(),
    height: size.height.toInt(),
  );
}

typedef _Drawn = ({ByteData back, int backWidth, ByteData? words});

Future<ByteData> _pixels(ui.Image image) async => (await image.toByteData())!;

_Layers _sent(_Drawn slide) => (
  back: TransferableTypedData.fromList([slide.back]),
  backWidth: slide.backWidth,
  words: slide.words == null
      ? null
      : TransferableTypedData.fromList([slide.words!]),
);

// Not where the images are, which would be sent along.
Future<List<VideoSample>> _encode(
  _Layers now,
  EventSummaryPage slide,
  _Layers? next,
  EventSummaryPage? coming, {
  required int index,
  required int width,
  required int height,
}) {
  final frames = storyFrames(slide);
  final isLeftwards = slide.isLeftwards;
  final framesAfter = coming == null ? 0 : storyFrames(coming);
  final isLeftwardsAfter = coming?.isLeftwards ?? false;
  return Isolate.run(
    () => encodeSlide(
      _received(now, frames, isLeftwards: isLeftwards),
      next == null
          ? null
          : _received(next, framesAfter, isLeftwards: isLeftwardsAfter),
      index: index,
      width: width,
      height: height,
    ),
  );
}

VideoSlide _received(
  _Layers layers,
  int frames, {
  required bool isLeftwards,
}) => (
  back: layers.back.materialize().asUint8List(),
  backWidth: layers.backWidth,
  words: layers.words?.materialize().asUint8List(),
  frames: frames,
  isLeftwards: isLeftwards,
);
