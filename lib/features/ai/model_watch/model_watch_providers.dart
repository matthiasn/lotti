import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderFamily;
import 'package:lotti/features/ai/model_watch/model_watch_service.dart';
import 'package:lotti/features/ai/model_watch/model_watch_state.dart';
import 'package:lotti/features/ai/providers/model_catalog_repository_providers.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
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
/// hours while it runs. Alive for as long as the app, once anything watches
/// it — the banner dock's new-model source does, which the shell mounts on
/// its main tabs. The settings pages do not: they only show what was found.
final modelWatchSchedulerProvider = Provider<void>((ref) {
  final service = ref.watch(modelWatchServiceProvider);
  // A check reports its own failures and never throws, so nothing is lost by
  // a timer having no one to hand its future to.
  final startup = Timer(ModelWatchService.startupDelay, service.checkDue);
  final periodic = Timer.periodic(
    ModelWatchService.checkInterval,
    (_) => service.checkDue(),
  );
  ref.onDispose(() {
    startup.cancel();
    periodic.cancel();
  });
}, name: 'modelWatchSchedulerProvider');

/// The watched providers of this device and what is new from each.
final modelWatchControllerProvider =
    AsyncNotifierProvider<ModelWatchController, ModelWatchState>(
      ModelWatchController.new,
      name: 'modelWatchControllerProvider',
      // Loading reports its own failures and answers with nothing watched;
      // what is left is a missing service, which trying again cannot mend.
      retry: (_, _) => null,
    );

/// Shows the [ModelWatchService]'s state and takes the user's choices to it.
class ModelWatchController extends AsyncNotifier<ModelWatchState> {
  late ModelWatchService _service;

  @override
  Future<ModelWatchState> build() {
    _service = ref.watch(modelWatchServiceProvider);
    final changes = _service.changes.listen(
      (next) => state = AsyncData(next),
    );
    ref.onDispose(changes.cancel);
    return _service.load();
  }

  /// Starts or stops watching [providerId]. Starting looks at the provider's
  /// catalog at once, so there is a baseline to compare the next check with.
  Future<void> setWatched(String providerId, {required bool watched}) async {
    await _service.setWatched(providerId, watched: watched);
    if (watched) await _service.checkDue();
  }

  /// Marks every new model of [providerId] as seen.
  Future<void> markSeen(String providerId) => _service.markSeen(providerId);
}

/// What this device knows about the models of one provider, by its id, or
/// null while that provider is not watched.
final ProviderFamily<ProviderModelWatch?, String> providerModelWatchProvider =
    Provider.family<ProviderModelWatch?, String>(
      (ref, providerId) =>
          ref.watch(modelWatchControllerProvider).value?[providerId],
      name: 'providerModelWatchProvider',
    );
