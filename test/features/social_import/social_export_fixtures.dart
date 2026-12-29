import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

/// Writes a ZIP that holds [files] by name, as text or as bytes.
String writeZip(Directory folder, String name, Map<String, Object> files) {
  final archive = Archive();
  for (final MapEntry(key: path, value: content) in files.entries) {
    archive.addFile(
      content is String
          ? ArchiveFile.string(path, content)
          : ArchiveFile.bytes(path, content as List<int>),
    );
  }
  final zip = File(p.join(folder.path, name))
    ..writeAsBytesSync(ZipEncoder().encodeBytes(archive));
  return zip.path;
}

/// [text] as Facebook and Instagram write it: each UTF-8 byte a character.
String garbled(String text) => latin1.decode(utf8.encode(text));

/// Seconds since 1970, as their exports count time.
int seconds(DateTime at) => at.millisecondsSinceEpoch ~/ 1000;

/// A Facebook export of an invented penguin, with every kind of post the real
/// one has. The files lie below [root], and [photos] are the bytes of each
/// picture and video it names, or null to leave them out.
Map<String, Object> facebookExport({
  String root = '',
  List<int>? photos = const [1, 2, 3],
}) {
  const posts = 'your_facebook_activity/posts';
  final day = DateTime.utc(2012, 3, 15, 10);
  Map<String, Object?> media(String path, DateTime at, {String? caption}) => {
    'uri': '$posts/media/$path',
    'creation_timestamp': seconds(at),
    'title': 'Timeline photos',
    'description': ?caption,
  };
  final files = <String, Object>{
    '$posts/your_posts__check_ins__photos_and_videos_1.json': jsonEncode([
      {
        'timestamp': seconds(day),
        'title': 'Pip Penguin updated his status.',
        'data': [
          {'post': garbled('Grüße vom Eis 🐧')},
          {'update_timestamp': seconds(day) + 60},
        ],
        'tags': [
          {'name': garbled('Zoé')},
        ],
      },
      {
        'timestamp': seconds(DateTime.utc(2014, 6, 1, 12)),
        'data': [<String, Object?>{}],
        'attachments': [
          {
            'data': [
              {
                'media': {
                  ...media(
                    'timeline/fjord_1.jpg',
                    DateTime.utc(2014, 6, 1, 11),
                    caption: garbled('Früh am Fjord'),
                  ),
                  'media_metadata': {
                    'photo_metadata': {
                      'exif_data': [
                        {
                          'taken_timestamp': seconds(DateTime.utc(2014, 5, 30)),
                          'upload_ip': '192.0.2.1',
                        },
                      ],
                    },
                  },
                },
              },
              {
                'media': media(
                  'videos/seal_2.mp4',
                  DateTime.utc(2014, 6, 1, 11),
                ),
              },
              {
                'place': {
                  'name': garbled('Café Aurora'),
                  'address': 'Nuuk',
                  'coordinate': {'latitude': 64.18, 'longitude': -51.72},
                },
              },
              {
                'external_context': {'url': 'https://example.com/ice'},
              },
            ],
          },
        ],
      },
    ]),
    '$posts/album/0.json': jsonEncode({
      'name': garbled('Südpol'),
      'description': 'Two days in March',
      'photos': [
        media('timeline/fjord_1.jpg', DateTime.utc(2014, 6, 1, 11)),
        media(
          'Sudpol/b_4.jpg',
          DateTime.utc(2015, 3, 2, 9),
          caption: 'Still snow',
        ),
        media('Sudpol/a_3.jpg', DateTime.utc(2015, 3, 1, 9)),
        media('Sudpol/c_5.jpg', DateTime.utc(2015, 3, 1, 8)),
      ],
    }),
    '$posts/your_uncategorized_photos.json': jsonEncode({
      'other_photos_v2': [
        media('other/d_6.png', DateTime.utc(2016)),
      ],
    }),
    '$posts/your_videos.json': jsonEncode({
      'videos_v2': [
        media('videos/seal_2.mp4', DateTime.utc(2014, 6, 1, 11)),
        media('videos/dive_7.mp4', DateTime.utc(2016, 1, 1, 5)),
      ],
    }),
    'personal_information/profile_information/profile_information.json':
        jsonEncode({
          'profile_v2': {
            'registration_timestamp': seconds(DateTime.utc(2009, 3, 14)),
          },
        }),
  };
  return {
    for (final MapEntry(:key, :value) in files.entries) '$root$key': value,
    if (photos != null)
      for (final path in [
        'timeline/fjord_1.jpg',
        'videos/seal_2.mp4',
        'Sudpol/b_4.jpg',
        'Sudpol/a_3.jpg',
        'Sudpol/c_5.jpg',
        'other/d_6.png',
        'videos/dive_7.mp4',
      ])
        '$root$posts/media/$path': photos,
  };
}

/// An Instagram export of the same penguin: a photo, a post of several with a
/// video, and a post that is there without its likes. [photos] are as in
/// [facebookExport].
Map<String, Object> instagramExport({List<int>? photos = const [1, 2, 3]}) {
  const posts = 'your_instagram_activity/media';
  Map<String, Object?> media(
    String path,
    DateTime at, {
    String title = '',
    Map<String, Object?>? exif,
  }) => {
    'uri': 'media/posts/$path',
    'creation_timestamp': seconds(at),
    'media_metadata': {
      if (exif != null)
        'photo_metadata': {
          'exif_data': [
            exif,
            {'device_id': 'penguin-phone'},
          ],
        },
      'camera_metadata': {'has_camera_metadata': false},
    },
    'title': title,
    'cross_post_source': {'source_app': 'FB'},
  };
  return {
    '$posts/posts_1.json': jsonEncode([
      {
        'media': [
          media(
            '201909/kayak_1.jpg',
            DateTime.utc(2019, 9, 8, 14),
            title: garbled('Kajak um elf 🛶'),
            exif: {
              'latitude': 64.18,
              'longitude': -51.72,
              'date_time_original': '20190907T221500',
            },
          ),
        ],
        'like_count': 27,
      },
      {
        'media': [
          media('201911/ice_2.jpg', DateTime.utc(2019, 11, 2, 8)),
          media('201911/seal_3.mp4', DateTime.utc(2019, 11, 2, 9)),
        ],
        'title': garbled('Zwei Tage im Eis'),
        'creation_timestamp': seconds(DateTime.utc(2019, 11, 3)),
        'like_count': 0,
      },
      {
        'media': [media('201801/old_4.jpg', DateTime.utc(2018))],
      },
    ]),
    // The same posts once more, and one the penguin archived.
    '$posts/posts.json': jsonEncode([
      {
        'timestamp': seconds(DateTime.utc(2019, 9, 8, 14)),
        'media': <Object>[],
        'label_values': <Object>[],
      },
    ]),
    '$posts/archived_posts.json': jsonEncode({
      'ig_archived_post_media': [
        {
          'media': [media('201801/hidden_5.jpg', DateTime.utc(2018, 1, 2))],
        },
      ],
    }),
    'security_and_login_information/login_and_profile_creation/'
        'signup_details.json': jsonEncode({
      'account_history_registration_info': [
        {
          'string_map_data': {
            'Benutzername': {'href': '', 'value': 'pip', 'timestamp': 0},
            'Zeit': {
              'href': '',
              'value': '',
              'timestamp': seconds(DateTime.utc(2011, 5, 6)),
            },
          },
        },
      ],
    }),
    if (photos != null)
      for (final path in [
        '201909/kayak_1.jpg',
        '201911/ice_2.jpg',
        '201911/seal_3.mp4',
        '201801/old_4.jpg',
      ])
        'media/posts/$path': photos,
  };
}

/// A data file of an X archive: a JSON list assigned to a variable.
String xData(String name, Object? json) =>
    'window.YTD.$name.part0 = ${jsonEncode(json)}';

/// An X archive of the same penguin: a post with a link, a mention and a
/// place, one with a photo and a video, a reply and a repost. [photos] are as
/// in [facebookExport].
Map<String, Object> xExport({
  String root = '',
  List<int>? photos = const [1, 2, 3],
}) {
  final files = <String, Object>{
    'Your archive.html': '<html></html>',
    'data/account.js': xData('account', [
      {
        'account': {
          'username': 'pip_penguin',
          'createdAt': '2010-02-03T04:05:06.000Z',
        },
      },
    ]),
    'data/tweets.js': xData('tweets', [
      {
        'tweet': {
          'id_str': '1001',
          'created_at': 'Sat Mar 15 10:00:00 +0000 2014',
          'full_text':
              'Fish &amp; chips with @olive https://t.co/short Grüße 🐧',
          'favorite_count': '12',
          'retweet_count': '1',
          'entities': {
            'urls': [
              {
                'url': 'https://t.co/short',
                'expanded_url': 'https://example.org/fish',
              },
            ],
            'user_mentions': [
              {'name': 'Olive Owl', 'screen_name': 'olive'},
            ],
          },
          'coordinates': {
            'type': 'Point',
            'coordinates': ['-51.72', '64.18'],
          },
        },
      },
      {
        'tweet': {
          'id_str': '1002',
          'created_at': 'Sun Jun 01 12:30:00 +0200 2014',
          'full_text': 'Früh am Fjord https://t.co/pic',
          'favorite_count': '0',
          'entities': {
            'media': [
              {'url': 'https://t.co/pic'},
            ],
          },
          'extended_entities': {
            'media': [
              {
                'url': 'https://t.co/pic',
                'type': 'photo',
                'media_url': 'http://pbs.twimg.com/media/fjord.jpg',
              },
              {
                'url': 'https://t.co/pic',
                'type': 'video',
                'media_url': 'http://pbs.twimg.com/thumb/seal_thumb.jpg',
                'video_info': {
                  'variants': [
                    {
                      'content_type': 'application/x-mpegURL',
                      'url': 'https://video.twimg.com/pl/seal.m3u8',
                    },
                    {
                      'bitrate': '832000',
                      'url': 'https://video.twimg.com/vid/small.mp4',
                    },
                    {
                      'bitrate': '2176000',
                      'url': 'https://video.twimg.com/vid/seal.mp4?tag=12',
                    },
                  ],
                },
              },
            ],
          },
        },
      },
      {
        'tweet': {
          'id_str': '1003',
          'created_at': 'Mon Jun 02 08:00:00 +0000 2014',
          'full_text': '@olive See you on the ice',
          'in_reply_to_status_id_str': '900',
          'entities': {
            'user_mentions': [
              {'name': 'Olive Owl', 'screen_name': 'olive'},
            ],
          },
        },
      },
      {
        'tweet': {
          'id_str': '1004',
          'created_at': 'Tue Jun 03 08:00:00 +0000 2014',
          'full_text': 'RT @olive: Somebody else’s words, cut o…',
        },
      },
    ]),
    'data/tweets_media/1002-fjord.jpg': ?photos,
    'data/tweets_media/1002-seal.mp4': ?photos,
  };
  return {
    for (final MapEntry(:key, :value) in files.entries) '$root$key': value,
  };
}
