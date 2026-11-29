import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/sync/matrix/matrix_service.dart';
import 'package:lotti/features/sync/matrix/pipeline/sync_metrics.dart';
import 'package:lotti/features/sync/matrix/sent_event_registry.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart';
import 'package:lotti/features/sync/queue/inbound_event_queue.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

class _MockInboundQueue extends Mock implements InboundQueue {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(StackTrace.empty);
    registerFallbackValue(<ConnectivityResult>[]);
    registerFallbackValue(SentEventRegistry());
    registerFallbackValue(Duration.zero);
    registerFallbackValue(
      SyncApplyDiagnostics(
        eventId: 'event',
        payloadType: 'type',
        conflictStatus: 'none',
        applied: true,
      ),
    );
  });

  late MockMatrixSyncGateway gateway;
  late MockDomainLogger logging;
  late MockSettingsDb settingsDb;
  late MockMatrixMessageSender messageSender;
  late MockSyncRoomManager roomManager;
  late MockMatrixSessionManager sessionManager;
  late MockMatrixStreamConsumer pipeline;
  late MockQueuePipelineCoordinator coordinator;
  late MockMatrixClient client;

  MockQueuePipelineCoordinator buildDefaultCoordinator() {
    final c = MockQueuePipelineCoordinator();
    when(c.start).thenAnswer((_) async {});
    when(() => c.isRunning).thenReturn(false);
    when(c.stop).thenAnswer((_) async {});
    when(c.triggerBridge).thenAnswer((_) async {});
    when(() => c.onRoomChanged(any())).thenAnswer((_) async {});
    return c;
  }

  /// Creates a [MatrixService] with all mocks wired up.
  MatrixService createService({
    bool collectMetrics = true,
    Stream<List<ConnectivityResult>>? connectivity,
    Map<String, int> metricsSnapshot = const {'dbApplied': 4},
    Map<String, String> diagnostics = const {'nextRetry': 'soon'},
    MockQueuePipelineCoordinator? queueCoordinator,
  }) {
    final connectivityStream =
        connectivity ?? const Stream<List<ConnectivityResult>>.empty();

    when(() => pipeline.reportDbApplyDiagnostics(any())).thenReturn(null);
    when(() => pipeline.start()).thenAnswer((_) async {});
    when(() => pipeline.metricsSnapshot()).thenReturn(metricsSnapshot);
    when(() => pipeline.diagnosticsStrings()).thenReturn(diagnostics);
    when(() => pipeline.recordConnectivitySignal()).thenReturn(null);

    when(() => sessionManager.client).thenReturn(client);
    when(() => sessionManager.dispose()).thenAnswer((_) async {});
    when(() => roomManager.saveRoomId(any())).thenAnswer((_) async {});
    when(() => roomManager.dispose()).thenAnswer((_) async {});

    coordinator = queueCoordinator ?? buildDefaultCoordinator();

    return MatrixService(
      gateway: gateway,
      loggingService: logging,
      messageSender: messageSender,
      settingsDb: settingsDb,
      queueCoordinator: coordinator,
      collectSyncMetrics: collectMetrics,
      roomManager: roomManager,
      sessionManager: sessionManager,
      pipelineOverride: pipeline,
      connectivityStream: connectivityStream,
    );
  }

  setUp(() {
    gateway = MockMatrixSyncGateway();
    logging = MockDomainLogger();
    settingsDb = MockSettingsDb();
    messageSender = MockMatrixMessageSender();
    roomManager = MockSyncRoomManager();
    sessionManager = MockMatrixSessionManager();
    pipeline = MockMatrixStreamConsumer();
    client = MockMatrixClient();
  });

  test('getSyncMetrics returns null when metrics collection disabled', () {
    fakeAsync((async) {
      final service = createService(collectMetrics: false);
      unawaited(
        service.getSyncMetrics().then((metrics) {
          expect(metrics, isNull);
        }),
      );
      async.flushMicrotasks();
    });
  });

  test('getSyncMetrics returns metrics when collection enabled', () {
    fakeAsync((async) {
      final service = createService(
        metricsSnapshot: const {'dbApplied': 7, 'failures': 0},
      );
      unawaited(
        service.getSyncMetrics().then((metrics) {
          expect(metrics, isA<SyncMetrics>());
          expect(metrics?.dbApplied, 7);
        }),
      );
      async.flushMicrotasks();
    });
  });

  test(
    'forceRescan(includeCatchUp: true) routes to the queue coordinator',
    () async {
      final service = createService();

      await service.forceRescan();

      verify(coordinator.triggerBridge).called(1);
    },
  );

  test(
    'forceRescan(includeCatchUp: false) is a no-op — live-only rescans '
    'have no meaning when the queue pipeline owns ingestion',
    () async {
      final service = createService();

      await service.forceRescan(includeCatchUp: false);

      verifyNever(coordinator.triggerBridge);
    },
  );

  test(
    'forceRescan swallows triggerBridge failure and logs it so a '
    'transient bridge error does not bubble out of the service API',
    () async {
      final coord = buildDefaultCoordinator();
      when(coord.triggerBridge).thenThrow(StateError('bridge down'));
      final service = createService(queueCoordinator: coord);

      await service.forceRescan();

      verify(
        () => logging.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: 'forceRescan.triggerBridge',
        ),
      ).called(1);
    },
  );

  test('retryNow nudges the queue coordinator bridge', () {
    fakeAsync((async) {
      final service = createService();
      unawaited(service.retryNow());
      async.flushMicrotasks();

      verify(coordinator.triggerBridge).called(1);
    });
  });

  test(
    'retryNow swallows triggerBridge failure and logs it',
    () async {
      final coord = buildDefaultCoordinator();
      when(coord.triggerBridge).thenThrow(StateError('bridge down'));
      final service = createService(queueCoordinator: coord);

      await service.retryNow();

      verify(
        () => logging.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: 'retryNow.triggerBridge',
        ),
      ).called(1);
    },
  );

  test(
    'saveRoom restarts the pipeline and drives catch-up via '
    'onRoomChanged + triggerBridge on the coordinator',
    () {
      fakeAsync((async) {
        final service = createService();
        unawaited(service.saveRoom('!room:server'));
        async.elapse(const Duration(milliseconds: 10));

        verify(() => roomManager.saveRoomId('!room:server')).called(1);
        verify(() => pipeline.start()).called(1);
        verifyInOrder([
          () => coordinator.onRoomChanged('!room:server'),
          coordinator.triggerBridge,
        ]);
      });
    },
  );

  test(
    'saveRoom bootstrap logs and swallows coordinator exceptions so a '
    'transient bridge error does not escape the unawaited background '
    'task into the zone error handler',
    () {
      fakeAsync((async) {
        final coord = buildDefaultCoordinator();
        when(
          () => coord.onRoomChanged(any()),
        ).thenThrow(StateError('room swap failed'));
        final service = createService(queueCoordinator: coord);

        unawaited(service.saveRoom('!room:server'));
        async.elapse(const Duration(milliseconds: 10));

        verify(
          () => logging.error(
            any<LogDomain>(),
            any<Object>(),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'saveRoom.bootstrap',
          ),
        ).called(1);
      });
    },
  );

  test(
    'connectivity regain records a diagnostic signal on the pipeline — '
    "catch-up itself is the coordinator's job, not the service's",
    () {
      fakeAsync((async) {
        final connectivityController =
            StreamController<List<ConnectivityResult>>.broadcast();
        addTearDown(connectivityController.close);

        final service = createService(
          connectivity: connectivityController.stream,
        );

        connectivityController.add([ConnectivityResult.wifi]);
        async.elapse(const Duration(milliseconds: 10));

        verify(() => pipeline.recordConnectivitySignal()).called(1);

        unawaited(service.dispose());
        async.flushMicrotasks();
      });
    },
  );

  test(
    'connectivity result without a network type (e.g. none) does not '
    'emit a signal',
    () {
      fakeAsync((async) {
        final connectivityController =
            StreamController<List<ConnectivityResult>>.broadcast();
        addTearDown(connectivityController.close);

        createService(connectivity: connectivityController.stream);

        connectivityController.add([ConnectivityResult.none]);
        async.elapse(const Duration(milliseconds: 10));

        verifyNever(() => pipeline.recordConnectivitySignal());
      });
    },
  );

  test('getSyncDiagnosticsText joins metrics and diagnostics strings', () {
    fakeAsync((async) {
      final service = createService(
        metricsSnapshot: const {'dbApplied': 3, 'failures': 1},
        diagnostics: const {'nextRetry': '42s'},
      );
      unawaited(
        service.getSyncDiagnosticsText().then((text) {
          expect(text, contains('dbApplied=3'));
          expect(text, contains('failures=1'));
          expect(text, contains('nextRetry=42s'));
        }),
      );
      async.flushMicrotasks();
    });
  });

  for (final stopFails in [false, true]) {
    test(
      'dispose stops the coordinator before the session and room managers '
      'go, and finishes only once that stop has'
      '${stopFails ? ' — a stop failing late is logged and shutdown goes on' : ''}',
      () async {
        final coord = buildDefaultCoordinator();
        when(() => coord.isRunning).thenReturn(true);
        final stopGate = Completer<void>();
        when(coord.stop).thenAnswer((_) => stopGate.future);
        final service = createService(queueCoordinator: coord);

        var disposed = false;
        final disposing = service.dispose().then((_) => disposed = true);
        await pumpEventQueue();
        verify(coord.stop).called(1);
        expect(disposed, isFalse);
        verifyNever(() => sessionManager.dispose());
        verifyNever(() => roomManager.dispose());

        if (stopFails) {
          stopGate.completeError(StateError('stop failed'));
        } else {
          stopGate.complete();
        }
        await disposing;

        verify(() => sessionManager.dispose()).called(1);
        verify(() => roomManager.dispose()).called(1);
        void loggedStopFailure() => logging.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: 'queue.dispose',
        );
        if (stopFails) {
          verify(loggedStopFailure).called(1);
        } else {
          verifyNever(loggedStopFailure);
        }
      },
    );
  }

  group('getSyncMetrics queue overlay', () {
    test(
      'when the queue coordinator is running, queueActive / queueApplied '
      '/ queueAbandoned / queueRetrying are overlaid on top of the '
      'pipeline snapshot so the Matrix Stats UI surfaces ledger state',
      () async {
        final coord = buildDefaultCoordinator();
        final queue = _MockInboundQueue();
        when(() => coord.isRunning).thenReturn(true);
        when(() => coord.queue).thenReturn(queue);
        when(queue.stats).thenAnswer(
          (_) async => const QueueStats(
            total: 7,
            byProducer: {InboundEventProducer.live: 7},
            oldestEnqueuedAt: 1,
            applied: 42,
            abandoned: 3,
            retrying: 2,
          ),
        );

        final service = createService(
          metricsSnapshot: const {'dbApplied': 11, 'failures': 0},
          queueCoordinator: coord,
        );

        final metrics = await service.getSyncMetrics();
        expect(metrics, isNotNull);
        final map = metrics!.toMap();
        expect(map['queueActive'], 7);
        expect(map['queueApplied'], 42);
        expect(map['queueAbandoned'], 3);
        expect(map['queueRetrying'], 2);
        // Consumer counters still flow through — the overlay augments.
        expect(map['dbApplied'], 11);
      },
    );

    test(
      'when queue.stats() throws, the overlay is silently skipped and '
      'the consumer snapshot still returns — a transient sync_db error '
      'must not hide the consumer counters',
      () async {
        final coord = buildDefaultCoordinator();
        final queue = _MockInboundQueue();
        when(() => coord.isRunning).thenReturn(true);
        when(() => coord.queue).thenReturn(queue);
        when(queue.stats).thenThrow(StateError('db locked'));

        final service = createService(
          metricsSnapshot: const {'dbApplied': 5},
          queueCoordinator: coord,
        );

        final metrics = await service.getSyncMetrics();
        expect(metrics, isNotNull);
        final map = metrics!.toMap();
        expect(map['dbApplied'], 5);
        expect(map['queueActive'], 0);
        expect(map['queueApplied'], 0);
        verify(
          () => logging.error(
            any<LogDomain>(),
            any<Object>(),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'metrics.queueStats',
          ),
        ).called(1);
      },
    );

    test(
      'when the queue coordinator is not running, the overlay is '
      'skipped entirely — never calling queue.stats() avoids a '
      'spurious db read',
      () async {
        final coord = buildDefaultCoordinator();
        final queue = _MockInboundQueue();
        when(() => coord.isRunning).thenReturn(false);
        when(() => coord.queue).thenReturn(queue);

        final service = createService(
          metricsSnapshot: const {'dbApplied': 3},
          queueCoordinator: coord,
        );

        final metrics = await service.getSyncMetrics();
        expect(metrics, isNotNull);
        verifyNever(queue.stats);
      },
    );
  });
}
