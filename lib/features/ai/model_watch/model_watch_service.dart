import 'dart:async';

import 'package:clock/clock.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/model_watch/model_watch_state.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/services/domain_logging.dart';

/// Where the watched providers and the models seen from them are kept: one
/// device-local settings row. It is not synced — each device asks for itself
/// and compares against what it saw itself.
const modelWatchSettingsKey = 'AI_MODEL_WATCH';

/// Reads the models a provider lists right now.
typedef ProviderModelCatalogFetcher = Future<List<KnownModel>> Function(
  AiConfigInferenceProvider provider,
);

/// Watches the model catalogs of the providers the user asked to be told
/// about, and remembers which models are new since it first looked.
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

  /// The providers whose catalog is being read right now, so two checks
  /// that overlap never ask one provider twice.
  final _reading = <String>{};

  /// How many times each provider's watch was started in this session. A
  /// catalog asked for under one watch is no baseline for the next.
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

  /// Starts or stops watching [providerId].
  ///
  /// Starting always begins from nothing recorded, so the next check is a
  /// baseline even for a provider watched before: what it listed back then is
  /// no measure of what is new now. Stopping forgets the provider's record.
  Future<void> setWatched(String providerId, {required bool watched}) {
    if (watched) {
      _watchStarts.update(providerId, (n) => n + 1, ifAbsent: () => 1);
    }
    return _change((state) {
      if (watched == state.containsKey(providerId)) return state;
      return watched
          ? {...state, providerId: const ProviderModelWatch()}
          : (Map.of(state)..remove(providerId));
    });
  }

  /// Marks every new model of [providerId] as seen.
  Future<void> markSeen(String providerId) => _change((state) {
    final watch = state[providerId];
    if (watch == null) return state;
    return {...state, providerId: watch.markSeen()};
  });

  /// Reads the catalog of every watched provider that is due and records what
  /// is new. A provider whose catalog cannot be read is logged and left for
  /// the next check; this never throws. A watched provider that is no longer
  /// configured is forgotten, so the record does not outlive it.
  ///
  /// The catalogs are read before the change is queued, and applied to the
  /// state as it is by then: a switch flipped while a provider answers is
  /// neither held up nor written over. A provider another check is already
  /// reading is left to that check. A catalog that was asked for before the
  /// provider's watch was started anew is dropped — it may predate a model
  /// the new watch must not call new — and the provider is asked again, as
  /// it is when such a request fails.
  Future<void> checkDue() async {
    final catalogs =
        <String, ({List<CatalogModel> models, String source, int? watch})>{};
    var outdated = false;
    var restarted = false;
    final gone = <String>{};
    final now = clock.now();
    try {
      final state = await load();
      if (state.isEmpty) return;
      final providers = [
        ...(await _configRepository.getConfigsByType(
          AiConfigType.inferenceProvider,
        )).whereType<AiConfigInferenceProvider>(),
      ];
      final configured = {for (final provider in providers) provider.id};
      gone.addAll(state.keys.where((id) => !configured.contains(id)));
      for (final provider in providers) {
        // Read as it is now, not as it was when this check began: a watch
        // switched off while an earlier provider answered is not asked.
        final watch = _state?[provider.id];
        final type = provider.inferenceProviderType;
        if (watch == null ||
            watch.checkedWithin(minCheckInterval, now) ||
            !ProviderConfig.supportsDynamicCatalog(type) ||
            !_reading.add(provider.id)) {
          continue;
        }
        final baseUrl = provider.baseUrl.trim();
        final watchStart = _watchStarts[provider.id];
        try {
          catalogs[provider.id] = (
            models: [
              for (final model in await _fetchCatalog(provider))
                (id: model.providerModelId, name: model.name),
            ],
            source:
                '${type.name}|'
                '${baseUrl.isEmpty ? ProviderConfig.getDefaultBaseUrl(type) : baseUrl}',
            watch: watchStart,
          );
        } catch (error, stackTrace) {
          _logger.error(
            LogDomain.ai,
            error,
            stackTrace: stackTrace,
            subDomain: _subDomain,
            message:
                'reading the model catalog of a '
                '${type.name} provider failed',
          );
          // A watch started anew while this request was out was skipped by
          // its own first check; it still needs its baseline.
          if (_watchStarts[provider.id] != watchStart) restarted = true;
        } finally {
          _reading.remove(provider.id);
        }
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
    if (catalogs.isEmpty && gone.isEmpty) {
      if (restarted) await checkDue();
      return;
    }
    await _change((state) {
      outdated = false;
      return {
        for (final MapEntry(:key, :value) in state.entries)
          if (!gone.contains(key))
            key: switch (catalogs[key]) {
              final catalog? when catalog.watch == _watchStarts[key] =>
                value.recordCatalog(
                  catalog.models,
                  now,
                  source: catalog.source,
                ),
              final _? => () {
                outdated = true;
                return value;
              }(),
              null => value,
            },
      };
    });
    if (outdated || restarted) await checkDue();
  }

  /// Closes [changes]. Changes still queued finish without announcing.
  Future<void> dispose() => _changes.close();

  /// Runs [alter] on the current state after every change queued before it,
  /// then stores and announces the result if it differs. A state that cannot
  /// be read or stored is logged and changes nothing.
  Future<void> _change(
    ModelWatchState Function(ModelWatchState state) alter,
  ) {
    final done = _tail.then((_) async {
      try {
        final before = await load();
        final after = alter(before);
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
