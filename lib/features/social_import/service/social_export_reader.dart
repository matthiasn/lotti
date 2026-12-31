import 'dart:isolate';

import 'package:archive/archive.dart';
import 'package:collection/collection.dart';
import 'package:lotti/features/social_import/logic/facebook_export_parser.dart';
import 'package:lotti/features/social_import/logic/instagram_export_parser.dart';
import 'package:lotti/features/social_import/logic/x_export_parser.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';
import 'package:lotti/map/cities.dart';
import 'package:lotti/map/place_files.dart';

const List<SocialExportParser> _parsers = [
  FacebookExportParser(),
  InstagramExportParser(),
  XExportParser(),
];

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
}

/// What can be imported, by time. The files can be exports of several platforms.
typedef SocialExport = ({
  List<SocialExportPost> posts,

  /// Posts that say no date and are left out.
  int undated,

  /// Photos and videos the posts name and the files do not hold.
  int missingPhotos,
  int missingVideos,
});

/// Reads the export in the ZIPs at [paths] on an isolate of its own, whichever
/// platforms they are from. [places] names the town a post is from.
///
/// Throws a [SocialExportException] when they are no export.
Future<SocialExport> readSocialExport(
  List<String> paths, {
  required PlaceData? places,
}) => Isolate.run(() => _read(paths, places));

SocialExport _read(List<String> paths, PlaceData? places) {
  final SocialArchive archive;
  try {
    archive = SocialArchive.open(paths);
  } on ArchiveException {
    throw const SocialExportException(SocialExportProblem.damaged);
  }
  try {
    final parsers = _parsers.where((it) => it.matches(archive));
    if (parsers.isEmpty) {
      final isHtml = archive.names.any((name) => name.endsWith('.html'));
      throw SocialExportException(
        isHtml ? SocialExportProblem.html : SocialExportProblem.unknown,
      );
    }
    final contents = [for (final it in parsers) it.parse(archive)];
    final posts = [
      for (final it in contents) ...it.posts,
    ].sortedBy((post) => post.at);
    final missing = [
      for (final post in posts)
        for (final media in post.media)
          if (archive.sizeOf(media.path) == null) media,
    ];
    final cities = places == null ? null : Cities.open(places);
    return (
      posts: [for (final post in posts) _withTown(post, cities)],
      undated: contents.map((it) => it.undated).sum,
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
SocialExportPost _withTown(SocialExportPost post, Cities? cities) {
  final at = post.place;
  if (at == null) return post;
  final place = cities?.placeAt(at.latitude, at.longitude);
  final town = place?.town;
  final name = post.data.place;
  if (name == null) {
    // Without a name it is no more than the town that is known.
    return post.withData(
      post.data.copyWith(
        place: town == null ? null : '${town.name}, ${place?.country}',
      ),
      place: at.copyWith(accuracy: town?.radius ?? smallestTown),
    );
  }
  if (town == null || name.toLowerCase().contains(town.name.toLowerCase())) {
    return post;
  }
  return post.withData(post.data.copyWith(place: '$name, ${town.name}'));
}
