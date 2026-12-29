import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/social_import/logic/x_export_parser.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';

import '../social_export_fixtures.dart';

void main() {
  const parser = XExportParser();
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('x_export'));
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

  SocialExportContent parseTweets(List<Map<String, Object?>> tweets) => parse({
    'data/tweets.js': xData('tweets', [
      for (final tweet in tweets) {'tweet': tweet},
    ]),
  });

  test('knows its own archive, in a folder too, and no other', () {
    expect(read(xExport(), parser.matches), isTrue);
    expect(read(xExport(root: 'twitter-2024/'), parser.matches), isTrue);
    expect(read({'data/tweet.js': '[]'}, parser.matches), isTrue);
    expect(read({'data/tweets-part1.js': '[]'}, parser.matches), isTrue);
    expect(read(facebookExport(), parser.matches), isFalse);
    expect(read(instagramExport(), parser.matches), isFalse);
    expect(read({'data/tweets_media/1-a.jpg': '[]'}, parser.matches), isFalse);
  });

  test('the day the user joined comes first, and reposts are left out', () {
    final content = parse(xExport());

    expect(content.posts.map((post) => post.at.toUtc()), [
      DateTime.utc(2010, 2, 3, 4, 5, 6),
      DateTime.utc(2014, 3, 15, 10),
      // Its own time zone, two hours ahead.
      DateTime.utc(2014, 6, 1, 10, 30),
      DateTime.utc(2014, 6, 2, 8),
    ]);
    expect(content.posts.first.data.kind, SocialPostKind.joined);
    expect(content.posts.map((post) => post.key), [
      'joined',
      '1001',
      '1002',
      '1003',
    ]);
    expect(
      {for (final post in content.posts) post.data.platform},
      {SocialPlatform.x},
    );
    expect(content.undated, 0);
  });

  test('a post has its words, its link, who it names, likes and place', () {
    final post = parse(xExport()).posts[1];

    // The short link gives way to the real one, and "&amp;" to "&".
    expect(
      post.text,
      'Fish & chips with @olive https://example.org/fish Grüße 🐧',
    );
    expect(post.data.links, ['https://example.org/fish']);
    expect(post.data.people, ['Olive Owl']);
    expect(post.data.likes, 12);
    expect((post.place?.latitude, post.place?.longitude), (64.18, -51.72));
    expect(post.place?.geohashString, isNotEmpty);
    expect(post.media, isEmpty);
  });

  test('a post has the files that begin with its id, without their link', () {
    final post = parse(xExport(root: 'twitter-2024/')).posts[2];

    expect(post.text, 'Früh am Fjord');
    expect(post.data.likes, 0);
    expect(post.media.map((it) => (it.key, it.path, it.isVideo)), [
      ('1002-fjord', 'twitter-2024/data/tweets_media/1002-fjord.jpg', false),
      ('1002-seal', 'twitter-2024/data/tweets_media/1002-seal.mp4', true),
    ]);
    expect(post.media.map((it) => it.at).toSet(), {post.at});
  });

  test('what the archive lacks of a post is named all the same', () {
    final post = parse(xExport(photos: null)).posts[2];

    // The video by the largest of its versions, without what follows "?".
    expect(post.media.map((it) => (it.key, it.path, it.isVideo)), [
      ('1002-fjord', 'data/tweets_media/1002-fjord.jpg', false),
      ('1002-seal', 'data/tweets_media/1002-seal.mp4', true),
    ]);
  });

  test('a photo only the short list names is asked for too, once', () {
    Map<String, Object?> photo(String name) => {
      'type': 'photo',
      'media_url_https': 'https://pbs.twimg.com/media/$name.jpg',
    };
    final posts = parseTweets([
      {
        'id_str': '1',
        'created_at': 'Sat Mar 15 10:00:00 +0000 2014',
        'entities': {
          'media': [photo('ice')],
        },
      },
      {
        'id_str': '2',
        'created_at': 'Sat Mar 15 11:00:00 +0000 2014',
        'entities': {
          'media': [photo('ice')],
        },
        'extended_entities': {
          'media': [photo('ice'), photo('seal')],
        },
      },
      {
        'id_str': '3',
        'created_at': 'Sat Mar 15 12:00:00 +0000 2014',
        'entities': {
          'media': [photo('ice')],
        },
        'extended_entities': {'media': <Object?>[]},
      },
    ]).posts;

    expect(posts.map((it) => [for (final media in it.media) media.path]), [
      ['data/tweets_media/1-ice.jpg'],
      ['data/tweets_media/2-ice.jpg', 'data/tweets_media/2-seal.jpg'],
      ['data/tweets_media/3-ice.jpg'],
    ]);
    expect(posts.map((it) => [for (final media in it.media) media.key]), [
      ['1-ice'],
      ['2-ice', '2-seal'],
      ['3-ice'],
    ]);
  });

  test('a video that is held is the video, whatever its name', () {
    final post = parse({
      ...xExport(root: 'twitter-2024/', photos: null),
      'twitter-2024/data/tweets_media/1002-other.mp4': [1],
    }).posts[2];

    // The photo is asked for beside it, in the folder the video is in.
    expect(post.media.map((it) => it.path), [
      'twitter-2024/data/tweets_media/1002-other.mp4',
      'twitter-2024/data/tweets_media/1002-fjord.jpg',
    ]);
  });

  test('a post that is not wrapped is read too, with likes as a number', () {
    final post = parse({
      'data/tweets.js': xData('tweets', [
        {
          'id_str': '9',
          'created_at': 'Sat Mar 15 10:00:00 +0000 2014',
          'full_text': 'Bare',
          'favorite_count': 3,
        },
      ]),
    }).posts.single;

    expect((post.key, post.text, post.data.likes), ('9', 'Bare', 3));
  });

  test('coordinates the wrong way round are put right', () {
    final post = parseTweets([
      {
        'id_str': '1',
        'created_at': 'Sat Mar 15 10:00:00 +0000 2014',
        'coordinates': {
          // Latitude first, though the longitude should be: 151 is no latitude.
          'coordinates': ['-33.86', '151.21'],
        },
      },
    ]).posts.single;

    expect((post.place?.latitude, post.place?.longitude), (-33.86, 151.21));
  });

  test('a reply is a post of its own', () {
    final post = parse(xExport()).posts[3];

    expect(post.text, '@olive See you on the ice');
    expect(post.data.people, ['Olive Owl']);
    expect(post.data.likes, isNull);
    expect(post.place, isNull);
  });

  test('a repost that says so is left out, whatever its words', () {
    final content = parseTweets([
      {
        'id_str': '1',
        'created_at': 'Sat Mar 15 10:00:00 +0000 2014',
        'full_text': 'Not mine',
        'retweeted_status': {'id_str': '0'},
      },
    ]);

    expect(content.posts, isEmpty);
    expect(content.undated, 0);
  });

  test('a repost field that holds no post does not make one a repost', () {
    final posts = parseTweets([
      for (final (index, odd) in <Object?>[
        false,
        '',
        <String, Object?>{},
      ].indexed)
        {
          'id_str': '$index',
          'created_at': 'Sat Mar 15 10:0$index:00 +0000 2014',
          'full_text': 'Mine',
          'retweeted_status': odd,
        },
    ]).posts;

    expect(posts.map((it) => it.key), ['0', '1', '2']);
  });

  test('a post without a date is counted, not imported', () {
    final content = parseTweets([
      {'id_str': '1', 'full_text': 'No date'},
      {'id_str': '2', 'created_at': 'yesterday', 'full_text': 'Odd date'},
      {
        'id_str': '3',
        'created_at': 'Sat Foo 15 10:00:00 +0000 2014',
        'full_text': 'Odd month',
      },
    ]);

    expect(content.posts, isEmpty);
    expect(content.undated, 3);
  });

  test('odd fields count as missing', () {
    final post = parseTweets([
      {
        'id': '7',
        'created_at': 'Sat Mar 15 10:00:00 +0000 2014',
        'text': '  ',
        'favorite_count': 'many',
        'entities': {
          'urls': [
            {'url': 'https://t.co/a'},
            'odd',
          ],
          'user_mentions': [
            {'screen_name': 'olive'},
            <String, Object?>{},
          ],
        },
        'geo': {
          'coordinates': [64.18, -51.72],
        },
      },
    ]).posts.single;

    expect(post.key, '7');
    expect(post.text, isNull);
    expect(post.data.likes, isNull);
    expect(post.data.links, isEmpty);
    // Without a name, the handle.
    expect(post.data.people, ['olive']);
    // `geo` has the latitude first.
    expect((post.place?.latitude, post.place?.longitude), (64.18, -51.72));
  });

  test('a place that is none, and negative likes, count as missing', () {
    final posts = parseTweets([
      {
        'id_str': '1',
        'created_at': 'Sat Mar 15 10:00:00 +0000 2014',
        'favorite_count': '-1',
        'coordinates': {
          'coordinates': ['east', 'north'],
        },
      },
      {
        'id_str': '2',
        'created_at': 'Sat Mar 15 11:00:00 +0000 2014',
        'coordinates': {
          'coordinates': [0, 0, 0],
        },
      },
    ]).posts;

    expect(posts.map((it) => it.place), [null, null]);
    expect(posts.first.data.likes, isNull);
  });

  test('a post without an id is told by its second, and listed once', () {
    final tweet = {
      'created_at': 'Sat Mar 15 10:00:00 +0000 2014',
      'full_text': 'Twice',
    };
    final posts = parse({
      'data/tweets.js': xData('tweets', [
        {'tweet': tweet},
        'odd',
      ]),
      'data/tweets-part1.js': xData('tweets', [
        {'tweet': tweet},
      ]),
    }).posts;

    expect(posts.single.key, 'at:1394877600:ccfdecde5bbe');
    expect(posts.single.text, 'Twice');
  });

  test('two posts of one second without an id stay two', () {
    const second = 'Sat Mar 15 10:00:00 +0000 2014';
    final posts = parseTweets([
      {'created_at': second, 'full_text': 'One'},
      {'created_at': second, 'full_text': 'Two'},
      {'created_at': second},
    ]).posts;

    expect(posts.map((it) => it.text), ['One', 'Two', null]);
    expect({for (final it in posts) it.key}, hasLength(3));
  });

  test('each video a post names and lacks is asked for', () {
    Map<String, Object?> video(String name) => {
      'type': 'video',
      'video_info': {
        'variants': [
          {'bitrate': '1', 'url': 'https://video.twimg.com/vid/$name.mp4'},
        ],
      },
    };
    List<String> paths(Map<String, Object> held) => [
      for (final it in parse({
        'data/tweets.js': xData('tweets', [
          {
            'tweet': {
              'id_str': '5',
              'created_at': 'Sat Mar 15 10:00:00 +0000 2014',
              'extended_entities': {
                'media': [video('ice'), video('seal')],
              },
            },
          },
        ]),
        ...held,
      }).posts.single.media)
        it.path,
    ];

    const folder = 'data/tweets_media';
    expect(paths({}), ['$folder/5-ice.mp4', '$folder/5-seal.mp4']);
    // The one that is held by its name leaves the other to ask for.
    expect(
      paths({
        '$folder/5-ice.mp4': [1],
      }),
      ['$folder/5-ice.mp4', '$folder/5-seal.mp4'],
    );
    // One held under another name stands for one of the two.
    expect(
      paths({
        '$folder/5-other.mp4': [1],
      }),
      ['$folder/5-other.mp4', '$folder/5-ice.mp4'],
    );
    // The same video in two ZIPs is one, and the other is still asked for.
    expect(
      paths({
        'a/$folder/5-ice.mp4': [1],
        'b/$folder/5-ice.mp4': [1],
      }),
      // Listed once, as media of one key are.
      ['b/$folder/5-ice.mp4', 'a/$folder/5-seal.mp4'],
    );
    expect(
      paths({
        '$folder/5-ice.mp4': [1],
        '$folder/5-seal.mp4': [1],
      }),
      ['$folder/5-ice.mp4', '$folder/5-seal.mp4'],
    );
  });

  test('a data file that is plain JSON is read too, "=" and all', () {
    final posts = parse({
      'data/tweet.js':
          '[{"tweet": {"id_str": "5", "text": "1 + 1 = 2", '
          '"created_at": "Sat Mar 15 10:00:00 +0000 2014"}}]',
    }).posts;

    expect(posts.single.key, '5');
    expect(posts.single.text, '1 + 1 = 2');
  });

  test('a repost is told by its older field of words too', () {
    final content = parseTweets([
      {
        'id_str': '1',
        'created_at': 'Sat Mar 15 10:00:00 +0000 2014',
        'text': 'RT @olive: Not mine',
      },
    ]);

    expect(content.posts, isEmpty);
  });

  test('an address is put in as it is, after the words are unescaped', () {
    final post = parseTweets([
      {
        'id_str': '1',
        'created_at': 'Sat Mar 15 10:00:00 +0000 2014',
        'full_text': 'a &lt; b https://t.co/x',
        'entities': {
          'urls': [
            {
              'url': 'https://t.co/x',
              'expanded_url': 'https://example.org/?q=&amp;lt;',
            },
          ],
        },
      },
    ]).posts.single;

    expect(post.text, 'a < b https://example.org/?q=&amp;lt;');
  });

  test('an id that is a number is the same post, with its files', () {
    final post = parse({
      'data/tweets.js': xData('tweets', [
        {
          'tweet': {
            'id': 1002,
            'created_at': 'Sat Mar 15 10:00:00 +0000 2014',
          },
        },
      ]),
      'data/tweets_media/1002-fjord.jpg': [1],
    }).posts.single;

    expect(post.key, '1002');
    expect(post.media.single.path, 'data/tweets_media/1002-fjord.jpg');
  });

  test('a data file that holds no list is a format error, not empty', () {
    for (final content in ['window.YTD.tweets.part0 = {"tweet": {}}', '7']) {
      expect(
        () => parse({'data/tweets.js': content}),
        throwsFormatException,
        reason: content,
      );
    }
  });

  test('a data file that is cut off is a format error', () {
    expect(
      () => parse({'data/tweets.js': 'window.YTD.tweets.part0 = [{"twe'}),
      throwsFormatException,
    );
  });
}
