import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderFamily;
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/model_watch/model_watch_service.dart';
import 'package:lotti/features/ai/model_watch/model_watch_state.dart';
import 'package:lotti/features/ai/providers/model_catalog_repository_providers.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/state/settings/ai_config_by_type_controller.dart';
import 'package:lotti/providers/service_providers.dart';

/// The one [ModelWatchService] of the app.
final modelWatchServiceProvider = Provider<ModelWatchService>((ref) {
  final service = ModelWatchService(
    settingsDb: ref.watch(settingsDbProvider),
    configRepository: ref.watch(aiConfigRepositoryProvider),
    fetchCatalog: (provider) => fetchProviderModelCatalog(ref, provider),
    logger: ref.watch(domainLoggerProvider),
  );
  ref.onDispose(service.dispose);
  return service;
}, name: 'modelWatchServiceProvider');

/// Checks the watched providers shortly after the app starts and every few
/// hours while it runs. The app shell holds it for as long as it is mounted,
/// whichever page is open; nothing else needs to.
final modelWatchSchedulerProvider = Provider<void>((ref) {
  // The service is asked for when a timer fires, not before: holding the
  // schedule costs nothing until a check is due. A check reports its own
  // failures and never throws, so nothing is lost by a timer having no one
  // to hand its future to.
  Future<void> check() => ref.read(modelWatchServiceProvider).checkDue();
  final startup = Timer(ModelWatchService.startupDelay, check);
  final periodic = Timer.periodic(
    ModelWatchService.checkInterval,
    (_) => check(),
  );
  ref.onDispose(() {
    startup.cancel();
    periodic.cancel();
  });
}, name: 'modelWatchSchedulerProvider');

/// What this device has seen from each watched provider, and what is new.
final modelWatchControllerProvider =
    AsyncNotifierProvider<ModelWatchController, ModelWatchState>(
      ModelWatchController.new,
      name: 'modelWatchControllerProvider',
      // A read that failed is not tried again from here: the next check
      // reads again, and the service announces what it finds.
      retry: (_, _) => null,
    );

/// Shows the [ModelWatchService]'s state and takes the user's choices to it.
///
/// While the stored state cannot be read this is an error, not an empty
/// state: nothing is watched, shown as new or taken down on a guess.
class ModelWatchController extends AsyncNotifier<ModelWatchState> {
  late ModelWatchService _service;

  /// How many of this controller's own switch changes are under way. They
  /// follow the switch themselves, and wait for it.
  var _switching = 0;

  @override
  Future<ModelWatchState> build() {
    _service = ref.watch(modelWatchServiceProvider);
    final changes = _service.changes.listen(
      (next) => state = AsyncData(next),
    );
    ref
      ..onDispose(changes.cancel)
      // A switch flipped on another device arrives with the provider: this
      // device then follows it at once instead of at its next scheduled
      // check.
      ..listen(
        aiConfigByTypeControllerProvider(AiConfigType.inferenceProvider),
        (previous, next) {
          final before = _watchedIds(previous);
          final after = _watchedIds(next);
          if (_switching > 0 || before == null || after == null) return;
          if (!const SetEquality<String>().equals(before, after)) {
            _service.checkDue();
          }
        },
      );
    return _service.load();
  }

  static Set<String>? _watchedIds(AsyncValue<List<AiConfig>>? configs) =>
      switch (configs?.value) {
        null => null,
        final list => {
          for (final provider in list.whereType<AiConfigInferenceProvider>())
            if (provider.watchNewModels) provider.id,
        },
      };

  /// Switches the watch of [providerId] on or off, for all the user's
  /// devices. Switching on looks at the provider's catalog at once, so this
  /// device has a baseline to compare the next check with.
  Future<void> setWatched(String providerId, {required bool watched}) async {
    _switching++;
    try {
      await _service.setWatched(providerId, watched: watched);
      if (watched) await _service.checkDue();
    } finally {
      _switching--;
    }
  }

  /// Marks every new model of [providerId] as seen.
  Future<void> markSeen(String providerId) => _service.markSeen(providerId);
}

/// What this device knows about the models of one provider, by its id, or
/// null while it keeps no record of that provider — it is not watched, or
/// its switch was only just found on.
final ProviderFamily<ProviderModelWatch?, String> providerModelWatchProvider =
    Provider.family<ProviderModelWatch?, String>(
      (ref, providerId) =>
          ref.watch(modelWatchControllerProvider).value?[providerId],
      name: 'providerModelWatchProvider',
    );
