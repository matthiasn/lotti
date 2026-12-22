import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/transcript_correction.dart';

import 'test_data.dart';

/// What was said in [correctedRecording].
const correctedRecordingWords = 'Vanja wants Opus 5.6 for the review bot.';

const _name = TranscriptCorrection(
  id: 'name',
  heard: 'Vanja',
  term: 'Wanja',
  offsets: [0],
);

const _version = TranscriptCorrection(
  id: 'version',
  heard: 'Opus 5.6',
  term: 'Opus 4.5',
  offsets: [12],
);

/// A recording with two corrections waiting for the user, and with
/// [summaryAwaitsReview] a summary waiting for them.
JournalAudio correctedRecording({
  String id = 'audio-1',
  bool summaryAwaitsReview = true,
  List<TranscriptCorrection> corrections = const [_name, _version],
}) => testAudioEntry.copyWith(
  meta: testAudioEntry.meta.copyWith(id: id),
  entryText: const EntryText(
    plainText: correctedRecordingWords,
    markdown: correctedRecordingWords,
  ),
  data: testAudioEntry.data.copyWith(
    transcripts: [
      AudioTranscript(
        created: DateTime(2026, 3),
        library: 'whisper',
        model: 'whisper-large-v3',
        detectedLanguage: '-',
        transcript: correctedRecordingWords,
        corrections: corrections,
        summaryAwaitsReview: summaryAwaitsReview ? true : null,
      ),
    ],
  ),
);
