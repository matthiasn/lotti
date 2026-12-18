import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/repository/gemini_thinking_config.dart';
import 'package:lotti/features/ai/state/settings/ai_config_by_type_controller.dart';
import 'package:lotti/features/ai/ui/inference_profile_form.dart';
import 'package:lotti/features/ai/ui/widgets/gemini_thinking_mode_picker_modal.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/settings/settings_picker_field.dart';
import 'package:material_ui/material_ui.dart';

/// The thinking levels Lotti can send [providerModelId] on [providerType],
/// or none for a model whose thinking it does not set.
///
/// Off/on models take `low` (off) and `high`: Mistral's none/high models and
/// DeepSeek V4.1 Flash on Melious. Mistral 5 takes the same two levels, but
/// its `low` still reasons, so it gets the picker rather than a switch. Mistral Large 4 takes graded effort but
/// cannot switch thinking off; Gemini 3 Flash takes all four levels and Gemini
/// 3 Pro only `low` and `high` (`GeminiThinkingConfig.effectiveMode`), both of
/// which think.
List<GeminiThinkingMode> thinkingLevelsFor(
  InferenceProviderType? providerType,
  String providerModelId,
) => switch (providerType) {
  InferenceProviderType.mistral
      when isMistralGradedReasoningModelId(providerModelId) =>
    const [
      GeminiThinkingMode.low,
      GeminiThinkingMode.medium,
      GeminiThinkingMode.high,
    ],
  InferenceProviderType.mistral
      when isMistralAdjustableReasoningModelId(providerModelId) =>
    const [GeminiThinkingMode.low, GeminiThinkingMode.high],
  InferenceProviderType.melious
      when isMeliousDeepseekV41FlashModelId(providerModelId) =>
    const [GeminiThinkingMode.low, GeminiThinkingMode.high],
  InferenceProviderType.gemini
      when GeminiThinkingConfig.isGemini3Flash(providerModelId) =>
    GeminiThinkingMode.values,
  InferenceProviderType.gemini
      when GeminiThinkingConfig.isGemini3(providerModelId) =>
    const [GeminiThinkingMode.low, GeminiThinkingMode.high],
  _ => const [],
};

/// How hard a profile slot's model thinks, shown under the slot when Lotti
/// can set that model's thinking at all.
///
/// [level] is the profile's own choice; null shows the model row's saved
/// level, which is what the slot uses until one is picked.
class ProfileThinkingLevelField extends ConsumerWidget {
  const new({
    required this.modelId,
    required this.level,
    required this.onChanged,
    super.key,
  });

  final String? modelId;
  final GeminiThinkingMode? level;
  final ValueChanged<GeminiThinkingMode> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final models =
        (ref
                    .watch(aiConfigByTypeControllerProvider(AiConfigType.model))
                    .value ??
                const <AiConfig>[])
            .whereType<AiConfigModel>()
            .toList();
    final model = resolveModelSlot(modelId, models);
    if (model == null) return const SizedBox.shrink();
    final provider =
        (ref
                    .watch(
                      aiConfigByTypeControllerProvider(
                        AiConfigType.inferenceProvider,
                      ),
                    )
                    .value ??
                const <AiConfig>[])
            .whereType<AiConfigInferenceProvider>()
            .where((p) => p.id == model.inferenceProviderId)
            .firstOrNull;
    final levels = thinkingLevelsFor(
      provider?.inferenceProviderType,
      model.providerModelId,
    );
    if (levels.isEmpty) return const SizedBox.shrink();

    final messages = context.messages;
    final current = level ?? model.geminiThinkingMode;
    // Gemini 3 Pro's and Mistral 5's two levels both think: they get the
    // picker, since a switch shown off would still send a reasoning request.
    if (levels.length == 2 &&
        provider?.inferenceProviderType != InferenceProviderType.gemini &&
        !isMistralAlwaysReasoningModelId(model.providerModelId)) {
      final thinks = current.index >= GeminiThinkingMode.medium.index;
      void toggle(bool value) =>
          onChanged(value ? GeminiThinkingMode.high : GeminiThinkingMode.low);
      return ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(messages.inferenceProfileThinkBeforeAnswering),
        subtitle: Text(
          messages.inferenceProfileThinkBeforeAnsweringDescription,
        ),
        trailing: DesignSystemToggle(
          value: thinks,
          semanticsLabel: messages.inferenceProfileThinkBeforeAnswering,
          onChanged: toggle,
        ),
        onTap: () => toggle(!thinks),
      );
    }

    // A saved level the model does not take reads as the one it gets sent.
    final shown = levels.contains(current)
        ? current
        : current.index >= GeminiThinkingMode.medium.index
        ? levels.last
        : levels.first;
    final field = SettingsPickerField(
      label: messages.inferenceProfileThinkingLevel,
      valueText: GeminiThinkingModePickerContent.label(context, shown),
      onTap: () async {
        final picked = await GeminiThinkingModePickerModal.show(
          context: context,
          selectedMode: shown,
          title: messages.inferenceProfileThinkingLevel,
          modes: levels,
        );
        if (picked != null) onChanged(picked);
      },
    );
    return Padding(
      padding: EdgeInsets.only(top: context.designTokens.spacing.step3),
      child: field,
    );
  }
}
