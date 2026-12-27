import 'package:collection/collection.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/social_import/logic/meta_text.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';
import 'package:lotti/utils/geohash.dart';
import 'package:path/path.dart' as p;

// What the exports of Facebook and Instagram have in common. A field that is
// not what it should be counts as missing.

SocialExportMedia? metaMedia(
  SocialArchive archive,
  Map<String, Object?> media,
  DateTime postedAt,
) {
  final uri = metaText(media['uri']);
  if (uri == null || p.url.extension(uri).isEmpty) return null;
  final created = metaTime(media['creation_timestamp']) ?? postedAt;
  final exif = metaExif(media).toList();
  return SocialExportMedia(
    // Without its folder and type, which differ between exports.
    key:
        '${p.url.basenameWithoutExtension(uri)}'
        ':${created.millisecondsSinceEpoch ~/ 1000}',
    path: archive.find(uri) ?? uri,
    at: postedAt,
    takenAt:
        exif
            .map((it) => metaTime(it['taken_timestamp']))
            .nonNulls
            .firstOrNull ??
        exif
            .map((it) => _cameraTime(it['date_time_original']))
            .nonNulls
            .firstOrNull,
  );
}

/// What the camera and the app wrote down about [media].
Iterable<Map<String, Object?>> metaExif(Map<String, Object?> media) => metaMap(
  media['media_metadata'],
).values.expand((it) => metaList(metaMap(it)['exif_data'])).map(metaMap);

/// The camera's own clock, which says no time zone: "20190908T153322" or
/// "2019:09:08 15:33:22".
DateTime? _cameraTime(Object? value) {
  final digits = value is String ? value.replaceAll(RegExp(r'\D'), '') : '';
  if (digits.length != 14 || digits.startsWith('0000')) return null;
  return DateTime.tryParse('${digits.substring(0, 8)}T${digits.substring(8)}');
}

Geolocation? metaLocation(Map<String, Object?> coordinate, DateTime at) {
  if (coordinate case {
    'latitude': final num latitude,
    'longitude': final num longitude,
  }) {
    final place = Geolocation(
      createdAt: at,
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      geohashString: '',
    );
    if (!place.isPlottable) return null;
    return place.copyWith(
      geohashString: getGeoHash(
        latitude: place.latitude,
        longitude: place.longitude,
      ),
    );
  }
  return null;
}

/// The day the user joined [platform], where their timeline begins.
SocialExportPost joinedPost(SocialPlatform platform, DateTime at) =>
    SocialExportPost(
      key: 'joined',
      at: at,
      data: SocialPostData(platform: platform, kind: SocialPostKind.joined),
    );

/// Items of the same second are one post, listed twice or in two files.
Iterable<SocialExportPost> onePostPerKey(Iterable<SocialExportPost> posts) =>
    posts.groupListsBy((post) => post.key).values.map(_merged);

SocialExportPost _merged(List<SocialExportPost> same) {
  final data = same.map((it) => it.data);
  return SocialExportPost(
    key: same.first.key,
    at: same.first.at,
    text: joinedTexts(same.map((it) => it.text)),
    place: same.map((it) => it.place).nonNulls.firstOrNull,
    media: distinctMedia([for (final it in same) ...it.media]),
    data: same.first.data.copyWith(
      title: data.map((it) => it.title).nonNulls.firstOrNull,
      place: data.map((it) => it.place).nonNulls.firstOrNull,
      likes: data.map((it) => it.likes).nonNulls.firstOrNull,
      links: {for (final it in data) ...it.links}.toList(),
      people: {for (final it in data) ...it.people}.toList(),
      comments: {for (final it in data) ...it.comments}.toList(),
    ),
  );
}

List<SocialExportMedia> distinctMedia(List<SocialExportMedia> media) => {
  for (final it in media) it.key: it,
}.values.toList();

String? joinedTexts(Iterable<String?> texts) {
  final distinct = texts.nonNulls.toSet();
  return distinct.isEmpty ? null : distinct.join('\n\n');
}

List<Object?> metaList(Object? value) => value is List ? value : const [];

Map<String, Object?> metaMap(Object? value) =>
    value is Map<String, Object?> ? value : const {};

String? metaText(Object? value) {
  if (value is! String) return null;
  final text = repairMetaText(value).trim();
  return text.isEmpty ? null : text;
}

/// Seconds since 1970. Zero and less stand for "not known", and more than a
/// [DateTime] can hold is no date.
DateTime? metaTime(Object? value) =>
    value is int && value > 0 && value <= 8640000000000
    ? DateTime.fromMillisecondsSinceEpoch(value * 1000)
    : null;
