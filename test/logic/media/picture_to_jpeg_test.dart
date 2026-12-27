import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:lotti/logic/media/picture_to_jpeg.dart';
import 'package:media_kit/media_kit.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_video.dart';
import '../../helpers/fallbacks.dart';
import '../../mocks/mocks.dart';

void main() {
  late Directory folder;
  late String target;
  late FakeVideoPlayer player;

  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(VideoTrack.auto());
  });

  setUp(() {
    folder = Directory.systemTemp.createTempSync('picture_to_jpeg');
    target = '${folder.path}/ice.jpg';
    final native = MockNativePlayer();
    when(() => native.setProperty(any(), any())).thenAnswer((_) async {});
    player = FakeVideoPlayer()..width = 16;
    when(() => player.platform).thenReturn(native);
    when(() => player.setVideoTrack(any())).thenAnswer((_) async {});
    when(
      () => player.open(any(), play: any(named: 'play')),
    ).thenAnswer((_) async {});
    // 16 x 16 pixels of blue, each as blue, green, red and nothing.
    when(() => player.screenshot(format: null)).thenAnswer(
      (_) async => Uint8List.fromList([
        for (var i = 0; i < 256; i++) ...[255, 0, 0, 0],
      ]),
    );
  });

  tearDown(() => folder.deleteSync(recursive: true));

  Future<bool> convert() =>
      pictureToJpeg('ice.avif', target, createPlayer: () => player);

  test('writes the picture as a JPEG in its colours', () async {
    expect(await convert(), isTrue);

    final jpeg = img.decodeJpg(File(target).readAsBytesSync())!;
    expect((jpeg.width, jpeg.height), (16, 16));
    final pixel = jpeg.getPixel(8, 8);
    expect(pixel.b, greaterThan(240));
    expect(pixel.r, lessThan(15));
    expect(folder.listSync(), hasLength(1));
    expect(player.disposed, isTrue);
  });

  test('waits for the picture to be decoded', () async {
    final heights = StreamController<int?>();
    addTearDown(heights.close);
    player.width = null;
    final stream = player.stream;
    when(() => stream.height).thenAnswer((_) => heights.stream);

    final converted = convert();
    await pumpEventQueue();
    verifyNever(() => player.screenshot(format: null));
    player.width = 16;
    heights.add(16);

    expect(await converted, isTrue);
  });

  test('a file that is no picture gives none', () async {
    when(
      () => player.open(any(), play: any(named: 'play')),
    ).thenAnswer((_) async => throw Exception('not a picture'));
    expect(await convert(), isFalse);

    when(
      () => player.open(any(), play: any(named: 'play')),
    ).thenAnswer((_) async {});
    when(
      () => player.screenshot(format: null),
    ).thenAnswer((_) async => null);
    expect(await convert(), isFalse);
    expect(folder.listSync(), isEmpty);
  });

  test('a place it cannot write to is a fault, not a bad picture', () async {
    target = '${folder.path}/gone/ice.jpg';

    await expectLater(convert(), throwsA(isA<FileSystemException>()));
    expect(player.disposed, isTrue);
  });
}
