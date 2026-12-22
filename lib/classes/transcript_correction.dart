import 'package:freezed_annotation/freezed_annotation.dart';

part 'transcript_correction.freezed.dart';
part 'transcript_correction.g.dart';

/// Where a proposed correction stands. Only the user moves it, once, from
/// [pending] to one of the others.
enum TranscriptCorrectionStatus { pending, accepted, rejected }

/// One proposal to replace [heard], words in a transcript, with [term], a
/// word the user expects.
///
/// It is kept beside the transcript it was made for, which always holds the
/// words as they were heard. A proposal changes no text by itself: until it
/// is accepted, [heard] is what was said.
@freezed
abstract class TranscriptCorrection with _$TranscriptCorrection {
  const factory({
    required String id,
    required String heard,
    required String term,

    /// Where in the transcript each occurrence of [heard] it covers starts.
    required List<int> offsets,
    @JsonKey(unknownEnumValue: TranscriptCorrectionStatus.pending)
    @Default(TranscriptCorrectionStatus.pending)
    TranscriptCorrectionStatus status,
    DateTime? decidedAt,
  }) = _TranscriptCorrection;

  const new _();

  factory fromJson(Map<String, dynamic> json) =>
      _$TranscriptCorrectionFromJson(json);

  bool get isPending => status == TranscriptCorrectionStatus.pending;
}

/// A whole-word match of [words]: never inside a longer word or number.
RegExp wholeWords(String words) => RegExp(
  '(?<![\\p{L}\\p{N}])${RegExp.escape(words)}(?![\\p{L}\\p{N}])',
  unicode: true,
);

/// [transcript] with the accepted ones among [corrections] applied. Each is
/// placed by its own offsets into the words as heard, so the order in which
/// they were accepted does not matter and none moves another.
String withAcceptedCorrections(
  String transcript,
  List<TranscriptCorrection> corrections,
) {
  final edits = [
    for (final correction in corrections)
      if (correction.status == TranscriptCorrectionStatus.accepted)
        for (final offset in correction.offsets)
          (start: offset, correction: correction),
  ]..sort((a, b) => b.start.compareTo(a.start));
  var text = transcript;
  for (final (:start, :correction) in edits) {
    if (!text.startsWith(correction.heard, start)) continue;
    text = text.replaceRange(
      start,
      start + correction.heard.length,
      correction.term,
    );
  }
  return text;
}

/// [text] — what the user sees, which holds [transcript] with its accepted
/// [corrections] — once the pending [correction] is accepted too.
///
/// Null when [text] was edited so that the words can no longer be placed
/// for certain: gone, or repeated where only some repeats were proposed. The
/// edit then stands as the user wrote it.
String? textWithCorrection(
  String text, {
  required String transcript,
  required List<TranscriptCorrection> corrections,
  required TranscriptCorrection correction,
}) {
  final shown = withAcceptedCorrections(transcript, corrections);
  final at = text.indexOf(shown);
  if (at >= 0) {
    return text.replaceRange(
      at,
      at + shown.length,
      withAcceptedCorrections(transcript, [
        for (final other in corrections)
          if (other.id == correction.id)
            other.copyWith(status: TranscriptCorrectionStatus.accepted)
          else
            other,
      ]),
    );
  }
  final words = wholeWords(correction.heard);
  final left = words.allMatches(text).length;
  final coversAll =
      words.allMatches(transcript).length == correction.offsets.length;
  return left == 1 || (left > 1 && coversAll)
      ? text.replaceAll(words, correction.term)
      : null;
}

/// [proposed] added to [existing], leaving out what overlaps a proposal
/// already there: two proposals for the same words could not both be
/// accepted.
List<TranscriptCorrection> mergeCorrections(
  List<TranscriptCorrection> existing,
  Iterable<TranscriptCorrection> proposed,
) {
  final merged = [...existing];
  for (final correction in proposed) {
    final offsets = [
      for (final start in correction.offsets)
        if (!merged.any(
          (other) => other.offsets.any(
            (taken) =>
                start < taken + other.heard.length &&
                taken < start + correction.heard.length,
          ),
        ))
          start,
    ];
    if (offsets.isNotEmpty) merged.add(correction.copyWith(offsets: offsets));
  }
  return merged;
}
