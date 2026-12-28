import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/social_import/logic/meta_export.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';
import 'package:path/path.dart' as p;

/// Reads the archive of an X (Twitter) account: the user's own posts and
/// replies, with their photos and videos, and the day they joined.
///
/// Its data files are JavaScript, a JSON list assigned to a variable. Reposts
/// are left out: they are somebody else's words, cut off. Every field can be
/// missing, and one that is not what it should be counts as missing.
class XExportParser implements SocialExportParser {
  const new();

  // `tweet.js` in old archives, `tweets-part1.js` and on in large ones.
  static final _posts = RegExp(r'(^|/)data/tweets?(-part\d+)?\.js$');
  static final _account = RegExp(r'(^|/)data/account\.js$');
  static final _media = RegExp(r'(^|/)data/tweets?_media/(\d+)-[^/]+$');
  static final _date = RegExp(
    r'^\w{3} (\w{3}) (\d{1,2}) (\d{2}):(\d{2}):(\d{2}) ([+-]\d{4}) (\d{4})$',
  );
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  SocialPlatform get platform => SocialPlatform.x;

  @override
  bool matches(SocialArchive archive) => archive.names.any(_posts.hasMatch);

  @override
  SocialExportContent parse(SocialArchive archive) {
    Iterable<Object?> read(RegExp files) => archive.names
        .where(files.hasMatch)
        .sorted()
        .expand((name) => metaList(_json(archive.readText(name))));

    // A file of a post begins with the post's id.
    final media = <String, List<String>>{};
    for (final name in archive.names.sorted()) {
      final id = _media.firstMatch(name)?.group(2);
      if (id != null) media.putIfAbsent(id, () => []).add(name);
    }

    final found = <SocialExportPost>[];
    var undated = 0;
    for (final item in read(_posts)) {
      final tweet = metaMap(metaMap(item)['tweet']);
      if (tweet.isEmpty || _isRepost(tweet)) continue;
      final post = _post(tweet, media);
      post == null ? undated++ : found.add(post);
    }

    final joined = read(_account)
        .map((it) => metaMap(metaMap(it)['account'])['createdAt'])
        .map((it) => it is String ? DateTime.tryParse(it) : null)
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

  SocialExportPost? _post(
    Map<String, Object?> tweet,
    Map<String, List<String>> media,
  ) {
    final at = _time(tweet['created_at']);
    final id = _string(tweet['id_str']) ?? _string(tweet['id']);
    if (at == null) return null;
    final entities = metaMap(tweet['entities']);
    final links = [
      for (final it in metaList(entities['urls']).map(metaMap))
        if (_string(it['expanded_url']) case final url?)
          (short: _string(it['url']), url: url),
    ];
    // The pictures stand in the text as a link to themselves.
    final pictures = {
      for (final from in [entities, metaMap(tweet['extended_entities'])])
        for (final it in metaList(from['media']).map(metaMap))
          ?_string(it['url']),
    };
    var text = _string(tweet['full_text']) ?? _string(tweet['text']) ?? '';
    for (final link in links) {
      if (link.short case final short?) {
        text = text.replaceAll(short, link.url);
      }
    }
    for (final picture in pictures) {
      text = text.replaceAll(picture, '');
    }
    text = _unescaped(text).trim();
    final likes = int.tryParse(_string(tweet['favorite_count']) ?? '');
    return SocialExportPost(
      // Without an id it is told by its second, as on the other platforms.
      key: id ?? '${at.millisecondsSinceEpoch ~/ 1000}',
      at: at,
      text: text.isEmpty ? null : text,
      place: _place(tweet, at),
      media: [
        for (final path in media[id] ?? const <String>[])
          SocialExportMedia(
            key: p.url.basenameWithoutExtension(path),
            path: path,
            at: at,
          ),
      ],
      data: SocialPostData(
        platform: platform,
        likes: likes != null && likes >= 0 ? likes : null,
        links: {for (final link in links) link.url}.toList(),
        people: {
          for (final it in metaList(entities['user_mentions']).map(metaMap))
            ?(_string(it['name']) ?? _string(it['screen_name'])),
        }.toList(),
      ),
    );
  }

  /// A repost says so, or begins with "RT @" in archives that do not.
  static bool _isRepost(Map<String, Object?> tweet) =>
      tweet['retweeted_status'] != null ||
      (_string(tweet['full_text']) ?? '').startsWith('RT @');

  /// The list a data file assigns: `window.YTD.tweets.part0 = [ … ]`.
  static Object? _json(String script) {
    final start = script.indexOf('=');
    return jsonDecode(start < 0 ? script : script.substring(start + 1));
  }

  /// "Wed Oct 10 20:19:24 +0000 2018".
  static DateTime? _time(Object? value) {
    final match = value is String ? _date.firstMatch(value.trim()) : null;
    if (match == null) return null;
    final month = _months.indexOf(match.group(1)!) + 1;
    if (month == 0) return null;
    final zone = match.group(6)!;
    return DateTime.tryParse(
      '${match.group(7)}-${'$month'.padLeft(2, '0')}'
      '-${match.group(2)!.padLeft(2, '0')}'
      'T${match.group(3)}:${match.group(4)}:${match.group(5)}$zone',
    )?.toLocal();
  }

  /// Longitude before latitude in `coordinates`, the other way round in `geo`,
  /// and both as text or as numbers.
  static Geolocation? _place(Map<String, Object?> tweet, DateTime at) {
    final point = metaList(metaMap(tweet['coordinates'])['coordinates']);
    final geo = metaList(metaMap(tweet['geo'])['coordinates']);
    final (latitude, longitude) = point.length == 2
        ? (_number(point[1]), _number(point[0]))
        : geo.length == 2
        ? (_number(geo[0]), _number(geo[1]))
        : (null, null);
    if (latitude == null || longitude == null) return null;
    return metaLocation({'latitude': latitude, 'longitude': longitude}, at);
  }

  static num? _number(Object? value) =>
      value is num ? value : (value is String ? num.tryParse(value) : null);

  static String? _string(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  /// X writes `&`, `<` and `>` as HTML does.
  static String _unescaped(String text) => text
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&amp;', '&');
}
