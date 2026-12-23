import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/agents/state/voice_auto_send_controller.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The switch under a voice input that sends a dictated turn by itself; off,
/// the words wait in the field for Send.
class VoiceAutoSendToggle extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: EdgeInsets.only(top: context.designTokens.spacing.step3),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: DesignSystemToggle(
        key: const ValueKey('voice-auto-send'),
        value: ref.watch(voiceAutoSendProvider).value ?? false,
        label: context.messages.voiceAutoSend,
        onChanged: (on) => ref.read(voiceAutoSendProvider.notifier).set(on: on),
      ),
    ),
  );
}
