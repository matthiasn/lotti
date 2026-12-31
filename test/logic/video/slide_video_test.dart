import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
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
          index: index,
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

  test('words cost only what they change', () {
    final words = Uint8List(32 * 32 * 4);
    for (var i = 32 * 16 * 4; i < 32 * 17 * 4; i++) {
      words[i] = 255;
    }
    int bytes(Uint8List? words) => encodeSlide(
      _slide([90, 90, 90, 255], words: words),
      null,
      index: 0,
      width: 32,
      height: 32,
    ).first.nal.length;
    expect(bytes(words), greaterThan(bytes(null)));
  });
}
