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
  InferenceProviderType.mistral || InferenceProviderType.lotti
      when isMistralGradedReasoningModelId(providerModelId) =>
    const [
      GeminiThinkingMode.low,
      GeminiThinkingMode.medium,
      GeminiThinkingMode.high,
    ],
  InferenceProviderType.mistral || InferenceProviderType.lotti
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
    this.defaultLevel,
    this.enabled = true,
    this.inCard = false,
    super.key,
  });

  final String? modelId;

  /// The level picked here; null while none is, which shows [defaultLevel],
  /// else the model row's saved level.
  final GeminiThinkingMode? level;
  final ValueChanged<GeminiThinkingMode> onChanged;

  /// The level used while none is picked, where that is not the model row's:
  /// a profile slot's own. Only a card says so, see [inCard].
  final GeminiThinkingMode? defaultLevel;

  /// Whether the level can be changed; off shows it fixed.
  final bool enabled;

  /// Sets the field as one of a card's: the card's type, a line saying what a
  /// higher level costs, the level marked as the default while none is
  /// picked, and no space of its own above — the card spaces its fields.
  final bool inCard;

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
    final tokens = context.designTokens;
    final inherited = defaultLevel ?? model.geminiThinkingMode;
    final current = level ?? inherited;
    final isDefault = inCard && level == null;
    // Gemini 3 Pro's and Mistral 5's two levels both think: they get the
    // picker, since a switch shown off would still send a reasoning request.
    if (levels.length == 2 &&
        provider?.inferenceProviderType != InferenceProviderType.gemini &&
        !isMistralAlwaysReasoningModelId(model.providerModelId)) {
      final thinks = current.index >= GeminiThinkingMode.medium.index;
      void toggle(bool value) =>
          onChanged(value ? GeminiThinkingMode.high : GeminiThinkingMode.low);
      if (!inCard) {
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(messages.inferenceProfileThinkBeforeAnswering),
          subtitle: Text(
            messages.inferenceProfileThinkBeforeAnsweringDescription,
          ),
          trailing: DesignSystemToggle(
            value: thinks,
            semanticsLabel: messages.inferenceProfileThinkBeforeAnswering,
            enabled: enabled,
            onChanged: toggle,
          ),
          enabled: enabled,
          onTap: () => toggle(!thinks),
        );
      }
      final title = isDefault
          ? messages.documentProposalDefaultValue(
              messages.inferenceProfileThinkBeforeAnswering,
            )
          : messages.inferenceProfileThinkBeforeAnswering;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => toggle(!thinks) : null,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                      color: tokens.colors.text.highEmphasis,
                    ),
                  ),
                  SizedBox(height: tokens.spacing.step1),
                  Text(
                    messages.documentProposalThinkingHint,
                    style: tokens.typography.styles.others.caption.copyWith(
                      color: tokens.colors.text.mediumEmphasis,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: tokens.spacing.step4),
            DesignSystemToggle(
              value: thinks,
              semanticsLabel: title,
              enabled: enabled,
              onChanged: toggle,
            ),
          ],
        ),
      );
    }

    // A saved level the model does not take reads as the one it gets sent.
    GeminiThinkingMode sent(GeminiThinkingMode mode) => levels.contains(mode)
        ? mode
        : mode.index >= GeminiThinkingMode.medium.index
        ? levels.last
        : levels.first;
    final shown = sent(current);
    final shownLabel = GeminiThinkingModePickerContent.label(context, shown);
    final field = SettingsPickerField(
      label: messages.inferenceProfileThinkingLevel,
      valueText: isDefault
          ? messages.documentProposalDefaultValue(shownLabel)
          : shownLabel,
      helperText: inCard ? messages.documentProposalThinkingHint : null,
      enabled: enabled,
      onTap: () async {
        final picked = await GeminiThinkingModePickerModal.show(
          context: context,
          selectedMode: shown,
          defaultMode: inCard ? sent(inherited) : null,
          title: messages.inferenceProfileThinkingLevel,
          modes: levels,
        );
        if (picked != null) onChanged(picked);
      },
    );
    return inCard
        ? field
        : Padding(
            padding: EdgeInsets.only(top: tokens.spacing.step3),
            child: field,
          );
  }
}
