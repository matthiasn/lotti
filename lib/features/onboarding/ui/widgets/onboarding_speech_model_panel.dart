import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/model_files/pinned_model_files.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/speech/speech_model_setup.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';
import 'package:lotti/features/ai/ui/speech_language_name.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';
import 'package:lotti/features/design_system/components/dropdowns/design_system_dropdown.dart';
import 'package:lotti/features/design_system/components/progress_bars/design_system_progress_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_connect_panel.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_stage.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/file_utils.dart';
import 'package:material_ui/material_ui.dart';

/// What the speech model step is doing.
enum OnboardingSpeechModelStatus { waiting, working, failed }

/// The key step's counterpart for TinyASR, which has no key: it downloads
/// the speech model when asked to, then creates the provider, its model and
/// its seeded profile, as the key step does for a cloud provider.
class OnboardingSpeechModelPanel extends ConsumerStatefulWidget {
  const new({
    required this.onBack,
    required this.onConnected,
    this.onClose,
    this.companion,
    this.progress,
    super.key,
  });

  /// Goes back to the providers; a running download is then left to finish
  /// unused, and is picked up again when the step is.
  final VoidCallback onBack;

  /// Called once the provider can transcribe.
  final VoidCallback onConnected;
  final VoidCallback? onClose;

  /// Builds the companion for how the download stands.
  final Widget Function(OnboardingSpeechModelStatus status)? companion;
  final OnboardingProgress? progress;

  @override
  ConsumerState<OnboardingSpeechModelPanel> createState() =>
      _OnboardingSpeechModelPanelState();
}

class _OnboardingSpeechModelPanelState
    extends ConsumerState<OnboardingSpeechModelPanel> {
  /// The language to download: the device's own until another is picked.
  late TinyAsrModel _language = tinyAsrModelFor(
    WidgetsBinding.instance.platformDispatcher.locale,
  );
  OnboardingSpeechModelStatus _status = OnboardingSpeechModelStatus.waiting;
  double _downloaded = 0;

  /// The model is here and the provider is being written: no way back now.
  bool _connecting = false;

  Future<void> _downloadAndConnect() async {
    final container = ProviderScope.containerOf(context, listen: false);
    final language = _language;
    final models = ref.read(tinyAsrModelRepositoryProvider);
    final configs = ref.read(aiConfigRepositoryProvider);
    final logger = ref.read(domainLoggerProvider);
    setState(() {
      _status = OnboardingSpeechModelStatus.working;
      _downloaded = 0;
    });
    try {
      await models.install(
        language.id,
        onProgress: (progress) {
          if (mounted) setState(() => _downloaded = progress);
        },
      );
      await announceSpeechModelsChanged(container);
      if (!mounted) return;
      setState(() => _connecting = true);
      // The engine is one per device, so a retry, or a second run of
      // onboarding, keeps the provider that is there.
      final existing =
          (await configs.getConfigsByType(AiConfigType.inferenceProvider))
              .whereType<AiConfigInferenceProvider>()
              .where(
                (provider) =>
                    provider.inferenceProviderType ==
                    InferenceProviderType.tinyAsr,
              )
              .firstOrNull;
      final providerId = existing?.id ?? uuid.v1();
      if (existing == null) {
        await configs.saveConfig(
          AiConfig.inferenceProvider(
            id: providerId,
            baseUrl: '',
            apiKey: '',
            name: TinyAsrModel.provider,
            createdAt: DateTime.now(),
            inferenceProviderType: InferenceProviderType.tinyAsr,
          ),
        );
      }
      await ensureSpeechModelConfiguration(
        configs: configs,
        providerId: providerId,
        model: tinyAsrSpeechModels.firstWhere(
          (model) => model.providerModelId == language.id,
        ),
      );
      // Bring back a profile the user once deleted: the areas made next are
      // bound to it, and seeding leaves a deleted one alone.
      await configs.restoreConfig(profileTinyAsrId);
      final profiles = ProfileSeedingService(
        aiConfigRepository: configs,
        domainLogger: logger,
      );
      await profiles.seedDefaults();
      await profiles.upgradeExisting();
      await useTinyAsrLanguage(
        configs: configs,
        providerId: providerId,
        modelId: language.id,
        replacing: {for (final model in tinyAsrModels) model.id},
      );
      if (mounted) widget.onConnected();
    } catch (error, stackTrace) {
      logger.error(
        LogDomain.onboarding,
        error,
        stackTrace: stackTrace,
        subDomain: 'OnboardingSpeechModelPanel',
        message: 'Failed to set up the speech model',
      );
      if (mounted) {
        setState(() {
          _status = OnboardingSpeechModelStatus.failed;
          _connecting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final working = _status == OnboardingSpeechModelStatus.working;
    final languageName = speechLanguageName(context, _language.tag);
    final megabytes = NumberFormat.decimalPattern(
      messages.localeName,
    ).format((pinnedModelBytes(_language) / 1000000).ceil());
    return OnboardingStage(
      companion: widget.companion?.call(_status),
      title: messages.onboardingSpeechModelTitle,
      text: messages.onboardingSpeechModelText,
      progress: widget.progress,
      onBack: _connecting ? null : widget.onBack,
      showBack: true,
      onClose: _connecting ? null : widget.onClose,
      showClose: widget.onClose != null,
      caption: messages.onboardingApiKeyProviderCaption,
      primary: OnboardingStageAction(
        label: _connecting
            ? messages.onboardingApiKeyConnecting
            : working
            ? messages.sherpaInstallingModel
            : messages.sherpaDownloadModel(TinyAsrModel.provider),
        onPressed: working ? null : _downloadAndConnect,
        icon: LottiIcons.forward,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          OnboardingProviderCard(
            type: InferenceProviderType.tinyAsr,
            chosen: null,
            onTap: null,
            // One slot for the size, the progress and a failure, so nothing
            // moves between them.
            status: SizedBox(
              height: tokens.spacing.step8,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: switch (_status) {
                  OnboardingSpeechModelStatus.working =>
                    DesignSystemProgressBar(
                      value: _downloaded,
                      semanticsLabel: messages.sherpaDownloadModel(
                        TinyAsrModel.provider,
                      ),
                    ),
                  OnboardingSpeechModelStatus.waiting => Text(
                    messages.tinyAsrModelSize(megabytes),
                    style: tokens.typography.styles.body.bodySmall.copyWith(
                      color: tokens.colors.text.mediumEmphasis,
                    ),
                  ),
                  OnboardingSpeechModelStatus.failed => Text(
                    messages.sherpaModelError,
                    style: tokens.typography.styles.body.bodySmall.copyWith(
                      color: tokens.colors.alert.error.ink,
                    ),
                  ),
                },
              ),
            ),
          ),
          SizedBox(height: tokens.spacing.step5),
          DesignSystemDropdown(
            label: messages.onboardingSpeechModelLanguage,
            inputLabel: languageName,
            semanticsLabel:
                '${messages.onboardingSpeechModelLanguage}, $languageName',
            enabled: !working,
            items: [
              for (final (:model, :name) in tinyAsrLanguagesByName(context))
                DesignSystemDropdownItem(
                  id: model.id,
                  label: name,
                  selected: model == _language,
                ),
            ],
            onItemPressed: (item) => setState(() {
              _language = tinyAsrModels.firstWhere(
                (model) => model.id == item.id,
              );
              _status = OnboardingSpeechModelStatus.waiting;
            }),
          ),
          SizedBox(height: tokens.spacing.step5),
        ],
      ),
    );
  }
}
