import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/speech/sherpa_installed_models_provider.dart';
import 'package:lotti/features/ai/ui/settings/inference_provider_form_edit.dart';
import 'package:lotti/features/ai/ui/settings/provider/ai_provider_connection_section.dart';
import 'package:lotti/features/ai/ui/settings/provider/ai_provider_model_watch_section.dart';
import 'package:lotti/features/ai/ui/settings/provider/ai_provider_models_section.dart';
import 'package:lotti/features/ai/ui/settings/util/ai_provider_visual.dart';
import 'package:lotti/features/ai/ui/settings/widgets/v2/ai_settings_cards.dart';
import 'package:lotti/features/design_system/components/badges/design_system_badge.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/nav_bar/design_system_bottom_navigation_bar.dart';
import 'package:material_ui/material_ui.dart';

/// Scrollable body of the provider detail page.
///
/// Lays out the provider header strip (icon, name, status pill), the
/// [ConnectionSection], the [ModelsSection], for a provider with a live
/// catalog the [ProviderModelWatchSection] above that catalog, an optional
/// [ProfilesUsingProviderSection]
/// when a profile uses this provider, and a danger-zone delete action. Wires
/// the page-level callbacks ([onAddModel], [onEdit], etc.) down to the
/// individual sections.
class DetailBody extends ConsumerWidget {
  const new({
    required this.provider,
    required this.models,
    required this.allModels,
    required this.profilesUsingProvider,
    required this.onAddModel,
    required this.onEdit,
    required this.onModelTap,
    required this.onDeleteModel,
    required this.onProfileTap,
    required this.onRemove,
    super.key,
  });

  final AiConfigInferenceProvider provider;
  final List<AiConfigModel> models;
  final List<AiConfigModel> allModels;

  /// Every profile with a model slot pointing at one of this provider's
  /// models — i.e. what would break if the provider were removed. Not a
  /// claim that any of them is "the active" profile.
  final List<AiConfigInferenceProfile> profilesUsingProvider;
  final VoidCallback onAddModel;
  final VoidCallback onEdit;
  final ValueChanged<AiConfigModel> onModelTap;

  /// Trash action on each model row; the page confirms before deleting.
  final ValueChanged<AiConfigModel> onDeleteModel;

  final ValueChanged<AiConfigInferenceProfile> onProfileTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final installedModels = modelsAvailableOnDevice(
      models: models,
      providers: [provider],
      installedSherpaModelIds:
          provider.inferenceProviderType == InferenceProviderType.sherpa
          ? ref.watch(sherpaInstalledModelIdsProvider).value ?? const {}
          : const {},
    );
    final showsModelCatalog =
        ProviderConfig.supportsDynamicCatalog(provider.inferenceProviderType) ||
        provider.inferenceProviderType == InferenceProviderType.sherpa;
    // Pad the bottom by the height the app's bottom nav bar occupies
    // (zero on desktop, ~88pt on mobile with the home indicator) plus
    // the page's normal step6 gap, so the danger-zone card always
    // clears the nav bar on mobile instead of slipping behind it.
    final bottomInset = DesignSystemBottomNavigationBar.occupiedHeight(
      context,
    );
    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.step5,
        tokens.spacing.step5,
        tokens.spacing.step5,
        tokens.spacing.step6 + bottomInset,
      ),
      children: [
        _HeaderStrip(provider: provider, models: models),
        SizedBox(height: tokens.spacing.step5),
        ConnectionSection(provider: provider, onEdit: onEdit),
        SizedBox(height: tokens.spacing.step6),
        // Installed models come first so users see what they already have
        // before scrolling on to the searchable catalog below.
        ModelsSection(
          provider: provider,
          models: installedModels,
          onAddModel: onAddModel,
          onModelTap: onModelTap,
          onDeleteModel: onDeleteModel,
        ),
        SizedBox(height: tokens.spacing.step6),
        if (ProviderConfig.supportsDynamicCatalog(
          provider.inferenceProviderType,
        )) ...[
          ProviderModelWatchSection(providerId: provider.id),
          SizedBox(height: tokens.spacing.step6),
        ],
        if (showsModelCatalog) ...[
          AvailableModelsSection(
            providerId: provider.id,
            providerType: provider.inferenceProviderType,
          ),
          SizedBox(height: tokens.spacing.step6),
        ],
        if (profilesUsingProvider.isNotEmpty) ...[
          ProfilesUsingProviderSection(
            profiles: profilesUsingProvider,
            providerType: provider.inferenceProviderType,
            models: allModels,
            onProfileTap: onProfileTap,
          ),
          SizedBox(height: tokens.spacing.step6),
        ],
        _DangerZoneSection(onRemove: onRemove),
      ],
    );
  }
}

class _HeaderStrip extends ConsumerWidget {
  const new({required this.provider, required this.models});

  final AiConfigInferenceProvider provider;
  final List<AiConfigModel> models;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEmbedded =
        provider.inferenceProviderType == InferenceProviderType.sherpa;
    final installed = isEmbedded
        ? ref.watch(sherpaInstalledModelIdsProvider).value ?? <String>{}
        : const <String>{};
    final modelCount = isEmbedded
        ? models
              .where((model) => installed.contains(model.providerModelId))
              .length
        : models.length;
    final tokens = context.designTokens;
    final messages = context.messages;
    final visual = aiProviderVisual(
      type: provider.inferenceProviderType,
      tokens: tokens,
      messages: messages,
    );
    final status = AiProviderCard.statusFor(
      provider: provider,
      modelCount: modelCount,
      installedEmbeddedModelCount: isEmbedded ? modelCount : 0,
    );
    final displayName = provider.name.isNotEmpty
        ? provider.name
        : visual.displayName;

    return Container(
      padding: EdgeInsets.all(tokens.spacing.step4),
      decoration: BoxDecoration(
        color: tokens.colors.background.level02,
        borderRadius: BorderRadius.circular(tokens.radii.l),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: tokens.spacing.step9,
            height: tokens.spacing.step9,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: visual.surface,
              borderRadius: BorderRadius.circular(tokens.radii.s),
            ),
            child: Icon(
              aiProviderIcon(provider.inferenceProviderType),
              size: tokens.spacing.step6,
              color: visual.accent,
            ),
          ),
          SizedBox(width: tokens.spacing.step4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        displayName,
                        style: tokens.typography.styles.heading.heading3
                            .copyWith(
                              color: tokens.colors.text.highEmphasis,
                              fontWeight: tokens.typography.weight.semiBold,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isProviderDraft(provider)) ...[
                      SizedBox(width: tokens.spacing.step3),
                      DesignSystemBadge.outlined(
                        label: messages.aiProviderCardDraftBadge,
                        tone: DesignSystemBadgeTone.secondary,
                      ),
                    ],
                  ],
                ),
                if (visual.tagline.isNotEmpty) ...[
                  SizedBox(height: tokens.spacing.step1),
                  Text(
                    visual.tagline,
                    style: tokens.typography.styles.body.bodySmall.copyWith(
                      color: tokens.colors.text.mediumEmphasis,
                    ),
                  ),
                ],
                SizedBox(height: tokens.spacing.step3),
                _StatusPill(
                  status: status,
                  modelCount: modelCount,
                  offlineHint: isEmbedded
                      ? messages.sherpaModelNotInstalled
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const new({
    required this.status,
    required this.modelCount,
    this.offlineHint,
  });

  final AiProviderCardStatus status;
  final int modelCount;
  final String? offlineHint;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final (dotColor, label, textColor) = switch (status) {
      AiProviderCardStatus.connected => (
        tokens.colors.alert.success.defaultColor,
        messages.aiProviderCardModelCount(modelCount),
        tokens.colors.text.highEmphasis,
      ),
      AiProviderCardStatus.invalidKey => (
        tokens.colors.alert.error.defaultColor,
        messages.aiProviderCardStatusInvalidKey,
        tokens.colors.alert.error.ink,
      ),
      AiProviderCardStatus.offline => (
        tokens.colors.text.lowEmphasis,
        offlineHint ?? messages.aiProviderCardOllamaHint,
        tokens.colors.text.highEmphasis,
      ),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        SizedBox(width: tokens.spacing.step2),
        Flexible(
          child: Text(
            label,
            style: tokens.typography.styles.others.caption.copyWith(
              color: textColor,
              fontWeight: tokens.typography.weight.semiBold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _DangerZoneSection extends StatelessWidget {
  const new({required this.onRemove});

  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    return Section(
      title: messages.aiProviderDetailDangerZoneTitle,
      child: Container(
        padding: EdgeInsets.all(tokens.spacing.step4),
        decoration: BoxDecoration(
          color: tokens.colors.alert.error.defaultColor.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(tokens.radii.l),
          border: Border.all(
            color: tokens.colors.alert.error.defaultColor.withValues(
              alpha: 0.18,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    messages.aiProviderDetailRemoveTitle,
                    style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                      color: tokens.colors.text.highEmphasis,
                      fontWeight: tokens.typography.weight.semiBold,
                    ),
                  ),
                  SizedBox(height: tokens.spacing.step1),
                  Text(
                    messages.aiProviderDetailRemoveDescription,
                    style: tokens.typography.styles.body.bodySmall.copyWith(
                      color: tokens.colors.text.mediumEmphasis,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: tokens.spacing.step4),
            DesignSystemButton(
              label: messages.aiProviderDetailRemoveButton,
              variant: DesignSystemButtonVariant.dangerSecondary,
              leadingIcon: LottiIcons.delete,
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}

/// Titled section wrapper used throughout the provider detail page: a header
/// row ([title] on the left, optional [trailing] action on the right) above the
/// section [child].
class Section extends StatelessWidget {
  const new({
    required this.title,
    required this.child,
    this.trailing,
    super.key,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                  color: tokens.colors.text.highEmphasis,
                  fontWeight: tokens.typography.weight.semiBold,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
        SizedBox(height: tokens.spacing.step3),
        child,
      ],
    );
  }
}

/// Placeholder card shown inside a [Section] when it has no content (e.g. a
/// provider with no models yet), rendering a centered [message].
class EmptySectionCard extends StatelessWidget {
  const new({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.step5,
        vertical: tokens.spacing.step6,
      ),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tokens.colors.background.level02,
        borderRadius: BorderRadius.circular(tokens.radii.l),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: tokens.typography.styles.body.bodySmall.copyWith(
          color: tokens.colors.text.mediumEmphasis,
        ),
      ),
    );
  }
}
