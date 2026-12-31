import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/logic/video/h264_encoder.dart';
import 'package:lotti/logic/video/yuv_picture.dart';

enum _Kind { noise, mixed, pan, dive }

/// A picture of a clip: noise, flat and busy parts side by side, or a pattern
/// that moves by two pixels each time, or one that also goes up by four.
YuvPicture _picture(_Kind kind, int width, int height, int frame) {
  final random = math.Random(width * height + frame);
  final picture = YuvPicture(width, height);
  int pattern(int x, int y) =>
      (x * 5 + y * 3) % 160 + ((x ~/ 24 + y ~/ 40).isEven ? 60 : 10);
  for (var y = 0; y < picture.rows * 16; y++) {
    for (var x = 0; x < picture.stride; x++) {
      final value = switch (kind) {
        _Kind.noise => random.nextInt(256),
        _Kind.mixed when x < width ~/ 3 => frame * 20 + 40,
        _Kind.mixed => pattern(x, y) + random.nextInt(6),
        _Kind.pan => pattern(x + 2 * frame, y),
        _Kind.dive => pattern(x + 2 * frame, y + 160 - 4 * frame),
      };
      picture.y[y * picture.stride + x] = value;
      if (y.isEven && x.isEven) {
        final at = (y >> 1) * picture.chromaStride + (x >> 1);
        picture.u[at] = kind == _Kind.noise ? random.nextInt(256) : 90 + x % 60;
        picture.v[at] = kind == _Kind.noise ? random.nextInt(256) : 90 + y % 60;
      }
    }
  }
  return picture;
}

typedef _Clip = ({
  Uint8List stream,
  List<YuvPicture> pictures,

  /// What a player should make of it.
  Uint8List shown,
});

_Clip _encode(_Kind kind, int width, int height, int quantizer) {
  final encoder = H264Encoder(width, height);
  final stream = BytesBuilder();
  final shown = BytesBuilder();
  void add(Uint8List nal) => stream
    ..add(const [0, 0, 0, 1])
    ..add(nal);
  add(encoder.sequence);
  add(encoder.pictures);
  final pictures = [
    for (var i = 0; i < 6; i++) _picture(kind, width, height, i),
  ];
  for (final (index, picture) in pictures.indexed) {
    add(
      index % 4 == 0
          ? encoder.encodeWhole(
              picture,
              quantizer: quantizer,
              id: index ~/ 4,
            )
          : encoder.encodeNext(
              picture,
              quantizer: quantizer,
              // Each corner its own, and some reach beyond the picture.
              motionsAt: (x, y) => [
                noMotion,
                const (x: 2, y: 0),
                const (x: -4, y: 0),
                if (kind == _Kind.dive) ...[
                  const (x: 2, y: -4),
                  (x: x ~/ 16 * 2 - 6, y: 20 - y ~/ 16 * 10),
                ],
              ],
            ),
    );
    final made = encoder.shown;
    for (var y = 0; y < height; y++) {
      shown.add(made.y.sublist(y * made.stride, y * made.stride + width));
    }
    for (final colour in [made.u, made.v]) {
      for (var y = 0; y < height ~/ 2; y++) {
        final from = y * made.chromaStride;
        shown.add(colour.sublist(from, from + width ~/ 2));
      }
    }
  }
  return (
    stream: stream.takeBytes(),
    pictures: pictures,
    shown: shown.takeBytes(),
  );
}

/// How far what is shown is from what was given, on average.
double _error(_Clip clip, int width, int height) {
  final size = width * height * 3 ~/ 2;
  var sum = 0;
  for (final (index, picture) in clip.pictures.indexed) {
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        sum +=
            (clip.shown[index * size + y * width + x] -
                    picture.y[y * picture.stride + x])
                .abs();
      }
    }
  }
  return sum / (clip.pictures.length * width * height);
}

void main() {
  /// The streams have been decoded by FFmpeg, to exactly what the encoder says
  /// is shown. After a change to the encoder run this file where there is an
  /// FFmpeg, and only then write down the new ones.
  const clips = [
    (_Kind.noise, 64, 64, 10, 'ba10bd5a8795ddc447fa93543c693391e76d4354'),
    (_Kind.noise, 72, 48, 22, 'a5e094f15c23ad4117103cbcb56306a8a76af4e4'),
    (_Kind.noise, 16, 16, 40, '73c13be7bfb0444a425b37c885a7772464467faa'),
    (_Kind.mixed, 100, 60, 28, '89c2cb4e2698e652b212e1b82affb1084032ca20'),
    (_Kind.mixed, 176, 144, 44, '1878a8cd1d8976740e783e8de2783618c9b86467'),
    (_Kind.pan, 90, 160, 24, '4d788901ff16ab5d2d5efaf51d165378e4228eab'),
    (_Kind.dive, 112, 96, 24, '6670988196aff1f791048c0581f251c56bee5b10'),
    (_Kind.dive, 16, 64, 30, '99253dabcea4021834eec3f361567aa7c40a156f'),
  ];

  for (final (kind, width, height, quantizer, sum) in clips) {
    final name = '${kind.name} $width x $height at $quantizer';
    test('$name is the stream that was checked with a player', () {
      final clip = _encode(kind, width, height, quantizer);
      expect(sha1.convert(clip.stream).toString(), sum);
    });

    test(
      '$name is played as the encoder says',
      () async {
        final folder = Directory.systemTemp.createTempSync('h264_test_');
        addTearDown(() => folder.deleteSync(recursive: true));
        final clip = _encode(kind, width, height, quantizer);
        File('${folder.path}/a.h264').writeAsBytesSync(clip.stream);
        final result = await Process.run('ffmpeg', [
          ...['-v', 'warning', '-i', '${folder.path}/a.h264'],
          ...['-f', 'rawvideo', '-pix_fmt', 'yuv420p'],
          ...['-fps_mode', 'passthrough', '${folder.path}/a.yuv'],
        ], stderrEncoding: utf8);
        expect(result.stderr, isEmpty);
        final played = File('${folder.path}/a.yuv').readAsBytesSync();
        expect(played.length, clip.shown.length);
        expect(sha1.convert(played), sha1.convert(clip.shown));
      },
      skip: _hasPlayer ? false : 'needs an FFmpeg',
    );
  }

  test('a finer quantizer is closer to the picture, and larger', () {
    final fine = _encode(_Kind.mixed, 96, 64, 16);
    final coarse = _encode(_Kind.mixed, 96, 64, 36);
    expect(_error(fine, 96, 64), lessThan(1.5));
    expect(_error(coarse, 96, 64), greaterThan(_error(fine, 96, 64) * 2));
    expect(coarse.stream.length, lessThan(fine.stream.length / 2));
  });

  test('what only moved costs next to nothing', () {
    final encoder = H264Encoder(160, 160);
    Uint8List next(int frame, List<Motion> motions) => encoder.encodeNext(
      _picture(_Kind.dive, 160, 160, frame),
      quantizer: 24,
      motionsAt: (_, _) => motions,
    );
    final whole = encoder.encodeWhole(
      _picture(_Kind.dive, 160, 160, 0),
      quantizer: 24,
    );
    final moved = next(1, const [(x: 2, y: -4), noMotion]);
    final unknown = next(2, const [noMotion]);
    expect(moved.length, lessThan(whole.length / 5));
    expect(unknown.length, greaterThan(moved.length * 2));
  });

  test('a picture that stands is a few bytes', () {
    final encoder = H264Encoder(160, 160)
      ..encodeWhole(_picture(_Kind.pan, 160, 160, 0), quantizer: 20);
    final shown = Uint8List.fromList(encoder.shown.y);
    final again = encoder.encodeNext(
      _picture(_Kind.pan, 160, 160, 0),
      quantizer: 40,
    );
    expect(again.length, lessThan(20));
    expect(encoder.shown.y, shown);
  });
}

final bool _hasPlayer = () {
  try {
    return Process.runSync('ffmpeg', const ['-version']).exitCode == 0;
  } on ProcessException {
    return false;
  }
}();
