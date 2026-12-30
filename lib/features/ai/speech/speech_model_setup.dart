import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/speech/installed_speech_models_provider.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';

/// Saves the synced configuration that inference profiles select for a
/// downloaded speech [model].
///
/// A synced row may already exist. Only a missing or deleted one is created,
/// so a download does not rewrite its profile references or user edits.
Future<void> ensureSpeechModelConfiguration({
  required AiConfigRepository configs,
  required String providerId,
  required KnownModel model,
}) async {
  final existing = await configs.getConfigsByType(AiConfigType.model);
  if (existing.whereType<AiConfigModel>().any(
    (row) =>
        row.inferenceProviderId == providerId &&
        row.providerModelId == model.providerModelId,
  )) {
    return;
  }
  await configs.saveConfig(
    model.toAiConfigModel(
      id: generateModelId(providerId, model.providerModelId),
      inferenceProviderId: providerId,
    ),
  );
}

/// Refreshes what this device can transcribe with after a model was
/// downloaded or removed, and tells paired devices. A sync failure is logged:
/// it does not undo a successful local file operation.
Future<void> announceSpeechModelsChanged(ProviderContainer container) async {
  final logger = container.read(domainLoggerProvider);
  try {
    container.invalidate(installedSpeechModelIdsProvider);
    await container.read(localNodeCapabilitiesChangedProvider)();
  } catch (error, stackTrace) {
    logger.error(
      LogDomain.speech,
      error,
      stackTrace: stackTrace,
      subDomain: 'announceSpeechModelsChanged',
      message: 'Failed to advertise updated speech capability',
    );
  }
}
