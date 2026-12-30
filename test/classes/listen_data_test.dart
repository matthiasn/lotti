import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/listen_data.dart';

import 'listen_fixtures.dart';

void main() {
  test('is the same after it was stored', () {
    final listen = listenEntry(text: 'On the ferry');
    final stored = JournalEntity.fromJson(
      jsonDecode(jsonEncode(listen.toJson())) as Map<String, dynamic>,
    );
    expect(stored, listen);
  });

  test('a song and an episode each lead to their page', () {
    expect(iceSong.isEpisode, isFalse);
    expect(
      '${iceSong.webLink}',
      'https://open.spotify.com/track/4uLU6hMCjMI75M1A2tKUQC',
    );
    expect(fishEpisode.isEpisode, isTrue);
    expect(
      '${fishEpisode.webLink}',
      'https://open.spotify.com/episode/512ojhOuo1ktJprKbVcKyQ',
    );
  });

  test('nothing else becomes a link', () {
    for (final uri in [
      '',
      'spotify:track',
      'spotify:track:',
      'spotify:track:../../evil',
      'spotify:user:pip',
      'https://example.com',
    ]) {
      expect(
        ListenData(title: 'x', uri: uri).webLink,
        isNull,
        reason: uri,
      );
    }
  });

  test('says who and which album, as far as that is known', () {
    expect(iceSong.byline, 'The Emperors · Shelf Life');
    expect(fishEpisode.byline, 'Deep Water');
    expect(const ListenData(title: 'x', uri: '').byline, isNull);
  });
}
