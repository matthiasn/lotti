import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/agents/ui/evolution/widgets/evolution_cancel_stop_buttons.dart';
import 'package:lotti/features/agents/ui/evolution/widgets/evolution_transcript_container.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_voice_waveform.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Waveform bars with cancel/stop buttons during batch recording, under the
/// words so far where they are followed live,
/// styled for the evolution dark/cyan theme.
class EvolutionVoiceControls extends ConsumerWidget {
  const new({
    required this.onCancel,
    required this.onStop,
    super.key,
  });

  final VoidCallback onCancel;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch only amplitude history so widget rebuilds as amplitudes change.
    ref.watch(
      chatRecorderControllerProvider.select((s) => s.amplitudeHistory),
    );
    final words = ref.watch(
      chatRecorderControllerProvider.select((s) => s.partialTranscript),
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): onCancel,
      },
      child: Focus(
        autofocus: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: context.designTokens.spacing.step3,
          children: [
            if (words != null) EvolutionTranscriptWords(words),
            Row(
              children: [
                Expanded(
                  child: DesignSystemVoiceWaveform(
                    key: const ValueKey('evolution_waveform'),
                    levels: ref
                        .read(chatRecorderControllerProvider.notifier)
                        .getNormalizedAmplitudeHistory(),
                  ),
                ),
                EvolutionCancelStopButtons(
                  onCancel: onCancel,
                  onStop: onStop,
                  cancelTooltip: context.messages.chatInputCancelRecording,
                  stopTooltip: context.messages.chatInputStopTranscribe,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
