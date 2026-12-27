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

  group('stories', () {
    Map<String, Object?> story(
      String file,
      int second, {
      String title = '',
      Map<String, Object?>? exif,
    }) => {
      'uri': 'media/stories/202012/$file',
      'creation_timestamp': second,
      'title': title,
      'media_metadata': {
        'video_metadata': {
          'exif_data': [?exif],
        },
      },
      'cross_post_source': {'source_app': 'FB'},
    };
    String file(List<Object?> stories) => jsonEncode({'ig_stories': stories});
    const path = 'your_instagram_activity/media/stories.json';

    test('each is an entry of its own, with its video, words and place', () {
      final content = parse({
        path: file([
          story('ice_1.jpg', 300),
          story(
            'seal_2.mp4',
            200,
            title: garbled('Robbe auf Eis 🦭'),
            exif: {'latitude': 64.18, 'longitude': -51.72},
          ),
        ]),
      });

      expect(
        {for (final it in content.posts) it.data.kind},
        {SocialPostKind.story},
      );
      final [seal, ice] = content.posts;
      expect(seal.text, 'Robbe auf Eis 🦭');
      expect((seal.place?.latitude, seal.place?.longitude), (64.18, -51.72));
      expect(seal.media.single.isVideo, isTrue);
      expect(seal.media.single.path, 'media/stories/202012/seal_2.mp4');
      expect((ice.text, ice.place, ice.data.likes), (null, null, null));
      expect(ice.at.millisecondsSinceEpoch, 300000);
    });

    test('a story and a post of the same second are two', () {
      final posts = parse({
        path: file([story('ice_1.jpg', 100)]),
        'your_instagram_activity/media/posts_1.json': jsonEncode([
          {
            'media': [
              {'uri': 'media/posts/a.jpg', 'creation_timestamp': 100},
            ],
          },
        ]),
      }).posts;

      expect({for (final it in posts) it.key}, {'100', 'story:ice_1:100'});
    });

    test('stories posted at once are one each, listed twice they are not', () {
      final posts = parse({
        path: file([story('ice_1.jpg', 100), story('seal_2.mp4', 100)]),
        'your_instagram_activity/media/stories_1.json': file([
          story('ice_1.jpg', 100),
        ]),
      }).posts;

      expect(posts, hasLength(2));
      expect(
        {for (final it in posts) it.media.single.path},
        {
          'media/stories/202012/ice_1.jpg',
          'media/stories/202012/seal_2.mp4',
        },
      );
    });

    test('an export of stories alone is one of Instagram', () {
      expect(read({path: file([])}, parser.matches), isTrue);
    });

    test('one without a date is counted, and an odd file stops nothing', () {
      expect(
        parse({
          path: file([
            {'uri': 'media/stories/a.jpg'},
            'not a story',
          ]),
        }).undated,
        2,
      );
      expect(
        parse({
          path: jsonEncode(['odd']),
        }).posts,
        isEmpty,
      );
    });
  });

  test('a Facebook export is not taken for one', () {
    expect(read(facebookExport(), parser.matches), isFalse);
    expect(read(instagramExport(), parser.matches), isTrue);
  });
}
