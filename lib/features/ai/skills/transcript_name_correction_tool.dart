import 'dart:convert';

import 'package:lotti/classes/transcript_correction.dart';
import 'package:openai_dart/openai_dart.dart';
import 'package:uuid/uuid.dart';

/// Wire argument names of the corrections a recording's post-processing
/// reports (`recordingSummaryTool`): which misheard words became which
/// dictionary term, quoted in their context.
abstract final class TranscriptNameCorrectionToolArgs {
  static const corrections = 'corrections';
  static const heard = 'heard';
  static const term = 'term';
  static const context = 'context';
}

/// One proposal: `heard` became `term` where it occurs inside `context`, an
/// exact quote of a few words around it — which is what says *which*
/// occurrence the model meant ("May called" is a name, "in May" is not).
typedef TranscriptNameProposal = ({String heard, String term, String? context});

/// Longest stretch of transcript, in words, one proposal may replace: a name
/// misheard as a few short words ("Kel son"), never a phrase.
const transcriptNameCorrectionMaxHeardWords = 3;

final _word = RegExp(r'\p{L}+', unicode: true);
final _upperInitial = RegExp(r'^\p{Lu}', unicode: true);

/// Decodes the proposals out of [toolCalls]; empty when there is no usable
/// call. A failed check is no correction, never an error: the transcript
/// stays as it was heard either way.
///
/// [toolName] is the tool that carries the proposals under
/// [TranscriptNameCorrectionToolArgs.corrections] alongside its own result.
List<TranscriptNameProposal> parseTranscriptNameCorrections(
  List<ToolCall> toolCalls, {
  required String toolName,
}) {
  final call = toolCalls.where((c) => c.function.name == toolName).firstOrNull;
  if (call == null) return const [];
  try {
    final args = jsonDecode(call.function.arguments);
    if (args is! Map<String, dynamic>) return const [];
    final items = args[TranscriptNameCorrectionToolArgs.corrections];
    if (items is! List) return const [];
    return [
      for (final item in items)
        if (item is Map<String, dynamic> &&
            item[TranscriptNameCorrectionToolArgs.heard] is String &&
            item[TranscriptNameCorrectionToolArgs.term] is String)
          (
            heard: (item[TranscriptNameCorrectionToolArgs.heard] as String)
                .trim(),
            term: (item[TranscriptNameCorrectionToolArgs.term] as String)
                .trim(),
            context: switch (item[TranscriptNameCorrectionToolArgs.context]) {
              final String context when context.trim().isNotEmpty =>
                context.trim(),
              _ => null,
            },
          ),
    ];
  } on FormatException {
    return const [];
  }
}

/// The [proposals] the model made for [transcript] as pending corrections,
/// keeping only those a check in code can stand behind. The model proposes
/// and the user decides; this only spares them the ones that make no sense:
///
/// * the replacement is one of [terms], or one word of a multi-word term,
///   spelled exactly as listed;
/// * what it replaces is written in the transcript as whole words, at most
///   [transcriptNameCorrectionMaxHeardWords] of them, starting with a capital
///   — a name, not an ordinary lower-case word — unless [knownMisheard]
///   lists it, case-insensitively, as a spelling that term has come out as
///   before, which is evidence enough for any casing;
/// * what it replaces is not itself a known name, so a correct name is never
///   swapped for another;
/// * it names its occurrence: only the occurrence inside the proposal's
///   quoted context is meant, and a context that is not in the transcript
///   drops the proposal. Without a context, a word that occurs more than
///   once is left alone — one proposal must not cover an occurrence the
///   model never looked at ("May called me in May").
List<TranscriptCorrection> proposeNameCorrections(
  String transcript,
  List<TranscriptNameProposal> proposals,
  List<String> terms, {
  Map<String, Set<String>> knownMisheard = const {},
}) {
  final targets = <String>{};
  final knownLower = <String>{};
  for (final term in terms) {
    final trimmed = term.trim();
    if (trimmed.isEmpty) continue;
    targets.add(trimmed);
    knownLower.add(trimmed.toLowerCase());
    for (final match in _word.allMatches(trimmed)) {
      final word = match.group(0)!;
      if (word.length < 3) continue;
      targets.add(word);
      knownLower.add(word.toLowerCase());
    }
  }

  final found = <TranscriptCorrection>[];
  for (final (:heard, :term, :context) in proposals) {
    if (!targets.contains(term)) continue;
    if (heard.isEmpty || heard == term) continue;
    final misheardBefore =
        knownMisheard[term]?.contains(heard.toLowerCase()) ?? false;
    if (!misheardBefore && !_upperInitial.hasMatch(heard)) continue;
    if (knownLower.contains(heard.toLowerCase())) continue;
    if (_word.allMatches(heard).length >
        transcriptNameCorrectionMaxHeardWords) {
      continue;
    }
    final at = context == null ? 0 : transcript.indexOf(context);
    if (at < 0) continue;
    final offsets = [
      for (final match in wholeWords(heard).allMatches(context ?? transcript))
        at + match.start,
    ];
    if (offsets.isEmpty || (context == null && offsets.length != 1)) continue;
    found.add(
      TranscriptCorrection(
        id: const Uuid().v4(),
        heard: heard,
        term: term,
        offsets: offsets,
      ),
    );
  }
  return mergeCorrections(const [], found);
}
