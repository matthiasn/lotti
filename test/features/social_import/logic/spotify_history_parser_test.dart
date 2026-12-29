import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/listen_data.dart';
import 'package:lotti/features/social_import/logic/spotify_history_parser.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';

import '../social_export_fixtures.dart';
import '../spotify_fixtures.dart';

void main() {
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync('spotify_parser_'));
  tearDown(() => folder.deleteSync(recursive: true));

  SocialArchive open(Map<String, Object> files) {
    final archive = SocialArchive.open([writeZip(folder, 'my.zip', files)]);
    addTearDown(archive.close);
    return archive;
  }

  SpotifyHistory parse(List<Object?> rows) =>
      parseSpotifyHistory(open(spotifyExport(rows)));

  test('a play ends when the export says, and began as long before as it '
      'was played for', () {
    final play = parse([spotifyRow()]).plays.single;

    expect(play.to, DateTime.utc(2019, 11, 5, 14, 28).toLocal());
    expect(play.to.isUtc, isFalse);
    expect(play.to.difference(play.from), const Duration(seconds: 200));
    expect(play.data.title, 'Thin Ice');
    expect(play.data.artist, 'The Emperors');
    expect(play.data.album, 'Shelf Life');
    expect(play.data.uri, 'spotify:track:4uLU6hMCjMI75M1A2tKUQC');
  });

  test('takes nothing of who, where and on what device', () {
    final stored = jsonEncode(parse([spotifyRow()]).plays.single.data.toJson());
    for (final secret in ['192.0.2.7', 'pip-penguin', 'AQ', 'Ice Phone']) {
      expect(stored, isNot(contains(secret)));
    }
  });

  test('an episode has its show for an artist', () {
    final data = parse([spotifyEpisodeRow()]).plays.single.data;
    expect(data.title, 'Where the herring went');
    expect(data.artist, 'Deep Water');
    expect(data.album, isNull);
    expect(data.isEpisode, isTrue);
  });

  test('counts from 30 seconds on', () {
    final history = parse([
      spotifyRow(played: 29999),
      spotifyRow(ts: '2019-11-05T15:00:00Z', played: 30000),
    ]);
    expect(history.plays, hasLength(1));
    expect(history.short, 1);
    expect(history.unnamed, 0);
  });

  test('says how many it cannot use, and goes on', () {
    final history = parse([
      spotifyRow(track: null),
      spotifyRow(track: ' '),
      spotifyRow(trackUri: null),
      spotifyRow(ts: 'yesterday'),
      spotifyRow(ts: null),
      spotifyRow(played: null),
      'no play at all',
      spotifyRow(),
    ]);
    expect(history.plays, hasLength(1));
    expect(history.unnamed, 7);
  });

  test('has the first play first, and one that is in two files once', () {
    final archive = open({
      '$spotifyFolder/Streaming_History_Audio_2020_1.json': jsonEncode([
        spotifyEpisodeRow(),
        spotifyRow(),
      ]),
      '$spotifyFolder/Streaming_History_Audio_2019_0.json': jsonEncode([
        spotifyRow(),
        spotifyRow(ts: '2019-11-05T14:35:00Z'),
      ]),
    });
    final plays = parseSpotifyHistory(archive).plays;
    expect(plays.map((it) => it.to.toUtc().toIso8601String()), [
      '2019-11-05T14:28:00.000Z',
      '2019-11-05T14:35:00.000Z',
      '2020-02-01T08:00:00.000Z',
    ]);
  });

  test('knows the files of older exports, and the other package', () {
    final older = open({'MyData/endsong_0.json': '[]'});
    expect(spotifyHistoryFiles(older), ['MyData/endsong_0.json']);
    expect(isSpotifyAccountData(older), isFalse);
  });

  test('tells the account data from the history', () {
    final account = open({
      'Spotify Account Data/StreamingHistory_music_0.json': '[]',
    });
    expect(spotifyHistoryFiles(account), isEmpty);
    expect(isSpotifyAccountData(account), isTrue);
  });

  test('a file with no list in it is no history', () {
    expect(
      () => parseSpotifyHistory(
        open({'$spotifyFolder/Streaming_History_Audio_0.json': '{}'}),
      ),
      throwsFormatException,
    );
  });
}
