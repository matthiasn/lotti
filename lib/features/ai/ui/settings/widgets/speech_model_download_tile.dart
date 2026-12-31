import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/speech/installed_speech_models_provider.dart';
import 'package:lotti/features/ai/speech/speech_model_repository.dart';
import 'package:lotti/features/ai/speech/speech_model_setup.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/progress_bars/design_system_progress_bar.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// One embedded speech model's download on this device: its size, progress
/// and removal. Downloading also saves the synced model configuration that
/// inference profiles select.
class SpeechModelDownloadTile extends ConsumerStatefulWidget {
  const new({
    required this.model,
    required this.repository,
    required this.providerId,
    required this.metadata,
    this.title,
    this.languages = const [],
    this.matchesQuery = true,
    super.key,
  });

  /// The configuration saved for the model once it is downloaded.
  final KnownModel model;

  /// The engine's files on this device.
  final Provider<SpeechModelRepository> repository;
  final String providerId;

  /// The line under the name, such as the download size.
  final String metadata;

  /// What the row is called, if not by the model's own name.
  final String? title;

  /// Names of the languages the model recognizes, when worth listing.
  final List<String> languages;

  /// Whether a search shows this model. A tile with work in progress or an
  /// error stays visible either way.
  final bool matchesQuery;

  @override
  ConsumerState<SpeechModelDownloadTile> createState() =>
      _SpeechModelDownloadTileState();
}

enum _ModelOperation { installing, removing, configuring }

class _SpeechModelDownloadTileState
    extends ConsumerState<SpeechModelDownloadTile> {
  late Future<bool> _installed;
  double? _progress;
  _ModelOperation? _operation;
  bool get _busy => _operation != null;
  bool _failed = false;
  bool _configurationFailed = false;
  bool _configurationMissing = false;

  @override
  void initState() {
    super.initState();
    _installed = _loadInstallation();
  }

  Future<bool> _loadInstallation() async {
    final models = ref.read(widget.repository);
    final installed = await models.isInstalled(widget.model.providerModelId);
    if (installed && mounted) {
      final configs = ref.read(aiConfigRepositoryProvider);
      try {
        final existing = await configs.getConfigsByType(AiConfigType.model);
        if (mounted) {
          _configurationMissing = !existing.whereType<AiConfigModel>().any(
            (model) =>
                model.inferenceProviderId == widget.providerId &&
                model.providerModelId == widget.model.providerModelId,
          );
        }
      } catch (_) {
        if (mounted) _configurationFailed = true;
      }
    }
    return installed;
  }

  Future<void> _download() async {
    if (_busy) return;
    final models = ref.read(widget.repository);
    final container = ProviderScope.containerOf(context, listen: false);
    final configs = ref.read(aiConfigRepositoryProvider);
    setState(() {
      _operation = _ModelOperation.installing;
      _progress = 0;
      _failed = false;
      _configurationFailed = false;
    });
    try {
      await models.install(
        widget.model.providerModelId,
        onProgress: (progress) {
          if (mounted) setState(() => _progress = progress);
        },
      );
      if (mounted) {
        setState(() {
          _installed = Future.syncValue(true);
        });
      }
      await announceSpeechModelsChanged(container);
      await _saveConfiguration(configs, container);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) {
        setState(() {
          _progress = null;
          _operation = null;
        });
      }
    }
  }

  /// Retry the synced configuration independently of verified device files.
  Future<void> _retryConfiguration() async {
    if (_busy) return;
    final configs = ref.read(aiConfigRepositoryProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() {
      _operation = _ModelOperation.configuring;
      _failed = false;
    });
    await _saveConfiguration(configs, container);
    if (mounted) setState(() => _operation = null);
  }

  Future<void> _saveConfiguration(
    AiConfigRepository configs,
    ProviderContainer container,
  ) async {
    try {
      await ensureSpeechModelConfiguration(
        configs: configs,
        providerId: widget.providerId,
        model: widget.model,
      );
      await leaveRemovedTinyAsrLanguage(
        container,
        providerId: widget.providerId,
        modelId: widget.model.providerModelId,
        downloaded: true,
      );
      if (mounted) {
        setState(() {
          _configurationFailed = false;
          _configurationMissing = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _configurationFailed = true);
    }
  }

  Future<void> _remove() async {
    if (_busy) return;
    final models = ref.read(widget.repository);
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() {
      _operation = _ModelOperation.removing;
      _failed = false;
    });
    try {
      await models.remove(widget.model.providerModelId);
      await leaveRemovedTinyAsrLanguage(
        container,
        providerId: widget.providerId,
        modelId: widget.model.providerModelId,
        downloaded: false,
      );
      await announceSpeechModelsChanged(container);
      if (mounted) {
        setState(() {
          _installed = Future.syncValue(false);
          _configurationFailed = false;
          _configurationMissing = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _operation = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(installedSpeechModelIdsProvider, (previous, next) {
      final before = previous?.value;
      final after = next.value;
      if (before != null &&
          after != null &&
          before.contains(widget.model.providerModelId) !=
              after.contains(widget.model.providerModelId)) {
        setState(() {
          _installed = _loadInstallation();
        });
      }
    });
    final tokens = context.designTokens;
    final messages = context.messages;
    final title = widget.title ?? widget.model.name;
    return Visibility(
      visible: widget.matchesQuery || _busy || _failed || _configurationFailed,
      maintainState: true,
      child: FutureBuilder<bool>(
        future: _installed,
        builder: (context, snapshot) => Padding(
          padding: EdgeInsets.all(tokens.spacing.step4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: tokens.spacing.step4,
                runSpacing: tokens.spacing.step3,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: tokens.typography.styles.subtitle.subtitle2,
                      ),
                      if (widget.languages.isNotEmpty) ...[
                        SizedBox(height: tokens.spacing.step2),
                        Text(
                          widget.languages.join(' · '),
                          style: tokens.typography.styles.body.bodySmall,
                        ),
                      ],
                      SizedBox(height: tokens.spacing.step2),
                      Text(
                        widget.metadata,
                        style: tokens.typography.styles.body.bodySmall.copyWith(
                          color: tokens.colors.text.mediumEmphasis,
                        ),
                      ),
                    ],
                  ),
                  if (_progress != null)
                    const SizedBox.shrink()
                  else if (snapshot.connectionState == ConnectionState.waiting)
                    const DesignSystemSpinner(
                      size: IconSizes.s,
                      strokeWidth: BorderWidths.emphasis,
                    )
                  else if (snapshot.data ?? false)
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: tokens.spacing.step2,
                      children: [
                        Text(
                          messages.sherpaModelInstalled,
                          style: tokens.typography.styles.body.bodySmall
                              .copyWith(
                                color: tokens.colors.text.mediumEmphasis,
                              ),
                        ),
                        if (_configurationMissing && !_configurationFailed)
                          DesignSystemButton(
                            label: messages.aiProviderDetailAddModelButton,
                            variant: DesignSystemButtonVariant.outlined,
                            isLoading:
                                _operation == _ModelOperation.configuring,
                            onPressed: _busy ? null : _retryConfiguration,
                          ),
                        DesignSystemIconAction(
                          icon: LottiIcons.delete,
                          tooltip: messages.sherpaDeleteModel(title),
                          isBusy: _operation == _ModelOperation.removing,
                          onPressed: _busy ? null : _remove,
                        ),
                      ],
                    )
                  else
                    DesignSystemButton(
                      label: messages.sherpaDownloadAction,
                      semanticsLabel: messages.sherpaDownloadModel(title),
                      leadingIcon: LottiIcons.download,
                      variant: DesignSystemButtonVariant.outlined,
                      tapTargetSize: MaterialTapTargetSize.padded,
                      onPressed: _download,
                    ),
                ],
              ),
              if (_progress != null) ...[
                SizedBox(height: tokens.spacing.step3),
                DesignSystemProgressBar(
                  value: _progress!,
                  label: messages.sherpaInstallingModel,
                  semanticsLabel: messages.sherpaDownloadModel(title),
                  progressText: NumberFormat.percentPattern(
                    messages.localeName,
                  ).format(_progress!.clamp(0, 1)),
                ),
              ],
              if (_configurationFailed) ...[
                SizedBox(height: tokens.spacing.step3),
                Text(
                  messages.sherpaModelConfigurationError,
                  style: tokens.typography.styles.body.bodySmall.copyWith(
                    color: tokens.colors.alert.error.ink,
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DesignSystemButton(
                    label: messages.aiProviderConnectionRetryButton,
                    isLoading: _operation == _ModelOperation.configuring,
                    variant: DesignSystemButtonVariant.tertiary,
                    onPressed: _busy ? null : _retryConfiguration,
                  ),
                ),
              ],
              if (_failed || snapshot.hasError) ...[
                SizedBox(height: tokens.spacing.step3),
                Text(
                  messages.sherpaModelError,
                  style: tokens.typography.styles.body.bodySmall.copyWith(
                    color: tokens.colors.alert.error.ink,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
