import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/journal/ui/widgets/video_thumbnail.dart';
import 'package:lotti/get_it.dart';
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
