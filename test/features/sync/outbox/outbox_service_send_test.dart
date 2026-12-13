// ignore_for_file: avoid_redundant_argument_values, unnecessary_lambdas, cascade_invocations

import 'package:drift/drift.dart' show Value;
import 'package:lotti/database/outbox_status.dart';
import 'package:lotti/features/sync/models/sync_login_state.dart';
import 'package:lotti/features/sync/outbox/outbox_repository.dart';

import 'outbox_service_test_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(configureOutboxServiceTestSuite);

  final harness = OutboxServiceTestHarness();

  late MockSyncDatabase syncDatabase;
  late MockDomainLogger loggingService;
  late MockOutboxRepository repository;
  late MockOutboxMessageSender messageSender;
  late MockOutboxProcessor processor;
  late MockJournalDb journalDb;
  late MockVectorClockService vectorClockService;
  late MockUserActivityService userActivityService;
  late Directory documentsDirectory;

  TestableOutboxService buildService({
    UserActivityGate? activityGate,
    bool? ownsActivityGate,
    SyncSequenceLogService? sequenceLogService,
    Future<void> Function(String path, String json)? saveJsonHandler,
    Duration postDrainSettle = Duration.zero,
  }) {
    return harness.buildService(
      activityGate: activityGate,
      ownsActivityGate: ownsActivityGate,
      sequenceLogService: sequenceLogService,
      saveJsonHandler: saveJsonHandler,
      postDrainSettle: postDrainSettle,
    );
  }

  setUp(() async {
    await harness.setUp();
    syncDatabase = harness.syncDatabase;
    loggingService = harness.loggingService;
    repository = harness.repository;
    messageSender = harness.messageSender;
    processor = harness.processor;
    journalDb = harness.journalDb;
    vectorClockService = harness.vectorClockService;
    userActivityService = harness.userActivityService;
    documentsDirectory = harness.documentsDirectory;
  });

  tearDown(() async {
    await harness.tearDown();
  });

  test('dispose cancels all pending send requests before their deadlines', () {
    fakeAsync((async) {
      final svc = MatrixOutboxService(
        syncDatabase: syncDatabase,
        loggingService: loggingService,
        vectorClockService: vectorClockService,
        journalDb: journalDb,
        documentsDirectory: documentsDirectory,
        userActivityService: userActivityService,
        repository: repository,
        messageSender: messageSender,
        processor: processor,
        activityGate: createGate(),
        ownsActivityGate: false,
      );
      async.flushMicrotasks();
      final initial = async.nonPeriodicTimerCount;
      svc.enqueueNextSendRequest(delay: const Duration(seconds: 1));
      svc.enqueueNextSendRequest(delay: const Duration(seconds: 5));
      expect(async.nonPeriodicTimerCount, initial + 2);

      unawaited(svc.dispose());
      async.flushMicrotasks();
      expect(async.nonPeriodicTimerCount, 0);
    });
  });

  group('orphaned claims (ADR 0085, Outbox.tla NewestLandsLast) -', () {
    // TLC's trace: the previous process claimed version 2 of an agent, sent
    // it and died before markSent; version 3 was enqueued as a fresh row
    // after the restart. While version 2's lease ran, the drain sent 3, and
    // once the lease ran out it sent 2 — the older payload landed last.
    // Released, the orphan is collapsed into the newer row's send (ADR 0086):
    // version 3 goes out once, covering 2, and both rows are settled.
    SyncMessage agentAt(int counter) => SyncMessage.agentEntity(
      agentEntity: AgentDomainEntity.agent(
        id: 'agent-1',
        agentId: 'agent-1',
        kind: 'task_agent',
        displayName: 'Agent',
        lifecycle: AgentLifecycle.active,
        mode: AgentInteractionMode.autonomous,
        allowedCategoryIds: const {},
        currentStateId: 'state-1',
        config: const AgentConfig(),
        createdAt: DateTime(2026, 9, 25),
        updatedAt: DateTime(2026, 9, 25),
        vectorClock: VectorClock({'host': counter}),
      ),
      status: SyncEntryStatus.update,
    );

    String sentOf(SyncMessage message) {
      final agent = message as SyncAgentEntity;
      final covered = [
        for (final vc in agent.coveredVectorClocks ?? <VectorClock>[])
          vc.vclock['host'],
      ];
      return '${agent.agentEntity!.vectorClock!.vclock['host']} '
          'covers $covered';
    }

    test(
      'a claim orphaned between send and mark is sent with the newer row, '
      'not after it',
      () async {
        final db = SyncDatabase(inMemoryDatabase: true);
        addTearDown(db.close);
        final now = DateTime(2026, 9, 25, 12);
        OutboxCompanion rowFor(int counter, OutboxStatus status) =>
            OutboxCompanion(
              status: Value(status.index),
              subject: Value('agentEntity:agent-1:$counter'),
              message: Value(jsonEncode(agentAt(counter).toJson())),
              outboxEntryId: const Value('agent-1'),
              createdAt: Value(now),
              updatedAt: Value(now),
            );
        final orphan = await db.addOutboxItem(
          rowFor(2, OutboxStatus.sending),
        );
        final newer = await db.addOutboxItem(rowFor(3, OutboxStatus.pending));

        when(
          () => journalDb.getConfigFlag(enableMatrixFlag),
        ).thenAnswer((_) async => true);
        final wire = <String>[];
        when(() => messageSender.send(any())).thenAnswer((invocation) async {
          final message = invocation.positionalArguments.single as SyncMessage;
          wire.addAll(
            message is SyncOutboxBundle
                ? message.children.map(sentOf)
                : [sentOf(message)],
          );
          return true;
        });

        final svc = TestableOutboxService(
          syncDatabase: syncDatabase,
          loggingService: loggingService,
          vectorClockService: vectorClockService,
          journalDb: journalDb,
          documentsDirectory: documentsDirectory,
          userActivityService: userActivityService,
          repository: DatabaseOutboxRepository(db),
          messageSender: messageSender,
          activityGate: createGate(),
          ownsActivityGate: false,
        );
        addTearDown(svc.dispose);

        // Seconds after the restart: the orphan's one-minute lease still runs.
        await withClock(
          Clock.fixed(now.add(const Duration(seconds: 5))),
          svc.sendNext,
        );

        expect(wire, ['3 covers [2]']);
        final statuses = {
          for (final item in await db.getOutboxItems()) item.id: item.status,
        };
        expect(statuses, {
          orphan: OutboxStatus.sent.index,
          newer: OutboxStatus.sent.index,
        });
      },
    );

    test(
      'dispose waits for the drain in flight (Outbox.tla Teardown)',
      () async {
        // TLC's trace: the generation is disposed while its drain awaits a
        // send; the same profile restarts, releases that row and sends it with
        // a newer one, and then the old send lands last. Dispose must not tear
        // the service down while its own drain can still send.
        when(
          () => journalDb.getConfigFlag(enableMatrixFlag),
        ).thenAnswer((_) async => true);
        final claimed = Completer<void>();
        final inFlight = Completer<OutboxProcessingResult>();
        when(() => processor.processQueue()).thenAnswer((_) {
          if (!claimed.isCompleted) claimed.complete();
          return inFlight.future;
        });
        var drainDone = false;
        bool? drainDoneAtTeardown;
        // The first thing dispose tears down after the quiesce: record whether
        // the drain had finished by then.
        final connectivity = StreamController<List<ConnectivityResult>>(
          onCancel: () => drainDoneAtTeardown = drainDone,
        );
        addTearDown(connectivity.close);

        final svc = MatrixOutboxService(
          syncDatabase: syncDatabase,
          loggingService: loggingService,
          vectorClockService: vectorClockService,
          journalDb: journalDb,
          documentsDirectory: documentsDirectory,
          userActivityService: userActivityService,
          repository: repository,
          messageSender: messageSender,
          processor: processor,
          activityGate: createGate(),
          ownsActivityGate: false,
          connectivityStream: connectivity.stream,
          postDrainSettle: Duration.zero,
        );
        final drain = svc.sendNext().then((_) => drainDone = true);
        await claimed.future;

        final disposing = svc.dispose();
        inFlight.complete(OutboxProcessingResult.none);
        await disposing;
        await drain;

        expect(drainDoneAtTeardown, isTrue);
        // The drain stopped at the disposal: no second pass after the settle.
        verify(() => processor.processQueue()).called(1);
      },
    );

    test('direct sendNext calls run one at a time, and dispose awaits them '
        'all', () async {
      // Two callers of the public sendNext: the second must not release the
      // first one's claim while that send is still in flight.
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      final events = <String>[];
      when(() => repository.releaseOrphanedClaims()).thenAnswer((_) async {
        events.add('release');
        return 0;
      });
      final firstClaimed = Completer<void>();
      final firstSend = Completer<OutboxProcessingResult>();
      var passes = 0;
      when(() => processor.processQueue()).thenAnswer((_) {
        passes++;
        events.add('claim$passes');
        if (passes == 1) {
          firstClaimed.complete();
          return firstSend.future.whenComplete(() => events.add('sent1'));
        }
        return Future.syncValue(OutboxProcessingResult.none);
      });

      final svc = buildService(activityGate: createGate());
      final first = svc.sendNext();
      await firstClaimed.future;
      final second = svc.sendNext();
      final disposing = svc.dispose().then((_) => events.add('disposed'));

      firstSend.complete(OutboxProcessingResult.none);
      await Future.wait([first, second, disposing]);

      // The second call started only after the first finished, and was then
      // dropped because the service had been disposed; dispose waited for it.
      expect(events, ['release', 'claim1', 'sent1', 'disposed']);
    });

    test('sendNext does nothing once the service is disposed', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      final svc = buildService(activityGate: createGate());
      await svc.dispose();

      await svc.sendNext();

      verifyNever(() => repository.releaseOrphanedClaims());
      verifyNever(() => processor.processQueue());
    });

    test('sendNext releases orphaned claims before it claims', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      when(
        () => processor.processQueue(),
      ).thenAnswer((_) async => OutboxProcessingResult.none);
      when(() => repository.releaseOrphanedClaims()).thenAnswer((_) async => 2);

      final svc = buildService(activityGate: createGate());
      await svc.sendNext();

      verifyInOrder([
        () => repository.releaseOrphanedClaims(),
        () => processor.processQueue(),
      ]);
      verify(
        () => loggingService.log(
          LogDomain.sync,
          'released orphaned claims count=2',
          subDomain: 'sendNext.release',
        ),
      ).called(1);
      await svc.dispose();
    });
  });

  group('sendNext', () {
    test('uses SyncTuning.outboxIdleThreshold for default gate', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      when(
        () => processor.processQueue(),
      ).thenAnswer((_) async => OutboxProcessingResult.none);

      final matrixService = stubMatrixService();

      final svc = MatrixOutboxService(
        syncDatabase: syncDatabase,
        loggingService: loggingService,
        vectorClockService: vectorClockService,
        journalDb: journalDb,
        documentsDirectory: documentsDirectory,
        userActivityService: userActivityService,
        repository: repository,
        messageSender: messageSender,
        processor: processor,
        matrixService: matrixService,
        postDrainSettle: Duration.zero,
      );

      // Access the gate via reflection (private) by invoking sendNext; gate is
      // injected in ctor and should use the tuned threshold.
      final gate = svc.getActivityGateForTest();
      expect(gate.idleThreshold, SyncTuning.outboxIdleThreshold);
      await svc.dispose();
    });

    test('skips processing when Matrix disabled', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => false);

      final gate = createGate();

      final svc = buildService(activityGate: gate);

      await svc.sendNext();

      verifyNever(() => processor.processQueue());
      expect(svc.enqueueCalls, 0);

      await svc.dispose();
    });

    test('schedules next run when processor requests it', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      when(() => processor.processQueue()).thenAnswer(
        (_) async =>
            OutboxProcessingResult.schedule(const Duration(seconds: 3)),
      );

      final gate = createGate();

      final svc = buildService(activityGate: gate);

      await svc.sendNext();

      // Processor requested scheduling; sendNext returns after first drain
      verify(() => processor.processQueue()).called(1);
      expect(svc.enqueueCalls, 1);
      expectDelayCloseTo(svc.lastDelay, const Duration(seconds: 3));

      await svc.dispose();
    });

    test('does not reschedule when queue empty', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      when(
        () => processor.processQueue(),
      ).thenAnswer((_) async => OutboxProcessingResult.none);

      final gate = createGate();

      final svc = buildService(activityGate: gate);

      await svc.sendNext();

      expect(svc.enqueueCalls, 0);
      await svc.dispose();
    });

    test('logs error and reschedules on failure', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      final exception = Exception('boom');
      when(() => processor.processQueue()).thenThrow(exception);

      final gate = createGate();

      final svc = buildService(activityGate: gate);

      await svc.sendNext();

      verify(
        () => loggingService.error(
          LogDomain.sync,
          exception,
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: 'sendNext',
        ),
      ).called(1);
      expect(svc.enqueueCalls, 1);
      expectDelayCloseTo(svc.lastDelay, const Duration(seconds: 15));

      await svc.dispose();
    });

    test(
      'schedules immediate continuation when drain pass cap reached and items remain',
      () async {
        when(
          () => journalDb.getConfigFlag(enableMatrixFlag),
        ).thenAnswer((_) async => true);
        // Always indicate more work immediately.
        when(() => processor.processQueue()).thenAnswer(
          (_) async => OutboxProcessingResult.schedule(Duration.zero),
        );
        // Indicate there are still pending items after the pass cap is reached.
        when(
          () => repository.fetchPending(limit: any(named: 'limit')),
        ).thenAnswer(
          (_) async => [
            OutboxItem(
              id: 1,
              createdAt: DateTime(2024, 3, 15, 10, 30),
              updatedAt: DateTime(2024, 3, 15, 10, 30),
              status: 0,
              retries: 0,
              message: '{}',
              subject: 'test',
              filePath: null,
              priority: OutboxPriority.low.index,
            ),
          ],
        );

        final gate = createGate();

        final svc = buildService(activityGate: gate);

        await svc.sendNext();

        // After hitting the internal pass cap, service should schedule an
        // immediate continuation because items remain pending.
        expect(svc.enqueueCalls, 1);
        expect(svc.lastDelay, Duration.zero);

        await svc.dispose();
      },
    );
  });

  group('sendNext login gate - ', () {
    test('returns early when sync enabled but not logged in', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      when(
        () => processor.processQueue(),
      ).thenAnswer((_) async => OutboxProcessingResult.none);

      final gate = createGate();

      final matrixService = stubMatrixService();
      when(matrixService.isLoggedIn).thenReturn(false);

      // Construct the service with matrixService so the login gate applies.
      final gatedSvc = MatrixOutboxService(
        syncDatabase: syncDatabase,
        loggingService: loggingService,
        vectorClockService: vectorClockService,
        journalDb: journalDb,
        documentsDirectory: documentsDirectory,
        userActivityService: userActivityService,
        processor: processor,
        activityGate: gate,
        ownsActivityGate: false,
        matrixService: matrixService,
        postDrainSettle: Duration.zero,
      );

      await gatedSvc.sendNext();

      // Should not attempt to drain
      verifyNever(() => processor.processQueue());

      await gatedSvc.dispose();
    });

    test('drains when sync enabled and logged in', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      when(
        () => processor.processQueue(),
      ).thenAnswer((_) async => OutboxProcessingResult.none);

      final gate = createGate();

      final matrixService = stubMatrixService();
      when(matrixService.isLoggedIn).thenReturn(true);

      final svc = MatrixOutboxService(
        syncDatabase: syncDatabase,
        loggingService: loggingService,
        vectorClockService: vectorClockService,
        journalDb: journalDb,
        documentsDirectory: documentsDirectory,
        userActivityService: userActivityService,
        processor: processor,
        activityGate: gate,
        ownsActivityGate: false,
        matrixService: matrixService,
        postDrainSettle: Duration.zero,
      );

      await svc.sendNext();

      // sendNext performs two drains (second after a short settle delay)
      verify(() => processor.processQueue()).called(2);

      await svc.dispose();
    });

    test(
      'post-login nudge enqueues and drains after SyncLoginState.loggedIn',
      () async {
        when(
          () => journalDb.getConfigFlag(enableMatrixFlag),
        ).thenAnswer((_) async => true);
        when(
          () => processor.processQueue(),
        ).thenAnswer((_) async => OutboxProcessingResult.none);

        final gate = createGate();

        final matrixService = MockMatrixService();
        final loginController = StreamController<SyncLoginState>.broadcast();
        addTearDown(loginController.close);
        when(
          () => matrixService.loginStateChanges,
        ).thenAnswer((_) => loginController.stream);

        var loggedIn = false;
        when(matrixService.isLoggedIn).thenAnswer((_) => loggedIn);

        fakeAsync((async) {
          final svc = MatrixOutboxService(
            syncDatabase: syncDatabase,
            loggingService: loggingService,
            vectorClockService: vectorClockService,
            journalDb: journalDb,
            documentsDirectory: documentsDirectory,
            userActivityService: userActivityService,
            processor: processor,
            activityGate: gate,
            ownsActivityGate: false,
            matrixService: matrixService,
          );
          // Flip to logged in and emit login event
          loggedIn = true;
          loginController.add(SyncLoginState.loggedIn);
          // Advance time to allow scheduled drain, then flush microtasks
          async
            ..elapse(const Duration(milliseconds: 50))
            ..flushMicrotasks();
          verify(
            () => processor.processQueue(),
          ).called(greaterThanOrEqualTo(1));
          unawaited(svc.dispose());
          async.flushMicrotasks();
        });
      },
    );

    test(
      'connectivity regain pre-login does not drain, drains after login',
      () async {
        when(
          () => journalDb.getConfigFlag(enableMatrixFlag),
        ).thenAnswer((_) async => true);
        when(
          () => processor.processQueue(),
        ).thenAnswer((_) async => OutboxProcessingResult.none);
        when(
          () => repository.fetchPending(limit: any(named: 'limit')),
        ).thenAnswer(
          (_) async => [
            OutboxItem(
              id: 1,
              message: '{}',
              subject: 's',
              status: OutboxStatus.pending.index,
              retries: 0,
              createdAt: DateTime(2024, 3, 15, 10, 30),
              updatedAt: DateTime(2024, 3, 15, 10, 30),
              filePath: null,
              priority: OutboxPriority.low.index,
            ),
          ],
        );

        final gate = createGate();

        final matrixService = MockMatrixService();
        final loginController = StreamController<SyncLoginState>.broadcast();
        addTearDown(loginController.close);
        when(
          () => matrixService.loginStateChanges,
        ).thenAnswer((_) => loginController.stream);

        var loggedIn = false;
        when(matrixService.isLoggedIn).thenAnswer((_) => loggedIn);

        final connectivityController =
            StreamController<List<ConnectivityResult>>.broadcast();
        addTearDown(connectivityController.close);

        fakeAsync((async) {
          final svc = MatrixOutboxService(
            syncDatabase: syncDatabase,
            loggingService: loggingService,
            vectorClockService: vectorClockService,
            journalDb: journalDb,
            documentsDirectory: documentsDirectory,
            userActivityService: userActivityService,
            processor: processor,
            activityGate: gate,
            ownsActivityGate: false,
            matrixService: matrixService,
            connectivityStream: connectivityController.stream,
          );
          // Connectivity regain before login — should enqueue but not drain
          connectivityController.add([ConnectivityResult.wifi]);
          async
            ..elapse(const Duration(milliseconds: 20))
            ..flushMicrotasks();
          verifyNever(() => processor.processQueue());

          // Now login completes — post-login nudge should drain
          loggedIn = true;
          loginController.add(SyncLoginState.loggedIn);
          async
            ..elapse(const Duration(milliseconds: 40))
            ..flushMicrotasks();
          verify(
            () => processor.processQueue(),
          ).called(greaterThanOrEqualTo(1));

          unawaited(svc.dispose());
          async.flushMicrotasks();
        });
      },
    );
  });

  group('drainOutbox behavior', () {
    test('pauses when canProcess is false initially', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      final gate = createGate(canProcess: false);

      final svc = buildService(activityGate: gate, ownsActivityGate: false);

      await svc.sendNext();

      verifyNever(() => processor.processQueue());
      expect(svc.enqueueCalls, 1);
      expectDelayCloseTo(svc.lastDelay, SyncTuning.outboxRetryDelay);

      await svc.dispose();
    });

    test('pauses mid-burst when canProcess flips to false', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      var canProcess = true;
      final gate = createGate();
      when(() => gate.canProcess).thenAnswer((_) => canProcess);

      var processCalls = 0;
      when(() => processor.processQueue()).thenAnswer((_) async {
        processCalls++;
        // First pass continues immediately; then mark active to force pause.
        if (processCalls == 1) {
          canProcess = false;
          return OutboxProcessingResult.schedule(Duration.zero);
        }
        return OutboxProcessingResult.none;
      });

      final svc = buildService(activityGate: gate, ownsActivityGate: false);

      await svc.sendNext();

      expect(processCalls, 1);
      expect(svc.enqueueCalls, 1);
      expectDelayCloseTo(svc.lastDelay, SyncTuning.outboxRetryDelay);

      await svc.dispose();
    });

    test('post-settle drain is skipped when activity resumes', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      var canProcess = true;
      final gate = createGate();
      when(() => gate.canProcess).thenAnswer((_) => canProcess);

      var calls = 0;
      when(() => processor.processQueue()).thenAnswer((_) async {
        calls++;
        if (calls == 1) {
          // Flip activity to false after first drain to skip post-settle.
          unawaited(Future.microtask(() => canProcess = false));
          return OutboxProcessingResult.none;
        }
        return OutboxProcessingResult.none;
      });

      final svc = buildService(activityGate: gate, ownsActivityGate: false);

      await svc.sendNext();

      expect(calls, 1);
      expect(svc.enqueueCalls, 1);
      expectDelayCloseTo(svc.lastDelay, SyncTuning.outboxRetryDelay);

      await svc.dispose();
    });

    test('sendNext aborts second drain when disposed during settle', () {
      // Regression: with `outboxPostDrainSettle = 1500ms`, the disposal
      // window grows. After awaiting the settle, sendNext must not run a
      // second drain on a disposed service.
      fakeAsync((async) {
        when(
          () => journalDb.getConfigFlag(enableMatrixFlag),
        ).thenAnswer((_) async => true);
        final gate = createGate();

        var calls = 0;
        when(() => processor.processQueue()).thenAnswer((_) async {
          calls++;
          return OutboxProcessingResult.none;
        });

        final svc = buildService(
          activityGate: gate,
          ownsActivityGate: false,
          postDrainSettle: const Duration(milliseconds: 50),
        );

        var pendingCompleted = false;
        final pending = svc.sendNext()
          ..then((_) {
            pendingCompleted = true;
          });
        async.flushMicrotasks();
        expect(calls, 1);

        // Dispose mid-settle, before the trailing drain runs.
        async.elapse(const Duration(milliseconds: 10));
        unawaited(svc.dispose());
        async
          ..elapse(const Duration(milliseconds: 40))
          ..flushMicrotasks();
        expect(pendingCompleted, isTrue);

        // First drain ran; trailing drain skipped because of disposal.
        expect(calls, 1);
        unawaited(pending);
      });
    });

    test('respects retry backoff and skips immediate re-entry', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      final gate = createGate();

      const delay = Duration(seconds: 5);
      var processCalls = 0;
      when(() => processor.processQueue()).thenAnswer((_) async {
        processCalls++;
        return OutboxProcessingResult.schedule(delay);
      });

      final svc = buildService(activityGate: gate, ownsActivityGate: false);

      await svc.sendNext();
      expect(processCalls, 1);
      expectDelayCloseTo(svc.lastDelay, delay);

      await svc.sendNext();
      expect(processCalls, 1);

      await svc.dispose();
    });

    test('pass cap schedules immediate continuation (delay=0)', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);

      // Processor always returns schedule(Duration.zero) to keep the loop running
      when(
        () => processor.processQueue(),
      ).thenAnswer((_) async => OutboxProcessingResult.schedule(Duration.zero));
      when(
        () => repository.fetchPending(limit: any(named: 'limit')),
      ).thenAnswer(
        (_) async => [
          OutboxItem(
            id: 1,
            message: '{}',
            subject: 's',
            status: OutboxStatus.pending.index,
            retries: 0,
            createdAt: DateTime(2024, 3, 15, 10, 30),
            updatedAt: DateTime(2024, 3, 15, 10, 30),
            filePath: null,
            priority: OutboxPriority.low.index,
          ),
        ],
      );

      // Gate returns immediately to avoid delaying the test
      final gate = createGate();

      // Custom testable service to capture enqueueNextSendRequest calls
      final svc = buildService(activityGate: gate, ownsActivityGate: false);

      await svc.sendNext();

      // Since we hit the pass cap, the service should have enqueued an
      // immediate continuation (delay zero).
      expect(svc.enqueueCalls, greaterThanOrEqualTo(1));
      expect(svc.lastDelay, Duration.zero);

      await svc.dispose();
    });

    test('runner logs gate wait when > 50ms', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      when(
        () => processor.processQueue(),
      ).thenAnswer((_) async => OutboxProcessingResult.none);

      // The service measures the gate wait with clock.now(): advance a
      // controllable clock from inside the gate stub so the 120 ms wait is
      // observed deterministically without any real wall-clock sleep.
      var now = DateTime(2026, 3, 15, 10);
      final gate = createGate();
      when(gate.waitUntilIdle).thenAnswer((_) {
        now = now.add(const Duration(milliseconds: 120));
        return Future<void>.value();
      });

      await withClock(Clock(() => now), () async {
        final svc = MatrixOutboxService(
          syncDatabase: syncDatabase,
          loggingService: loggingService,
          vectorClockService: vectorClockService,
          journalDb: journalDb,
          documentsDirectory: documentsDirectory,
          userActivityService: userActivityService,
          repository: repository,
          messageSender: messageSender,
          processor: processor,
          activityGate: gate,
          ownsActivityGate: false,
        );

        // Trigger the runner via the public enqueue API and drain the
        // event queue so the runner callback completes.
        svc.enqueueNextSendRequest(delay: Duration.zero);
        await pumpEventQueue();

        verify(
          () => loggingService.log(
            LogDomain.sync,
            any<String>(that: startsWith('activityGate.wait ms=')),
            subDomain: 'activityGate',
          ),
        ).called(greaterThanOrEqualTo(1));
        await svc.dispose();
      });
    });
  });

  group('computeEnqueueDelay / backoff gate', () {
    test('negative delays clamp to zero when no backoff gate is set', () {
      final svc = buildService();
      addTearDown(svc.dispose);

      expect(
        svc.computeEnqueueDelay(const Duration(seconds: -5)),
        Duration.zero,
      );
      expect(svc.computeEnqueueDelay(Duration.zero), Duration.zero);
    });

    test('a backoff gate in the past is ignored — the plain delay wins', () {
      final svc = buildService();
      addTearDown(svc.dispose);
      svc.debugNextSendAllowedAt = DateTime.utc(2000);

      expect(
        svc.computeEnqueueDelay(const Duration(seconds: 5)),
        const Duration(seconds: 5),
      );
    });

    test('a backoff gate in the future dominates shorter delays', () {
      final svc = buildService();
      addTearDown(svc.dispose);
      svc.debugNextSendAllowedAt = DateTime.utc(9999);

      final adjusted = svc.computeEnqueueDelay(const Duration(seconds: 1));
      expect(adjusted, greaterThan(const Duration(days: 365)));
    });

    test('recordBackoff short-circuits on zero/negative delays', () {
      final svc = buildService();
      addTearDown(svc.dispose);

      svc
        ..debugRecordBackoff(Duration.zero)
        ..debugRecordBackoff(const Duration(seconds: -3));

      // The gate was never set: enqueue delays pass through untouched.
      expect(svc.debugNextSendAllowedAt, isNull);
      expect(
        svc.computeEnqueueDelay(const Duration(seconds: 2)),
        const Duration(seconds: 2),
      );
    });

    test('recordBackoff keeps the furthest gate (monotonic candidate)', () {
      final svc = buildService();
      addTearDown(svc.dispose);

      svc.debugRecordBackoff(const Duration(minutes: 30));
      final first = svc.debugNextSendAllowedAt!;
      // A shorter follow-up backoff must not pull the gate closer.
      svc.debugRecordBackoff(const Duration(minutes: 1));
      expect(svc.debugNextSendAllowedAt, first);
    });
  });

  for (final pruneFirst in [true, false]) {
    test(
      'dispose waits for both watchdog and prune (prune finishes first: $pruneFirst)',
      () async {
        final async = FakeAsync();
        final prune = Completer<int>();
        final pending = Completer<List<OutboxItem>>();
        when(
          () => repository.pruneSentOutboxItemsChunked(
            retention: any(named: 'retention'),
            chunkSize: any(named: 'chunkSize'),
            vacuumWhenDone: any(named: 'vacuumWhenDone'),
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((_) => prune.future);
        when(() => repository.fetchPending(limit: 1))
            .thenAnswer((_) => pending.future);
        final svc = async.run((_) => buildService(activityGate: createGate()));
        async.elapse(const Duration(seconds: 31));
        // Await platform subscription cancellation outside the timer zone.
        var disposed = false;
        final disposing = svc.dispose().then((_) => disposed = true);
        if (pruneFirst) {
          prune.complete(0);
        } else {
          pending.complete([]);
        }
        await pumpEventQueue();
        async.flushMicrotasks();
        await pumpEventQueue();
        expect(disposed, isFalse);
        if (pruneFirst) {
          pending.complete([]);
        } else {
          prune.complete(0);
        }
        await pumpEventQueue();
        async.flushMicrotasks();
        await disposing;
        verify(() => repository.fetchPending(limit: 1)).called(1);
        verifyNever(repository.oldestRequeueableFailure);
      },
    );
  }

  group('watchdog', () {
    test('enqueues when pending + logged in + idle queue', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      when(
        () => processor.processQueue(),
      ).thenAnswer((_) async => OutboxProcessingResult.none);
      when(
        () => repository.fetchPending(limit: any(named: 'limit')),
      ).thenAnswer(
        (_) async => [
          OutboxItem(
            id: 1,
            message: '{}',
            subject: 's',
            status: OutboxStatus.pending.index,
            retries: 0,
            createdAt: DateTime(2024, 3, 15, 10, 30),
            updatedAt: DateTime(2024, 3, 15, 10, 30),
            filePath: null,
            priority: OutboxPriority.low.index,
          ),
        ],
      );
      final gate = createGate();
      final matrixService = MockMatrixService();
      when(() => matrixService.isLoggedIn()).thenReturn(true);
      when(
        () => matrixService.loginStateChanges,
      ).thenAnswer((_) => const Stream<SyncLoginState>.empty());

      // Controlled outbox count stream to avoid extra nudges
      final countController = StreamController<int>.broadcast();
      addTearDown(countController.close);
      when(
        () => syncDatabase.watchOutboxCount(),
      ).thenAnswer((_) => countController.stream);

      fakeAsync((async) {
        final svc = MatrixOutboxService(
          syncDatabase: syncDatabase,
          loggingService: loggingService,
          vectorClockService: vectorClockService,
          journalDb: journalDb,
          documentsDirectory: documentsDirectory,
          userActivityService: userActivityService,
          repository: repository,
          messageSender: messageSender,
          processor: processor,
          activityGate: gate,
          ownsActivityGate: false,
          matrixService: matrixService,
        );

        // Tick the 10s watchdog
        async
          ..elapse(const Duration(seconds: 10))
          // Allow pending tasks and the post-drain settle (250ms)
          ..elapse(const Duration(milliseconds: 300));
        verify(
          () => loggingService.log(
            LogDomain.sync,
            'watchdog: pending+loggedIn idleQueue → enqueue',
            subDomain: 'watchdog',
          ),
        ).called(1);
        verify(() => processor.processQueue()).called(greaterThanOrEqualTo(1));
        unawaited(svc.dispose());
        async.flushMicrotasks();
      });
    });

    test('does not enqueue when queue active', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      when(
        () => repository.fetchPending(limit: any(named: 'limit')),
      ).thenAnswer(
        (_) async => [
          OutboxItem(
            id: 1,
            message: '{}',
            subject: 's',
            status: OutboxStatus.pending.index,
            retries: 0,
            createdAt: DateTime(2024, 3, 15, 10, 30),
            updatedAt: DateTime(2024, 3, 15, 10, 30),
            filePath: null,
            priority: OutboxPriority.low.index,
          ),
        ],
      );
      final gate = createGate();
      // Keep the runner busy so queueSize > 0 when watchdog fires
      late Completer<void> gateReleased;
      when(gate.waitUntilIdle).thenAnswer((_) => gateReleased.future);
      final matrixService = MockMatrixService();
      when(() => matrixService.isLoggedIn()).thenReturn(true);
      when(
        () => matrixService.loginStateChanges,
      ).thenAnswer((_) => const Stream<SyncLoginState>.empty());
      when(
        () => processor.processQueue(),
      ).thenAnswer((_) async => OutboxProcessingResult.none);
      when(
        () => syncDatabase.watchOutboxCount(),
      ).thenAnswer((_) => const Stream<int>.empty());

      fakeAsync((async) {
        gateReleased = Completer<void>();
        final svc = MatrixOutboxService(
          syncDatabase: syncDatabase,
          loggingService: loggingService,
          vectorClockService: vectorClockService,
          journalDb: journalDb,
          documentsDirectory: documentsDirectory,
          userActivityService: userActivityService,
          repository: repository,
          messageSender: messageSender,
          processor: processor,
          activityGate: gate,
          ownsActivityGate: false,
          matrixService: matrixService,
        );
        // Make the queue active
        svc.enqueueNextSendRequest(delay: Duration.zero);
        async
          ..flushMicrotasks()
          ..elapse(Duration.zero)
          // Now watchdog fires while the queue is active
          ..elapse(const Duration(seconds: 10));
        verifyNever(
          () => loggingService.log(
            LogDomain.sync,
            'watchdog: pending+loggedIn idleQueue → enqueue',
            subDomain: 'watchdog',
          ),
        );
        gateReleased.complete();
        async.flushMicrotasks();
        unawaited(svc.dispose());
        async.flushMicrotasks();
      });
    });

    test('does not enqueue when not logged in', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      final gate = createGate();
      final matrixService = MockMatrixService();
      when(() => matrixService.isLoggedIn()).thenReturn(false);
      when(
        () => matrixService.loginStateChanges,
      ).thenAnswer((_) => const Stream<SyncLoginState>.empty());
      when(
        () => repository.fetchPending(limit: any(named: 'limit')),
      ).thenAnswer(
        (_) async => [
          OutboxItem(
            id: 1,
            message: '{}',
            subject: 's',
            status: OutboxStatus.pending.index,
            retries: 0,
            createdAt: DateTime(2024, 3, 15, 10, 30),
            updatedAt: DateTime(2024, 3, 15, 10, 30),
            filePath: null,
            priority: OutboxPriority.low.index,
          ),
        ],
      );
      when(
        () => syncDatabase.watchOutboxCount(),
      ).thenAnswer((_) => const Stream<int>.empty());
      when(
        () => processor.processQueue(),
      ).thenAnswer((_) async => OutboxProcessingResult.none);

      fakeAsync((async) {
        final svc = MatrixOutboxService(
          syncDatabase: syncDatabase,
          loggingService: loggingService,
          vectorClockService: vectorClockService,
          journalDb: journalDb,
          documentsDirectory: documentsDirectory,
          userActivityService: userActivityService,
          repository: repository,
          messageSender: messageSender,
          processor: processor,
          activityGate: gate,
          ownsActivityGate: false,
          matrixService: matrixService,
        );
        async.elapse(watchdogInterval);
        verifyNever(
          () => loggingService.log(
            LogDomain.sync,
            'watchdog: pending+loggedIn idleQueue → enqueue',
            subDomain: 'watchdog',
          ),
        );
        unawaited(svc.dispose());
        async.flushMicrotasks();
      });
    });

    test('handles fetchPending errors gracefully', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      when(
        () => repository.fetchPending(limit: any(named: 'limit')),
      ).thenThrow(Exception('boom'));
      when(
        () => processor.processQueue(),
      ).thenAnswer((_) async => OutboxProcessingResult.none);
      final gate = createGate();
      final matrixService = MockMatrixService();
      when(() => matrixService.isLoggedIn()).thenReturn(true);
      when(
        () => matrixService.loginStateChanges,
      ).thenAnswer((_) => const Stream<SyncLoginState>.empty());
      when(
        () => syncDatabase.watchOutboxCount(),
      ).thenAnswer((_) => const Stream<int>.empty());

      fakeAsync((async) {
        final svc = MatrixOutboxService(
          syncDatabase: syncDatabase,
          loggingService: loggingService,
          vectorClockService: vectorClockService,
          journalDb: journalDb,
          documentsDirectory: documentsDirectory,
          userActivityService: userActivityService,
          repository: repository,
          messageSender: messageSender,
          processor: processor,
          activityGate: gate,
          ownsActivityGate: false,
          matrixService: matrixService,
        );
        async.elapse(watchdogInterval);
        verify(
          () => loggingService.error(
            LogDomain.sync,
            any<Object>(),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'watchdog',
          ),
        ).called(1);
        unawaited(svc.dispose());
        async.flushMicrotasks();
      });
    });

    test('stops after dispose', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      when(
        () => repository.fetchPending(limit: any(named: 'limit')),
      ).thenAnswer(
        (_) async => [
          OutboxItem(
            id: 1,
            message: '{}',
            subject: 's',
            status: OutboxStatus.pending.index,
            retries: 0,
            createdAt: DateTime(2024, 3, 15, 10, 30),
            updatedAt: DateTime(2024, 3, 15, 10, 30),
            filePath: null,
            priority: OutboxPriority.low.index,
          ),
        ],
      );
      final gate = createGate();
      final matrixService = MockMatrixService();
      when(() => matrixService.isLoggedIn()).thenReturn(true);
      when(
        () => matrixService.loginStateChanges,
      ).thenAnswer((_) => const Stream<SyncLoginState>.empty());
      when(
        () => syncDatabase.watchOutboxCount(),
      ).thenAnswer((_) => const Stream<int>.empty());
      when(
        () => processor.processQueue(),
      ).thenAnswer((_) async => OutboxProcessingResult.none);

      fakeAsync((async) {
        final svc = MatrixOutboxService(
          syncDatabase: syncDatabase,
          loggingService: loggingService,
          vectorClockService: vectorClockService,
          journalDb: journalDb,
          documentsDirectory: documentsDirectory,
          userActivityService: userActivityService,
          repository: repository,
          messageSender: messageSender,
          processor: processor,
          activityGate: gate,
          ownsActivityGate: false,
          matrixService: matrixService,
        );
        async.elapse(watchdogInterval);
        unawaited(svc.dispose());
        // Further elapse should not trigger watchdog again
        async.elapse(const Duration(seconds: 20));
        verify(
          () => loggingService.log(
            LogDomain.sync,
            'watchdog: pending+loggedIn idleQueue → enqueue',
            subDomain: 'watchdog',
          ),
        ).called(1);
      });
    });
  });

  group('sent-outbox prune', () {
    test('startup prune fires after the 30-second grace and logs the removed '
        'count when rows are deleted — uses the SyncTuning retention so both '
        'desktop and mobile agree on the cutoff window. Calls the chunked '
        'variant so the writer lock is released between batches even on '
        'devices with hundreds of thousands of stale sent rows', () {
      fakeAsync((async) {
        when(
          () => repository.pruneSentOutboxItemsChunked(
            retention: SyncTuning.outboxSentRetention,
            chunkSize: any(named: 'chunkSize'),
            vacuumWhenDone: any(named: 'vacuumWhenDone'),
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((_) async => 42);

        final svc = buildService(
          activityGate: createGate(),
          ownsActivityGate: false,
        );
        addTearDown(() async {
          await svc.dispose();
          async.flushMicrotasks();
        });

        // Before the 30s grace — prune must not have fired yet.
        async
          ..elapse(const Duration(seconds: 20))
          ..flushMicrotasks();
        verifyNever(
          () => repository.pruneSentOutboxItemsChunked(
            retention: any(named: 'retention'),
            chunkSize: any(named: 'chunkSize'),
            vacuumWhenDone: any(named: 'vacuumWhenDone'),
            onProgress: any(named: 'onProgress'),
          ),
        );

        // Cross the 30s boundary — startup prune kicks.
        async
          ..elapse(const Duration(seconds: 20))
          ..flushMicrotasks();

        verify(
          () => repository.pruneSentOutboxItemsChunked(
            retention: SyncTuning.outboxSentRetention,
            chunkSize: any(named: 'chunkSize'),
            vacuumWhenDone: any(named: 'vacuumWhenDone'),
            onProgress: any(named: 'onProgress'),
          ),
        ).called(1);
        verify(
          () => loggingService.log(
            LogDomain.sync,
            any<String>(that: contains('prune.sent removed=42')),
            subDomain: 'prune',
          ),
        ).called(1);

        // The startup prune is a one-shot Timer that nulls itself out in
        // its callback (_startupPruneTimer = null). Advancing well past the
        // grace but short of the 24h periodic interval must NOT fire a
        // second startup prune — proving the one-shot timer does not
        // re-arm.
        async
          ..elapse(const Duration(minutes: 5))
          ..flushMicrotasks();
        verifyNever(
          () => repository.pruneSentOutboxItemsChunked(
            retention: any(named: 'retention'),
            chunkSize: any(named: 'chunkSize'),
            vacuumWhenDone: any(named: 'vacuumWhenDone'),
            onProgress: any(named: 'onProgress'),
          ),
        );
      });
    });

    test('periodic background prune passes vacuumWhenDone=false — VACUUM '
        'rewrites the whole DB file and would dominate the daily sweep cost '
        'long after the backlog has settled. The user-triggered Maintenance '
        'action is the place that pays for VACUUM', () {
      fakeAsync((async) {
        bool? capturedVacuum;
        when(
          () => repository.pruneSentOutboxItemsChunked(
            retention: any(named: 'retention'),
            chunkSize: any(named: 'chunkSize'),
            vacuumWhenDone: any(named: 'vacuumWhenDone'),
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((invocation) async {
          capturedVacuum = invocation.namedArguments[#vacuumWhenDone] as bool?;
          return 0;
        });

        final svc = buildService(
          activityGate: createGate(),
          ownsActivityGate: false,
        );
        addTearDown(() async {
          await svc.dispose();
          async.flushMicrotasks();
        });

        // Step past the 30s startup grace so the one-shot startup
        // prune fires and returns. Reset the captured value + the
        // mock interaction log so the assertion below proves the
        // periodic timer (not the startup timer) called the
        // repository — without this clear the test could pass on
        // the startup invocation alone, which says nothing about
        // the periodic path.
        async
          ..elapse(const Duration(seconds: 31))
          ..flushMicrotasks();
        capturedVacuum = null;
        clearInteractions(repository);

        // Now advance one full periodic interval. Only the periodic
        // timer can fire here, so the captured `vacuumWhenDone`
        // value belongs to it.
        async
          ..elapse(SyncTuning.outboxPruneInterval + const Duration(seconds: 1))
          ..flushMicrotasks();

        verify(
          () => repository.pruneSentOutboxItemsChunked(
            retention: any(named: 'retention'),
            chunkSize: any(named: 'chunkSize'),
            vacuumWhenDone: any(named: 'vacuumWhenDone'),
            onProgress: any(named: 'onProgress'),
          ),
        ).called(1);
        expect(capturedVacuum, isFalse);
      });
    });

    test('no log emission when the prune deletes zero rows — prevents the '
        'daily sweep from spamming the log once the backlog is drained', () {
      fakeAsync((async) {
        when(
          () => repository.pruneSentOutboxItemsChunked(
            retention: any(named: 'retention'),
            chunkSize: any(named: 'chunkSize'),
            vacuumWhenDone: any(named: 'vacuumWhenDone'),
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((_) async => 0);

        final svc = buildService(
          activityGate: createGate(),
          ownsActivityGate: false,
        );
        addTearDown(() async {
          await svc.dispose();
          async.flushMicrotasks();
        });

        async
          ..elapse(const Duration(seconds: 31))
          ..flushMicrotasks();

        verify(
          () => repository.pruneSentOutboxItemsChunked(
            retention: any(named: 'retention'),
            chunkSize: any(named: 'chunkSize'),
            vacuumWhenDone: any(named: 'vacuumWhenDone'),
            onProgress: any(named: 'onProgress'),
          ),
        ).called(1);
        verifyNever(
          () => loggingService.log(
            LogDomain.sync,
            any<String>(),
            subDomain: 'prune',
          ),
        );
      });
    });

    test('prune errors are captured under OUTBOX/prune and do not propagate — '
        'a transient DB failure in the sweep must not kill the outbox '
        "service's background work", () {
      fakeAsync((async) {
        when(
          () => repository.pruneSentOutboxItemsChunked(
            retention: any(named: 'retention'),
            chunkSize: any(named: 'chunkSize'),
            vacuumWhenDone: any(named: 'vacuumWhenDone'),
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((_) async => throw StateError('db gone'));

        final svc = buildService(
          activityGate: createGate(),
          ownsActivityGate: false,
        );
        addTearDown(() async {
          await svc.dispose();
          async.flushMicrotasks();
        });

        async
          ..elapse(const Duration(seconds: 31))
          ..flushMicrotasks();

        verify(
          () => loggingService.error(
            LogDomain.sync,
            any<Object>(),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: 'prune',
          ),
        ).called(1);
      });
    });

    test('dispose cancels the periodic prune timer — after dispose no further '
        'prune fires even when time advances past the interval', () {
      fakeAsync((async) {
        when(
          () => repository.pruneSentOutboxItemsChunked(
            retention: any(named: 'retention'),
            chunkSize: any(named: 'chunkSize'),
            vacuumWhenDone: any(named: 'vacuumWhenDone'),
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((_) async => 0);

        final svc = buildService(
          activityGate: createGate(),
          ownsActivityGate: false,
        );

        async
          ..elapse(const Duration(seconds: 31))
          ..flushMicrotasks();
        // Startup prune fired once.
        verify(
          () => repository.pruneSentOutboxItemsChunked(
            retention: any(named: 'retention'),
            chunkSize: any(named: 'chunkSize'),
            vacuumWhenDone: any(named: 'vacuumWhenDone'),
            onProgress: any(named: 'onProgress'),
          ),
        ).called(1);

        unawaited(svc.dispose());
        async.flushMicrotasks();

        // Advance past a full prune interval — nothing should fire.
        async
          ..elapse(SyncTuning.outboxPruneInterval + const Duration(hours: 1))
          ..flushMicrotasks();
        verifyNever(
          () => repository.pruneSentOutboxItemsChunked(
            retention: any(named: 'retention'),
            chunkSize: any(named: 'chunkSize'),
            vacuumWhenDone: any(named: 'vacuumWhenDone'),
            onProgress: any(named: 'onProgress'),
          ),
        );
      });
    });
  });

  group('_recordBackoff duplicate call — longer existing backoff not replaced -', () {
    test('when a shorter backoff arrives while a longer one is already set, '
        'the longer backoff is preserved', () async {
      when(
        () => journalDb.getConfigFlag(enableMatrixFlag),
      ).thenAnswer((_) async => true);
      when(
        () => repository.fetchPending(limit: any(named: 'limit')),
      ).thenAnswer((_) async => <OutboxItem>[]);

      final gate = createGate();
      var callCount = 0;
      // First call returns a long delay (15s), triggering _recordBackoff(15s).
      // Second call returns a shorter delay (5s), triggering _recordBackoff(5s).
      // The shorter backoff should NOT replace the longer one.
      when(() => processor.processQueue()).thenAnswer((_) async {
        callCount++;
        if (callCount == 1) {
          return OutboxProcessingResult.schedule(const Duration(seconds: 15));
        }
        // After the long backoff is set, if drain ever runs again return none.
        return OutboxProcessingResult.none;
      });

      final svc = buildService(
        activityGate: gate,
        ownsActivityGate: false,
        postDrainSettle: Duration.zero,
      );

      // First sendNext — drain returns a 15-second backoff.
      await svc.sendNext();
      expect(callCount, 1);

      // Verify a retry was scheduled (enqueueNextSendRequest called with
      // the 15s-derived delay).
      expect(svc.enqueueCalls, greaterThan(0));
      // The last adjusted delay should be close to the 15-second backoff.
      expectDelayCloseTo(
        svc.lastDelay,
        const Duration(seconds: 15),
        tolerance: const Duration(milliseconds: 200),
      );

      // Second sendNext — still within the 15-second window, so early return.
      await svc.sendNext();
      // processQueue NOT called again because we're still in the backoff window.
      expect(callCount, 1);

      await svc.dispose();
    });
  });

  group('sendNext backoff expiry -', () {
    test(
      'when backoff window has already elapsed by the next sendNext call, '
      '_nextSendAllowedAt is cleared and the drain proceeds',
      () async {
        when(
          () => journalDb.getConfigFlag(enableMatrixFlag),
        ).thenAnswer((_) async => true);
        when(
          () => repository.fetchPending(limit: any(named: 'limit')),
        ).thenAnswer((_) async => <OutboxItem>[]);

        final gate = createGate();
        var callCount = 0;
        when(() => processor.processQueue()).thenAnswer((_) async {
          callCount++;
          return OutboxProcessingResult.none;
        });

        final svc = buildService(
          activityGate: gate,
          ownsActivityGate: false,
          postDrainSettle: Duration.zero,
        );

        svc.debugNextSendAllowedAt = DateTime.utc(2000);

        await svc.sendNext();

        expect(svc.debugNextSendAllowedAt, isNull);
        expect(callCount, greaterThan(0));

        await svc.dispose();
      },
    );
  });

  group('sendNext coalesced state logging -', () {
    test(
      'second sendNext with same loggedIn/canProcess state skips the DB probe '
      'when called within the quiet window',
      () async {
        when(
          () => journalDb.getConfigFlag(enableMatrixFlag),
        ).thenAnswer((_) async => true);
        when(
          () => processor.processQueue(),
        ).thenAnswer((_) async => OutboxProcessingResult.none);
        when(
          () => repository.fetchPending(limit: any(named: 'limit')),
        ).thenAnswer((_) async => <OutboxItem>[]);

        final gate = createGate();
        final svc = MatrixOutboxService(
          syncDatabase: syncDatabase,
          loggingService: loggingService,
          vectorClockService: vectorClockService,
          journalDb: journalDb,
          documentsDirectory: documentsDirectory,
          userActivityService: userActivityService,
          repository: repository,
          messageSender: messageSender,
          processor: processor,
          activityGate: gate,
          ownsActivityGate: false,
          postDrainSettle: Duration.zero,
        );

        // First call — always logs (no previous state recorded).
        await svc.sendNext();
        final firstCallFetchCount = verify(
          () => repository.fetchPending(limit: any(named: 'limit')),
        ).callCount;
        expect(firstCallFetchCount, greaterThanOrEqualTo(1));

        clearInteractions(repository);
        clearInteractions(processor);
        when(
          () => repository.fetchPending(limit: any(named: 'limit')),
        ).thenAnswer((_) async => <OutboxItem>[]);

        // Second call — same state, within quiet window → skips DB probe.
        await svc.sendNext();
        verifyNever(
          () => repository.fetchPending(limit: any(named: 'limit')),
        );
        verify(() => processor.processQueue()).called(greaterThanOrEqualTo(1));

        await svc.dispose();
      },
    );
  });
}
