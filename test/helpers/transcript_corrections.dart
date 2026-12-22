import 'package:lotti/classes/transcript_correction.dart';

/// [transcript] as it reads once the user accepted all of [corrections].
String acceptingAll(
  String transcript,
  List<TranscriptCorrection> corrections,
) => withAcceptedCorrections(transcript, [
  for (final correction in corrections)
    correction.copyWith(status: TranscriptCorrectionStatus.accepted),
]);

/// What each of [corrections] proposes, for comparing without their ids.
List<({String heard, String term})> proposalsOf(
  List<TranscriptCorrection> corrections,
) => [
  for (final correction in corrections)
    (heard: correction.heard, term: correction.term),
];
