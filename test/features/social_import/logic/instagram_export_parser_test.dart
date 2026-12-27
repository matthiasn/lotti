import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/social_import/logic/instagram_export_parser.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';

import '../social_export_fixtures.dart';

void main() {
  const parser = InstagramExportParser();
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('instagram'));
  tearDown(() => folder.deleteSync(recursive: true));

  T read<T>(Map<String, Object> files, T Function(SocialArchive) use) {
    final archive = SocialArchive.open([writeZip(folder, 'a.zip', files)]);
    try {
      return use(archive);
    } finally {
      archive.close();
    }
  }

  SocialExportContent parse(Map<String, Object> files) =>
      read(files, parser.parse);

  SocialExportContent parsePosts(Object? json) =>
      parse({'your_instagram_activity/media/posts_1.json': jsonEncode(json)});

  test('each post is there once, without the archived one', () {
    final posts = parse(instagramExport()).posts;

    expect(posts.map((post) => post.at.toUtc()), [
      DateTime.utc(2011, 5, 6),
      DateTime.utc(2018),
      DateTime.utc(2019, 9, 8, 14),
      DateTime.utc(2019, 11, 3),
    ]);
    expect(posts.first.data.kind, SocialPostKind.joined);
    expect(
      {for (final post in posts) post.data.platform},
      {SocialPlatform.instagram},
    );
  });

  test('a post of one photo has its words, its likes and its place', () {
    final post = parse(instagramExport()).posts[2];

    expect(post.text, 'Kajak um elf 🛶');
    expect(post.data.likes, 27);
    expect((post.place?.latitude, post.place?.longitude), (64.18, -51.72));
    final photo = post.media.single;
    expect(photo.at, post.at);
    // The camera's clock, wherever the penguin was.
    expect(photo.takenAt, DateTime(2019, 9, 7, 22, 15));
  });

  test('a post of several has its own time, and its photos in order', () {
    final post = parse(instagramExport()).posts.last;

    expect(post.text, 'Zwei Tage im Eis');
    expect(post.media.map((it) => it.path), [
      'media/posts/201911/ice_2.jpg',
      'media/posts/201911/seal_3.mp4',
    ]);
    expect(post.media.map((it) => it.isVideo), [false, true]);
    expect({for (final it in post.media) it.at}, {post.at});
  });

  test('an item listed in two files is one post', () {
    final item = {
      'media': [
        {'uri': 'media/posts/a.jpg', 'creation_timestamp': 100},
      ],
    };
    final posts = parse({
      'media/posts_1.json': jsonEncode([item]),
      'media/posts_2.json': jsonEncode([
        {...item, 'like_count': 5},
      ]),
    }).posts;

    expect(posts.single.media, hasLength(1));
    expect(posts.single.data.likes, 5);
  });

  test('no likes is not the same as not knowing them', () {
    final posts = parse(instagramExport()).posts;

    expect((posts.last.data.likes, posts[1].data.likes), (0, null));
  });

  test("the camera's time is read as EXIF writes it too, or left out", () {
    DateTime? takenAt(Object? time) => parsePosts([
      {
        'media': [
          {
            'uri': 'media/posts/a.jpg',
            'creation_timestamp': 100,
            'media_metadata': {
              'photo_metadata': {
                'exif_data': [
                  {'date_time_original': time},
                ],
              },
            },
          },
        ],
      },
    ]).posts.single.media.single.takenAt;

    expect(takenAt('2019:09:07 22:15:00'), DateTime(2019, 9, 7, 22, 15));
    expect(takenAt('0000:00:00 00:00:00'), isNull);
    expect(takenAt('yesterday'), isNull);
    expect(takenAt(20190907), isNull);
  });

  test('fields that are missing or odd stop nothing', () {
    final content = parsePosts([
      'not a post',
      {'like_count': 3},
      {
        'title': 'A caption alone',
        'creation_timestamp': 100,
        'media': null,
        'like_count': 'many',
      },
    ]);

    expect(content.undated, 2);
    final post = content.posts.single;
    expect(post.text, 'A caption alone');
    expect(post.media, isEmpty);
    expect((post.data.likes, post.place), (null, null));
  });

  test('a Facebook export is not taken for one', () {
    expect(read(facebookExport(), parser.matches), isFalse);
    expect(read(instagramExport(), parser.matches), isTrue);
  });
}
