import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/service/event_story_video.dart';
import 'package:lotti/logic/video/slide_video.dart';

import '../../../logic/video/mp4_reader.dart';

const _size = Size(32, 48);

EventSummaryPage _slide(double seconds, {double spare = 0}) => EventSummaryPage(
  size: _size,
  ground: const Color(0xFF203040),
  marks: [WordsMark(TextPainter(), Offset.zero)],
  seconds: seconds,
  spare: spare,
);

Future<ui.Image> _draw(EventSummaryPage page, {double scale = 1}) {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawColor(page.ground, BlendMode.src);
  final picture = recorder.endRecording();
  try {
    return picture.toImage(
      page.size.width * scale ~/ 1,
      page.size.height * scale ~/ 1,
    );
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
    expect(seen, hasLength(4));
    expect(seen, [...seen]..sort());
    expect(seen.last, closeTo(1, 1e-9));
  });

  test('a map is flown over, a frame at a time, and then stands', () async {
    final flown = <double>[];
    EventSummaryPage map(double span, {EventSlideFlight? flight}) =>
        EventSummaryPage(
          size: _size,
          ground: const Color(0xFF203040),
          marks: [
            MapMark(
              box: Offset.zero & _size,
              view: (centre: const Offset(0.5, 0.5), span: span),
              trail: const [],
              brightness: Brightness.dark,
            ),
          ],
          seconds: 2,
          flight: flight,
        );
    final slides = [
      _slide(1),
      map(
        0.1,
        flight: (
          seconds: 1.0,
          at: (time) {
            flown.add(time);
            return map(0.2 - time / 10);
          },
        ),
      ),
      _slide(1),
    ];
    final seen = <double>[];
    final bytes = await eventStoryVideo(
      slides,
      draw: _draw,
      onProgress: seen.add,
    );

    final video = readMp4(bytes!);
    expect(video.samples, hasLength(120 - 2 * videoFade));
    // It can be jumped to where the flight begins, and to where it is over.
    expect(video.whole, [1, 31, 31 + 30 - videoFade, 91 - videoFade]);
    // Once for the slide before to go over into, then one after the other.
    expect(flown.first, 0);
    expect(flown.skip(1).toList(), [
      for (var i = videoFade; i < 30; i++) i / 30,
    ]);
    expect(seen, [...seen]..sort());
    expect(seen.last, closeTo(1, 1e-9));

    var frames = 0;
    final none = await eventStoryVideo(
      slides,
      draw: (page) {
        frames++;
        return _draw(page);
      },
      isCancelled: () => frames > 8,
    );
    expect(none, isNull);
    expect(frames, lessThan(14));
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

  test('of more slides than are encoded at once none is left out', () async {
    final bytes = await eventStoryVideo([
      for (var i = 0; i < 9; i++) _slide(0.6),
    ], draw: _draw);
    expect(
      readMp4(bytes!).samples,
      hasLength(videoLength(List.filled(9, 18))),
    );
  });

  test(
    'one that cannot be encoded says why, also while others are drawn',
    () async {
      var drawn = 0;
      await expectLater(
        eventStoryVideo(
          [for (var i = 0; i < 4; i++) _slide(1)],
          draw: (page) async {
            // Smaller than the others, which no video can have.
            if (++drawn == 1) return _draw(page, scale: 0.5);
            // Long enough for the first to have failed in the meantime.
            for (var i = 0; drawn == 3 && i < 400; i++) {
              (await _draw(page)).dispose();
            }
            return _draw(page);
          },
        ),
        throwsA(isNot(isA<TypeError>())),
      );
    },
  );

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
