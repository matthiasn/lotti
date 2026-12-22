import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/ui/transcript_correction_rows.dart';
import 'package:lotti/features/ai/services/transcript_correction_service.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The corrections proposed for [audio]'s transcript that the user has yet to
/// accept or reject, for every surface that shows a recording's words. It
/// brings its own gap above and renders nothing without any.
class RecordingCorrections extends ConsumerWidget {
  const new(this.audio, {this.onSettled, this.padding, super.key});

  final JournalAudio audio;

  /// Called once the last one is decided, for a surface with work of its own
  /// that waited; `summaryComing` when the recording's summary is already
  /// being written.
  final Future<void> Function({required bool summaryComing})? onSettled;

  /// The space around the rows; a gap above them unless given.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transcript = audio.newestTranscript;
    final pending = audio.pendingCorrections;
    if (transcript == null || pending.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding:
          padding ?? EdgeInsets.only(top: context.designTokens.spacing.step3),
      child: TranscriptCorrectionRows(
        pending: [
          for (final correction in pending)
            (correction: correction, transcript: transcript.transcript),
        ],
        summaryWaits: transcript.summaryAwaitsReview ?? false,
        onDecide: (correction, {required accept}) async {
          final outcome = await ref
              .read(transcriptCorrectionServiceProvider)
              .decide(
                audioId: audio.meta.id,
                correctionId: correction.id,
                accept: accept,
              );
          switch (outcome) {
            case TranscriptCorrectionOutcome.saved:
              break;
            case TranscriptCorrectionOutcome.resumedSummary:
              await onSettled?.call(summaryComing: true);
            case TranscriptCorrectionOutcome.settled:
              await onSettled?.call(summaryComing: false);
            case TranscriptCorrectionOutcome.notSaved:
              if (!context.mounted) return;
              context.showToast(
                tone: DesignSystemToastTone.error,
                title: context.messages.transcriptCorrectionNotSaved,
              );
          }
        },
      ),
    );
  }
}
