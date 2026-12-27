import 'dart:io';

import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/repository/tunnel_check_in_reader.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:lotti/utils/video_utils.dart';

/// The imported [posts] as memories. [linked] is what is linked from each of
/// them, and [messages] names one that has no words of its own.
List<TunnelCheckInSource> tunnelPosts(
  Iterable<SocialPostEntry> posts, {
  required Map<String, List<JournalEntity>> linked,
  required AppLocalizations messages,
}) => [
  for (final post in posts)
    _sourceOf(post, linked[post.meta.id] ?? const [], messages),
];

TunnelCheckInSource _sourceOf(
  SocialPostEntry post,
  List<JournalEntity> linked,
  AppLocalizations messages,
) {
  final SocialPostEntry(:meta, :data) = post;
  final platform = data.platform.label;
  final text = post.entryText?.plainText.trim() ?? '';
  final isJoined = data.kind == SocialPostKind.joined;
  final picture = _firstPicture(data.mediaIds, linked);
  return TunnelCheckInSource(
    id: meta.id,
    at: meta.dateFrom,
    categoryId: meta.categoryId,
    mark: tunnelMarkOf(post),
    place: tunnelPlaceOf(post, meta.dateFrom),
    photoPath: picture?.path,
    isPictured: linked.any((it) => it is JournalImage || it is JournalVideo),
    checkIn: TunnelCheckIn(
      kind: isJoined ? TunnelCheckInKind.joined : TunnelCheckInKind.post,
      name: isJoined ? platform : data.whereabouts(messages),
      path: '/journal/${meta.id}',
      summary: isJoined
          ? messages.socialPostJoined(platform)
          : text.isNotEmpty
          ? null
          : data.title ??
                data.place ??
                switch (picture?.isVideo) {
                  true => messages.entryTypeLabelJournalVideo,
                  false => messages.eventsTimelinePhoto,
                  null => null,
                },
      ownWords: text.isEmpty ? null : text,
    ),
  );
}

/// The first of what came with the post that this device can show. Of a video
/// that is its preview picture.
({String path, bool isVideo})? _firstPicture(
  List<String> mediaIds,
  List<JournalEntity> linked,
) {
  final byId = {for (final entry in linked) entry.meta.id: entry};
  for (final id in mediaIds) {
    final picture = switch (byId[id]) {
      final JournalImage image => (
        path: getFullImagePath(image),
        isVideo: false,
      ),
      final JournalVideo video => (
        path: videoPosterPath(getFullVideoPath(video)),
        isVideo: true,
      ),
      _ => null,
    };
    if (picture != null && File(picture.path).existsSync()) return picture;
  }
  return null;
}
