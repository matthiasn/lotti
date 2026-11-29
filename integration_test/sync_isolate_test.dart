import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_host.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_host_services.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_protocol.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_startup.dart';
import 'package:lotti/features/sync/queue/inbound_event_queue.dart';
import 'package:lotti/features/sync/queue/inbound_queue_settlement.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;

import '../test/database/test_utils.dart';
import '../test/features/sync/queue/test_utils.dart';
import '../test/mocks/mocks.dart';

/// The sync isolate in a real app build (ADR 0142): a worker answering
/// inside the running engine.
///
/// Unit tests spawn the worker on the Dart VM; this runs it in the compiled
/// app, which is where a stray platform-channel call or an isolate the
/// engine will not start would show — and, with the stack hosted, where the
/// worker's own vodozemac and SDK database are proven to open. The two-device
/// behaviour is the docker suite's (`helpers/sync_test_helpers.dart`).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerJournalDbTestFallbacks);

  late JournalDb journalDb;
  late SyncDatabase syncDb;
  late Directory tempDir;
  late MockDomainLogger logger;
  late GetIt services;

  setUp(() async {
    journalDb = JournalDb(inMemoryDatabase: true);
    tempDir = await Directory.systemTemp.createTemp('sync_isolate_it');
    syncDb = SyncDatabase(
      background: false,
      documentsDirectoryProvider: () async => tempDir,
      tempDirectoryProvider: () async => tempDir,
    );
    logger = MockDomainLogger();
    when(
      () => logger.log(
        any(),
        any(),
        subDomain: any(named: 'subDomain'),
        level: any(named: 'level'),
      ),
    ).thenReturn(null);
    when(
      () => logger.error(
        any(),
        any<Object>(),
        stackTrace: any(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
        message: any(named: 'message'),
      ),
    ).thenReturn(null);
    services = GetIt.asNewInstance();
  });

  tearDown(() async {
    await services.reset();
    await journalDb.close();
    await syncDb.close();
    await tempDir.delete(recursive: true);
  });

  Future<SyncIsolateHost> register({bool hostMatrixStack = false}) =>
      registerSyncIsolate(
        getIt: services,
        syncDatabase: syncDb,
        documentsDirectory: tempDir,
        temporaryDirectory: () async => tempDir,
        logger: logger,
        hostMatrixStack: hostMatrixStack,
        services: hostMatrixStack
            ? DatabaseSyncIsolateHostServices(
                settings: MockSettingsDb(),
                journal: journalDb,
                vectorClock: MockVectorClockService(),
                localVcDominance: (_, _) async => false,
              )
            : null,
      );

  testWidgets('the worker starts in the app and answers until '
      'it is disposed', (tester) async {
    final host = await register();
    await tester.runAsync(
      () => host.states.firstWhere((s) => s == SyncIsolateState.running),
    );

    final health = await tester.runAsync(host.ping);
    expect(health!.handled, 1);
    verifyNever(
      () => logger.error(
        any(),
        any<Object>(),
        stackTrace: any(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
        message: any(named: 'message'),
      ),
    );

    await tester.runAsync(services.reset);
    expect(host.state, SyncIsolateState.disposed);
  });

  testWidgets("the worker owns the inbound queue in the app's own "
      'sync.sqlite: it leases what the UI isolate enqueued and its settlement '
      "reaches the UI isolate's Drift streams", (tester) async {
    final host = await register();
    await tester.runAsync(
      () => host.states.firstWhere((s) => s == SyncIsolateState.running),
    );
    final queue = InboundQueue(
      trust: AdmittingSyncEventTrust(),
      db: syncDb,
      logging: logger,
    );
    addTearDown(queue.dispose);
    // The UI isolate's own Drift stream over the row. It fires for the
    // worker's settlement only through the startup's tables-changed bridge.
    final statuses = syncDb
        .select(syncDb.inboundEventQueue)
        .watchSingleOrNull()
        .where((row) => row != null)
        .map((row) => row!.status);
    final seenApplied = statuses.firstWhere(
      (status) => status == InboundQueueStatuses.applied,
    );

    await tester.runAsync(() async {
      await queue.enqueueLive(
        buildSyncEvent(
          eventId: r'$in-app',
          roomId: '!room:example.org',
          originTsMs: 1,
        ),
      );
      final leased = await host.lease(maxBatch: 1);
      expect(leased.single.eventId, r'$in-app');
      final applied = await host.settle([
        InboundEntryOutcome(leased.single, ApplyOutcome.applied),
      ]);
      expect(applied, 1);
      await seenApplied.timeout(const Duration(seconds: 10));
    });

    expect((await queue.stats()).applied, 1);
    await tester.runAsync(services.reset);
  });

  testWidgets('with the stack hosted, the worker composes the Matrix '
      'client in the app — its own crypto and SDK database — reports the stack '
      'ready and answers a snapshot for a device that is not logged in', (
    tester,
  ) async {
    final host = await register(hostMatrixStack: true);
    final stackReady = host.events
        .where((event) => event is SyncIsolateStackChanged)
        .cast<SyncIsolateStackChanged>()
        .first;
    await tester.runAsync(
      () => host.states.firstWhere((s) => s == SyncIsolateState.running),
    );
    final ready = await tester.runAsync(
      () => stackReady.timeout(const Duration(seconds: 30)),
    );
    expect(ready!.ready, isTrue, reason: ready.error);

    final snapshot = await tester.runAsync(
      () async =>
          (await host.send(const SyncIsolateGetSnapshot()))!
              as SyncIsolateSnapshot,
    );
    expect(snapshot!.isLoggedIn, isFalse);
    expect(snapshot.syncRoomId, isNull);
    expect(
      Directory(p.join(tempDir.path, 'matrix')).existsSync(),
      isTrue,
      reason: 'the SDK database lives where the worker was told to put it',
    );
    verifyNever(
      () => logger.error(
        any(),
        any<Object>(),
        stackTrace: any(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
        message: any(named: 'message'),
      ),
    );

    await tester.runAsync(services.reset);
    expect(host.state, SyncIsolateState.disposed);
  });
}
