import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/audio_transcript_timing.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/utils/spoken_passage.dart';

const _choir =
    'Choir went late again. We finally got the third verse, and nobody '
    'wanted to leave the hall! I should go to bed earlier though.';

AudioTimedSegment _segment(String text, int start, int end) =>
    AudioTimedSegment(
      text: text,
      startMilliseconds: start,
      endMilliseconds: end,
    );

final List<AudioTimedSegment> _segments = [
  _segment('Choir went late again.', 0, 2000),
  _segment('We finally got the third verse,', 2100, 4000),
  _segment('and nobody wanted to leave the hall!', 4000, 7000),
  _segment('I should go to bed earlier though.', 7500, 9000),
];

JournalAudio _recording(
  String text, {
  Map<String, AudioTranscriptTiming> timings = const {},
  List<String> transcripts = const [],
}) {
  final at = DateTime(2026, 12, 19, 21);
  return JournalAudio(
    meta: Metadata(
      id: 'choir',
      createdAt: at,
      updatedAt: at,
      dateFrom: at,
      dateTo: at,
    ),
    entryText: EntryText(plainText: text),
    data: AudioData(
      dateFrom: at,
      dateTo: at,
      audioFile: 'a.m4a',
      audioDirectory: '/audio/',
      duration: const Duration(seconds: 9),
      transcriptTimings: timings,
      transcripts: [
        for (final (index, transcript) in transcripts.indexed)
          AudioTranscript(
            created: at.add(Duration(days: index)),
            library: 'library',
            model: 'model',
            detectedLanguage: '-',
            transcript: transcript,
          ),
      ],
    ),
  );
}

void main() {
  group('verbatimPassage', () {
    test('answers the words as the text has them, whatever the model did to '
        'case and marks', () {
      expect(
        verbatimPassage(
          _choir,
          '“we finally got the third verse and nobody wanted to leave the '
          'hall”',
        ),
        'We finally got the third verse, and nobody wanted to leave the hall!',
      );
    });

    test('answers nothing for words that were never said', () {
      expect(verbatimPassage(_choir, 'We nailed the third verse'), isNull);
      expect(verbatimPassage(_choir, '…'), isNull);
      expect(verbatimPassage('', 'Choir'), isNull);
    });

    test('does not take a part of a word for the word', () {
      expect(verbatimPassage('A chorister sang.', 'chor'), isNull);
    });

    test('reads past the labels a transcriber puts before speakers', () {
      expect(
        verbatimPassage(
          '[Speaker 1] It was late.\n[Speaker 2] Nobody left.',
          'It was late. Nobody left.',
        ),
        'It was late. Nobody left.',
      );
    });

    test('takes no account of gaps between the words, so whatever is offered '
        'can be chosen', () {
      // The first time it is said it runs over a gap longer than a moment.
      final text = 'We${' ' * spokenHighlightMaxChars}won.\nWe won.';
      expect(spokenSentences(text), ['We won.', 'We won.']);
      expect(verbatimPassage(text, 'We won.'), 'We won.');
    });
  });

  group('timedPassage', () {
    test('runs from the segment it starts in to the one it ends in', () {
      expect(
        timedPassage(
          _segments,
          'We finally got the third verse, and nobody wanted to leave the '
          'hall!',
        ),
        (start: 2100, end: 7000),
      );
    });

    test('is null for words said twice, which could be either', () {
      final twice = [
        _segment('It works.', 0, 1000),
        _segment('No, wait. It works.', 5000, 7000),
      ];
      expect(timedPassage(twice, 'It works.'), isNull);
      expect(timedPassage(twice, 'No, wait.'), (start: 5000, end: 7000));
    });

    test('is null for words the segments do not have', () {
      expect(timedPassage(_segments, 'third chorus'), isNull);
      expect(timedPassage(const [], 'verse'), isNull);
    });
  });

  test('findSpokenWords finds a phrase that starts inside a failed match', () {
    final words = 'a b a b a c a b a c'.split(' ');
    expect(findSpokenWords(words, 'a b a c'.split(' ')), (
      first: 2,
      second: 6,
    ));
  });

  group('spokenHighlight', () {
    Map<String, AudioTranscriptTiming> timings() => spokenTimings(
      text: _choir,
      audioBytes: const [1, 2, 3],
      providerId: 'provider',
      model: 'model',
      segments: _segments,
      createdAt: DateTime(2026, 12, 19, 22),
    );

    test('has its place in the recording when the transcriber gave times', () {
      expect(
        spokenHighlight(
          _recording(_choir, timings: timings()),
          quote: 'I should go to bed earlier though.',
          source: AudioHighlightSource.user,
        ),
        const AudioHighlight(
          source: AudioHighlightSource.user,
          quote: 'I should go to bed earlier though.',
          startMilliseconds: 7500,
          endMilliseconds: 9000,
        ),
      );
    });

    test('is a quote without times when there are none', () {
      expect(
        spokenHighlight(
          _recording(_choir),
          quote: 'Choir went late again.',
          source: AudioHighlightSource.agent,
        ),
        const AudioHighlight(
          source: AudioHighlightSource.agent,
          quote: 'Choir went late again.',
        ),
      );
    });

    test('has no times when the text it is in says it twice, though an older '
        'transcript heard it once', () {
      Map<String, AudioTranscriptTiming> heard(
        String text,
        DateTime at,
      ) => spokenTimings(
        text: text,
        audioBytes: const [1, 2, 3],
        providerId: 'provider',
        model: 'model',
        segments: [
          for (final (index, sentence) in spokenSentences(text).indexed)
            AudioTimedSegment(
              text: sentence,
              startMilliseconds: index * 1000,
              endMilliseconds: index * 1000 + 900,
            ),
        ],
        createdAt: at,
      );
      const once = 'It works. Soup next.';
      const twice = 'It works. Soup next. It works.';
      final timedOnce = heard(once, DateTime(2026, 12, 18));
      final timedTwice = heard(twice, DateTime(2026, 12, 19));
      int? startIn(
        String text,
        List<String> transcripts,
        Map<String, AudioTranscriptTiming> timings,
      ) => spokenHighlight(
        _recording(text, timings: timings, transcripts: transcripts),
        quote: 'It works.',
        source: AudioHighlightSource.user,
      )!.startMilliseconds;

      final both = {...timedOnce, ...timedTwice};
      expect(startIn(twice, [once, twice], both), isNull);
      expect(startIn(once, [once, twice], both), 0);
      // Edited by hand: the newest transcript is the one that was edited.
      expect(startIn('It works! Soup came.', [once, twice], both), isNull);
      expect(startIn('It works! Soup came.', [once], timedOnce), 0);
      // The newest transcript came without times.
      expect(startIn(twice, [once, twice], timedOnce), isNull);
    });

    test('is nothing for a retelling, or for words nobody said', () {
      final long = List.filled(60, 'waddle').join(' ');
      expect(long.length, greaterThan(spokenHighlightMaxChars));
      for (final (text, quote) in [(long, long), (_choir, 'So proud of us.')]) {
        expect(
          spokenHighlight(
            _recording(text),
            quote: quote,
            source: AudioHighlightSource.agent,
          ),
          isNull,
        );
      }
    });

    test('timings are kept by the text they belong to', () {
      final kept = timings().entries.single;
      final fingerprint = sha256.convert(utf8.encode(_choir)).toString();
      expect(kept.key, fingerprint);
      expect(kept.value.sourceFingerprint, fingerprint);
      expect(kept.value.audioSha256, sha256.convert([1, 2, 3]).toString());
      expect(kept.value.segments, _segments);
    });
  });

  test('spokenSentences are the ones short enough to choose', () {
    expect(spokenSentences(_choir), [
      'Choir went late again.',
      'We finally got the third verse, and nobody wanted to leave the hall!',
      'I should go to bed earlier though.',
    ]);
    expect(
      spokenSentences(
        '[Speaker 1] Hm…\n\n${List.filled(60, 'waddle').join(' ')}. Done',
      ),
      ['Hm…', 'Done'],
    );
  });
}
