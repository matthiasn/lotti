import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agent_wake_cadence.dart';
import 'package:lotti/features/ai/model/ai_runtime_settings.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/providers/local_preferences.dart';

/// The explicit device-wide fallback for otherwise unconfigured inference.
final defaultInferenceProfileControllerProvider =
    AsyncNotifierProvider<DefaultInferenceProfileController, String?>(
      DefaultInferenceProfileController.new,
      name: 'defaultInferenceProfileControllerProvider',
    );

class DefaultInferenceProfileController extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async {
    try {
      return await ref.watch(aiConfigRepositoryProvider).getDefaultProfileId();
    } on Object {
      // A failed preference read must not prevent choosing a new default.
      return null;
    }
  }

  Future<void> _pendingSave = Future<void>.value();

  /// Serializes choices and publishes only persisted values. A failed save
  /// leaves the last choice visible and does not block subsequent changes.
  Future<void> selectProfile(String? profileId) {
    final save = _pendingSave.then((_) async {
      await future;
      await ref.read(aiConfigRepositoryProvider).setDefaultProfileId(profileId);
      if (ref.mounted) state = AsyncData(profileId);
    });
    _pendingSave = save.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return save;
  }
}

/// Holds device-local AI runtime settings and persists user changes.
final aiRuntimeSettingsControllerProvider =
    NotifierProvider<AiRuntimeSettingsController, AiRuntimeSettings>(
      AiRuntimeSettingsController.new,
      name: 'aiRuntimeSettingsControllerProvider',
    );

/// Loads, exposes, and persists the device-local AI runtime settings.
class AiRuntimeSettingsController extends Notifier<AiRuntimeSettings> {
  int? _concurrency;
  AgentWakeCadence? _cadence;

  @override
  AiRuntimeSettings build() => AiRuntimeSettings.fromStored(
    agentWakeConcurrency:
        _concurrency?.toString() ??
        ref.watchInitialSetting(
          agentWakeConcurrencySettingsKey,
          source: 'agentWakeConcurrency',
        ),
    defaultWakeCadence:
        _cadence?.name ??
        ref.watchInitialSetting(
          defaultAgentWakeCadenceSettingsKey,
          source: 'defaultWakeCadence',
        ),
  );

  /// Updates and persists the maximum number of concurrent agent wakes.
  Future<void> setAgentWakeConcurrency(int value) {
    final next = state.copyWith(agentWakeConcurrency: value);
    _concurrency = next.agentWakeConcurrency;
    state = next;
    return ref.savePreference(
      agentWakeConcurrencySettingsKey,
      next.agentWakeConcurrency.toString(),
      source: 'agentWakeConcurrency',
    );
  }

  /// Sets the wake cadence used when neither task nor category specifies one.
  Future<void> setDefaultWakeCadence(AgentWakeCadence cadence) {
    _cadence = cadence;
    state = state.copyWith(defaultWakeCadence: cadence);
    return ref.savePreference(
      defaultAgentWakeCadenceSettingsKey,
      cadence.name,
      source: 'defaultWakeCadence',
    );
  }
}
