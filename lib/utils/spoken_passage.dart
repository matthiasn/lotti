import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/audio_transcript_timing.dart';
import 'package:lotti/classes/journal_entities.dart';

/// The longest passage that is still a moment, not a retelling.
const int spokenHighlightMaxChars = 280;

/// Asks a model that reads a recording for its best moment. Prompt text, so
/// English; what comes back is checked by [spokenHighlight].
const String bestMomentPrompt =
    'the one passage most worth hearing again in a year: one or two whole '
    'sentences about something good, moving or funny, copied word for word '
    'from the recording, at most $spokenHighlightMaxChars characters, '
    'without quotation marks around it. null when nothing stands out';

final RegExp _word = RegExp(r'[\p{L}\p{M}\p{N}]+', unicode: true);
final RegExp _speaker = RegExp(
  r'^[ \t]*\[Speaker \d+\][ \t]*',
  multiLine: true,
);

/// The words of [text] in lower case, without generated speaker labels.
List<String> spokenWords(String text) => [
  for (final match in _word.allMatches(text.replaceAll(_speaker, '')))
    match.group(0)!.toLowerCase(),
];

/// Where [phrase] occurs in [words]: its first and, when it occurs again, its
/// second index. Linear in the length of an hours-long transcript.
({int? first, int? second}) findSpokenWords(
  List<String> words,
  List<String> phrase,
) {
  if (phrase.isEmpty || phrase.length > words.length) {
    return (first: null, second: null);
  }
  final prefix = List.filled(phrase.length, 0);
  for (var i = 1, matched = 0; i < phrase.length; i++) {
    while (matched > 0 && phrase[i] != phrase[matched]) {
      matched = prefix[matched - 1];
    }
    if (phrase[i] == phrase[matched]) matched++;
    prefix[i] = matched;
  }
  int? first;
  for (var i = 0, matched = 0; i < words.length; i++) {
    while (matched > 0 && words[i] != phrase[matched]) {
      matched = prefix[matched - 1];
    }
    if (words[i] == phrase[matched]) matched++;
    if (matched == phrase.length) {
      final at = i - phrase.length + 1;
      if (first != null) return (first: first, second: at);
      first = at;
      matched = prefix[matched - 1];
    }
  }
  return (first: first, second: null);
}

/// The part of [text] that says [quote], word for word as [text] has it, on
/// one line and with the mark that ends its sentence. Null when [text] does not say it: a passage
/// is never put into anybody's mouth.
String? verbatimPassage(String text, String quote) {
  final spoken = text.replaceAll(_speaker, '');
  final matches = _word.allMatches(spoken).toList();
  final phrase = spokenWords(quote);
  final at = findSpokenWords([
    for (final match in matches) match.group(0)!.toLowerCase(),
  ], phrase).first;
  if (at == null) return null;
  final end = matches[at + phrase.length - 1].end;
  final stop = RegExp('[.!?…]+').matchAsPrefix(spoken, end);
  return _onOneLine(spoken.substring(matches[at].start, stop?.end ?? end));
}

String _onOneLine(String text) => text.trim().replaceAll(RegExp(r'\s+'), ' ');

/// Where [quote] is in a recording with the timed [segments], in
/// milliseconds. Null when they do not have it, or have it twice.
({int start, int end})? timedPassage(
  List<AudioTimedSegment> segments,
  String quote,
) {
  final words = <String>[];
  final owners = <int>[];
  for (final (index, segment) in segments.indexed) {
    final spoken = spokenWords(segment.text);
    words.addAll(spoken);
    owners.addAll(List.filled(spoken.length, index));
  }
  final phrase = spokenWords(quote);
  final (:first, :second) = findSpokenWords(words, phrase);
  if (first == null || second != null) return null;
  return (
    start: segments[owners[first]].startMilliseconds,
    end: segments[owners[first + phrase.length - 1]].endMilliseconds,
  );
}

String _fingerprint(String text) =>
    sha256.convert(utf8.encode(text)).toString();

/// [segments] as the timing of a recording whose stored text is [text], keyed
/// by that text in [AudioData.transcriptTimings].
Map<String, AudioTranscriptTiming> spokenTimings({
  required String text,
  required List<int> audioBytes,
  required String providerId,
  required String model,
  required List<AudioTimedSegment> segments,
  required DateTime createdAt,
}) {
  final fingerprint = _fingerprint(text);
  return {
    fingerprint: AudioTranscriptTiming(
      createdAt: createdAt,
      audioSha256: sha256.convert(audioBytes).toString(),
      sourceFingerprint: fingerprint,
      sourceVersion: 'entryText',
      providerId: providerId,
      model: model,
      segments: segments,
    ),
  };
}

/// [quote] as the best moment of [recording], with its times when the
/// recording's transcriber gave any. Null when the recording does not say it,
/// or it is too long for a moment.
AudioHighlight? spokenHighlight(
  JournalAudio recording, {
  required String quote,
  required AudioHighlightSource source,
}) {
  final text = recording.entryText?.plainText ?? '';
  final passage = verbatimPassage(text, quote);
  if (passage == null || passage.length > spokenHighlightMaxChars) return null;
  final timings = recording.data.transcriptTimings;
  // The times of the text as it stands, or of the newest transcript when that
  // text was edited by hand. Never of an older transcript, not even when the
  // newest has none: it may have heard a passage once that is said twice.
  final timing =
      timings[_fingerprint(text)] ??
      timings[_fingerprint(recording.newestTranscript?.transcript ?? '')];
  final at = timing == null ? null : timedPassage(timing.segments, passage);
  return AudioHighlight(
    source: source,
    quote: passage,
    startMilliseconds: at?.start,
    endMilliseconds: at?.end,
  );
}

/// The sentences of [text] that are short enough for a moment.
List<String> spokenSentences(String text) => [
  for (final match in RegExp(
    r'[^.!?…\n]+[.!?…]*',
  ).allMatches(text.replaceAll(_speaker, '')))
    if (_onOneLine(match.group(0)!) case final sentence
        when _word.hasMatch(sentence) &&
            sentence.length <= spokenHighlightMaxChars)
      sentence,
];
