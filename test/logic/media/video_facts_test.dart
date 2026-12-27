import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/logic/media/video_facts.dart';
import 'package:lotti/utils/video_utils.dart';
import 'package:media_kit/media_kit.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_video.dart';
import '../../helpers/fallbacks.dart';
import '../../mocks/mocks.dart';

void main() {
  late Directory folder;
  late String path;
  late FakeVideoPlayer player;

  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(VideoTrack.auto());
  });

  setUp(() {
    folder = Directory.systemTemp.createTempSync('video_facts');
    path = '${folder.path}/clip.mp4';
    player = FakeVideoPlayer()..width = 960;
    when(() => player.platform).thenReturn(null);
    when(() => player.setVolume(any())).thenAnswer((_) async {});
    when(() => player.setVideoTrack(any())).thenAnswer((_) async {});
    when(
      () => player.open(any(), play: any(named: 'play')),
    ).thenAnswer((_) async {});
    when(
      () => player.screenshot(),
    ).thenAnswer((_) async => Uint8List.fromList([7, 8]));
  });

  tearDown(() => folder.deleteSync(recursive: true));

  test('reads the length and writes the preview picture', () async {
    final length = await readVideoFacts(path, createPlayer: () => player);

    expect(length, const Duration(seconds: 8));
    expect(File(videoPosterPath(path)).readAsBytesSync(), [7, 8]);
    expect(player.disposed, isTrue);
  });

  test('has mpv decode on the CPU and make the picture small', () async {
    final native = MockNativePlayer();
    when(() => native.setProperty(any(), any())).thenAnswer((_) async {});
    when(() => player.platform).thenReturn(native);

    await readVideoFacts(path, createPlayer: () => player);

    verifyInOrder([
      () => native.setProperty('hwdec', 'no'),
      () => native.setProperty('vf', any(that: contains('scale='))),
      () => player.open(any(), play: false),
    ]);
  });

  test('waits for the first picture of a video that opens slowly', () async {
    final widths = StreamController<int?>();
    addTearDown(widths.close);
    player.width = null;
    final stream = player.stream;
    when(() => stream.width).thenAnswer((_) => widths.stream);

    final facts = readVideoFacts(path, createPlayer: () => player);
    await pumpEventQueue();
    verifyNever(() => player.screenshot());
    widths.add(960);
    await facts;

    expect(File(videoPosterPath(path)).existsSync(), isTrue);
  });

  test('keeps a preview picture that is already there', () async {
    File(videoPosterPath(path)).writeAsBytesSync([1]);

    await readVideoFacts(path, createPlayer: () => player);

    expect(File(videoPosterPath(path)).readAsBytesSync(), [1]);
    verifyNever(() => player.screenshot());
  });

  test('a file the player cannot open has no length and no picture', () async {
    when(
      () => player.open(any(), play: any(named: 'play')),
    ).thenAnswer((_) async => throw Exception('not a video'));

    expect(await readVideoFacts(path, createPlayer: () => player), isNull);
    expect(File(videoPosterPath(path)).existsSync(), isFalse);
    expect(player.disposed, isTrue);
  });

  test('a video whose preview picture fails still has a length', () async {
    when(
      () => player.screenshot(),
    ).thenAnswer((_) async => throw Exception('no frame'));

    expect(
      await readVideoFacts(path, createPlayer: () => player),
      const Duration(seconds: 8),
    );
    expect(File(videoPosterPath(path)).existsSync(), isFalse);
  });

  test('a player that hangs is left behind', () {
    when(
      () => player.open(any(), play: any(named: 'play')),
    ).thenAnswer((_) => Completer<void>().future);
    when(player.dispose).thenAnswer((_) => Completer<void>().future);

    fakeAsync((async) {
      Object? length = 'none yet';
      readVideoFacts(
        path,
        createPlayer: () => player,
      ).then((it) => length = it);
      async.elapse(const Duration(seconds: 30));

      expect(length, isNull);
    });
  });

  test('a device without a player gives no facts', () async {
    expect(
      await readVideoFacts(path, createPlayer: () => throw StateError('none')),
      isNull,
    );
  });

  test('preview pictures are made one at a time, each once', () async {
    final first = Completer<Duration?>();
    final asked = <String>[];
    Future<Duration?> read(String path) {
      asked.add(path);
      return path == 'one' ? first.future : Future.value();
    }

    final one = ensureVideoPoster('one', readFacts: read);
    final again = ensureVideoPoster('one', readFacts: read);
    final two = ensureVideoPoster('two', readFacts: read);
    await pumpEventQueue();
    expect(asked, ['one']);

    first.complete(null);
    await Future.wait([one, again, two]);
    expect(asked, ['one', 'two']);
  });
}
