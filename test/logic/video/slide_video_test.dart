import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/logic/video/frame_isolate.dart';
import 'package:lotti/logic/video/slide_video.dart';

import 'mp4_reader.dart';

Uint8List _colour(int width, int height, List<int> rgba) => Uint8List.fromList([
  for (var i = 0; i < width * height; i++) ...rgba,
]);

VideoSlide _slide(
  List<int> rgba, {
  int width = 32,
  int frames = 40,
  Uint8List? words,
}) => (
  back: _colour(width, 32, rgba),
  backWidth: width,
  words: words,
  frames: frames,
  isLeftwards: false,
);

void main() {
  test('a slide moves by whole steps from one end to the other', () {
    for (final (frames, spare) in [(120, 700), (60, 12), (24, 300), (200, 0)]) {
      final way = [
        for (var i = 0; i < frames; i++) videoOffset(i, frames, spare),
      ];
      expect(way.first, 0);
      expect(way.last, spare);
      expect(way.every((it) => it.isEven), isTrue);
      expect(way, [...way]..sort());
    }
  });

  test('words are never over each other while slides fade', () {
    for (var i = 0; i < videoFade; i++) {
      final (:leaving, :coming) = videoWords(videoShare(i));
      expect(leaving == 0 || coming == 0, isTrue);
    }
    expect(videoWords(0), (leaving: 1.0, coming: 0.0));
    expect(videoWords(1), (leaving: 0.0, coming: 1.0));
  });

  test('slides encoded apart fit together, and each can be jumped to', () {
    final slides = [
      _slide([200, 30, 30, 255]),
      _slide([30, 200, 30, 255], width: 48, frames: 50),
      _slide([30, 30, 200, 255]),
    ];
    final parts = [
      for (final (index, slide) in slides.indexed)
        encodeSlide(
          slide,
          index + 1 < slides.length ? slides[index + 1] : null,
          from: index == 0 ? 0 : videoFade,
          id: index & 1,
          width: 32,
          height: 32,
        ),
    ];
    final video = readMp4(
      slideVideo(
        [for (final part in parts) ...part],
        width: 32,
        height: 32,
      ),
    );

    // They share the frames they fade for.
    expect(video.samples, hasLength(videoLength([40, 50, 40])));
    expect(video.seconds, closeTo((130 - 2 * videoFade) / 30, 0.001));
    expect(video.whole, [1, 41, 77]);
    // Two that follow each other are told apart.
    expect(video.samples[0].first, 0x65);
    expect(video.samples[1].first, 0x41);
  });

  group('frames drawn one by one', () {
    const side = 96;

    /// A pattern that comes closer by a tenth each time.
    Uint8List frame(int index) {
      final scale = math.pow(1 / 1.1, index);
      return Uint8List.fromList([
        for (var y = 0; y < side; y++)
          for (var x = 0; x < side; x++)
            ...() {
              final (a, b) = ((x - 48) * scale + 48, (y - 48) * scale + 48);
              final value = (128 + 100 * math.sin(a / 5) * math.cos(b / 7))
                  .round();
              return [value, value, value, 255];
            }(),
      ]);
    }

    const closer = (
      scale: 1 / 1.1,
      x: 48 * (1 - 1 / 1.1),
      y: 48 * (1 - 1 / 1.1),
    );
    const standing = (scale: 1.0, x: 0.0, y: 0.0);

    test('cost less where it is known how they grow', () {
      int bytes(VideoShift shift) {
        final encoder = FrameEncoder(width: side, height: side, id: 1);
        expect(encoder.add(frame(0), standing).isWhole, isTrue);
        final next = encoder.add(frame(1), shift);
        expect(next.isWhole, isFalse);
        return next.nal.length;
      }

      expect(bytes(closer), lessThan(bytes(standing) * 0.7));
    });

    test('are the same from another isolate, in their order', () async {
      final isolate = await FrameIsolate.start(
        width: side,
        height: side,
        id: 0,
      );
      addTearDown(isolate.close);
      final samples = await Future.wait([
        for (var i = 0; i < 3; i++)
          isolate.add(ByteData.sublistView(frame(i)), closer),
      ]);
      final encoder = FrameEncoder(width: side, height: side, id: 0);
      for (var i = 0; i < 3; i++) {
        expect(samples[i].nal, encoder.add(frame(i), closer).nal);
      }
    });

    test('one that cannot be encoded is an error, not a wait', () async {
      final isolate = await FrameIsolate.start(
        width: side,
        height: side,
        id: 0,
      );
      addTearDown(isolate.close);
      await expectLater(
        isolate.add(ByteData(8), standing),
        throwsA(isA<RemoteError>()),
      );
    });
  });

  test('words cost only what they change', () {
    final words = Uint8List(32 * 32 * 4);
    // Not up to the edges.
    for (var i = (32 * 16 + 4) * 4; i < (32 * 16 + 28) * 4; i++) {
      words[i] = 255;
    }
    int bytes(Uint8List? words) => encodeSlide(
      _slide([90, 90, 90, 255], words: words),
      null,
      from: 0,
      id: 0,
      width: 32,
      height: 32,
    ).first.nal.length;
    expect(bytes(words), greaterThan(bytes(null)));
  });

  test('words have their colour on every line', () {
    // As light as what is under them, so only their colour is seen.
    Uint8List onLine(int line) {
      final words = Uint8List(32 * 32 * 4);
      for (var x = 4; x < 28; x++) {
        words.setAll((32 * line + x) * 4, const [250, 60, 60, 255]);
      }
      return words;
    }

    int bytes(Uint8List? words) => encodeSlide(
      _slide(const [100, 100, 100, 255], words: words),
      null,
      from: 0,
      id: 0,
      width: 32,
      height: 32,
    ).first.nal.length;
    final colour = bytes(onLine(16)) - bytes(null);
    expect(colour, greaterThan(0));
    expect(bytes(onLine(17)) - bytes(null), closeTo(colour, 2));
  });
}
