import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Where what the user says or writes here goes: *Sent to* the providers of
/// [profile] outside this device, or *Stays on your devices*. Nothing while
/// no [profile] is known, since then nothing is known about it either.
class GoalPrivacyLine extends StatelessWidget {
  const new({
    required this.profile,
    this.listens = false,
    this.speaks = false,
    super.key,
  });

  final ResolvedProfile? profile;

  /// Whether the surface also takes dictation.
  final bool listens;

  /// Whether the coach reads aloud here, which repeats the user's words.
  final bool speaks;

  @override
  Widget build(BuildContext context) {
    final profile = this.profile;
    if (profile == null) return const SizedBox.shrink();
    final tokens = context.designTokens;
    final messages = context.messages;
    final outside = <AiConfigInferenceProvider?>[
      profile.thinkingProvider,
      // Dictation here is transcribed and nothing more: no model corrects it
      // afterwards (`settingsDefaultDictationTargetProvider`).
      if (listens) profile.transcriptionProvider,
      if (speaks && TtsCloudRoute.namesCloudVoice(profile))
        profile.speechProvider,
    ].nonNulls.where((provider) => !ProviderConfig.runsOnThisDevice(provider));
    final names = {for (final provider in outside) provider.name};
    return Text(
      names.isEmpty
          ? messages.goalStaysOnDevices
          : messages.goalSentTo(names.join(', ')),
      key: const ValueKey('goal-privacy-line'),
      style: tokens.typography.styles.body.bodySmall.copyWith(
        color: tokens.colors.text.mediumEmphasis,
      ),
    );
  }
}
