import 'package:collection/collection.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/social_import/logic/meta_export.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';

/// Reads the JSON export of an Instagram account: the posts on its profile, its
/// stories and the day the user joined.
///
/// `posts.json` holds the same posts once more, without their likes, and those
/// the user archived. It is left alone.
class InstagramExportParser implements SocialExportParser {
  const new();

  static final _posts = RegExp(r'(^|/)(media|content)/posts_\d+\.json$');
  static final _stories = RegExp(
    r'(^|/)(media|content)/stories(_\d+)?\.json$',
  );
  static final _signup = RegExp(
    r'(^|/)signup_(details|information)\.json$',
  );

  @override
  SocialPlatform get platform => SocialPlatform.instagram;

  @override
  bool matches(SocialArchive archive) => archive.names.any(
    (name) => _posts.hasMatch(name) || _stories.hasMatch(name),
  );

  @override
  SocialExportContent parse(SocialArchive archive) {
    Iterable<Object?> read(RegExp files) =>
        archive.names.where(files.hasMatch).sorted().map(archive.readJson);

    final found = <SocialExportPost>[];
    var undated = 0;
    for (final post in [
      for (final item in read(_posts).expand(metaList))
        _post(archive, metaMap(item)),
      for (final story in read(
        _stories,
      ).expand((file) => metaList(metaMap(file)['ig_stories'])))
        // It is written down like the photo of a post of one.
        _post(archive, {
          'media': [story],
        }, kind: SocialPostKind.story),
    ]) {
      post == null ? undated++ : found.add(post);
    }

    // The names of the fields follow the user's language.
    final joined = read(_signup)
        .expand(
          (file) =>
              metaList(metaMap(file)['account_history_registration_info']),
        )
        .expand((it) => metaMap(metaMap(it)['string_map_data']).values)
        .map((it) => metaTime(metaMap(it)['timestamp']))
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
    SocialArchive archive,
    Map<String, Object?> item, {
    SocialPostKind kind = SocialPostKind.post,
  }) {
    final attached = metaList(item['media']).map(metaMap).toList();
    // Only a post of several says its own time and words. One of a single photo
    // has them with the photo.
    final at =
        metaTime(item['creation_timestamp']) ??
        attached
            .map((it) => metaTime(it['creation_timestamp']))
            .nonNulls
            .firstOrNull;
    if (at == null) return null;
    final likes = item['like_count'];
    final media = distinctMedia([
      for (final it in attached) ?metaMedia(archive, it, at),
    ]);
    final second = '${at.millisecondsSinceEpoch ~/ 1000}';
    return SocialExportPost(
      // Several stories can be posted at once, but a story has only one file.
      key: kind == SocialPostKind.story
          ? 'story:${media.firstOrNull?.key ?? second}'
          : second,
      at: at,
      text: joinedTexts([
        metaText(item['title']),
        for (final it in attached) metaText(it['title']),
      ]),
      place: attached
          .expand(metaExif)
          .map((it) => metaLocation(it, at))
          .nonNulls
          .firstOrNull,
      media: media,
      data: SocialPostData(
        platform: platform,
        kind: kind,
        likes: likes is int && likes >= 0 ? likes : null,
      ),
    );
  }
}
