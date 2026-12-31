import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/service/event_story_video.dart';

import '../../../logic/video/mp4_reader.dart';

const _size = Size(32, 48);

EventSummaryPage _slide(double seconds, {double spare = 0}) => EventSummaryPage(
  size: _size,
  ground: const Color(0xFF203040),
  marks: const [],
  seconds: seconds,
  spare: spare,
);

Future<ui.Image> _draw(EventSummaryPage page) {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawColor(page.ground, BlendMode.src);
  final picture = recorder.endRecording();
  try {
    return picture.toImage(page.size.width.toInt(), page.size.height.toInt());
  } finally {
    picture.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('is as long as it says, with all slides in their order', () async {
    final slides = [_slide(1), _slide(1.5, spare: 16), _slide(1), _slide(1)];
    final seen = <double>[];
    final bytes = await eventStoryVideo(
      slides,
      draw: _draw,
      onProgress: seen.add,
    );

    final video = readMp4(bytes!);
    expect((video.width, video.height), (32, 48));
    expect(
      video.seconds,
      closeTo(storyLength(slides).inMilliseconds / 1000, 0.01),
    );
    expect(video.whole, hasLength(4));
    expect(seen, [0.25, 0.5, 0.75, 1]);
  });

  test('stops once nobody wants it any more', () async {
    var isCancelled = false;
    final bytes = await eventStoryVideo(
      [for (var i = 0; i < 4; i++) _slide(1)],
      draw: _draw,
      onProgress: (_) => isCancelled = true,
      isCancelled: () => isCancelled,
    );
    expect(bytes, isNull);
  });

  test('a slide that cannot be drawn is an error, not a gap', () async {
    var drawn = 0;
    await expectLater(
      eventStoryVideo(
        [_slide(1), _slide(1)],
        draw: (page) =>
            ++drawn > 1 ? Future.error(StateError('no memory')) : _draw(page),
      ),
      throwsStateError,
    );
  });
}
