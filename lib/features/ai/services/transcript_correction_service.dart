import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/transcript_correction.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/skill_trigger_providers.dart';
import 'package:lotti/features/speech_dictionary/repository/speech_dictionary_repository.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';

/// What a decision left behind.
enum TranscriptCorrectionOutcome {
  /// Not stored: the recording is gone, the correction was already decided,
  /// or the write did not land.
  notSaved,

  /// Stored; other corrections of the recording still wait.
  saved,

  /// Stored, and it was the last one, with a summary waiting on it: that
  /// summary is being written now.
  resumedSummary,

  /// Stored, and it was the last one; no summary was waiting.
  settled,
}

/// Records what the user decided about a proposed transcript correction, and
/// is the only place one is ever applied to a recording.
class TranscriptCorrectionService {
  const new(this._ref);

  final Ref _ref;

  static const _attempts = 3;

  /// Accepts or rejects correction [correctionId] of recording [audioId].
  ///
  /// Accepting puts the term into the recording's text; rejecting leaves the
  /// text alone. Either is stored in one write with the decision, applied
  /// only to the version it was built on, so an edit made meanwhile is kept.
  Future<TranscriptCorrectionOutcome> decide({
    required String audioId,
    required String correctionId,
    required bool accept,
  }) async {
    for (var attempt = 0; attempt < _attempts; attempt++) {
      final audio = await _ref
          .read(journalDbProvider)
          .journalEntityById(audioId);
      if (audio is! JournalAudio) break;
      final correction = audio.pendingCorrections
          .where((pending) => pending.id == correctionId)
          .firstOrNull;
      if (correction == null) break;
      final decided = _decided(audio, correction, accept: accept);
      if (!await _ref
          .read(journalRepositoryProvider)
          .updateJournalEntity(decided, onlyIfUnchanged: true)) {
        continue;
      }
      await teachDictionary(correction, accepted: accept);
      if (decided.pendingCorrections.isNotEmpty) {
        return TranscriptCorrectionOutcome.saved;
      }
      if (!(audio.newestTranscript?.summaryAwaitsReview ?? false)) {
        return TranscriptCorrectionOutcome.settled;
      }
      _resumeSummary(audioId);
      return TranscriptCorrectionOutcome.resumedSummary;
    }
    return TranscriptCorrectionOutcome.notSaved;
  }

  /// Starts the summary that waited, without holding the decision up for it:
  /// it reports through the recording's own AI status, and one that fails is
  /// offered again as a missing summary.
  void _resumeSummary(String audioId) => _ref
      .read(
        triggerSkillProvider((
          entityId: audioId,
          skillId: skillAudioSummaryId,
          linkedTaskId: null,
          referenceImages: null,
          overrideModelId: null,
          geminiThinkingMode: null,
        )).future,
      )
      .then<void>(
        (_) {},
        onError: (Object error, StackTrace stackTrace) => _ref
            .read(domainLoggerProvider)
            .error(
              LogDomain.ai,
              error,
              stackTrace: stackTrace,
              subDomain: 'transcriptCorrection.resumeSummary',
            ),
      )
      .ignore();

  /// Keeps the speech dictionary in step with a decision: an accepted pair is
  /// a known mishearing, a rejected one is not, whoever learned it before.
  /// A failure is logged; the decision stands without it.
  Future<void> teachDictionary(
    TranscriptCorrection correction, {
    required bool accepted,
  }) async {
    try {
      final dictionary = _ref.read(speechDictionaryRepositoryProvider);
      final pair = (from: correction.heard, to: correction.term);
      if (accepted) {
        await dictionary.learnMisheardForms([pair]);
      } else {
        await dictionary.forgetMisheardForm(pair);
      }
    } catch (error, stackTrace) {
      _ref
          .read(domainLoggerProvider)
          .error(
            LogDomain.ai,
            error,
            stackTrace: stackTrace,
            subDomain: 'transcriptCorrection.teachDictionary',
          );
    }
  }

  JournalAudio _decided(
    JournalAudio audio,
    TranscriptCorrection correction, {
    required bool accept,
  }) {
    final transcript = audio.newestTranscript!;
    final corrections = transcript.corrections!;
    final settles = corrections.every(
      (other) => !other.isPending || other.id == correction.id,
    );
    return audio.copyWith(
      entryText: accept
          ? _accepted(audio.entryText, transcript, correction)
          : audio.entryText,
      data: audio.data.copyWith(
        transcripts: [
          for (final existing in audio.data.transcripts!)
            if (identical(existing, transcript))
              transcript.copyWith(
                corrections: [
                  for (final other in corrections)
                    if (other.id == correction.id)
                      correction.copyWith(
                        status: accept
                            ? TranscriptCorrectionStatus.accepted
                            : TranscriptCorrectionStatus.rejected,
                        decidedAt: clock.now(),
                      )
                    else
                      other,
                ],
                summaryAwaitsReview: settles
                    ? null
                    : transcript.summaryAwaitsReview,
              )
            else
              existing,
        ],
      ),
    );
  }

  /// [text] with [correction] in it, or [text] itself when an edit left it
  /// no certain place. The editor rebuilds its document from the Markdown.
  EntryText? _accepted(
    EntryText? text,
    AudioTranscript transcript,
    TranscriptCorrection correction,
  ) {
    String? correct(String? source) => source == null
        ? null
        : textWithCorrection(
            source,
            transcript: transcript.transcript,
            corrections: transcript.corrections!,
            correction: correction,
          );
    final plainText = correct(text?.plainText);
    if (text == null || plainText == null) return text;
    return text.copyWith(
      plainText: plainText,
      markdown: correct(text.markdown) ?? plainText,
      quill: null,
    );
  }
}

final transcriptCorrectionServiceProvider =
    Provider<TranscriptCorrectionService>(
      TranscriptCorrectionService.new,
      name: 'transcriptCorrectionServiceProvider',
    );
