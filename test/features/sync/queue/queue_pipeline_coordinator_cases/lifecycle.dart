part of '../queue_pipeline_coordinator_test.dart';

extension _QueueLifecycleCases on _QueueCoordinatorTestSetup {
  void registerStart() {
    test(
      'start seeds the marker, prunes strays, starts the bridge, and only '
      'then reports it has started',
      () async {
        final coordinator = build();
        var startedAfterPrune = false;
        coordinator.onStarted = () {
          // The hook is what opens the sync isolate's leases: pruning must
          // be behind it, or a stranded row could be leased first.
          verify(() => queue.pruneStrandedEntries(roomId)).called(1);
          verify(bridge.start).called(1);
          startedAfterPrune = true;
        };
        await coordinator.start();
        expect(coordinator.isRunning, isTrue);
        expect(startedAfterPrune, isTrue);
        verify(() => seeder.seedIfAbsent(roomId)).called(1);
        await coordinator.stop();
      },
    );
  }

  void registerProducerOnly() {
    test(
      'the producer seam the UI isolate drives answers from the bridge and '
      'the queue',
      () async {
        final coordinator = build();
        var started = false;
        coordinator.onStarted = () => started = true;

        await coordinator.start();
        expect(coordinator.isRunning, isTrue);
        expect(started, isTrue);
        verify(() => queue.pruneStrandedEntries(roomId)).called(1);
        verify(bridge.start).called(1);

        when(() => bridge.isBridgeInFlight).thenReturn(true);
        expect(coordinator.isBridgeInFlight, isTrue);
        void completed() {}
        coordinator.onBridgeCompleted = completed;
        verify(() => bridge.onBridgeCompleted = completed).called(1);
        when(() => bridge.onBridgeCompleted).thenReturn(completed);
        expect(coordinator.onBridgeCompleted, same(completed));
        // Start ran its own catch-up pass; the trigger is one more.
        verify(bridge.bridgeNow).called(1);
        await coordinator.triggerBridge();
        verify(bridge.bridgeNow).called(1);
        // No barren bridge recorded: nothing to recover, nothing thrown.
        coordinator.maybeStartGapRecovery();
        when(queue.resurrectAll).thenAnswer((_) async => 3);
        expect(await coordinator.retrySkipped(), 3);
        void walkStarted() {}
        coordinator.onBridgeStarted = walkStarted;
        verify(() => bridge.onBridgeStarted = walkStarted).called(1);
        when(() => bridge.onBridgeStarted).thenReturn(walkStarted);
        expect(coordinator.onBridgeStarted, same(walkStarted));

        await coordinator.stop();
        expect(coordinator.isRunning, isFalse);
        verify(queue.dispose).called(1);
      },
    );
  }

  void registerStartUnwind() {
    test(
      'startup unwind waits for response admission before stopping the '
      'bridge',
      () async {
        // Start parks on its first resurrection pass with the live
        // subscriptions attached; the started hook then fails it.
        final startGate = Completer<int>();
        final enqueueGate = Completer<EnqueueResult>();
        when(
          () => queue.resurrectByReason(undecodableReason),
        ).thenAnswer((_) => startGate.future);
        when(
          () => queue.enqueueLive(any()),
        ).thenAnswer((_) => enqueueGate.future);
        final coordinator = build()
          ..onStarted = () => throw StateError('started hook failed');
        final startFuture = coordinator.start();
        var startFinished = false;
        final result = expectLater(
          startFuture,
          throwsStateError,
        ).then((_) => startFinished = true);
        await pumpEventQueue();
        deliverPayload(buildEvent(EventTypes.Message));
        await pumpEventQueue();
        verify(() => queue.enqueueLive(any())).called(1);
        startGate.complete(0);
        await pumpEventQueue();
        try {
          expect(startFinished, isFalse);
          verifyNever(bridge.stop);
        } finally {
          enqueueGate.complete(EnqueueResult.empty);
          await result;
        }
        verify(bridge.stop).called(1);
        expect(coordinator.isRunning, isFalse);
        coordinator.onStarted = null;
        await coordinator.start();
        expect(coordinator.isRunning, isTrue);
        await coordinator.stop();
      },
    );

    test(
      'startup unwind contains a pending ciphertext floor failure',
      () async {
        final startGate = Completer<int>();
        final floorGate = Completer<void>();
        when(
          () => queue.resurrectByReason(undecodableReason),
        ).thenAnswer((_) => startGate.future);
        when(
          () => queue.lowerResumeFloor(roomId: roomId, originTs: 1234),
        ).thenAnswer((_) => floorGate.future);
        final startError = StateError('started hook failed');
        final coordinator = build()..onStarted = () => throw startError;
        final startFuture = coordinator.start();
        var finished = false;
        final result = expectLater(
          startFuture,
          throwsA(same(startError)),
        ).then((_) => finished = true);
        await pumpEventQueue();
        timelineCtl.add(buildEvent(EventTypes.Encrypted));
        await pumpEventQueue();
        verify(
          () => queue.lowerResumeFloor(roomId: roomId, originTs: 1234),
        ).called(1);
        startGate.complete(0);
        await pumpEventQueue();
        try {
          expect(finished, isFalse);
          verifyNever(bridge.stop);
        } finally {
          floorGate.completeError(StateError('floor failed'));
          await result;
        }
        verify(bridge.stop).called(1);
        expect(coordinator.isRunning, isFalse);
        verify(
          () => logging.error(
            LogDomain.sync,
            any(),
            stackTrace: any(named: 'stackTrace'),
            subDomain: 'queue.coordinator.start.inFlightEnqueues',
          ),
        ).called(1);
        coordinator.onStarted = null;
        await coordinator.start();
        expect(coordinator.isRunning, isTrue);
        await coordinator.stop();
      },
    );

    test(
      'start() unwind awaits an in-flight attachment-path flush before '
      'tearing down and leaves the coordinator retryable',
      () async {
        final bench = _GladosBench();
        addTearDown(bench.dispose);
        final attachmentIndex = _SyncPathAttachmentIndex();
        final flushGate = Completer<void>();

        when(
          () => bench.queue.resurrectByPaths(any()),
        ).thenAnswer((_) => flushGate.future.then((_) => 0));

        final coordinator = bench.buildCoordinator(
          attachmentIndex: attachmentIndex,
        );
        coordinator.onStarted = () {
          // _attachmentPathSub is live by now. Land a path synchronously
          // and force the debounced flush to start (it parks on
          // flushGate); the throw then runs the unwind with
          // _attachmentPathFlushInFlight non-null.
          attachmentIndex.ctl.add('/attachments/a.json');
          unawaited(coordinator.flushPendingPathResurrectionsForTest());
          throw StateError('started hook failed');
        };

        final startFuture = coordinator.start();
        // Let start() reach the unwind's `await pendingFlush`.
        await pumpEventQueue();
        // The unwind is parked on the flush; the failure has not
        // propagated yet and the bridge has not been torn down.
        verifyNever(bench.bridge.stop);

        flushGate.complete();
        await expectLater(startFuture, throwsStateError);

        // The flush completed before teardown and teardown ran fully.
        verify(
          () => bench.queue.resurrectByPaths(['/attachments/a.json']),
        ).called(1);
        verify(bench.bridge.stop).called(1);
        expect(coordinator.isRunning, isFalse);

        // The unwind left a retryable coordinator: a second start() (with
        // the hook now healthy) succeeds.
        coordinator.onStarted = null;
        await coordinator.start();
        expect(coordinator.isRunning, isTrue);
        await coordinator.stop();
        await attachmentIndex.ctl.close();
      },
    );
  }

  void registerShutdown() {
    for (final failingStage in <String?>[null, 'bridge', 'queue']) {
      test(
        'stop disposes the queue only once the bridge has stopped, and '
        'returns only once the queue is disposed'
        '${failingStage == null ? '' : ' — $failingStage failing late'}',
        () async {
          final failure = StateError('$failingStage teardown failed');
          final bridgeStopped = Completer<void>();
          final queueDisposed = Completer<void>();
          final stages = <String>[];
          when(bridge.stop).thenAnswer((_) async {
            stages.add('bridge');
            await bridgeStopped.future;
            if (failingStage == 'bridge') throw failure;
          });
          when(queue.dispose).thenAnswer((_) async {
            stages.add('queue');
            await queueDisposed.future;
            if (failingStage == 'queue') throw failure;
          });
          final coordinator = build();
          await coordinator.start();

          var stopped = false;
          final stopping = coordinator.stop().then((_) => stopped = true);
          await pumpEventQueue();
          expect(stages, ['bridge']);
          expect(stopped, isFalse);

          bridgeStopped.complete();
          await pumpEventQueue();
          expect(stages, ['bridge', 'queue']);
          expect(stopped, isFalse);

          queueDisposed.complete();
          await stopping;
          expect(coordinator.isRunning, isFalse);
          if (failingStage == null) {
            verifyNever(
              () => logging.error(
                LogDomain.sync,
                any<Object>(),
                stackTrace: any<StackTrace>(named: 'stackTrace'),
                subDomain: any(
                  named: 'subDomain',
                  that: startsWith('queue.coordinator.stop'),
                ),
              ),
            );
          } else {
            verify(
              () => logging.error(
                LogDomain.sync,
                failure,
                stackTrace: any<StackTrace>(named: 'stackTrace'),
                subDomain: 'queue.coordinator.stop.$failingStage',
              ),
            ).called(1);
          }

          // A second stop is a no-op once the first tore everything down.
          await coordinator.stop();
          expect(stages, ['bridge', 'queue']);
        },
      );
    }
  }

  void registerBridgeFacade() {
    test('triggerBridge delegates to bridge.bridgeNow', () async {
      when(bridge.bridgeNow).thenAnswer((_) async {});
      final coordinator = build();
      await coordinator.triggerBridge();
      verify(bridge.bridgeNow).called(1);
    });

    test(
      'isBridgeInFlight forwards from the bridge coordinator — this is '
      'the gate the backfill service reads to skip analysis during a walk',
      () {
        when(() => bridge.isBridgeInFlight).thenReturn(true);
        final coordinator = build();
        expect(coordinator.isBridgeInFlight, isTrue);

        when(() => bridge.isBridgeInFlight).thenReturn(false);
        expect(coordinator.isBridgeInFlight, isFalse);
      },
    );

    test(
      'onBridgeCompleted getter/setter forwards to the bridge — backfill '
      'service subscribes through the coordinator facade so the two do '
      'not need to know about each other directly',
      () {
        void callback() {}
        final coordinator = build()..onBridgeCompleted = callback;
        verify(() => bridge.onBridgeCompleted = callback).called(1);

        when(() => bridge.onBridgeCompleted).thenReturn(callback);
        expect(coordinator.onBridgeCompleted, same(callback));
      },
    );
  }

  void registerStartErrors() {
    test('start logs noRoom when there is no current room', () async {
      when(() => roomManager.currentRoomId).thenReturn(null);
      final coordinator = build();
      await coordinator.start();

      verifyNever(() => seeder.seedIfAbsent(any()));
      verify(
        () => logging.log(
          any<LogDomain>(),
          any<String>(that: contains('queue.coordinator.start.noRoom')),
          subDomain: any<String>(named: 'subDomain'),
        ),
      ).called(1);
      expect(coordinator.isRunning, isTrue);
      await coordinator.stop();
    });

    test('start swallows seeder errors and continues', () async {
      when(
        () => seeder.seedIfAbsent(any()),
      ).thenThrow(StateError('seed failed'));
      final coordinator = build();
      await coordinator.start();

      expect(coordinator.isRunning, isTrue);
      verify(
        () => logging.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: any<String>(
            named: 'subDomain',
            that: contains('start.seed'),
          ),
        ),
      ).called(1);
      await coordinator.stop();
    });

    test(
      'start unwinds when the started hook throws and leaves the '
      'coordinator stopped and startable',
      () async {
        final coordinator = build()
          ..onStarted = () => throw StateError('hook died');

        await expectLater(coordinator.start(), throwsA(isA<StateError>()));
        expect(coordinator.isRunning, isFalse);
        verify(bridge.stop).called(1);

        coordinator.onStarted = null;
        await coordinator.start();
        expect(coordinator.isRunning, isTrue);
        await coordinator.stop();
      },
    );
  }

  void registerQueueFacade() {
    test('queue getter exposes the underlying InboundQueue', () {
      final coordinator = build();
      expect(coordinator.queue, same(queue));
    });
  }

  void registerPendingShutdownAndDefaultLifecycle() {
    test(
      'stop() waits for an in-flight live enqueue before disposing the '
      'queue — a producer mid-insert when shutdown begins must finish its '
      'write so disposal never races a live enqueueLive() call',
      () async {
        // Gate enqueueLive on a completer so the tracked future stays in
        // `_inFlightEnqueues` across the start of stop().
        final enqueueGate = Completer<EnqueueResult>();
        when(
          () => queue.enqueueLive(any()),
        ).thenAnswer((_) => enqueueGate.future);

        final coordinator = build();
        await coordinator.start();

        deliverPayload(buildEvent(EventTypes.Message));
        // Let _handleLiveEvent run through _safeEnqueue so the
        // gated enqueueLive future is registered in _inFlightEnqueues.
        await pumpEventQueue();
        verify(() => queue.enqueueLive(any())).called(1);

        var stopDone = false;
        final stopFuture = coordinator.stop().then((_) => stopDone = true);
        await pumpEventQueue();
        // stop() is parked on Future.wait(_inFlightEnqueues) — the queue
        // must not be disposed while the enqueue is still in flight.
        expect(
          stopDone,
          isFalse,
          reason: 'stop must await the in-flight enqueue',
        );
        verifyNever(() => queue.dispose());

        // Release the enqueue; stop() can now drain the in-flight set and
        // proceed to teardown.
        enqueueGate.complete(EnqueueResult.empty);
        await stopFuture;

        expect(stopDone, isTrue);
        verify(() => queue.dispose()).called(1);
        expect(coordinator.isRunning, isFalse);
      },
    );

    test(
      'coordinator built without overrides drives a real start/stop '
      'lifecycle: the default QueueMarkerSeeder seeds the live syncDb '
      'marker from legacy settings and isRunning flips true then false',
      () async {
        // No override collaborators: the coordinator builds its own
        // InboundQueue, BridgeCoordinator, and QueueMarkerSeeder
        // against the real in-memory databases.
        when(() => sessionManager.client).thenReturn(client);
        // The default seeder reads the legacy marker from settings; supply a
        // value so a successful seed is observable as a queue_markers row.
        when(
          () => settingsDb.itemByKey(lastReadMatrixEventId),
        ).thenAnswer((_) async => r'$legacy-anchor');
        when(
          () => settingsDb.itemByKey(lastReadMatrixEventTs),
        ).thenAnswer((_) async => '7000');
        // Keep the fire-and-forget startup bridge a clean no-op (noRoom)
        // rather than letting it attempt a real /messages walk.
        when(() => client.getRoomById(RoomId(roomId))).thenReturn(null);

        final coordinator = QueuePipelineCoordinator(
          syncEventTrust: AdmittingSyncEventTrust(),
          syncDb: syncDb,
          settingsDb: settingsDb,
          sessionManager: sessionManager,
          roomManager: roomManager,
          logging: logging,
        );

        expect(coordinator.isRunning, isFalse);

        await coordinator.start();
        expect(coordinator.isRunning, isTrue);

        // The default seeder ran against the real syncDb during start() and
        // migrated the legacy marker — proving the default collaborator was
        // wired with the live databases, not a stub.
        final marker = await (syncDb.select(
          syncDb.queueMarkers,
        )..where((t) => t.roomId.equals(roomId))).getSingle();
        expect(marker.lastAppliedEventId, r'$legacy-anchor');
        expect(marker.lastAppliedTs, 7000);

        await coordinator.stop();
        expect(coordinator.isRunning, isFalse);
      },
    );
  }

  void registerStartupRecovery() {
    group('P1 fixes', () {
      test(
        'start() fires a background bridge pass for startup catch-up',
        () async {
          final coordinator = build();
          await coordinator.start();
          // The unawaited safeStartupBridge microtask needs to settle.
          await pumpEventQueue();

          verify(bridge.bridgeNow).called(1);
          await coordinator.stop();
        },
      );

      test(
        'start() skips startup bridge when there is no current room',
        () async {
          when(() => roomManager.currentRoomId).thenReturn(null);
          final coordinator = build();
          await coordinator.start();
          await pumpEventQueue();

          verifyNever(bridge.bridgeNow);
          await coordinator.stop();
        },
      );

      test(
        'start() swallows startup bridge errors with a captured exception',
        () async {
          when(bridge.bridgeNow).thenThrow(StateError('bridge broke'));
          final coordinator = build();
          await coordinator.start();
          await pumpEventQueue();

          verify(
            () => logging.error(
              any<LogDomain>(),
              any<Object>(),
              stackTrace: any<StackTrace>(named: 'stackTrace'),
              subDomain: any<String>(
                named: 'subDomain',
                that: contains('startupBridge'),
              ),
            ),
          ).called(1);
          await coordinator.stop();
        },
      );

      test(
        'onRoomChanged seeds the new room and prunes stranded rows',
        () async {
          final coordinator = build();
          await coordinator.onRoomChanged('!other:example.org');

          verify(() => seeder.seedIfAbsent('!other:example.org')).called(1);
          verify(
            () => queue.pruneStrandedEntries('!other:example.org'),
          ).called(1);
        },
      );

      test(
        'onRoomChanged swallows seeder errors and still logs the event',
        () async {
          when(
            () => seeder.seedIfAbsent(any()),
          ).thenThrow(StateError('seed failed'));

          final coordinator = build();
          await coordinator.onRoomChanged('!other:example.org');

          verify(
            () => logging.error(
              any<LogDomain>(),
              any<Object>(),
              stackTrace: any<StackTrace>(named: 'stackTrace'),
              subDomain: any<String>(
                named: 'subDomain',
                that: contains('onRoomChanged'),
              ),
            ),
          ).called(1);
        },
      );
    });
  }
}
