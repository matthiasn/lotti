import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:collection/collection.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/logic/video/frame_isolate.dart';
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

/// How many of them the way over its map, or into its photo, takes.
int storyFlightFrames(EventSummaryPage slide) =>
    ((slide.flight?.seconds ?? 0) * videoFramesPerSecond).round();

/// A [frame] of that way.
EventSummaryPage storyFlightAt(EventSummaryPage slide, int frame) =>
    slide.flight!.at(frame / videoFramesPerSecond);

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
  var isOver = false;
  bool isUnwanted() => isOver || (isCancelled?.call() ?? false);
  var size = ui.Size.zero;
  var done = 0;

  Future<_Drawn> drawn(EventSummaryPage slide) async {
    final back = await draw(slide.back);
    final front = slide.front;
    final words = front == null ? null : await draw(front);
    try {
      size = ui.Size(
        // What is wider than the slide moves past.
        (back.width * slide.size.width / slide.back.size.width).roundToDouble(),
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

  final frames = slides.map(storyFrames).sum;
  void report(int more) {
    if (!isOver) onProgress?.call((done += more) / frames);
  }

  Future<List<VideoSample>?> flown(
    EventSummaryPage slide, {
    required int from,
    required int id,
  }) async {
    final samples = <Future<VideoSample>>[];
    FrameIsolate? isolate;
    try {
      EventSummaryPage? before;
      for (var i = from; i < storyFlightFrames(slide); i++) {
        if (isUnwanted()) return null;
        final page = storyFlightAt(slide, i);
        final image = await draw(page);
        final ByteData pixels;
        try {
          isolate ??= await FrameIsolate.start(
            width: image.width,
            height: image.height,
            id: id,
          );
          pixels = await _pixels(image);
        } finally {
          image.dispose();
        }
        // One is drawn while the one before is encoded, and no more than that.
        if (samples.lastOrNull case final last?) await last;
        samples.add(
          isolate.add(pixels, _shift(before ?? page, page))..ignore(),
        );
        before = page;
        report(1);
      }
      return await Future.wait(samples);
    } finally {
      isolate?.close();
    }
  }

  // What the slide before goes over into.
  EventSummaryPage start(EventSummaryPage slide) =>
      slide.flight == null ? slide : storyFlightAt(slide, 0);

  try {
    var id = 0;
    var next = await drawn(start(slides.first));
    for (final (i, slide) in slides.indexed) {
      final flight = storyFlightFrames(slide);
      final now = flight == 0 ? next : await drawn(slide);
      final coming = i == slides.length - 1 ? null : slides[i + 1];
      if (coming != null) next = await drawn(start(coming));
      while (running.length >= most) {
        await Future.any(running);
      }
      if (isUnwanted()) return null;
      final from = i == 0 ? 0 : videoFade;
      // Taken now: by the time a flight is over, other slides had their turn.
      final flownId = flight == 0 ? 0 : id++ & 1;
      final standingId = id++ & 1;
      final standing = _sent(now);
      final after = coming == null ? null : _sent(next);
      late final Future<void> job;
      // One that fails stays, for whoever waits next to hear of it.
      job = () async {
        final before = flight == 0
            ? const <VideoSample>[]
            : await flown(slide, from: from, id: flownId);
        if (before == null) return;
        final rest = await _encode(
          standing,
          slide,
          after,
          coming,
          frames: storyFrames(slide) - flight,
          from: flight == 0 ? from : 0,
          id: standingId,
          width: size.width.toInt(),
          height: size.height.toInt(),
        );
        parts[i] = [...before, ...rest];
        report(storyFrames(slide) - math.max(0, flight - from));
      }().then((_) => running.remove(job));
      running.add(job..ignore());
    }
    await Future.wait(running.toList());
    if (isUnwanted()) return null;
    return slideVideo(
      [for (final part in parts) ...part!],
      width: size.width.toInt(),
      height: size.height.toInt(),
    );
  } finally {
    // Nothing goes on behind the back of whoever tries it once more.
    isOver = true;
    await Future.wait([
      for (final job in running) job.then((_) {}, onError: (_) {}),
    ]);
  }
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
  required int frames,
  required int from,
  required int id,
  required int width,
  required int height,
}) {
  final isLeftwards = slide.isLeftwards;
  final framesAfter = coming == null ? 0 : storyFrames(coming);
  final isLeftwardsAfter = coming?.isLeftwards ?? false;
  return Isolate.run(
    () => encodeSlide(
      _received(now, frames, isLeftwards: isLeftwards),
      next == null
          ? null
          : _received(next, framesAfter, isLeftwards: isLeftwardsAfter),
      from: from,
      id: id,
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

/// How the map or the photo lies [now] by where it was [before].
VideoShift _shift(EventSummaryPage before, EventSummaryPage now) {
  if (before.photos.firstOrNull case PhotoMark(:final box, part: final from)) {
    final to = now.photos.first.part;
    return (
      scale: to.width / from.width,
      x: (to.left - from.left) / from.width * box.width * eventSlideScale,
      y: (to.top - from.top) / from.height * box.height * eventSlideScale,
    );
  }
  final MapMark(:box, view: from) = before.maps.single;
  final to = now.maps.single.view;
  final scale = to.span / from.span;
  final moved =
      (to.centre - from.centre) * (box.shortestSide / from.span) +
      box.center * (1 - scale);
  return (
    scale: scale,
    x: moved.dx * eventSlideScale,
    y: moved.dy * eventSlideScale,
  );
}
