import 'dart:async';

import 'package:clock/clock.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/model_watch/model_watch_state.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/services/domain_logging.dart';

/// Where the models seen from each watched provider are kept: one
/// device-local settings row. It is not synced — each device asks for itself
/// and compares against what it saw itself. Whether a provider is watched is
/// not kept here: that is [AiConfigInferenceProvider.watchNewModels], which
/// is part of the provider and travels with it.
const modelWatchSettingsKey = 'AI_MODEL_WATCH';

/// Reads the models a provider lists right now.
typedef ProviderModelCatalogFetcher = Future<List<KnownModel>> Function(
  AiConfigInferenceProvider provider,
);

/// Watches the model catalogs of the providers the user asked to be told
/// about, and remembers which models are new since this device first looked.
///
/// The user's choice is the provider's own switch, shared by all their
/// devices; the record of what was seen, and so every notice, is this
/// device's alone. The record follows the switch: it is started when the
/// switch is found on and dropped when it is found off, wherever it was
/// flipped.
///
/// Watching a provider starts with a baseline — the first successful read
/// records everything and calls nothing new. Each later read marks the models
/// it had not recorded before as new, until the user marks them as seen.
///
/// Every change reads, alters and writes the one stored record, so changes run
/// one after another.
class ModelWatchService {
  new({
    required this._settingsDb,
    required this._configRepository,
    required this._fetchCatalog,
    required this._logger,
  });

  /// How long after the app starts the first check runs, so it does not
  /// compete with everything else a start does.
  static const startupDelay = Duration(seconds: 30);

  /// How often a running app checks again.
  static const checkInterval = Duration(hours: 3);

  /// The shortest time between two checks of one provider, so restarting the
  /// app several times in a row asks each provider once.
  static const minCheckInterval = Duration(hours: 1);

  static const _subDomain = 'modelWatch';

  final SettingsDb _settingsDb;
  final AiConfigRepository _configRepository;
  final ProviderModelCatalogFetcher _fetchCatalog;
  final DomainLogger _logger;

  // Synchronous: a change is announced as the last step of storing it, so
  // whoever awaited the change already sees its result.
  final _changes = StreamController<ModelWatchState>.broadcast(sync: true);
  ModelWatchState? _state;
  var _readFailed = false;

  /// The providers whose catalog is being read or stored right now, so two
  /// checks that overlap never ask one provider twice.
  final _reading = <String>{};

  /// How many times each provider's watch was started on this device in
  /// this session. A catalog asked for under one watch is no baseline for
  /// the next.
  final _watchStarts = <String, int>{};
  Future<void> _tail = Future<void>.value();

  /// The state after each change that altered it.
  Stream<ModelWatchState> get changes => _changes.stream;

  /// The stored state, read once and kept.
  ///
  /// A read that fails is logged and thrown, and not kept: "could not read"
  /// is not "nothing watched", so nothing is shown, raised, taken down or
  /// written on the strength of it, and the next call reads again. The first
  /// read to succeed after one that failed is announced on [changes], so
  /// whoever saw the failure learns the state without asking again.
  Future<ModelWatchState> load() async {
    final known = _state;
    if (known != null) return known;
    final String? stored;
    try {
      stored = await _settingsDb.itemByKey(modelWatchSettingsKey);
    } catch (error, stackTrace) {
      _readFailed = true;
      _logger.error(
        LogDomain.ai,
        error,
        stackTrace: stackTrace,
        subDomain: _subDomain,
        message: 'reading the watched providers failed',
      );
      rethrow;
    }
    // A change that ran during the read has already set the state.
    final state = _state ??= decodeModelWatchState(stored);
    if (_readFailed) {
      _readFailed = false;
      if (!_changes.isClosed) _changes.add(state);
    }
    return state;
  }

  /// Switches the watch of [providerId] on or off.
  ///
  /// The choice is stored on the provider, so it travels to the user's other
  /// devices; this device then follows it at once. A provider that is not
  /// there, or a choice that cannot be stored, is logged and changes nothing.
  Future<void> setWatched(String providerId, {required bool watched}) async {
    try {
      final provider = (await _providers())[providerId];
      if (provider == null) return;
      if (provider.watchNewModels != watched) {
        await _configRepository.saveConfig(
          provider.copyWith(watchNewModels: watched, updatedAt: clock.now()),
        );
      }
    } catch (error, stackTrace) {
      _logger.error(
        LogDomain.ai,
        error,
        stackTrace: stackTrace,
        subDomain: _subDomain,
        message: 'storing the choice to watch a provider failed',
      );
      return;
    }
    await _follow();
  }

  /// Brings this device's records in line with the providers' switches: a
  /// provider switched on gets an empty record, so its next check is a
  /// baseline; one switched off or deleted loses its record, here or on
  /// another device. The providers are read inside the write queue, so the
  /// records follow them as they are at that moment.
  Future<void> _follow() => _change((state) async {
    final providers = await _providers();
    return {
      for (final provider in providers.values)
        if (provider.watchNewModels)
          provider.id: state[provider.id] ?? _started(provider.id),
    };
  });

  /// An empty record for a watch of [providerId] that starts now.
  ProviderModelWatch _started(String providerId) {
    _watchStarts.update(providerId, (n) => n + 1, ifAbsent: () => 1);
    return const ProviderModelWatch();
  }

  /// Marks every new model of [providerId] as seen.
  Future<void> markSeen(String providerId) => _change((state) {
    final watch = state[providerId];
    if (watch == null) return state;
    return {...state, providerId: watch.markSeen()};
  });

  /// Follows the providers' switches, then reads the catalog of every
  /// watched provider that is due and records what is new. A provider whose
  /// catalog cannot be read is logged and left for the next check; this
  /// never throws.
  ///
  /// Providers are taken one at a time, each as it is configured and watched
  /// at that moment, and each answer is stored before the next provider is
  /// asked. A provider another check is reading or storing is left to that
  /// check, so no two checks ever answer for the same provider. An answer is
  /// dropped when, by the time it arrives, the provider's watch was started
  /// anew, switched off, or the provider was removed or moved to another
  /// endpoint: what it lists is no measure for the watch as it is now. A
  /// provider that is still watched is then asked again.
  Future<void> checkDue() async {
    var again = false;
    final now = clock.now();
    try {
      await _follow();
      for (final id in (await load()).keys) {
        if (await _check(id, now)) again = true;
      }
    } catch (error, stackTrace) {
      _logger.error(
        LogDomain.ai,
        error,
        stackTrace: stackTrace,
        subDomain: _subDomain,
        message: 'checking the watched providers failed',
      );
    }
    if (again) await checkDue();
  }

  /// Reads and records the catalog of the provider [id] if it is due.
  /// Answers whether the provider should be asked again at once, because
  /// what came back was for an earlier watch or another endpoint.
  Future<bool> _check(String id, DateTime now) async {
    final provider = (await _providers())[id];
    // The watch as it is now, read with nothing awaited before the request:
    // one switched off while an earlier provider answered is not asked.
    final watch = _state?[id];
    if (provider == null ||
        !provider.watchNewModels ||
        watch == null ||
        watch.checkedWithin(minCheckInterval, now) ||
        !ProviderConfig.supportsDynamicCatalog(
          provider.inferenceProviderType,
        ) ||
        !_reading.add(id)) {
      return false;
    }
    final watchStart = _watchStarts[id];
    final source = _source(provider);
    var again = false;
    try {
      final catalog = [
        for (final model in await _fetchCatalog(provider))
          (id: model.providerModelId, name: model.name),
      ];
      await _change((state) async {
        final watch = state[id];
        if (watch == null) return state;
        // Read here, inside the queue and right before the answer is
        // stored, so nothing waits between this look and the write.
        final current = (await _providers())[id];
        if (current == null || !current.watchNewModels) return state;
        if (_source(current) != source || _watchStarts[id] != watchStart) {
          again = true;
          return state;
        }
        return {
          ...state,
          id: watch.recordCatalog(catalog, now, source: source),
        };
      });
    } catch (error, stackTrace) {
      _logger.error(
        LogDomain.ai,
        error,
        stackTrace: stackTrace,
        subDomain: _subDomain,
        message:
            'reading the model catalog of a '
            '${provider.inferenceProviderType.name} provider failed',
      );
      // A watch started anew while this request was out was skipped by its
      // own first check; it still needs its baseline.
      again = _watchStarts[id] != watchStart;
    } finally {
      _reading.remove(id);
    }
    return again;
  }

  /// The configured inference providers as they are now, by id.
  Future<Map<String, AiConfigInferenceProvider>> _providers() async => {
    for (final provider in (await _configRepository.getConfigsByType(
      AiConfigType.inferenceProvider,
    )).whereType<AiConfigInferenceProvider>())
      provider.id: provider,
  };

  /// Which catalog a read of [provider] comes from: its kind and endpoint.
  /// Trailing slashes are left out, as they are when the request is built:
  /// tidying the URL is not a move to another server.
  static String _source(AiConfigInferenceProvider provider) {
    final type = provider.inferenceProviderType;
    final typed = provider.baseUrl.trim();
    final baseUrl = typed.isEmpty
        ? ProviderConfig.getDefaultBaseUrl(type)
        : typed;
    return '${type.name}|${baseUrl.replaceAll(RegExp(r'/+$'), '')}';
  }

  /// Closes [changes]. Changes still queued finish without announcing.
  Future<void> dispose() => _changes.close();

  /// Runs [alter] on the current state after every change queued before it,
  /// then stores and announces the result if it differs. A state that cannot
  /// be read or stored is logged and changes nothing.
  Future<void> _change(
    FutureOr<ModelWatchState> Function(ModelWatchState state) alter,
  ) {
    final done = _tail.then((_) async {
      try {
        final before = await load();
        final after = await alter(before);
        if (modelWatchStatesEqual(before, after)) return;
        // Stored before it is kept or announced: a write that fails leaves
        // everything as it was, so the same choice can simply be made again
        // — and a watch the user switched off is never shown as off while it
        // is still stored as on.
        await _settingsDb.saveSettingsItem(
          modelWatchSettingsKey,
          encodeModelWatchState(after),
        );
        _state = after;
        if (!_changes.isClosed) _changes.add(after);
      } catch (error, stackTrace) {
        _logger.error(
          LogDomain.ai,
          error,
          stackTrace: stackTrace,
          subDomain: _subDomain,
          message: 'changing the watched providers failed',
        );
      }
    });
    _tail = done;
    return done;
  }
}
