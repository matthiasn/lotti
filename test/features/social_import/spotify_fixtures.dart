import 'dart:convert';

import 'package:lotti/classes/listen_data.dart';
import 'package:lotti/features/social_import/logic/spotify_history_parser.dart';

/// A row of Spotify's "Extended streaming history" of an invented penguin, with
/// what the real one has. The addresses are ones kept for documentation.
Map<String, Object?> spotifyRow({
  Object? ts = '2019-11-05T14:28:00Z',
  Object? played = 200000,
  String? track = 'Thin Ice',
  String? artist = 'The Emperors',
  String? album = 'Shelf Life',
  String? trackUri = 'spotify:track:4uLU6hMCjMI75M1A2tKUQC',
  String? episode,
  String? show,
  String? episodeUri,
}) => {
  'ts': ts,
  'username': 'pip-penguin',
  'platform': 'Android OS 9 API 28 (Penguin, Ice Phone)',
  'ms_played': played,
  'conn_country': 'AQ',
  'ip_addr_decrypted': '192.0.2.7',
  'user_agent_decrypted': 'unknown',
  'master_metadata_track_name': track,
  'master_metadata_album_artist_name': artist,
  'master_metadata_album_album_name': album,
  'spotify_track_uri': trackUri,
  'episode_name': episode,
  'episode_show_name': show,
  'spotify_episode_uri': episodeUri,
  'reason_start': 'trackdone',
  'reason_end': 'trackdone',
  'shuffle': false,
  'skipped': null,
  'offline': false,
  'offline_timestamp': 0,
  'incognito_mode': false,
};

Map<String, Object?> spotifyEpisodeRow({
  Object? ts = '2020-02-01T08:00:00Z',
}) => spotifyRow(
  ts: ts,
  played: 1800000,
  track: null,
  artist: null,
  album: null,
  trackUri: null,
  episode: 'Where the herring went',
  show: 'Deep Water',
  episodeUri: 'spotify:episode:512ojhOuo1ktJprKbVcKyQ',
);

const spotifyFolder = 'Spotify Extended Streaming History';

/// The files of an export with [rows], as Spotify packs them.
Map<String, Object> spotifyExport(List<Object?> rows) => {
  '$spotifyFolder/ReadMeFirst_ExtendedStreamingHistory.pdf': 'pdf',
  '$spotifyFolder/Streaming_History_Audio_2019-2020_0.json': jsonEncode(rows),
};

SpotifyPlay spotifyPlay(DateTime from, {String title = 'Thin Ice'}) =>
    SpotifyPlay(
      from: from,
      to: from.add(const Duration(minutes: 3)),
      data: ListenData(
        title: title,
        uri: 'spotify:track:${title.replaceAll(' ', '')}',
        artist: 'The Emperors',
      ),
    );

SpotifyHistory spotifyHistory(
  List<SpotifyPlay> plays, {
  int short = 0,
  int unnamed = 0,
}) => (plays: plays, short: short, unnamed: unnamed);
