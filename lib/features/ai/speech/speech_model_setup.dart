import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/speech/installed_speech_models_provider.dart';
import 'package:lotti/features/ai/speech/speech_model_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';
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
  if (!existing.whereType<AiConfigModel>().any(
    (row) =>
        row.inferenceProviderId == providerId &&
        row.providerModelId == model.providerModelId,
  )) {
    await configs.saveConfig(
      model.toAiConfigModel(
        id: generateModelId(providerId, model.providerModelId),
        inferenceProviderId: providerId,
      ),
    );
  }
  if (_isTinyAsr(model.providerModelId)) {
    await useTinyAsrLanguage(
      configs: configs,
      providerId: providerId,
      modelId: model.providerModelId,
    );
  }
}

bool _isTinyAsr(String modelId) =>
    tinyAsrModels.any((model) => model.id == modelId);

/// Makes the seeded TinyASR profile transcribe in the language of [modelId].
///
/// The seed names English. A language that was never downloaded anywhere
/// gives way, so the first download makes the profile work and a later one
/// leaves the user's choice alone. Those in [replacing] give way as well.
/// Slots with a model of another provider always stay.
Future<void> useTinyAsrLanguage({
  required AiConfigRepository configs,
  required String providerId,
  required String modelId,
  Set<String> replacing = const {},
}) async {
  final profile = await configs.getConfigById(profileTinyAsrId);
  if (profile is! AiConfigInferenceProfile) return;
  final rows = (await configs.getConfigsByType(
    AiConfigType.model,
  )).whereType<AiConfigModel>().toList();
  final chosen = rows.firstWhereOrNull(
    (row) =>
        row.inferenceProviderId == providerId && row.providerModelId == modelId,
  );
  if (chosen == null) return;

  bool givesWay(String? slot) {
    if (slot == null) return false;
    final row = rows.firstWhereOrNull(
      (row) => row.id == slot || row.providerModelId == slot,
    );
    return row == null
        ? _isTinyAsr(slot)
        : replacing.contains(row.providerModelId);
  }

  final updated = profile.copyWith(
    thinkingModelId: givesWay(profile.thinkingModelId)
        ? chosen.id
        : profile.thinkingModelId,
    transcriptionModelId: givesWay(profile.transcriptionModelId)
        ? chosen.id
        : profile.transcriptionModelId,
  );
  if (updated != profile) await configs.saveConfig(updated);
}

/// Settings key of the TinyASR languages removed from this device that the
/// profile may still name, separated by commas.
const removedTinyAsrLanguagesKey = 'TINY_ASR_REMOVED_LANGUAGES';

/// Moves the seeded TinyASR profile off a language the user removed here, to
/// one this device has, after [modelId] was removed or [downloaded].
///
/// Languages are swapped in either order, so a removal that leaves none is
/// remembered until the next download. One whose configuration could not be
/// saved does not count, as a profile cannot name it yet. One that is only missing here does not
/// give way: the profile is synced, and another device may use it. A failure
/// is logged, as it does not undo what was done to the files.
Future<void> leaveRemovedTinyAsrLanguage(
  ProviderContainer container, {
  required String providerId,
  required String modelId,
  required bool downloaded,
}) async {
  if (!_isTinyAsr(modelId)) return;
  await container
      .read(_languageMovesProvider)
      .add(
        () => _leaveRemovedTinyAsrLanguage(
          container,
          providerId: providerId,
          modelId: modelId,
          downloaded: downloaded,
        ),
      );
}

/// Rows are removed and downloaded side by side, and each reads what the
/// others wrote down, so they take turns.
final _languageMovesProvider = Provider<_Turns>((ref) => _Turns());

class _Turns {
  Future<void> _last = Future.value();

  Future<void> add(Future<void> Function() action) =>
      _last = _last.then((_) => action());
}

Future<void> _leaveRemovedTinyAsrLanguage(
  ProviderContainer container, {
  required String providerId,
  required String modelId,
  required bool downloaded,
}) async {
  final logger = container.read(domainLoggerProvider);
  try {
    final settings = container.read(settingsDbProvider);
    final stored = await settings.itemByKey(removedTinyAsrLanguagesKey);
    final removed = {...?stored?.split(','), if (!downloaded) modelId};
    if (removed.isEmpty) return;
    if (!downloaded) {
      // First, so it is still known if moving the profile fails.
      await settings.saveSettingsItem(
        removedTinyAsrLanguagesKey,
        removed.join(','),
      );
    }

    final here = await container
        .read(tinyAsrModelRepositoryProvider)
        .availableIds();
    final configs = container.read(aiConfigRepositoryProvider);
    final ready = {
      for (final row in await configs.getConfigsByType(AiConfigType.model))
        if (row is AiConfigModel &&
            row.inferenceProviderId == providerId &&
            here.contains(row.providerModelId))
          row.providerModelId,
    };
    final own = tinyAsrModelFor(
      WidgetsBinding.instance.platformDispatcher.locale,
    ).id;
    final next = downloaded
        ? modelId
        : ready.contains(own)
        ? own
        : ready.firstOrNull;
    if (next == null) return;
    await useTinyAsrLanguage(
      configs: configs,
      providerId: providerId,
      modelId: next,
      replacing: removed.difference(here),
    );
    await settings.removeSettingsItem(removedTinyAsrLanguagesKey);
  } catch (error, stackTrace) {
    logger.error(
      LogDomain.speech,
      error,
      stackTrace: stackTrace,
      subDomain: 'leaveRemovedTinyAsrLanguage',
      message: 'Failed to move the TinyASR profile to another language',
    );
  }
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
