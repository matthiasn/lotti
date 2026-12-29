import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';

final lottiAiConnectionProvider = Provider<LottiAiConnection>(
  (ref) => LottiAiConnection(
    repository: ref.watch(aiConfigRepositoryProvider),
    domainLogger: ref.watch(domainLoggerProvider),
  ),
  name: 'lottiAiConnectionProvider',
);

/// Turns the AI of a Lotti account on and off on this device.
///
/// On, there is a provider ([lottiAiProviderId]) with its models and its
/// profile ([profileLottiId]), as after setting up any other. Their rows sync
/// like all AI settings; the credential, this device's sign-in, never does.
/// Off, only the credential goes: other devices may still be signed in.
class LottiAiConnection {
  new({required this._repository, required this._domainLogger});

  final AiConfigRepository _repository;
  final DomainLogger _domainLogger;

  /// Turns run one at a time, in the order they were asked for, so signing
  /// out while the AI is being set up ends with it off.
  Future<void> _last = Future.value();

  /// Sets the AI up at [baseUrl] with the session [token], unless
  /// [stillWanted] says by its turn that the sign-in has changed.
  Future<void> connect({
    required String baseUrl,
    required String token,
    required bool Function() stillWanted,
  }) => _inTurn(() async {
    if (!stillWanted()) return;
    final held = await _repository.getConfigById(lottiAiProviderId);
    final provider = held is AiConfigInferenceProvider ? held : null;
    if (provider == null || provider.baseUrl != baseUrl) {
      await _repository.saveConfig(
        AiConfig.inferenceProvider(
          id: lottiAiProviderId,
          baseUrl: baseUrl,
          apiKey: token,
          name: ProviderConfig.getDefaultName(InferenceProviderType.lotti),
          createdAt: provider?.createdAt ?? clock.now(),
          inferenceProviderType: InferenceProviderType.lotti,
        ),
      );
    } else {
      await _repository.setDeviceApiKey(lottiAiProviderId, token);
    }
    await _addMissingModels();
    // Signing in asks for the AI, so a profile deleted earlier comes back.
    // While it was on, a deletion is the user's word.
    if (!(provider?.isUsable ?? false)) {
      await _repository.restoreConfig(profileLottiId);
    }
    final profiles = ProfileSeedingService(
      aiConfigRepository: _repository,
      domainLogger: _domainLogger,
    );
    await profiles.seedDefaults();
    await profiles.upgradeExisting();
  });

  /// Takes the credential away; nothing is deleted.
  Future<void> disconnect() =>
      _inTurn(() => _repository.setDeviceApiKey(lottiAiProviderId, ''));

  /// Creates the models that have no row. Unlike the startup backfill, this
  /// brings back ones deleted together with the provider, whose id, and so
  /// theirs, is always the same. One the user deleted keeps its row.
  Future<void> _addMissingModels() async {
    for (final model in lottiAiModels) {
      final id = generateModelId(lottiAiProviderId, model.providerModelId);
      if (await _repository.getConfigById(id, includeDeleted: true) != null) {
        continue;
      }
      await _repository.saveConfig(
        model.toAiConfigModel(id: id, inferenceProviderId: lottiAiProviderId),
      );
    }
  }

  Future<void> _inTurn(Future<void> Function() turn) {
    final run = _last.then((_) => turn());
    _last = run.catchError((Object _) {});
    return run;
  }
}
