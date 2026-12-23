import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/journal_entities.dart';

void main() {
  final plain = AudioData(
    dateFrom: DateTime(2026, 12, 19),
    dateTo: DateTime(2026, 12, 19),
    audioFile: 'a.m4a',
    audioDirectory: '/audio/',
    duration: const Duration(seconds: 9),
  );
  Map<String, dynamic> stored(AudioData data) =>
      jsonDecode(jsonEncode(data)) as Map<String, dynamic>;

  test('a recording without one is stored as it was before there were any', () {
    expect(stored(plain), isNot(contains('highlight')));
    expect(AudioData.fromJson(stored(plain)), plain);
  });

  test('a best moment, and the wish for none, survive being stored', () {
    for (final highlight in const [
      AudioHighlight(
        source: AudioHighlightSource.agent,
        quote: 'Nobody wanted to leave.',
        startMilliseconds: 2100,
        endMilliseconds: 7000,
      ),
      AudioHighlight(source: AudioHighlightSource.user),
    ]) {
      final data = plain.copyWith(highlight: highlight);
      expect(AudioData.fromJson(stored(data)), data);
    }
  });
}
