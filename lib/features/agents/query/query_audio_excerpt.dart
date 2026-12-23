import 'dart:math' as math;

import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/audio_transcript_timing.dart';
import 'package:lotti/utils/spoken_passage.dart';

/// A range of the original recording, including a little listening context.
/// Long quotations retain their full duration rather than being cut mid-proof.
class QueryAudioExcerpt {
  const new({required this.start, required this.end});

  final Duration start;
  final Duration end;
}

/// Locates the saved words without asking an LLM to invent a time offset.
/// Case, punctuation, whitespace and generated speaker labels may differ;
/// substituted, missing or repeated wording fails closed. Every timestamp
/// comes from a provider segment bound to this source's text fingerprint.
QueryAudioExcerpt? queryAudioExcerpt({
  required QueryEvidence evidence,
  required AudioTranscriptTiming timing,
  required Duration duration,
}) {
  if (!evidence.hasValidPassage ||
      evidence.kind != QuerySourceKind.recording ||
      evidence.fingerprint != timing.sourceFingerprint ||
      duration < Duration.zero ||
      timing.segments.isEmpty ||
      timing.segments.length > 30000) {
    return null;
  }
  // Imported recordings may lack duration metadata. Timed speech provides a
  // conservative end boundary; never pad beyond it when duration is unknown.
  final recordingEnd = duration == Duration.zero
      ? timing.segments.last.endMilliseconds
      : duration.inMilliseconds;
  final words = <String>[];
  final owners = <int>[];
  var previousStart = -1;
  var previousEnd = -1;
  var characters = 0;
  for (final (index, segment) in timing.segments.indexed) {
    final start = segment.startMilliseconds;
    final end = segment.endMilliseconds;
    characters += segment.text.length;
    if (start < 0 ||
        end <= start ||
        start < previousStart ||
        end < previousEnd ||
        end > recordingEnd ||
        characters > 2000000) {
      return null;
    }
    final segmentWords = spokenWords(segment.text);
    if (segmentWords.isEmpty) return null;
    words.addAll(segmentWords);
    owners.addAll(List.filled(segmentWords.length, index));
    previousStart = start;
    previousEnd = end;
  }
  final quote = spokenWords(evidence.quote);
  final (first: found, :second) = findSpokenWords(words, quote);
  if (found == null || second != null) return null;
  final first = timing.segments[owners[found]].startMilliseconds;
  final last =
      timing.segments[owners[found + quote.length - 1]].endMilliseconds;
  final padding = math.max(5000, (60000 - (last - first)) ~/ 2);
  final start = math.max(0, first - padding);
  final end = math.min(recordingEnd, last + padding);
  return QueryAudioExcerpt(
    start: Duration(milliseconds: start),
    end: Duration(milliseconds: end),
  );
}
