import 'dart:convert';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:crypto/crypto.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/social_import/logic/meta_export.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';
import 'package:lotti/logic/video_import.dart';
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
  static const _folder = 'data/tweets_media';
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
        .expand((name) => _json(archive.readText(name)));

    // A file of a post begins with the post's id.
    final media = <String, List<String>>{};
    for (final name in archive.names.sorted()) {
      final id = _media.firstMatch(name)?.group(2);
      if (id != null) media.putIfAbsent(id, () => []).add(name);
    }

    final found = <SocialExportPost>[];
    var undated = 0;
    for (final item in read(_posts)) {
      // Wrapped in `tweet`, or the post itself in some archives.
      final wrapped = metaMap(metaMap(item)['tweet']);
      final tweet = wrapped.isEmpty ? metaMap(item) : wrapped;
      if (tweet.isEmpty || _isRepost(tweet)) continue;
      final post = _post(tweet, media);
      post == null ? undated++ : found.add(post);
    }

    final joined = read(_account)
        .map((it) => metaMap(metaMap(it)['account'])['createdAt'])
        .map((it) => it is String ? DateTime.tryParse(it)?.toLocal() : null)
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
    final id = _id(tweet['id_str']) ?? _id(tweet['id']);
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
    // Unescaped first, so that an address is put in as it is.
    var text = _unescaped(_words(tweet));
    for (final link in links) {
      if (link.short case final short?) {
        text = text.replaceAll(short, link.url);
      }
    }
    for (final picture in pictures) {
      text = text.replaceAll(picture, '');
    }
    text = text.trim();
    final likes = _number(tweet['favorite_count']);
    return SocialExportPost(
      // Without an id it is told by its second and its words, which no id can
      // be taken for: two posts of one second stay two.
      key:
          id ??
          'at:${at.millisecondsSinceEpoch ~/ 1000}'
              ':${sha1.convert(utf8.encode(text)).toString().substring(0, 12)}',
      at: at,
      text: text.isEmpty ? null : text,
      place: _place(tweet, at),
      media: [
        for (final path in _files(tweet, id, media[id] ?? const []))
          SocialExportMedia(
            key: p.url.basenameWithoutExtension(path),
            path: path,
            at: at,
          ),
      ],
      data: SocialPostData(
        platform: platform,
        likes: likes is int && likes >= 0 ? likes : null,
        links: {for (final link in links) link.url}.toList(),
        people: {
          for (final it in metaList(entities['user_mentions']).map(metaMap))
            ?(_string(it['name']) ?? _string(it['screen_name'])),
        }.toList(),
      ),
    );
  }

  /// The files of the post [id]: those the archive [holds], and what the post
  /// names that it lacks, as when a ZIP was not among those chosen. The reader
  /// counts those as missing.
  ///
  /// A photo's file is named after its address. A video's is named after the
  /// largest of its versions, so one is asked for only where no video is held.
  static List<String> _files(
    Map<String, Object?> tweet,
    String? id,
    List<String> holds,
  ) {
    if (id == null) return holds;
    final folder = holds.isEmpty ? _folder : p.url.dirname(holds.first);
    final there = {for (final path in holds) p.url.basename(path)};
    bool isVideo(Map<String, Object?> media) =>
        media['type'] == 'video' || media['type'] == 'animated_gif';
    String? named(Map<String, Object?> media) {
      final url = isVideo(media)
          ? _largest(media)
          : media['type'] == 'photo'
          ? _string(media['media_url_https']) ?? _string(media['media_url'])
          : null;
      // A video's address ends in "?tag=…".
      final name = url == null
          ? null
          : Uri.tryParse(url)?.pathSegments.lastOrNull;
      return name == null || name.isEmpty ? null : '$id-$name';
    }

    final attached = _attached(tweet).toList();
    Set<String> lacking({required bool videos}) => {
      for (final it in attached)
        if (isVideo(it) == videos) ?named(it),
    }.difference(there);

    // As many videos as the post names more than are held: one that is held
    // under another name stands for one of them.
    // The same file in two ZIPs is one video.
    final heldVideos = there
        .where(
          (name) => videoExtensions.contains(
            p.url.extension(name).replaceFirst('.', '').toLowerCase(),
          ),
        )
        .length;
    final namedVideos = attached.where(isVideo).length;
    return [
      ...holds,
      for (final name in [
        ...lacking(videos: false),
        ...lacking(videos: true).take(max(0, namedVideos - heldVideos)),
      ])
        '$folder/$name',
    ];
  }

  /// What the post says came with it. `extended_entities` lists it all, and
  /// `entities` only the first, so that one is read where the other has none.
  static Iterable<Map<String, Object?>> _attached(Map<String, Object?> tweet) {
    final all = metaList(metaMap(tweet['extended_entities'])['media']);
    return (all.isEmpty ? metaList(metaMap(tweet['entities'])['media']) : all)
        .map(metaMap);
  }

  /// The address of the version of a video with the most bits per second.
  static String? _largest(Map<String, Object?> media) =>
      metaList(
            metaMap(media['video_info'])['variants'],
          )
          .map(metaMap)
          .where((it) => _string(it['url']) != null)
          .sortedBy<num>((it) => _number(it['bitrate']) ?? -1)
          .map((it) => _string(it['url']))
          .lastOrNull;

  static String _words(Map<String, Object?> tweet) =>
      _string(tweet['full_text']) ?? _string(tweet['text']) ?? '';

  /// A repost holds the post it repeats, or begins with "RT @": the archive
  /// leaves the first out and says `retweeted: false` of every post, so the
  /// words are what tells one. A `retweeted_status` that is no post is not one.
  static bool _isRepost(Map<String, Object?> tweet) =>
      metaMap(tweet['retweeted_status']).isNotEmpty ||
      _words(tweet).startsWith('RT @');

  /// The list a data file assigns: `window.YTD.tweets.part0 = [ … ]`. What
  /// stands before the list is dropped, and nothing of a file that is the list
  /// alone. Throws a [FormatException] when it holds no list: its posts would
  /// be left out without a word.
  static List<Object?> _json(String script) {
    final start = script.indexOf(RegExp(r'[=\[{]'));
    final json = jsonDecode(
      start >= 0 && script[start] == '=' ? script.substring(start + 1) : script,
    );
    if (json is! List) throw const FormatException('No list of items');
    return json;
  }

  /// The id of a post, which is text in the archive and a number elsewhere.
  /// Both are the same post in the next export.
  static String? _id(Object? value) => value is int ? '$value' : _string(value);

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
  /// and both as text or as numbers. A latitude past the poles is a longitude
  /// that stands in the wrong place.
  static Geolocation? _place(Map<String, Object?> tweet, DateTime at) {
    final point = metaList(metaMap(tweet['coordinates'])['coordinates']);
    final geo = metaList(metaMap(tweet['geo'])['coordinates']);
    final (latitude, longitude) = point.length == 2
        ? (_number(point[1]), _number(point[0]))
        : geo.length == 2
        ? (_number(geo[0]), _number(geo[1]))
        : (null, null);
    if (latitude == null || longitude == null) return null;
    final swapped = latitude.abs() > 90 && longitude.abs() <= 90;
    return metaLocation({
      'latitude': swapped ? longitude : latitude,
      'longitude': swapped ? latitude : longitude,
    }, at);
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
