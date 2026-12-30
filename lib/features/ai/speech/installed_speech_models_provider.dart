import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/model_files/pinned_model_files.dart';
import 'package:lotti/features/ai/speech/sherpa_model_repository.dart';
import 'package:lotti/features/ai/speech/speech_model_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';

/// Every embedded engine's models on this device, by provider type. An id is
/// unique across the engines.
final _speechModelRepositoryProviders =
    <InferenceProviderType, Provider<SpeechModelRepository>>{
      InferenceProviderType.sherpa: sherpaModelRepositoryProvider,
      InferenceProviderType.tinyAsr: tinyAsrModelRepositoryProvider,
    };

/// Device-local readiness, refreshed after explicit model changes. Synced
/// configuration rows are not evidence that this device can transcribe.
final installedSpeechModelIdsProvider = FutureProvider<Set<String>>((
  ref,
) async {
  final repositories = [
    for (final provider in _speechModelRepositoryProviders.values)
      ref.watch(provider),
  ];
  return {
    for (final repository in repositories)
      for (final PinnedModel(:id) in repository.models)
        if (await repository.isAvailable(id)) id,
  };
});

/// Whether a provider of a type can run a model here: always for one behind
/// a server, and once its verified files are on this device for an embedded
/// one.
final speechModelRunsHereProvider =
    Provider<Future<bool> Function(InferenceProviderType type, String modelId)>(
      (ref) => (type, modelId) async {
        final repository = _speechModelRepositoryProviders[type];
        return repository == null ||
            await ref.read(repository).isAvailable(modelId);
      },
      name: 'speechModelRunsHereProvider',
    );

/// Announces that this device's local speech capabilities changed, so
/// paired devices learn which models it can now transcribe with.
///
/// A no-op until the composition root wires it to the sync feature's
/// node-profile broadcast; the AI feature does not depend on sync.
final localNodeCapabilitiesChangedProvider = Provider<Future<void> Function()>(
  (ref) => () async {},
  name: 'localNodeCapabilitiesChangedProvider',
);

/// Whether resolving availability for [models] needs the installed-model
/// probe at all: true only when at least one of them routes through an
/// embedded provider.
///
/// The probe ([installedSpeechModelIdsProvider]) verifies every downloaded
/// speech model once per process by hashing its files, a gigabyte-scale read
/// on a device with Whisper installed. A caller whose candidates are all
/// cloud or text models must not wait on it: the answer cannot change which
/// of those models it may offer.
bool needsSpeechModelAvailability({
  required Iterable<AiConfigModel> models,
  required Iterable<AiConfigInferenceProvider> providers,
}) {
  final embeddedProviderIds = {
    for (final provider in providers)
      if (provider.inferenceProviderType.isEmbedded) provider.id,
  };
  if (embeddedProviderIds.isEmpty) return false;
  return models.any(
    (model) => embeddedProviderIds.contains(model.inferenceProviderId),
  );
}

/// Models usable on this device. Synced configurations preserve profile
/// references, but only verified local files make an embedded model available.
/// Wait for provider identity before admitting a configuration: the provider
/// and model streams can resolve in either order.
List<AiConfigModel> modelsAvailableOnDevice({
  required Iterable<AiConfigModel> models,
  required Iterable<AiConfigInferenceProvider> providers,
  required Set<String> installedSpeechModelIds,
}) {
  final providerTypes = {
    for (final provider in providers)
      provider.id: provider.inferenceProviderType,
  };
  return models.where((model) {
    final type = providerTypes[model.inferenceProviderId];
    return type != null &&
        (!type.isEmbedded ||
            installedSpeechModelIds.contains(model.providerModelId));
  }).toList();
}
