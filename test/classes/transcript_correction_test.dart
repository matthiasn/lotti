import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/transcript_correction.dart';

import '../helpers/transcript_corrections.dart';

TranscriptCorrection _correction(
  String heard,
  String term,
  List<int> offsets, {
  TranscriptCorrectionStatus status = TranscriptCorrectionStatus.pending,
}) => TranscriptCorrection(
  id: '$heard@${offsets.first}',
  heard: heard,
  term: term,
  offsets: offsets,
  status: status,
);

void main() {
  const said = 'Vanja tried Opus 5.6 and Vanja liked it.';
  final name = _correction('Vanja', 'Wanja', [0, 25]);
  final model = _correction('Opus 5.6', 'Opus 4.5', [12]);

  group('withAcceptedCorrections', () {
    test('ignores what is pending or rejected', () {
      expect(
        withAcceptedCorrections(said, [
          name,
          model.copyWith(status: TranscriptCorrectionStatus.rejected),
        ]),
        said,
      );
    });

    test('places each accepted one by the words as heard', () {
      expect(
        acceptingAll(said, [model, name]),
        'Wanja tried Opus 4.5 and Wanja liked it.',
      );
    });
  });

  group('textWithCorrection', () {
    String? accept(
      String text,
      TranscriptCorrection correction,
      List<TranscriptCorrection> all,
    ) => textWithCorrection(
      text,
      transcript: said,
      corrections: all,
      correction: correction,
    );

    test('changes only the correction that was accepted', () {
      expect(
        accept(said, name, [name, model]),
        'Wanja tried Opus 5.6 and Wanja liked it.',
      );
    });

    test('builds on the ones accepted before, whatever the order', () {
      final accepted = name.copyWith(
        status: TranscriptCorrectionStatus.accepted,
      );

      expect(
        accept('Wanja tried Opus 5.6 and Wanja liked it.', model, [
          accepted,
          model,
        ]),
        'Wanja tried Opus 4.5 and Wanja liked it.',
      );
    });

    test('finds the words in a text the user added to', () {
      expect(
        accept('Before.\n\n$said\n\nAfter.', model, [name, model]),
        'Before.\n\nVanja tried Opus 4.5 and Vanja liked it.\n\nAfter.',
      );
    });

    test('finds the words in a text the user reworded around them', () {
      expect(
        accept('We tried Opus 5.6 today.', model, [name, model]),
        'We tried Opus 4.5 today.',
      );
    });

    test('leaves a text alone that no longer has the words', () {
      expect(accept('We tried it today.', model, [name, model]), isNull);
      expect(accept('We tried Opus 5.60 today.', model, [model]), isNull);
    });

    test('leaves a reworded text alone when only some of the repeats were '
        'proposed', () {
      final first = _correction('Vanja', 'Wanja', [0]);

      expect(accept('Vanja and Vanja.', first, [first]), isNull);
      expect(accept('Vanja and Vanja.', name, [name]), 'Wanja and Wanja.');
    });
  });

  group('mergeCorrections', () {
    test('keeps the proposal already there for the same words', () {
      final rejected = model.copyWith(
        status: TranscriptCorrectionStatus.rejected,
      );

      expect(
        mergeCorrections(
          [rejected],
          [
            _correction('5.6', '4.5', [17]),
            name,
          ],
        ),
        [rejected, name],
      );
    });

    test('keeps the occurrences nobody asked about yet', () {
      final first = _correction('Vanja', 'Wanja', [0]);

      expect(mergeCorrections([first], [name]).last.offsets, [25]);
    });
  });

  group('storage', () {
    AudioTranscript transcript(List<TranscriptCorrection>? corrections) =>
        AudioTranscript(
          created: DateTime(2026),
          library: 'lib',
          model: 'model',
          detectedLanguage: '-',
          transcript: said,
          corrections: corrections,
          summaryAwaitsReview: corrections == null ? null : true,
        );

    test('every status, and the waiting summary, survive a save', () {
      final saved = transcript([
        name,
        model.copyWith(
          status: TranscriptCorrectionStatus.rejected,
          decidedAt: DateTime(2026, 3),
        ),
        _correction(
          'liked',
          'loved',
          [31],
          status: TranscriptCorrectionStatus.accepted,
        ),
      ]);

      final restored = AudioTranscript.fromJson(
        jsonDecode(jsonEncode(saved)) as Map<String, dynamic>,
      );

      expect(restored, saved);
    });

    test('a transcript without corrections stores nothing new', () {
      final json = transcript(null).toJson();

      expect(json, isNot(contains('corrections')));
      expect(json, isNot(contains('summaryAwaitsReview')));
    });

    test('a status from a newer build waits for the user', () {
      final json = name.toJson()..['status'] = 'deferred';

      expect(TranscriptCorrection.fromJson(json).isPending, isTrue);
    });
  });

  test('a recording asks about its newest transcript only', () {
    AudioTranscript at(DateTime created, List<TranscriptCorrection> asked) =>
        AudioTranscript(
          created: created,
          library: 'lib',
          model: 'model',
          detectedLanguage: '-',
          transcript: said,
          corrections: asked,
        );
    final audio = JournalAudio(
      meta: Metadata(
        id: 'audio-1',
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        dateFrom: DateTime(2026),
        dateTo: DateTime(2026),
      ),
      data: AudioData(
        dateFrom: DateTime(2026),
        dateTo: DateTime(2026),
        audioFile: 'a.m4a',
        audioDirectory: '/',
        duration: const Duration(seconds: 5),
        transcripts: [
          at(DateTime(2026, 2), [
            name.copyWith(status: TranscriptCorrectionStatus.rejected),
            model,
          ]),
          at(DateTime(2026), [name]),
        ],
      ),
    );

    expect(audio.newestTranscript?.created, DateTime(2026, 2));
    expect(audio.pendingCorrections, [model]);
  });
}
