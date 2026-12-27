import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lotti/l10n/app_localizations.dart';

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

  /// Was gone from the platform after a day.
  story,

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

/// Facebook's line about a post on somebody else's timeline, in the languages it
/// is known in: "Pip wrote on Olive's timeline."
final _onTimeline = [
  RegExp(
    r"^(?<author>.+?) (?:wrote|posted|shared|added) (?:.+ )?(?:on|to) (?<name>.+?)['’]s? timeline\b",
    caseSensitive: false,
  ),
  RegExp(
    r'^(?<author>.+?) hat (?:.+ )?in (?:die|der) Chronik von (?<name>.+?) (?:geschrieben|gepostet|geteilt)\b',
  ),
  RegExp(
    r"^(?<author>.+?) hat (?:.+ )?in (?<name>.+?)(?:s|['’]) Chronik\b",
  ),
];

extension SocialPostTimeline on SocialPostData {
  /// On whose timeline the user posted this, as a birthday wish. Null on their
  /// own, and where the platform's line is not one that is known.
  String? get onTimelineOf {
    final match = _onTimeline
        .map((it) => it.firstMatch(title ?? ''))
        .nonNulls
        .firstOrNull;
    final name = match?.namedGroup('name');
    return name == match?.namedGroup('author') ? null : name;
  }

  /// "Instagram", or "Instagram story".
  String platformName(AppLocalizations messages) => kind == SocialPostKind.story
      ? messages.socialPostStory(platform.label)
      : platform.label;

  /// Where it was posted: "Facebook", "Facebook → Olive" or "Instagram story".
  String whereabouts(AppLocalizations messages) => [
    platformName(messages),
    if (onTimelineOf case final name?) '→ $name',
  ].join(' ');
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
