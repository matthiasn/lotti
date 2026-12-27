import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/social_import/logic/facebook_export_parser.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';

import '../social_export_fixtures.dart';

void main() {
  const parser = FacebookExportParser();
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('facebook'));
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

  SocialExportContent parsePosts(
    Object? json, {
    String file = 'your_posts_1',
  }) => parse({'posts/$file.json': jsonEncode(json)});

  test('a status keeps its words, its time and who was with it', () {
    final post = parse(facebookExport()).posts[1];

    expect(post.text, 'Grüße vom Eis 🐧');
    expect(post.at.toUtc(), DateTime.utc(2012, 3, 15, 10));
    expect(post.data.people, ['Zoé']);
    expect(post.data.title, 'Pip Penguin updated his status.');
    expect(post.data.likes, isNull);
    expect(post.media, isEmpty);
  });

  test('a post keeps its photo, its video, its place and its link', () {
    final post = parse(facebookExport()).posts[2];

    // What was written under the photo is part of what the post says.
    expect(post.text, 'Früh am Fjord');
    expect(post.data.place, 'Café Aurora');
    expect(post.place?.latitude, 64.18);
    expect(post.data.links, ['https://example.com/ice']);
    final [photo, video] = post.media;
    expect((photo.isVideo, video.isVideo), (false, true));
    expect(photo.takenAt?.toUtc(), DateTime.utc(2014, 5, 30));
    // Both belong to the moment they were posted.
    expect({photo.at, video.at}, {post.at});
  });

  test('photos of an album become one post a day, without those posted', () {
    final posts = parse(facebookExport()).posts;
    final album = posts.where((post) => post.data.title == 'Südpol').toList();

    expect(
      album.map((post) => post.media.map((it) => it.path.split('/').last)),
      [
        ['c_5.jpg', 'a_3.jpg'],
        ['b_4.jpg'],
      ],
    );
    expect(album.map((post) => post.text), [
      'Two days in March',
      'Still snow',
    ]);
    final loose = posts.last;
    expect(loose.data.title, isNull);
    expect(loose.media.map((it) => it.extension), ['png', 'mp4']);
  });

  test('the timeline begins on the day they joined', () {
    final first = parse(facebookExport()).posts.first;

    expect(first.data.kind, SocialPostKind.joined);
    expect(first.at.toUtc(), DateTime.utc(2009, 3, 14));
  });

  test('an export packed once more in a folder is read all the same', () {
    final posts = read(facebookExport(root: 'facebook-pip/'), (archive) {
      expect(parser.matches(archive), isTrue);
      final posts = parser.parse(archive).posts;
      for (final media in posts.expand((post) => post.media)) {
        expect(archive.sizeOf(media.path), 3);
      }
      return posts;
    });
    expect(
      posts.map((post) => post.key),
      parse(facebookExport()).posts.map((post) => post.key),
    );
  });

  test('a photo captioned with the words of its post does not repeat them', () {
    final post = parsePosts([
      {
        'timestamp': 100,
        'data': [
          {'post': 'Snow!'},
        ],
        'attachments': [
          {
            'data': [
              {
                'media': {'uri': 'posts/media/a.jpg', 'description': 'Snow! '},
              },
            ],
          },
        ],
      },
    ]).posts.single;

    expect(post.text, 'Snow!');
  });

  test('two items of one second are one post', () {
    final posts = parsePosts([
      {
        'timestamp': 100,
        'data': [
          {'post': 'Snow!'},
        ],
      },
      {
        'timestamp': 100,
        'data': [
          {'post': 'Snow!'},
        ],
        'tags': [
          {'name': 'Pip'},
        ],
      },
      {
        'timestamp': 100,
        'data': [
          {'post': 'More snow!'},
        ],
      },
    ]).posts;

    expect(posts.single.text, 'Snow!\n\nMore snow!');
    expect(posts.single.data.people, ['Pip']);
  });

  test('words said twice in one second are kept once, others between', () {
    final posts = parsePosts([
      for (final text in ['Snow!', 'Ice!', 'Snow!'])
        {
          'timestamp': 100,
          'data': [
            {'post': text},
          ],
        },
    ]).posts;

    expect(posts.single.text, 'Snow!\n\nIce!');
  });

  test('an album that was renamed is the same posts', () {
    Set<String> keysOf(String name) => {
      for (final post in parse({
        'posts/your_posts_1.json': '[]',
        'posts/album/0.json': jsonEncode({
          'name': name,
          'photos': [
            for (final (index, day) in [3, 1, 1].indexed)
              {
                'uri': 'posts/media/$index.jpg',
                'creation_timestamp': seconds(DateTime.utc(2015, 3, day)),
              },
          ],
        }),
      }).posts)
        post.key,
    };

    expect(keysOf('Trip'), hasLength(2));
    expect(keysOf('Holiday'), keysOf('Trip'));
  });

  test('comments with names are kept where an export has them', () {
    final posts = parsePosts([
      {
        'timestamp': 100,
        'attachments': [
          {
            'data': [
              {
                'media': {
                  'uri': 'posts/media/a.jpg',
                  'comments': [
                    {'timestamp': 200, 'comment': 'Brr', 'author': 'Olive'},
                    {'timestamp': 300, 'author': 'No words'},
                  ],
                },
              },
            ],
          },
        ],
      },
    ]).posts;

    final comment = posts.single.data.comments.single;
    expect((comment.author, comment.text), ('Olive', 'Brr'));
    expect(comment.at, DateTime.fromMillisecondsSinceEpoch(200000));
  });

  test('fields that are missing or odd stop nothing', () {
    final content = parsePosts([
      {'title': 'No date'},
      'not a post',
      {'timestamp': 0},
      // More than a date can be.
      {'timestamp': 8640000000001},
      {
        'timestamp': 100,
        'title': 7,
        'data': 'none',
        'attachments': [
          null,
          {
            'data': [
              {
                'media': {'uri': 'posts/media/no-type'},
                'place': {
                  'name': 'Nowhere',
                  'coordinate': {'latitude': 'x'},
                },
              },
            ],
          },
        ],
      },
    ]);

    expect(content.undated, 4);
    final post = content.posts.single;
    expect(post.data.title, isNull);
    expect(post.media, isEmpty);
    expect(post.place, isNull);
    expect(post.data.place, 'Nowhere');
  });

  test('another ZIP is no Facebook export', () {
    read({'media/posts_1.json': '[]'}, (archive) {
      expect(parser.matches(archive), isFalse);
    });
  });
}
