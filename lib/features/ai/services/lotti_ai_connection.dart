import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/state/ai_runtime_settings_controller.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';

final lottiAiConnectionProvider = Provider<LottiAiConnection>(
  (ref) => LottiAiConnection(
    repository: ref.watch(aiConfigRepositoryProvider),
    domainLogger: ref.watch(domainLoggerProvider),
    selectDefaultProfile: (id) => ref
        .read(defaultInferenceProfileControllerProvider.notifier)
        .selectProfile(id),
  ),
  name: 'lottiAiConnectionProvider',
);

/// Turns the AI of a Lotti account on and off on this device.
///
/// On, there is a provider ([lottiAiProviderId]) with its models and its
/// profile ([profileLottiId]), as after setting up any other. Their rows sync
/// like all AI settings; the credential, this device's sign-in, never does.
/// Off, only the credential goes: other devices may still be signed in.
///
/// What has no profile of its own runs on the Settings default. That is the
/// account's AI where the user has chosen none, for as long as it is on.
class LottiAiConnection {
  new({
    required this._repository,
    required this._domainLogger,
    required this._selectDefaultProfile,
  });

  final AiConfigRepository _repository;
  final DomainLogger _domainLogger;
  final Future<void> Function(String? id) _selectDefaultProfile;

  /// Turns run one at a time, in the order they were asked for, so signing
  /// out while the AI is being set up ends with it off.
  Future<void> _last = Future.value();

  /// Turning the AI on stopped halfway, so the next try has to finish it even
  /// though the provider has its credential by then.
  bool _unfinished = false;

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
    final turnsOn = _unfinished || !(provider?.isUsable ?? false);
    _unfinished = turnsOn;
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
    if (turnsOn) await _repository.restoreConfig(profileLottiId);
    final profiles = ProfileSeedingService(
      aiConfigRepository: _repository,
      domainLogger: _domainLogger,
    );
    await profiles.seedDefaults();
    await profiles.upgradeExisting();
    if (turnsOn && await _repository.getDefaultProfileId() == null) {
      await _selectDefaultProfile(profileLottiId);
    }
    _unfinished = false;
  });

  /// Takes the credential away; nothing is deleted. A default that can't answer
  /// any more goes too, so that the next provider can take its place.
  Future<void> disconnect() => _inTurn(() async {
    await _repository.setDeviceApiKey(lottiAiProviderId, '');
    if (await _repository.getDefaultProfileId() == profileLottiId) {
      await _selectDefaultProfile(null);
    }
  });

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
