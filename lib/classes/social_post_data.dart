import 'package:freezed_annotation/freezed_annotation.dart';

part 'social_post_data.freezed.dart';
part 'social_post_data.g.dart';

/// Where an imported post comes from.
enum SocialPlatform {
  facebook('Facebook'),
  instagram('Instagram'),
  tiktok('TikTok'),
  x('X');

  new(this.label);

  /// Its name, the same in every language.
  final String label;
}

enum SocialPostKind {
  post,

  /// The day the user joined the platform, where their timeline begins.
  joined,
}

/// What an imported post holds beyond its entry: the time is
/// `Metadata.dateFrom`, the text `entryText`, its coordinates `geolocation`,
/// and its photos and videos are entries of their own, linked from it.
@freezed
abstract class SocialPostData with _$SocialPostData {
  const factory({
    required SocialPlatform platform,
    @Default(SocialPostKind.post) SocialPostKind kind,

    /// The album's name or the platform's line about the activity.
    String? title,
    @Default(<String>[]) List<String> links,
    @Default(<SocialComment>[]) List<SocialComment> comments,

    /// Null when the export does not say, which is not the same as none.
    int? likes,

    /// Where it was posted from, as a name to show: "Café Aurora, Nuuk".
    String? place,

    /// The names of the people tagged in it.
    @Default(<String>[]) List<String> people,

    /// The photos and videos that came with it, in its order. What the user
    /// links later is not among them.
    @Default(<String>[]) List<String> mediaIds,
  }) = _SocialPostData;

  factory fromJson(Map<String, dynamic> json) => _$SocialPostDataFromJson(json);
}

@freezed
abstract class SocialComment with _$SocialComment {
  const factory({
    required String text,
    String? author,
    DateTime? at,
  }) = _SocialComment;

  factory fromJson(Map<String, dynamic> json) => _$SocialCommentFromJson(json);
}
