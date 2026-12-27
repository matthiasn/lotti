import 'package:collection/collection.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/social_import/logic/meta_text.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';
import 'package:lotti/utils/geohash.dart';
import 'package:path/path.dart' as p;

/// Reads the JSON export of a Facebook profile: the user's own posts, the
/// photos and videos that belong to none, and the day they joined.
///
/// Every field can be missing, and one that is not what it should be counts as
/// missing: a single odd post never stops an import.
class FacebookExportParser implements SocialExportParser {
  const new();

  static final _posts = RegExp(r'(^|/)posts/your_posts[^/]*\.json$');
  static final _album = RegExp(r'(^|/)posts/album/[^/]*\.json$');
  static final _loose = RegExp(
    r'(^|/)posts/(your_uncategorized_photos|your_videos)\.json$',
  );
  static final _profile = RegExp(
    r'(^|/)profile_information/profile_information\.json$',
  );

  @override
  SocialPlatform get platform => SocialPlatform.facebook;

  @override
  bool matches(SocialArchive archive) => archive.names.any(_posts.hasMatch);

  @override
  SocialExportContent parse(SocialArchive archive) {
    Iterable<Object?> read(RegExp files) =>
        archive.names.where(files.hasMatch).sorted().map(archive.readJson);

    final byKey = <String, SocialExportPost>{};
    var undated = 0;
    void add(SocialExportPost post) => byKey.update(
      post.key,
      (same) => _merged(same, post),
      ifAbsent: () => post,
    );

    for (final item in read(_posts).expand(_list)) {
      final post = _post(archive, _map(item));
      post == null ? undated++ : add(post);
    }

    // An album lists its photos again that came with a post.
    final posted = {
      for (final post in byKey.values)
        for (final media in post.media) media.key,
    };
    for (final album in read(_album).map(_map)) {
      _byDay(
        archive,
        _list(album['photos']),
        except: posted,
        title: _text(album['name']),
        text: _text(album['description']),
      ).forEach(add);
    }
    for (final file in read(_loose).map(_map)) {
      _byDay(
        archive,
        file.values.expand(_list),
        except: posted,
      ).forEach(add);
    }

    final joined = read(_profile)
        .map(
          (file) =>
              _time(_map(_map(file)['profile_v2'])['registration_timestamp']),
        )
        .nonNulls
        .firstOrNull;
    return (
      posts: [
        if (joined != null)
          SocialExportPost(
            key: 'joined',
            at: joined,
            data: SocialPostData(
              platform: platform,
              kind: SocialPostKind.joined,
            ),
          ),
        ...byKey.values,
      ].sortedBy((post) => post.at),
      undated: undated,
    );
  }

  SocialExportPost? _post(SocialArchive archive, Map<String, Object?> item) {
    final at = _time(item['timestamp']);
    if (at == null) return null;
    final attached = _list(
      item['attachments'],
    ).expand((it) => _list(_map(it)['data'])).map(_map).toList();
    final place = attached
        .map((it) => _map(it['place']))
        .firstWhereOrNull((it) => it.isNotEmpty);
    return SocialExportPost(
      key: '${at.millisecondsSinceEpoch ~/ 1000}',
      at: at,
      text: _joined([
        for (final it in _list(item['data'])) _text(_map(it)['post']),
        for (final it in attached) _text(it['text']),
        // Not into the photo's own entry, whose text agents can read.
        for (final it in attached) _text(_map(it['media'])['description']),
      ]),
      place: _location(_map(place?['coordinate']), at),
      media: _distinct([
        for (final it in attached) ?_media(archive, _map(it['media']), at),
      ]),
      data: SocialPostData(
        platform: platform,
        title: _text(item['title']),
        place: _text(place?['name']),
        links: {
          for (final it in attached)
            ?_text(_map(it['external_context'])['url']),
        }.toList(),
        people: {
          for (final it in _list(item['tags'])) ?_text(_map(it)['name']),
        }.toList(),
        comments: [
          for (final it in attached) ..._comments(_map(it['media'])),
        ],
      ),
    );
  }

  /// [items] as one post for each day they were uploaded on, without those in
  /// [except], to which it adds what it takes.
  Iterable<SocialExportPost> _byDay(
    SocialArchive archive,
    Iterable<Object?> items, {
    required Set<String> except,
    String? title,
    String? text,
  }) sync* {
    final days = <DateTime, List<(SocialExportMedia, Map<String, Object?>)>>{};
    for (final item in items.map(_map)) {
      final at = _time(item['creation_timestamp']);
      if (at == null) continue;
      final media = _media(archive, item, at);
      if (media == null || !except.add(media.key)) continue;
      // By the day in UTC: the user's own would make it another post when they
      // import again from another time zone.
      final utc = at.toUtc();
      days
          .putIfAbsent(DateTime.utc(utc.year, utc.month, utc.day), () => [])
          .add((media, item));
    }
    // What the album says about itself is told once, on its first day.
    final first = days.keys.minOrNull;
    for (final MapEntry(key: day, value: found) in days.entries) {
      found.sortBy((it) => it.$1.at);
      final media = [for (final it in found) it.$1];
      yield SocialExportPost(
        key: 'album:${title ?? ''}:${day.toIso8601String().substring(0, 10)}',
        at: media.first.at,
        text: _joined([
          if (day == first) text,
          for (final it in found) _text(it.$2['description']),
        ]),
        media: media,
        data: SocialPostData(
          platform: platform,
          title: title,
          comments: [for (final it in found) ..._comments(it.$2)],
        ),
      );
    }
  }

  SocialExportMedia? _media(
    SocialArchive archive,
    Map<String, Object?> media,
    DateTime postedAt,
  ) {
    final uri = _text(media['uri']);
    if (uri == null || p.url.extension(uri).isEmpty) return null;
    final created = _time(media['creation_timestamp']) ?? postedAt;
    final exif = _map(media['media_metadata']).values
        .expand((it) => _list(_map(it)['exif_data']))
        .map((it) => _time(_map(it)['taken_timestamp']))
        .nonNulls;
    return SocialExportMedia(
      // Without its folder and type, which differ between exports.
      key:
          '${p.url.basenameWithoutExtension(uri)}'
          ':${created.millisecondsSinceEpoch ~/ 1000}',
      path: archive.find(uri) ?? uri,
      at: postedAt,
      takenAt: exif.firstOrNull,
    );
  }

  static List<SocialComment> _comments(Map<String, Object?> media) => [
    for (final it in _list(media['comments']).map(_map))
      if (_text(it['comment']) case final text?)
        SocialComment(
          text: text,
          author: _text(it['author']),
          at: _time(it['timestamp']),
        ),
  ];

  static Geolocation? _location(Map<String, Object?> coordinate, DateTime at) {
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

  /// Two items of the same second are one post, listed twice or in two files.
  static SocialExportPost _merged(SocialExportPost a, SocialExportPost b) =>
      SocialExportPost(
        key: a.key,
        at: a.at,
        text: _joined([a.text, b.text]),
        place: a.place ?? b.place,
        media: _distinct([...a.media, ...b.media]),
        data: a.data.copyWith(
          title: a.data.title ?? b.data.title,
          place: a.data.place ?? b.data.place,
          links: {...a.data.links, ...b.data.links}.toList(),
          people: {...a.data.people, ...b.data.people}.toList(),
          comments: {...a.data.comments, ...b.data.comments}.toList(),
        ),
      );

  static List<SocialExportMedia> _distinct(List<SocialExportMedia> media) => {
    for (final it in media) it.key: it,
  }.values.toList();

  static String? _joined(Iterable<String?> texts) {
    final distinct = texts.nonNulls.toSet();
    return distinct.isEmpty ? null : distinct.join('\n\n');
  }

  static List<Object?> _list(Object? value) => value is List ? value : const [];

  static Map<String, Object?> _map(Object? value) =>
      value is Map<String, Object?> ? value : const {};

  static String? _text(Object? value) {
    if (value is! String) return null;
    final text = repairMetaText(value).trim();
    return text.isEmpty ? null : text;
  }

  /// Seconds since 1970. Zero and less stand for "not known".
  static DateTime? _time(Object? value) => value is int && value > 0
      ? DateTime.fromMillisecondsSinceEpoch(value * 1000)
      : null;
}
