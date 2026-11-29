import 'dart:io';

import 'package:drift/drift.dart';
import 'package:get_it/get_it.dart';
import 'package:lotti/classes/config.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_host.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_protocol.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_worker.dart';
import 'package:lotti/services/domain_logging.dart';

/// Starts the sync isolate (ADR 0142) for a real profile's sync stack —
/// guest worlds never reach this.
///
/// [syncDatabase] is opened first, so its schema exists and is current by the
/// time the worker opens the same file. The host is registered in [getIt],
/// so a profile switch disposes it with everything else, and started;
/// startup does not wait for the spawn, and
/// the host logs the handshake or retries a worker that will not start. The
/// worker opens its own connection to `sync.sqlite` in [documentsDirectory],
/// with SQLite's temporary files in [temporaryDirectory], and owns the
/// inbound queue's leases and settlements; the tables it reports written are
/// replayed into [syncDatabase], the UI isolate's connection, so its
/// `watch()` streams fire for them. With [hostMatrixStack] the worker
/// composes the Matrix stack too — from [matrixConfig], [deviceDisplayName]
/// and [collectSyncMetrics] — and answers the stack's questions from
/// [services]; without it the caller wires the inbound worker to lease
/// through the returned host.
Future<SyncIsolateHost> registerSyncIsolate({
  required GetIt getIt,
  required SyncDatabase syncDatabase,
  required Directory documentsDirectory,
  required Future<Directory> Function() temporaryDirectory,
  required DomainLogger logger,
  SyncIsolateEntry entry = syncIsolateEntry,
  SyncIsolateHostServices? services,
  bool hostMatrixStack = false,
  MatrixConfig? matrixConfig,
  String deviceDisplayName = 'lotti',
  bool collectSyncMetrics = false,
}) async {
  // The UI isolate's connection creates or migrates the schema before the
  // worker opens its own: two connections running the same CREATE or
  // migration on one file at once fail with "already exists".
  await syncDatabase.customSelect('SELECT 1').get();
  final host = SyncIsolateHost(
    logger: logger,
    entry: entry,
    services: services,
    config: SyncIsolateConfig(
      documentsPath: documentsDirectory.path,
      temporaryPath: (await temporaryDirectory()).path,
      hostMatrixStack: hostMatrixStack,
      matrixConfig: matrixConfig,
      deviceDisplayName: deviceDisplayName,
      collectSyncMetrics: collectSyncMetrics,
    ),
  );
  host.tablesChanged.listen(
    (tables) => syncDatabase.notifyUpdates({
      for (final table in tables) TableUpdate(table),
    }),
  );
  getIt.registerSingleton<SyncIsolateHost>(
    host,
    dispose: (host) => host.dispose(),
  );
  host.start();
  return host;
}
