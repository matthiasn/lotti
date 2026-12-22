import 'package:lotti/classes/transcript_correction.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposal_row_widgets_part.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// A correction waiting for the user, with the transcript it was made for.
typedef PendingTranscriptCorrection = ({
  TranscriptCorrection correction,
  String transcript,
});

/// The corrections proposed for what the user said, each to accept or reject
/// on its own: what was heard, what would replace it, and the words around
/// it. The verdict buttons are the agents' own proposal buttons.
///
/// Nothing is applied here, and nothing renders without [pending].
class TranscriptCorrectionRows extends StatefulWidget {
  const new({
    required this.pending,
    required this.onDecide,
    this.summaryWaits = false,
    super.key,
  });

  final List<PendingTranscriptCorrection> pending;
  final Future<void> Function(
    TranscriptCorrection correction, {
    required bool accept,
  })
  onDecide;

  /// Whether the recording's summary is held back until all are decided.
  final bool summaryWaits;

  @override
  State<TranscriptCorrectionRows> createState() =>
      _TranscriptCorrectionRowsState();
}

class _TranscriptCorrectionRowsState extends State<TranscriptCorrectionRows> {
  /// The corrections whose decision is being stored.
  final _deciding = <String>{};

  Future<void> _decide(
    TranscriptCorrection correction, {
    required bool accept,
  }) async {
    if (!_deciding.add(correction.id)) return;
    setState(() {});
    try {
      await widget.onDecide(correction, accept: accept);
    } finally {
      _deciding.remove(correction.id);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.pending.isEmpty) return const SizedBox.shrink();
    final tokens = context.designTokens;
    final messages = context.messages;
    final caption = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          messages.transcriptCorrectionsTitle(widget.pending.length),
          style: tokens.typography.styles.subtitle.subtitle2.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
        SizedBox(height: tokens.spacing.step1),
        Text(
          widget.summaryWaits
              ? messages.transcriptCorrectionsHintSummaryWaits
              : messages.transcriptCorrectionsHint,
          style: caption,
        ),
        for (final (:correction, :transcript) in widget.pending) ...[
          SizedBox(height: tokens.spacing.step3),
          Row(
            key: ValueKey('transcript-correction-${correction.id}'),
            children: [
              Expanded(
                child: Semantics(
                  label: messages.transcriptCorrectionSemantics(
                    correction.heard,
                    correction.term,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                        child: Text(
                          '${correction.heard} → ${correction.term}',
                          style: tokens.typography.styles.body.bodyMedium
                              .copyWith(
                                color: tokens.colors.text.highEmphasis,
                                fontWeight: tokens.typography.weight.semiBold,
                              ),
                        ),
                      ),
                      Text(
                        transcriptExcerpt(transcript, correction),
                        style: caption,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: tokens.spacing.step2),
              RowActions(
                busy: _deciding.contains(correction.id),
                onReject: () => _decide(correction, accept: false),
                onConfirm: () => _decide(correction, accept: true),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Characters of transcript shown on either side of the words in question.
const _excerptReach = 40;

/// The words of [transcript] around [correction]'s first occurrence, cut
/// between words.
String transcriptExcerpt(String transcript, TranscriptCorrection correction) {
  final start = correction.offsets.first;
  final end = start + correction.heard.length;
  var from = start - _excerptReach;
  if (from > 0) {
    final gap = transcript.indexOf(RegExp(r'\s'), from);
    from = gap < 0 || gap >= start ? start : gap + 1;
  }
  var to = end + _excerptReach;
  if (to < transcript.length) {
    final gap = transcript.lastIndexOf(RegExp(r'\s'), to);
    to = gap < end ? end : gap;
  }
  final cut = to < transcript.length;
  var words = transcript
      .substring(from.clamp(0, start), to.clamp(end, transcript.length))
      .replaceAll(RegExp(r'\s+'), ' ');
  // A sentence's own mark would run into the one for the cut.
  if (cut) words = words.replaceFirst(RegExp(r'[.,;:!?…]+$'), '');
  return '${from > 0 ? '…' : ''}$words${cut ? '…' : ''}';
}
