import 'package:flutter_riverpod/flutter_riverpod.dart';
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
/// The switch follows the stored choice and stays where it is while the
/// state reloads; until the first read it shows off and takes no taps, so a
/// tap cannot be written over by the load.
class ProviderModelWatchSection extends ConsumerWidget {
  const new({required this.providerId, super.key});

  final String providerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final loaded = ref.watch(
      modelWatchControllerProvider.select((state) => state.hasValue),
    );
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
          value: watch != null,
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
