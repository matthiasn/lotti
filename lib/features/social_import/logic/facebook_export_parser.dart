import 'package:collection/collection.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/social_import/logic/meta_export.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';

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

    final found = <SocialExportPost>[];
    var undated = 0;
    for (final item in read(_posts).expand(metaList)) {
      final post = _post(archive, metaMap(item));
      post == null ? undated++ : found.add(post);
    }

    // An album lists its photos again that came with a post.
    final posted = {
      for (final post in found)
        for (final media in post.media) media.key,
    };
    for (final album in read(_album).map(metaMap)) {
      found.addAll(
        _byDay(
          archive,
          metaList(album['photos']),
          except: posted,
          isAlbum: true,
          title: metaText(album['name']),
          text: metaText(album['description']),
        ),
      );
    }
    for (final file in read(_loose).map(metaMap)) {
      found.addAll(
        _byDay(archive, file.values.expand(metaList), except: posted),
      );
    }

    final joined = read(_profile)
        .map(
          (file) => metaTime(
            metaMap(metaMap(file)['profile_v2'])['registration_timestamp'],
          ),
        )
        .nonNulls
        .firstOrNull;
    return (
      posts: [
        if (joined != null) joinedPost(platform, joined),
        ...onePostPerKey(found),
      ].sortedBy((post) => post.at),
      undated: undated,
    );
  }

  SocialExportPost? _post(SocialArchive archive, Map<String, Object?> item) {
    final at = metaTime(item['timestamp']);
    if (at == null) return null;
    final attached = metaList(
      item['attachments'],
    ).expand((it) => metaList(metaMap(it)['data'])).map(metaMap).toList();
    final place = attached
        .map((it) => metaMap(it['place']))
        .firstWhereOrNull((it) => it.isNotEmpty);
    return SocialExportPost(
      key: '${at.millisecondsSinceEpoch ~/ 1000}',
      at: at,
      text: joinedTexts([
        for (final it in metaList(item['data'])) metaText(metaMap(it)['post']),
        for (final it in attached) metaText(it['text']),
        // Not into the photo's own entry, whose text agents can read.
        for (final it in attached)
          metaText(metaMap(it['media'])['description']),
      ]),
      place: metaLocation(metaMap(place?['coordinate']), at),
      media: distinctMedia([
        for (final it in attached)
          ?metaMedia(archive, metaMap(it['media']), at),
      ]),
      data: SocialPostData(
        platform: platform,
        title: metaText(item['title']),
        place: metaText(place?['name']),
        links: {
          for (final it in attached)
            ?metaText(metaMap(it['external_context'])['url']),
        }.toList(),
        people: {
          for (final it in metaList(item['tags']))
            ?metaText(metaMap(it)['name']),
        }.toList(),
        comments: [
          for (final it in attached) ..._comments(metaMap(it['media'])),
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
    bool isAlbum = false,
    String? title,
    String? text,
  }) sync* {
    final all = [
      for (final item in items.map(metaMap))
        if (metaTime(item['creation_timestamp']) case final at?)
          if (metaMedia(archive, item, at) case final media?) (media, item),
    ];
    // An album is told by its first photo: it has no id, and its name can
    // change from one export to the next.
    final album = isAlbum
        ? all.map((it) => it.$1).sortedBy((it) => it.at).firstOrNull?.key
        : null;
    final days = <DateTime, List<(SocialExportMedia, Map<String, Object?>)>>{};
    for (final (media, item) in all) {
      if (!except.add(media.key)) continue;
      // By the day in UTC: the user's own would make it another post when they
      // import again from another time zone.
      final utc = media.at.toUtc();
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
        key: 'album:${album ?? ''}:${day.toIso8601String().substring(0, 10)}',
        at: media.first.at,
        text: joinedTexts([
          if (day == first) text,
          for (final it in found) metaText(it.$2['description']),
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

  static List<SocialComment> _comments(Map<String, Object?> media) => [
    for (final it in metaList(media['comments']).map(metaMap))
      if (metaText(it['comment']) case final text?)
        SocialComment(
          text: text,
          author: metaText(it['author']),
          at: metaTime(it['timestamp']),
        ),
  ];
}
