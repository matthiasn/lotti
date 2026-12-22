import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/transcript_correction.dart';
import 'package:lotti/features/ai/services/transcript_correction_service.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/skill_trigger_providers.dart';
import 'package:lotti/features/speech_dictionary/repository/speech_dictionary_repository.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/transcript_corrections.dart';

void main() {
  late MockJournalDb db;
  late MockJournalRepository journal;
  late MockSpeechDictionaryRepository dictionary;
  late MockDomainLogger logger;
  late ProviderContainer container;
  late List<String> summaries;
  Error? summaryError;

  /// The recording as it is stored: every write goes through JSON, as the
  /// database's does, so a decision only counts if it survives a restore.
  JournalAudio? stored;

  final decidedAt = DateTime(2026, 3, 1, 9);

  setUpAll(registerAllFallbackValues);

  setUp(() {
    db = MockJournalDb();
    journal = MockJournalRepository();
    dictionary = MockSpeechDictionaryRepository();
    logger = MockDomainLogger();
    summaries = [];
    summaryError = null;
    stored = correctedRecording();
    when(
      () => db.journalEntityById(any()),
    ).thenAnswer((_) async => stored);
    when(
      () => journal.updateJournalEntity(
        any(),
        onlyIfUnchanged: any(named: 'onlyIfUnchanged'),
      ),
    ).thenAnswer((invocation) async {
      stored = JournalEntity.fromJson(
        jsonDecode(jsonEncode(invocation.positionalArguments.first))
            as Map<String, dynamic>,
      ) as JournalAudio;
      return true;
    });
    when(() => dictionary.learnMisheardForms(any())).thenAnswer((_) async => 1);
    when(() => dictionary.forgetMisheardForm(any())).thenAnswer((_) async {});
    container = ProviderContainer(
      overrides: [
        journalDbProvider.overrideWithValue(db),
        journalRepositoryProvider.overrideWithValue(journal),
        speechDictionaryRepositoryProvider.overrideWithValue(dictionary),
        domainLoggerProvider.overrideWithValue(logger),
        triggerSkillProvider.overrideWith((ref, params) async {
          expect(params.skillId, skillAudioSummaryId);
          // Started on the decided recording, never ahead of the write.
          expect(stored!.pendingCorrections, isEmpty);
          summaries.add(params.entityId);
          if (summaryError case final error?) throw error;
        }),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<TranscriptCorrectionOutcome> decide(
    String correctionId, {
    required bool accept,
  }) => withClock(
    Clock.fixed(decidedAt),
    () => container
        .read(transcriptCorrectionServiceProvider)
        .decide(
          audioId: stored?.id ?? 'gone',
          correctionId: correctionId,
          accept: accept,
        ),
  );

  Map<String, TranscriptCorrectionStatus> statuses() => {
    for (final correction in stored!.newestTranscript!.corrections!)
      correction.id: correction.status,
  };

  test('accepting applies that correction and no other', () async {
    final outcome = await decide('version', accept: true);

    expect(outcome, TranscriptCorrectionOutcome.saved);
    expect(
      stored!.entryText?.plainText,
      'Vanja wants Opus 4.5 for the review bot.',
    );
    expect(stored!.entryText?.markdown, stored!.entryText?.plainText);
    expect(statuses(), {
      'name': TranscriptCorrectionStatus.pending,
      'version': TranscriptCorrectionStatus.accepted,
    });
    expect(
      stored!.newestTranscript!.corrections!.last.decidedAt,
      decidedAt,
    );
    // What was heard stays on record.
    expect(stored!.newestTranscript!.transcript, correctedRecordingWords);
    verify(
      () => dictionary.learnMisheardForms([(from: 'Opus 5.6', to: 'Opus 4.5')]),
    ).called(1);
    // Another correction still waits, and so does the summary.
    expect(summaries, isEmpty);
    expect(stored!.newestTranscript!.summaryAwaitsReview, isTrue);
  });

  test('rejecting leaves the text alone and unlearns the pair', () async {
    final before = stored!.entryText;

    final outcome = await decide('version', accept: false);

    expect(outcome, TranscriptCorrectionOutcome.saved);
    expect(stored!.entryText, before);
    expect(statuses(), {
      'name': TranscriptCorrectionStatus.pending,
      'version': TranscriptCorrectionStatus.rejected,
    });
    verify(
      () => dictionary.forgetMisheardForm((from: 'Opus 5.6', to: 'Opus 4.5')),
    ).called(1);
    verifyNever(() => dictionary.learnMisheardForms(any()));
  });

  for (final acceptFirst in [true, false]) {
    test(
      'the last of several decisions starts the waiting summary, once — '
      '${acceptFirst ? 'accept, then reject' : 'reject, then accept'}',
      () async {
        await decide('version', accept: !acceptFirst);
        final outcome = await decide('name', accept: acceptFirst);

        expect(outcome, TranscriptCorrectionOutcome.resumedSummary);
        expect(summaries, [stored!.id]);
        expect(stored!.newestTranscript!.summaryAwaitsReview, isNull);
        expect(
          stored!.entryText?.plainText,
          acceptFirst
              ? 'Wanja wants Opus 5.6 for the review bot.'
              : 'Vanja wants Opus 4.5 for the review bot.',
        );
      },
    );
  }

  test('a summary that cannot start costs only itself: the decision '
      'stands, and the failure is logged', () async {
    summaryError = StateError('no profile');
    await decide('version', accept: false);

    expect(
      await decide('name', accept: false),
      TranscriptCorrectionOutcome.resumedSummary,
    );
    await pumpEventQueue();

    expect(stored!.pendingCorrections, isEmpty);
    verify(
      () => logger.error(
        LogDomain.ai,
        any<Object>(),
        stackTrace: any(named: 'stackTrace', that: isNotNull),
        subDomain: 'transcriptCorrection.resumeSummary',
      ),
    ).called(1);
  });

  test('starts no summary for a recording none was waiting on', () async {
    stored = correctedRecording(summaryAwaitsReview: false);

    await decide('version', accept: false);

    expect(
      await decide('name', accept: false),
      TranscriptCorrectionOutcome.settled,
    );
    expect(summaries, isEmpty);
  });

  test('an earlier transcript in the history is left as it is', () async {
    final earlier = AudioTranscript(
      created: DateTime(2026, 2),
      library: 'whisper',
      model: 'whisper-1',
      detectedLanguage: '-',
      transcript: 'An earlier take on it.',
    );
    stored = stored!.copyWith(
      data: stored!.data.copyWith(
        transcripts: [earlier, ...stored!.data.transcripts!],
      ),
    );

    await decide('version', accept: true);

    expect(stored!.data.transcripts, hasLength(2));
    expect(stored!.data.transcripts!.first, earlier);
    expect(statuses()['version'], TranscriptCorrectionStatus.accepted);
  });

  test('a decision is made once: a second answer changes nothing', () async {
    await decide('version', accept: false);

    expect(
      await decide('version', accept: true),
      TranscriptCorrectionOutcome.notSaved,
    );
    expect(stored!.entryText?.plainText, correctedRecordingWords);
  });

  test('accepting after the words were edited away keeps the edit', () async {
    const edited = EntryText(plainText: 'My own words.', quill: '[]');
    stored = stored!.copyWith(entryText: edited);

    await decide('version', accept: true);

    expect(stored!.entryText, edited);
    expect(statuses()['version'], TranscriptCorrectionStatus.accepted);
  });

  test('an accepted correction is rebuilt into the editor document', () async {
    stored = stored!.copyWith(
      entryText: const EntryText(
        plainText: 'Later: Opus 5.6 it is.\n',
        markdown: 'Later: **Opus 5.6** it is.\n',
        quill: r'[{"insert":"Later: Opus 5.6 it is.\n"}]',
      ),
    );

    await decide('version', accept: true);

    expect(
      stored!.entryText,
      const EntryText(
        plainText: 'Later: Opus 4.5 it is.\n',
        markdown: 'Later: **Opus 4.5** it is.\n',
      ),
    );
  });

  test('a write refused for a newer version is built again on it', () async {
    var writes = 0;
    when(
      () => journal.updateJournalEntity(any(), onlyIfUnchanged: true),
    ).thenAnswer((invocation) async {
      if (++writes == 1) {
        // An edit lands in between.
        stored = stored!.copyWith(
          entryText: const EntryText(plainText: 'So: Opus 5.6, please.'),
        );
        return false;
      }
      stored = invocation.positionalArguments.first as JournalAudio;
      return true;
    });

    await decide('version', accept: true);

    expect(stored!.entryText?.plainText, 'So: Opus 4.5, please.');
  });

  test('a write that never lands decides nothing', () async {
    when(
      () => journal.updateJournalEntity(any(), onlyIfUnchanged: true),
    ).thenAnswer((_) async => false);

    expect(
      await decide('version', accept: true),
      TranscriptCorrectionOutcome.notSaved,
    );
    verify(
      () => journal.updateJournalEntity(any(), onlyIfUnchanged: true),
    ).called(3);
    verifyNever(() => dictionary.learnMisheardForms(any()));
  });

  test('a recording that is gone decides nothing', () async {
    stored = null;

    expect(
      await decide('version', accept: true),
      TranscriptCorrectionOutcome.notSaved,
    );
  });

  test('a dictionary that cannot be written costs only the lesson', () async {
    when(
      () => dictionary.forgetMisheardForm(any()),
    ).thenThrow(StateError('dictionary closed'));

    expect(
      await decide('version', accept: false),
      TranscriptCorrectionOutcome.saved,
    );
    expect(statuses()['version'], TranscriptCorrectionStatus.rejected);
    verify(
      () => logger.error(
        LogDomain.ai,
        any<Object>(that: isA<StateError>()),
        stackTrace: any(named: 'stackTrace', that: isNotNull),
        subDomain: 'transcriptCorrection.teachDictionary',
      ),
    ).called(1);
  });
}
