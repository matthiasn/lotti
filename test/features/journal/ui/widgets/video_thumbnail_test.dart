import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/journal/ui/widgets/video_thumbnail.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/media/video_facts.dart';
import 'package:lotti/utils/video_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_video.dart';
import '../../../../widget_test_utils.dart';

void main() {
  late Directory folder;
  late List<String> made;

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('video_thumbnail');
    made = [];
    await setUpTestGetIt(
      additionalSetup: () => getIt.registerSingleton<Directory>(folder),
    );
  });

  tearDown(() async {
    await tearDownTestGetIt();
    folder.deleteSync(recursive: true);
  });

  Future<void> show(WidgetTester tester, Widget child) => tester.pumpWidget(
    makeTestableWidget(
      child,
      overrides: [
        videoPosterMakerProvider.overrideWithValue((path) async {
          made.add(path);
          File(videoPosterPath(path)).writeAsBytesSync(videoPosterPng);
        }),
      ],
    ),
  );

  testWidgets('a video without a preview picture gets one, once', (
    tester,
  ) async {
    final video = testVideo('synced');
    final path = putVideoFile(video, poster: false);

    await show(tester, VideoThumbnail(video, size: 104));
    expect(find.byType(Image), findsNothing);
    await tester.pump();
    await show(tester, VideoThumbnail(video, size: 104));
    await tester.pump();

    expect(made, [path]);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('a preview picture that is no picture leaves the play mark', (
    tester,
  ) async {
    final video = testVideo('damaged');
    final path = putVideoFile(video);
    File(videoPosterPath(path)).writeAsBytesSync([1, 2, 3]);

    await tester.runAsync(() async {
      await show(tester, VideoThumbnail(video, size: 104));
      final picture = tester.widget<Image>(find.byType(Image)).image;
      final failed = Completer<void>();
      picture
          .resolve(ImageConfiguration.empty)
          .addListener(
            ImageStreamListener(
              (_, _) {},
              onError: (_, _) => failed.complete(),
            ),
          );
      await failed.future;
    });
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(RawImage), findsNothing);
    expect(find.byType(VideoPlayMark), findsOneWidget);
  });

  test('the app makes preview pictures with its own player', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(videoPosterMakerProvider), ensureVideoPoster);
  });

  testWidgets('a synced path outside the documents directory is left alone', (
    tester,
  ) async {
    final outside = Directory.systemTemp.createTempSync('elsewhere');
    addTearDown(() => outside.deleteSync(recursive: true));
    File('${outside.path}/secret.mp4').writeAsBytesSync([1]);
    final hostile = testVideo('hostile');
    final video = hostile.copyWith(
      data: hostile.data.copyWith(
        videoDirectory: '/../${outside.path.split('/').last}/',
        videoFile: 'secret.mp4',
      ),
    );
    expect(File(getFullVideoPath(video)).existsSync(), isTrue);

    await show(tester, VideoThumbnail(video, size: 104));

    expect(made, isEmpty);
  });

  testWidgets('the length shows only where there is room for it', (
    tester,
  ) async {
    final video = testVideo('fjord');
    putVideoFile(video);

    await show(tester, VideoThumbnail(video, size: 104));
    expect(find.text('00:08'), findsOneWidget);

    await show(tester, VideoThumbnail(video, size: 40));
    expect(find.text('00:08'), findsNothing);
    expect(find.byType(VideoPlayMark), findsOneWidget);
    expect(made, isEmpty);
  });
}
