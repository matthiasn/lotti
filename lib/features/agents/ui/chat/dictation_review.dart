import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/transcript_correction.dart';
import 'package:lotti/features/agents/ui/transcript_correction_rows.dart';
import 'package:lotti/features/ai/services/transcript_correction_service.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';

/// The corrections proposed for words dictated into [field], until the user
/// decides on them.
///
/// The field holds the words as heard. Accepting one puts it into the field;
/// rejecting one, sending the words or editing them away leaves the field
/// alone — so a correction nobody accepted is never sent.
class DictationReview extends ChangeNotifier {
  new(this.field) {
    field.addListener(_onField);
  }

  final TextEditingController field;

  final _takes =
      <({String transcript, List<TranscriptCorrection> corrections})>[];

  /// Forgets a take once the field holds none of its open words: it was sent
  /// or discarded, and must not ask about the next message.
  void _onField() {
    _takes.removeWhere(
      (take) => !take.corrections.any(_isOpen),
    );
    notifyListeners();
  }

  bool _isOpen(TranscriptCorrection correction) =>
      correction.isPending && wholeWords(correction.heard).hasMatch(field.text);

  /// Adds the [corrections] proposed for [transcript], which the field holds.
  void add(String transcript, List<TranscriptCorrection> corrections) {
    if (corrections.isEmpty) return;
    _takes.add((transcript: transcript, corrections: corrections));
    notifyListeners();
  }

  /// What is still to decide: only corrections whose words the field holds.
  List<PendingTranscriptCorrection> get pending => [
    for (final (:transcript, :corrections) in _takes)
      for (final correction in corrections)
        if (_isOpen(correction))
          (correction: correction, transcript: transcript),
  ];

  void decide(TranscriptCorrection correction, {required bool accept}) {
    final at = _takes.indexWhere(
      (take) => take.corrections.any((c) => c.id == correction.id),
    );
    if (at < 0) return;
    final (:transcript, :corrections) = _takes[at];
    final text = accept
        ? textWithCorrection(
            field.text,
            transcript: transcript,
            corrections: corrections,
            correction: correction,
          )
        : null;
    _takes[at] = (
      transcript: transcript,
      corrections: [
        for (final other in corrections)
          if (other.id == correction.id)
            correction.copyWith(
              status: accept
                  ? TranscriptCorrectionStatus.accepted
                  : TranscriptCorrectionStatus.rejected,
            )
          else
            other,
      ],
    );
    if (text == null) {
      notifyListeners();
    } else {
      field.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  @override
  void dispose() {
    field.removeListener(_onField);
    super.dispose();
  }
}

/// [review]'s pending corrections above the field they are about; nothing
/// without any.
class DictationReviewRows extends ConsumerWidget {
  const new({required this.review, super.key});

  final DictationReview review;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListenableBuilder(
    listenable: review,
    builder: (context, _) {
      final pending = review.pending;
      if (pending.isEmpty) return const SizedBox.shrink();
      final tokens = context.designTokens;
      return Padding(
        padding: EdgeInsets.only(bottom: tokens.spacing.step3),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.colors.background.level02,
            borderRadius: BorderRadius.circular(tokens.radii.m),
          ),
          child: Padding(
            padding: EdgeInsets.all(tokens.spacing.step4),
            child: TranscriptCorrectionRows(
              pending: pending,
              onDecide: (correction, {required accept}) async {
                review.decide(correction, accept: accept);
                await ref
                    .read(transcriptCorrectionServiceProvider)
                    .teachDictionary(correction, accepted: accept);
              },
            ),
          ),
        ),
      );
    },
  );
}
