import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/database/maintenance.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/logging_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/notification_service.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/services/secure_storage.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/services/vector_clock_service.dart';

/// Provides the shared [Maintenance] service. Must be overridden in [ProviderScope].
final maintenanceProvider = Provider<Maintenance>(
  (ref) => throw UnimplementedError(
    'maintenanceProvider must be overridden before use.',
  ),
  name: 'maintenanceProvider',
);

/// Provides the shared [JournalDb] instance. Must be overridden in [ProviderScope].
final journalDbProvider = Provider<JournalDb>(
  (ref) => throw UnimplementedError(
    'journalDbProvider must be overridden before use.',
  ),
  name: 'journalDbProvider',
);

/// An active maintenance rebuild. Hosts without maintenance never wait.
final fts5RebuildProvider = Provider<Future<void>?>(
  (ref) => null,
  name: 'fts5RebuildProvider',
);

/// Resolves this profile's current index at the point of use. Maintenance
/// replaces it during a rebuild. A guest profile has no index.
final fts5DbProvider = Provider<Fts5Db? Function()>(
  (ref) => throw UnimplementedError(
    'fts5DbProvider must be overridden before use.',
  ),
  name: 'fts5DbProvider',
);

/// Provides the shared [SyncDatabase] instance. Must be overridden in [ProviderScope].
final syncDatabaseProvider = Provider<SyncDatabase>(
  (ref) => throw UnimplementedError(
    'syncDatabaseProvider must be overridden before use.',
  ),
  name: 'syncDatabaseProvider',
);

/// Provides the shared [LoggingService]. Must be overridden in [ProviderScope].
final loggingServiceProvider = Provider<LoggingService>(
  (ref) => throw UnimplementedError(
    'loggingServiceProvider must be overridden before use.',
  ),
  name: 'loggingServiceProvider',
);

/// The shared [DomainLogger].
///
/// `buildProviderOverrides` overrides it with the generation's instance, whose
/// domain flags `DomainLogger.listenToDomainFlags` keeps current. A scope
/// built without those overrides — a test — reads the getIt instance if one is
/// registered, else a standalone logger: no domain is enabled on it, and its
/// [LoggingService] writes nothing in a test environment, so code that only
/// logs needs no wiring at all.
final domainLoggerProvider = Provider<DomainLogger>(
  (ref) => getIt.isRegistered<DomainLogger>()
      ? getIt<DomainLogger>()
      : DomainLogger(loggingService: LoggingService()),
  name: 'domainLoggerProvider',
);

/// The shared [EntitiesCacheService], or `null` in a world without one.
///
/// `buildProviderOverrides` supplies the registered instance. Readers treat
/// `null` as "no cached definitions" — a category then has no settings of its
/// own — so a test wires one only when it needs categories.
final entitiesCacheServiceProvider = Provider<EntitiesCacheService?>(
  (ref) => null,
  name: 'entitiesCacheServiceProvider',
);

/// Provides the shared [SecureStorage] (the OS keystore). Must be overridden
/// in [ProviderScope].
final secureStorageProvider = Provider<SecureStorage>(
  (ref) => throw UnimplementedError(
    'secureStorageProvider must be overridden before use.',
  ),
  name: 'secureStorageProvider',
);

/// Provides the shared [SettingsDb]. Must be overridden in [ProviderScope].
final settingsDbProvider = Provider<SettingsDb>(
  (ref) => throw UnimplementedError(
    'settingsDbProvider must be overridden before use.',
  ),
  name: 'settingsDbProvider',
);

/// Provides the shared [PersistenceLogic]. Must be overridden in
/// [ProviderScope].
final persistenceLogicProvider = Provider<PersistenceLogic>(
  (ref) => throw UnimplementedError(
    'persistenceLogicProvider must be overridden before use.',
  ),
  name: 'persistenceLogicProvider',
);

/// Provides the shared [NavService]. Must be overridden in [ProviderScope].
final navServiceProvider = Provider<NavService>(
  (ref) => throw UnimplementedError(
    'navServiceProvider must be overridden before use.',
  ),
  name: 'navServiceProvider',
);

/// Provides the shared [TimeService]. Must be overridden in [ProviderScope].
/// The app's [NotificationService]. Bridged from getIt by the composition
/// root, lazily: the service registers itself on first use.
final notificationServiceProvider = Provider<NotificationService>(
  (ref) => throw UnimplementedError(
    'notificationServiceProvider must be overridden before use.',
  ),
  name: 'notificationServiceProvider',
);

final timeServiceProvider = Provider<TimeService>(
  (ref) => throw UnimplementedError(
    'timeServiceProvider must be overridden before use.',
  ),
  name: 'timeServiceProvider',
);

/// Provides the shared [VectorClockService]. Must be overridden in
/// [ProviderScope].
final vectorClockServiceProvider = Provider<VectorClockService>(
  (ref) => throw UnimplementedError(
    'vectorClockServiceProvider must be overridden before use.',
  ),
  name: 'vectorClockServiceProvider',
);

/// Provides the shared [OutboxService]. Must be overridden in [ProviderScope].
final outboxServiceProvider = Provider<OutboxService>(
  (ref) => throw UnimplementedError(
    'outboxServiceProvider must be overridden before use.',
  ),
  name: 'outboxServiceProvider',
);

/// Emits an event whenever the Outbox hits the login gate during a send attempt.
final outboxLoginGateStreamProvider = StreamProvider<void>(
  (ref) => ref.watch(outboxServiceProvider).notLoggedInGateStream,
  name: 'outboxLoginGateStreamProvider',
);
