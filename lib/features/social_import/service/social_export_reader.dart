import 'dart:isolate';

import 'package:archive/archive.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/social_import/logic/facebook_export_parser.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';
import 'package:lotti/map/cities.dart';

const List<SocialExportParser> _parsers = [FacebookExportParser()];

/// Why the chosen files cannot be imported.
enum SocialExportProblem {
  /// A file is damaged or no ZIP at all.
  damaged,

  /// The export holds web pages instead of data.
  html,

  /// No platform known here made it.
  unknown,
}

class SocialExportException implements Exception {
  const new(this.problem);

  final SocialExportProblem problem;

  @override
  String toString() => 'SocialExportException: ${problem.name}';
}

/// An export that can be imported.
typedef SocialExport = ({
  SocialPlatform platform,
  List<SocialExportPost> posts,

  /// Posts that say no date and are left out.
  int undated,

  /// Photos and videos the posts name and the files do not hold.
  int missingPhotos,
  int missingVideos,
});

/// Reads the export in the ZIPs at [paths] on an isolate of its own, whichever
/// platform it is from. [citiesSource] names the town a post is from.
///
/// Throws a [SocialExportException] when they are no export.
Future<SocialExport> readSocialExport(
  List<String> paths, {
  required String citiesSource,
}) => Isolate.run(() => _read(paths, citiesSource));

SocialExport _read(List<String> paths, String citiesSource) {
  final SocialArchive archive;
  try {
    archive = SocialArchive.open(paths);
  } on ArchiveException {
    throw const SocialExportException(SocialExportProblem.damaged);
  }
  try {
    final parser = _parsers.where((it) => it.matches(archive)).firstOrNull;
    if (parser == null) {
      final isHtml = archive.names.any((name) => name.endsWith('.html'));
      throw SocialExportException(
        isHtml ? SocialExportProblem.html : SocialExportProblem.unknown,
      );
    }
    final (:posts, :undated) = parser.parse(archive);
    final missing = [
      for (final post in posts)
        for (final media in post.media)
          if (archive.sizeOf(media.path) == null) media,
    ];
    final cities = Cities.parse(citiesSource);
    return (
      platform: parser.platform,
      posts: [for (final post in posts) _withTown(post, cities)],
      undated: undated,
      missingPhotos: missing.where((it) => !it.isVideo).length,
      missingVideos: missing.where((it) => it.isVideo).length,
    );
  } on FormatException {
    // One of the export's own files is cut off.
    throw const SocialExportException(SocialExportProblem.damaged);
  } finally {
    archive.close();
  }
}

/// The place's own name with its town, or the town with its country.
SocialExportPost _withTown(SocialExportPost post, Cities cities) {
  final at = post.place;
  final town = at == null ? null : cities.near(at.latitude, at.longitude);
  if (town == null) return post;
  final name = post.data.place;
  if (name != null && name.toLowerCase().contains(town.name.toLowerCase())) {
    return post;
  }
  return post.withData(
    post.data.copyWith(
      place:
          '${name ?? town.name}, '
          '${name == null ? town.country : town.name}',
    ),
  );
}
