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
