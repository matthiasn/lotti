import 'package:freezed_annotation/freezed_annotation.dart';

part 'listen_data.freezed.dart';
part 'listen_data.g.dart';

/// A song or a podcast episode the user listened to. When is
/// `Metadata.dateFrom` to `dateTo`, the time it was played for.
@freezed
abstract class ListenData with _$ListenData {
  const factory({
    /// The song's or the episode's name.
    required String title,

    /// `spotify:track:…` or `spotify:episode:…`.
    required String uri,

    /// The album's artist, as the export names no other; the show of an episode.
    String? artist,
    String? album,
  }) = _ListenData;

  factory fromJson(Map<String, dynamic> json) => _$ListenDataFromJson(json);
}

extension ListenLinks on ListenData {
  bool get isEpisode => uri.startsWith('spotify:episode:');

  /// "Gorillaz · Humanz". Null when neither is known.
  String? get byline {
    final parts = [?artist, ?album];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  /// The page of it that a browser or the Spotify app opens. Null when [uri] is
  /// not of the kind that is known.
  Uri? get webLink => switch (uri.split(':')) {
    ['spotify', final kind && ('track' || 'episode'), final id]
        when RegExp(r'^[A-Za-z0-9]+$').hasMatch(id) =>
      Uri.https('open.spotify.com', '/$kind/$id'),
    _ => null,
  };
}
