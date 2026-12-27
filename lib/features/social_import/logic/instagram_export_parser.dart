import 'package:collection/collection.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/social_import/logic/meta_export.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';

/// Reads the JSON export of an Instagram account: the posts on its profile and
/// the day the user joined.
///
/// `posts.json` holds the same posts once more, without their likes, and those
/// the user archived. It is left alone, as are stories.
class InstagramExportParser implements SocialExportParser {
  const new();

  static final _posts = RegExp(r'(^|/)(media|content)/posts_\d+\.json$');
  static final _signup = RegExp(
    r'(^|/)signup_(details|information)\.json$',
  );

  @override
  SocialPlatform get platform => SocialPlatform.instagram;

  @override
  bool matches(SocialArchive archive) => archive.names.any(_posts.hasMatch);

  @override
  SocialExportContent parse(SocialArchive archive) {
    Iterable<Object?> read(RegExp files) =>
        archive.names.where(files.hasMatch).sorted().map(archive.readJson);

    final byKey = <String, SocialExportPost>{};
    var undated = 0;
    for (final item in read(_posts).expand(metaList)) {
      final post = _post(archive, metaMap(item));
      if (post == null) {
        undated++;
      } else {
        byKey.update(
          post.key,
          (same) => mergedPosts(same, post),
          ifAbsent: () => post,
        );
      }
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
        ...byKey.values,
      ].sortedBy((post) => post.at),
      undated: undated,
    );
  }

  SocialExportPost? _post(SocialArchive archive, Map<String, Object?> item) {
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
    return SocialExportPost(
      key: '${at.millisecondsSinceEpoch ~/ 1000}',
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
      media: distinctMedia([
        for (final it in attached) ?metaMedia(archive, it, at),
      ]),
      data: SocialPostData(
        platform: platform,
        likes: likes is int && likes >= 0 ? likes : null,
      ),
    );
  }
}
