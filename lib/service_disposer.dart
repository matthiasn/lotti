import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:lotti/database/agents/agent_database.dart';
import 'package:lotti/database/common.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/day_processing_db.dart';
import 'package:lotti/database/editor_db.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/database/history_db.dart';
import 'package:lotti/database/notifications_db.dart';
import 'package:lotti/database/onboarding_metrics_db.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/ai/database/embedding_store.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/service/embedding_service.dart';
import 'package:lotti/features/ai_consumption/database/consumption_database.dart';
import 'package:lotti/features/habits/service/habit_auto_completion_notifier.dart';
import 'package:lotti/features/habits/service/habit_auto_completion_service.dart';
import 'package:lotti/features/sync/backfill/backfill_request_service.dart';
import 'package:lotti/features/sync/backfill/sync_recovery_service.dart';
import 'package:lotti/features/sync/isolate/isolate_apply_loop.dart';
import 'package:lotti/features/sync/media/media_repair_service.dart';
import 'package:lotti/features/sync/sync_service.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/services/service_disposal_failure.dart';
import 'package:lotti/services/time_service.dart';

export 'package:lotti/services/service_disposal_failure.dart';

/// Default deadline for best-effort cleanup. Dependency-sensitive drains opt
/// out because timing out a Future does not stop it from using its stores.
const _perOperationTimeout = Duration(seconds: 3);

/// Disposes long-running services and databases in dependency-safe order.
///
/// Cleanup failures are guarded independently. Services still using the
/// databases or outbox drain without deadlines. Best-effort cleanup steps
/// have individual deadlines. Every failure is
/// logged and also returned, so a caller that must know the generation
/// really closed (a backup) can refuse to proceed, while shutdown and profile
/// switches simply carry on.
///
/// Order matters:
/// 1. Drain active writes and stop periodic services
/// 2. Stop the outbox (depends on MatrixService being alive)
/// 3. Stop Matrix sync and close its FFI-backed database
/// 4. Close the ObjectBox embedding store (no FFI-callback issue, safe on macOS)
/// 5. Close repositories that own private Drift databases
/// 6. Close all registered application Drift databases
class ServiceDisposer {
  new(this._getIt, this._logError);

  final GetIt _getIt;
  final void Function(dynamic error, StackTrace stackTrace, String service)
  _logError;

  final List<ServiceDisposalFailure> _failures = [];

  /// Disposes all services and databases, returning every one that did not
  /// dispose cleanly. An empty list means each registered service and
  /// database finished closing (within its deadline where one applies).
  Future<List<ServiceDisposalFailure>> disposeAll() async {
    _failures.clear();
    await _disposeServices();
    await _disposeDatabases();
    return List.unmodifiable(_failures);
  }

  Future<void> _disposeServices() async {
    // A running timer stops with the app, and its end is written first,
    // while the journal and the outbox are still open: otherwise the entry
    // keeps the end of its last autosave, and the time since is lost
    // (`specs/tla/RunningTimer.tla`, ShutdownPersists). Drained, not timed
    // out: a timeout would leave the write running against the stores
    // closed below.
    await _disposeAsyncSafely<TimeService>(
      (s) => s.stop(),
      'TimeService',
      timeout: null,
    );

    // Recovery can still enqueue a resend or a burn marker. Drain it before
    // closing the outbox and the stores whose durable intents it reconciles.
    // A timeout would leave that work running against closed dependencies.
    await _disposeAsyncSafely<SyncRecoveryService>(
      (s) => s.dispose(),
      'SyncRecoveryService',
      timeout: null,
    );

    // 1. Stop periodic background services.
    // Stop both producers before waiting for either. Already-started writes
    // need the journal and the notification store until they settle.
    await Future.wait<void>([
      _disposeAsyncSafely<HabitAutoCompletionNotifier>(
        (s) => s.dispose(),
        'HabitAutoCompletionNotifier',
        timeout: null,
      ),
      _disposeAsyncSafely<HabitAutoCompletionService>(
        (s) => s.dispose(),
        'HabitAutoCompletionService',
        timeout: null,
      ),
    ]);

    await _disposeAsyncSafely<BackfillRequestService>(
      (s) => s.stopAndDrain(),
      'BackfillRequestService',
      timeout: null,
    );

    await _disposeAsyncSafely<MediaRepairService>(
      (s) => s.stopAndDrain(),
      'MediaRepairService',
      timeout: null,
    );

    await _disposeAsyncSafely<EmbeddingService>(
      (s) => s.stop(),
      'EmbeddingService',
    );

    // The UI isolate's apply loop: a batch it already leased finishes and
    // settles while the journal, the outbox it can answer through and the
    // sync isolate's host are all still open; no new lease starts after.
    await _disposeAsyncSafely<IsolateApplyLoop>(
      (loop) => loop.dispose(),
      'IsolateApplyLoop',
      timeout: null,
    );

    // 2. Dispose OutboxService (depends on the sync service).
    await _disposeAsyncSafely<OutboxService>(
      (s) => s.dispose(),
      'OutboxService',
    );

    // 3. Dispose the sync service: the isolate proxy and its
    // subscriptions; the worker goes with the host when getIt resets.
    await _disposeAsyncSafely<SyncService>(
      (s) => s.dispose(),
      'MatrixService',
    );

    // 4. Close the ObjectBox embedding store. ObjectBox holds a native lock
    // file and does not register Dart NativeFinalizers, so it's safe to close
    // on macOS — unlike Drift/sqlite which is deferred to _disposeDatabases.
    _disposeSyncSafely<EmbeddingStore>(
      (s) => s.close(),
      'EmbeddingStore',
    );
  }

  Future<void> _disposeDatabases() async {
    // 5. Close repositories that own databases not registered directly.
    await _disposeAsyncSafely<AiConfigRepository>(
      (repository) => repository.close(),
      'AiConfigRepository',
    );

    // 6. Close every registered Drift database so no native handle is left
    // for a Dart finalizer to release after the Flutter engine starts tearing
    // down FFI callback metadata. Each one refreshes its planner statistics
    // on the way out (see optimizeAndClose): shutdown is the one moment that
    // work costs the user nothing.
    await _disposeAsyncSafely<JournalDb>(
      optimizeAndClose,
      'JournalDb',
    );
    await _disposeAsyncSafely<SyncDatabase>(
      optimizeAndClose,
      'SyncDatabase',
    );
    await _disposeAsyncSafely<AgentDatabase>(
      optimizeAndClose,
      'AgentDatabase',
    );
    await _disposeAsyncSafely<EditorDb>(
      optimizeAndClose,
      'EditorDb',
    );
    await _disposeAsyncSafely<Fts5Db>(optimizeAndClose, 'Fts5Db');
    await _disposeAsyncSafely<ConsumptionDatabase>(
      optimizeAndClose,
      'ConsumptionDatabase',
    );
    await _disposeAsyncSafely<NotificationsDb>(
      optimizeAndClose,
      'NotificationsDb',
    );
    await _disposeAsyncSafely<OnboardingMetricsDb>(
      optimizeAndClose,
      'OnboardingMetricsDb',
    );
    await _disposeAsyncSafely<HistoryDb>(optimizeAndClose, 'HistoryDb');
    await _disposeAsyncSafely<DayProcessingDb>(
      optimizeAndClose,
      'DayProcessingDb',
    );
    await _disposeAsyncSafely<SettingsDb>(
      optimizeAndClose,
      'SettingsDb',
    );
  }

  void _disposeSyncSafely<T extends Object>(
    void Function(T) action,
    String name,
  ) {
    if (!_getIt.isRegistered<T>()) return;
    try {
      action(_getIt<T>());
    } catch (e, s) {
      _recordFailure(e, s, name);
    }
  }

  Future<void> _disposeAsyncSafely<T extends Object>(
    Future<void> Function(T) action,
    String name, {
    Duration? timeout = _perOperationTimeout,
  }) async {
    if (!_getIt.isRegistered<T>()) return;
    try {
      final future = action(_getIt<T>());
      await (timeout == null ? future : future.timeout(timeout));
    } catch (e, s) {
      _recordFailure(e, s, name);
    }
  }

  void _recordFailure(Object error, StackTrace stackTrace, String service) {
    _failures.add(
      ServiceDisposalFailure(
        service: service,
        error: error,
        stackTrace: stackTrace,
      ),
    );
    _logError(error, stackTrace, service);
  }
}
