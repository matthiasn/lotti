import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/model_watch/model_watch_providers.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/settings/settings_switch_row.dart';
import 'package:material_ui/material_ui.dart';

/// The provider page's "tell me about new models" part: the switch that
/// starts and stops watching the provider, and — while it has models the
/// user has not seen — a notice naming them with the action that marks them
/// as seen.
///
/// The switch shows the provider's own choice, which is shared with the
/// user's other devices; the notice shows what this device has not seen.
/// Until this device's record is read the switch takes no taps.
class ProviderModelWatchSection extends ConsumerWidget {
  const new({required this.provider, super.key});

  final AiConfigInferenceProvider provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final loaded = ref.watch(
      modelWatchControllerProvider.select((state) => state.hasValue),
    );
    final providerId = provider.id;
    final watch = ref.watch(providerModelWatchProvider(providerId));
    final newModels = watch?.newModels ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SettingsSwitchRow(
          key: const ValueKey('provider-model-watch-switch'),
          icon: LottiIcons.notification,
          title: messages.aiModelWatchToggleTitle,
          subtitle: messages.aiModelWatchToggleSubtitle,
          value: provider.watchNewModels,
          enabled: loaded,
          onChanged: (watched) => ref
              .read(modelWatchControllerProvider.notifier)
              .setWatched(providerId, watched: watched),
        ),
        if (newModels.isNotEmpty) ...[
          SizedBox(height: tokens.spacing.step3),
          DesignSystemInlineCallout(
            key: const ValueKey('provider-model-watch-new-models'),
            icon: LottiIcons.aiSpark,
            tone: tokens.colors.alert.info.defaultColor,
            title: messages.aiModelWatchNewModelsTitle(newModels.length),
            text: newModels.map((model) => model.name).join(', '),
            actions: [
              DesignSystemButton(
                label: messages.aiModelWatchMarkSeenButton,
                variant: DesignSystemButtonVariant.tertiary,
                onPressed: () => ref
                    .read(modelWatchControllerProvider.notifier)
                    .markSeen(providerId),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
