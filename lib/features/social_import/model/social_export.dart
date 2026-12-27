import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';
import 'package:lotti/logic/video_import.dart';
import 'package:path/path.dart' as p;

/// What one platform's export holds, in the shape every platform shares.
///
/// A platform is added with one of these; reading the ZIPs, storing, progress
/// and leaving out what is there already are the same for all. It runs in a
/// background isolate, so it holds no services.
abstract interface class SocialExportParser {
  SocialPlatform get platform;

  /// Whether [archive] is an export of this platform.
  bool matches(SocialArchive archive);

  /// Every post, with the day the user joined as one of its own kind.
  SocialExportContent parse(SocialArchive archive);
}

typedef SocialExportContent = ({
  List<SocialExportPost> posts,

  /// Posts that say no date, so they have no place in a timeline.
  int undated,
});

class SocialExportPost {
  const new({
    required this.key,
    required this.at,
    required this.data,
    this.text,
    this.place,
    this.media = const [],
  });

  /// What makes it the same post in the next export. The platform is added by
  /// the importer.
  final String key;
  final DateTime at;
  final SocialPostData data;
  final String? text;
  final Geolocation? place;
  final List<SocialExportMedia> media;

  SocialExportPost withData(
    SocialPostData data, {
    Geolocation? place,
  }) => SocialExportPost(
    key: key,
    at: at,
    data: data,
    text: text,
    place: place ?? this.place,
    media: media,
  );
}

/// A photo or a video of a post.
class SocialExportMedia {
  const new({
    required this.key,
    required this.path,
    required this.at,
    this.takenAt,
  });

  /// What makes it the same one in the next export, wherever its folder is.
  final String key;

  /// Where the ZIPs hold it.
  final String path;

  /// When it was posted.
  final DateTime at;

  /// When the camera took it, where the export says so.
  final DateTime? takenAt;

  /// Without the dot, in lower case.
  String get extension => p.extension(path).replaceFirst('.', '').toLowerCase();

  bool get isVideo => videoExtensions.contains(extension);
}
