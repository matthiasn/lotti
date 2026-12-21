import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable thinking-level picker.
///
/// Inference profiles use it for a slot's level, offering only the levels the
/// slot's model takes. Invocation flows use the same content as a one-run
/// override picker for Gemini 3, preselected to the model's saved level.
abstract final class GeminiThinkingModePickerModal {
  static Future<GeminiThinkingMode?> show({
    required BuildContext context,
    required GeminiThinkingMode selectedMode,
    String? title,
    List<GeminiThinkingMode> modes = GeminiThinkingMode.values,
    GeminiThinkingMode? defaultMode,
  }) {
    return ModalUtils.showSinglePageModal<GeminiThinkingMode>(
      context: context,
      title: title ?? context.messages.modelEditGeminiThinkingModeLabel,
      padding: EdgeInsets.zero,
      builder: (modalContext) => GeminiThinkingModePickerContent(
        selectedMode: selectedMode,
        modes: modes,
        defaultMode: defaultMode,
        onChanged: (mode) => Navigator.of(modalContext).pop(mode),
      ),
    );
  }
}

class GeminiThinkingModePickerContent extends StatelessWidget {
  const new({
    required this.selectedMode,
    required this.onChanged,
    this.modes = GeminiThinkingMode.values,
    this.defaultMode,
    super.key,
  });

  final GeminiThinkingMode selectedMode;
  final ValueChanged<GeminiThinkingMode> onChanged;

  /// The levels to offer: a model takes only some of them.
  final List<GeminiThinkingMode> modes;

  /// The level a choice starts at, marked as the default in its row.
  final GeminiThinkingMode? defaultMode;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final mode in modes)
            DesignSystemSelectionRow(
              key: ValueKey('gemini-thinking-${mode.name}'),
              title: mode == defaultMode
                  ? context.messages.documentProposalDefaultValue(
                      label(context, mode),
                    )
                  : label(context, mode),
              subtitle: description(context, mode),
              type: DesignSystemSelectionRowType.singleSelect,
              selected: mode == selectedMode,
              leading: Icon(
                icon(mode),
                color: tokens.colors.text.mediumEmphasis,
                size: tokens.spacing.step6,
              ),
              onTap: () => onChanged(mode),
            ),
        ],
      ),
    );
  }

  static String label(BuildContext context, GeminiThinkingMode mode) {
    final messages = context.messages;
    return switch (mode) {
      GeminiThinkingMode.minimal => messages.geminiThinkingModeMinimalLabel,
      GeminiThinkingMode.low => messages.geminiThinkingModeLowLabel,
      GeminiThinkingMode.medium => messages.geminiThinkingModeMediumLabel,
      GeminiThinkingMode.high => messages.geminiThinkingModeHighLabel,
    };
  }

  static String description(BuildContext context, GeminiThinkingMode mode) {
    final messages = context.messages;
    return switch (mode) {
      GeminiThinkingMode.minimal =>
        messages.geminiThinkingModeMinimalDescription,
      GeminiThinkingMode.low => messages.geminiThinkingModeLowDescription,
      GeminiThinkingMode.medium => messages.geminiThinkingModeMediumDescription,
      GeminiThinkingMode.high => messages.geminiThinkingModeHighDescription,
    };
  }

  static IconData icon(GeminiThinkingMode mode) {
    return switch (mode) {
      GeminiThinkingMode.minimal => LottiIcons.bolt,
      GeminiThinkingMode.low => LottiIcons.speed,
      GeminiThinkingMode.medium => LottiIcons.reasoning,
      GeminiThinkingMode.high => LottiIcons.aiSpark,
    };
  }
}
