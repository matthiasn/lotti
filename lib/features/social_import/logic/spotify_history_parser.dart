import 'package:lotti/classes/listen_data.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';
import 'package:path/path.dart' as p;

/// Something played, from when it began to when it ended.
class SpotifyPlay {
  const new({required this.from, required this.to, required this.data});

  final DateTime from;
  final DateTime to;
  final ListenData data;

  /// What makes it the same play in the next export: what it was and when it
  /// ended, which is what the export says.
  String get key => '${data.uri}:${to.millisecondsSinceEpoch}';
}

/// The plays of a "Extended streaming history", the first one first.
typedef SpotifyHistory = ({
  List<SpotifyPlay> plays,

  /// Plays too short to count as listened to.
  int short,

  /// Those that say no name, date or address, as videos and audiobooks.
  int unnamed,
});

/// Shorter than this is skipping through, not listening.
const shortestListen = Duration(seconds: 30);

/// The files with the plays. Older exports call them `endsong_0.json`.
Iterable<String> spotifyHistoryFiles(SocialArchive archive) =>
    _named(archive, RegExp(r'^(Streaming_History_|endsong_).*\.json$'));

/// Whether [archive] is the other package that Spotify offers, "Account data". Its
/// history covers one year and names neither album nor address.
bool isSpotifyAccountData(SocialArchive archive) =>
    _named(archive, RegExp(r'^StreamingHistory.*\.json$')).isNotEmpty;

Iterable<String> _named(SocialArchive archive, RegExp pattern) =>
    archive.names.where((name) => pattern.hasMatch(p.url.basename(name)));

SpotifyHistory parseSpotifyHistory(SocialArchive archive) {
  // The files of an export overlap at times, and name some plays twice.
  final plays = <String, SpotifyPlay>{};
  var (short, unnamed) = (0, 0);
  for (final file in spotifyHistoryFiles(archive)) {
    final rows = archive.readJson(file);
    if (rows is! List) throw FormatException('no list of plays', file);
    for (final row in rows) {
      if (row case {'ms_played': final int played}
          when played < shortestListen.inMilliseconds) {
        short++;
      } else if (_play(row) case final play?) {
        plays[play.key] = play;
      } else {
        unnamed++;
      }
    }
  }
  return (
    plays: plays.values.toList()..sort((a, b) => a.from.compareTo(b.from)),
    short: short,
    unnamed: unnamed,
  );
}

/// Null where [row] lacks what a listen needs. It also holds the address,
/// device and country of each play, which are not read.
SpotifyPlay? _play(Object? row) {
  if (row is! Map<String, Object?>) return null;
  final ended = DateTime.tryParse(_text(row['ts']) ?? '')?.toLocal();
  final played = row['ms_played'];
  final data = _dataOf(row);
  if (ended == null || played is! int || data == null) return null;
  return SpotifyPlay(
    from: ended.subtract(Duration(milliseconds: played)),
    to: ended,
    data: data,
  );
}

ListenData? _dataOf(Map<String, Object?> row) {
  final track = _text(row['master_metadata_track_name']);
  final trackUri = _text(row['spotify_track_uri']);
  if (track != null && trackUri != null) {
    return ListenData(
      title: track,
      uri: trackUri,
      artist: _text(row['master_metadata_album_artist_name']),
      album: _text(row['master_metadata_album_album_name']),
    );
  }
  final episode = _text(row['episode_name']);
  final episodeUri = _text(row['spotify_episode_uri']);
  if (episode != null && episodeUri != null) {
    return ListenData(
      title: episode,
      uri: episodeUri,
      artist: _text(row['episode_show_name']),
    );
  }
  return null;
}

String? _text(Object? value) {
  final text = value is String ? value.trim() : '';
  return text.isEmpty ? null : text;
}
