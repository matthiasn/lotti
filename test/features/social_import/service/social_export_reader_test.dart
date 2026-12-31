import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/social_import/service/social_export_reader.dart';
import 'package:path/path.dart' as p;

import '../../../map/place_test_data.dart';
import '../social_export_fixtures.dart';

void main() {
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('social_reader'));
  tearDown(() => folder.deleteSync(recursive: true));

  Future<SocialExport> read(Map<String, Object> files) => readSocialExport(
    [writeZip(folder, 'export.zip', files)],
    places: realPlaces(),
  );

  Matcher failsWith(SocialExportProblem problem) => throwsA(
    isA<SocialExportException>().having((it) => it.problem, 'problem', problem),
  );

  test('reads a Facebook export and names the town of a place', () async {
    final export = await read(facebookExport());

    expect(
      {for (final post in export.posts) post.data.platform},
      {SocialPlatform.facebook},
    );
    expect(export.posts.first.data.kind, SocialPostKind.joined);
    expect(
      export.posts.map((it) => it.data.place).nonNulls,
      ['Café Aurora, Nuuk'],
    );
    // A place with a name of its own is exact.
    expect(
      export.posts.map((it) => it.place).nonNulls.single.accuracy,
      isNull,
    );
    expect((export.missingPhotos, export.missingVideos), (0, 0));
  });

  test('reads an X archive, though it holds a web page too', () async {
    final export = await read(xExport());

    expect(
      {for (final post in export.posts) post.data.platform},
      {SocialPlatform.x},
    );
    expect(export.posts.first.data.kind, SocialPostKind.joined);
    // Coordinates without a name are no more than their town.
    expect(
      export.posts.map((it) => it.place).nonNulls.single.accuracy,
      isNotNull,
    );
    expect((export.missingPhotos, export.missingVideos), (0, 0));

    final without = await read(xExport(photos: null));
    expect((without.missingPhotos, without.missingVideos), (1, 1));
  });

  test('reads exports of two platforms chosen together, by time', () async {
    final export = await readSocialExport([
      writeZip(folder, 'facebook.zip', facebookExport()),
      writeZip(folder, 'instagram.zip', instagramExport()),
    ], places: realPlaces());

    expect(
      export.posts.map((it) => it.data.platform).toSet(),
      {SocialPlatform.facebook, SocialPlatform.instagram},
    );
    final times = [for (final it in export.posts) it.at];
    expect(times, [...times]..sort());
    expect(
      export.posts
          .where((it) => it.data.platform == SocialPlatform.instagram)
          .map((it) => it.data.place)
          .nonNulls,
      ['Nuuk, Greenland'],
    );
    // All that is known is the town, so that is how exact it is.
    final spot = export.posts
        .where((it) => it.data.platform == SocialPlatform.instagram)
        .map((it) => it.place)
        .nonNulls
        .single;
    expect(spot.reach, closeTo(1300, 100));
  });

  test(
    'a place without a name or a town near it is not exact either',
    () async {
      final export = await readSocialExport([
        writeZip(folder, 'instagram.zip', instagramExport()),
      ], places: placesOf('=Fiji\n+\nIceport\t-16.80\t179.95\t20'));

      final post = export.posts.singleWhere((it) => it.place != null);
      expect((post.data.place, post.place!.reach), (null, 1000));
    },
  );

  test('without the towns, posts are read without theirs', () async {
    final export = await readSocialExport([
      writeZip(folder, 'facebook.zip', facebookExport()),
      writeZip(folder, 'instagram.zip', instagramExport()),
    ], places: null);

    expect(export.posts.map((it) => it.data.place).nonNulls, ['Café Aurora']);
  });

  test('counts the photos and videos that the files do not hold', () async {
    final export = await read(facebookExport(photos: null));

    expect((export.missingPhotos, export.missingVideos), (5, 2));
  });

  test(
    'says when the export is in HTML',
    () => expectLater(
      read({'your_facebook_activity/posts/your_posts_1.html': '<html></html>'}),
      failsWith(SocialExportProblem.html),
    ),
  );

  test(
    'says when it is no export',
    () => expectLater(
      read({'holiday/beach.jpg': 'x'}),
      failsWith(SocialExportProblem.unknown),
    ),
  );

  test('says when the ZIP is no ZIP', () async {
    final file = File(p.join(folder.path, 'export.zip'))
      ..writeAsStringSync('the download broke off');

    await expectLater(
      readSocialExport([file.path], places: realPlaces()),
      failsWith(SocialExportProblem.damaged),
    );
  });

  test(
    'says when a file in the export is cut off',
    () => expectLater(
      read({
        'your_facebook_activity/posts/'
                'your_posts__check_ins__photos_and_videos_1.json':
            '[{"timestamp": 13',
      }),
      failsWith(SocialExportProblem.damaged),
    ),
  );
}
