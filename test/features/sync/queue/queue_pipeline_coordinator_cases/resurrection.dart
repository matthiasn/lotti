part of '../queue_pipeline_coordinator_test.dart';

extension _ResurrectionCases on _QueueCoordinatorTestSetup {
  void registerResurrection() {
    group('signal-driven resurrection', () {
      test(
        'when the AttachmentIndex records a new path, the coordinator '
        'flushes the debounced batch through resurrectByPaths so an '
        'abandoned row waiting on that attachment is flipped back to '
        'enqueued in a single bulk DB call instead of a per-path SELECT '
        '+ UPDATE pair (see 2026-05-12 super_slow log: 222 hits/day at '
        '~384 ms each)',
        () async {
          final attachmentIndex = AttachmentIndex(logging: logging);
          addTearDown(attachmentIndex.dispose);
          when(
            () => queue.resurrectByPaths(any<Iterable<String>>()),
          ).thenAnswer((_) async => 1);

          final coordinator = QueuePipelineCoordinator(
            syncEventTrust: AdmittingSyncEventTrust(),
            syncDb: syncDb,
            settingsDb: settingsDb,
            sessionManager: sessionManager,
            roomManager: roomManager,
            logging: logging,
            attachmentIndex: attachmentIndex,
            queueOverride: queue,
            bridgeOverride: bridge,
            seederOverride: seeder,
          );
          await coordinator.start();

          final event = MockEvent();
          when(() => event.attachmentMimetype).thenReturn('audio/m4a');
          when(() => event.content).thenReturn({
            'relativePath': 'audio/2026-04-21/foo.m4a.json',
          });
          when(() => event.eventId)
              .thenReturn(const EventId(r'$attachmentEvent'));
          attachmentIndex.record(event);

          await pumpEventQueue();
          await coordinator.flushPendingPathResurrectionsForTest();

          final captured =
              verify(
                    () =>
                        queue.resurrectByPaths(captureAny<Iterable<String>>()),
                  ).captured.single
                  as Iterable<String>;
          expect(captured, contains('/audio/2026-04-21/foo.m4a.json'));

          await coordinator.stop();
        },
      );

      test(
        'a burst of pathRecorded events lands in a single resurrectByPaths '
        'call once the debounce window closes — fold the N writer-lock '
        'transactions captured in the 2026-05-12 super_slow log (10+ '
        'identical-elapsed hits in the same millisecond span) into one '
        'bulk DB round-trip',
        () async {
          final attachmentIndex = AttachmentIndex(logging: logging);
          addTearDown(attachmentIndex.dispose);
          when(
            () => queue.resurrectByPaths(any<Iterable<String>>()),
          ).thenAnswer((_) async => 3);

          final coordinator = QueuePipelineCoordinator(
            syncEventTrust: AdmittingSyncEventTrust(),
            syncDb: syncDb,
            settingsDb: settingsDb,
            sessionManager: sessionManager,
            roomManager: roomManager,
            logging: logging,
            attachmentIndex: attachmentIndex,
            queueOverride: queue,
            bridgeOverride: bridge,
            seederOverride: seeder,
          );
          await coordinator.start();

          for (final path in [
            'audio/2026-04-21/a.m4a.json',
            'audio/2026-04-21/b.m4a.json',
            'images/2026-04-21/c.jpg.json',
          ]) {
            final event = MockEvent();
            when(() => event.attachmentMimetype).thenReturn('audio/m4a');
            when(() => event.content).thenReturn({'relativePath': path});
            when(() => event.eventId)
                .thenReturn(EventId('\$ev-${path.hashCode}'));
            attachmentIndex.record(event);
          }
          // Flush all queued microtasks first, then drain the timer.
          await pumpEventQueue();
          await coordinator.flushPendingPathResurrectionsForTest();

          final captured =
              verify(
                    () =>
                        queue.resurrectByPaths(captureAny<Iterable<String>>()),
                  ).captured.single
                  as Iterable<String>;
          expect(
            captured.toSet(),
            {
              '/audio/2026-04-21/a.m4a.json',
              '/audio/2026-04-21/b.m4a.json',
              '/images/2026-04-21/c.jpg.json',
            },
            reason:
                'three paths recorded inside one debounce window must '
                'collapse to one bulk resurrectByPaths call, not three '
                'separate ones',
          );
          // Single call covers the whole burst.

          await coordinator.stop();
        },
      );

      test(
        'stop waits for every attachment batch even when the last finishes first',
        () async {
          final attachmentIndex = AttachmentIndex(logging: logging);
          addTearDown(attachmentIndex.dispose);
          final first = Completer<int>();
          var calls = 0;
          when(
            () => queue.resurrectByPaths(any<Iterable<String>>()),
          ).thenAnswer((_) async => ++calls == 1 ? first.future : 1);

          final coordinator = QueuePipelineCoordinator(
            syncEventTrust: AdmittingSyncEventTrust(),
            syncDb: syncDb,
            settingsDb: settingsDb,
            sessionManager: sessionManager,
            roomManager: roomManager,
            logging: logging,
            attachmentIndex: attachmentIndex,
            queueOverride: queue,
            bridgeOverride: bridge,
            seederOverride: seeder,
          );
          await coordinator.start();

          Future<void> record(String id) async {
            final event = MockEvent();
            when(() => event.attachmentMimetype).thenReturn('audio/m4a');
            when(() => event.content).thenReturn({
              'relativePath': 'audio/2026-04-21/$id.m4a.json',
            });
            when(() => event.eventId).thenReturn(EventId(id));
            attachmentIndex.record(event);
            await pumpEventQueue();
          }

          await record(r'$first');
          final earlier = coordinator.flushPendingPathResurrectionsForTest();
          await record(r'$second');
          final later = coordinator.flushPendingPathResurrectionsForTest();
          await pumpEventQueue();
          expect(calls, 2);

          var stopped = false;
          final stop = coordinator.stop().whenComplete(() => stopped = true);
          await pumpEventQueue();
          expect(stopped, isFalse);
          verifyNever(queue.dispose);
          first.complete(1);
          await Future.wait([earlier, later, stop]);
          verify(queue.dispose).called(1);
        },
      );

      test(
        'starting the pipeline resurrects the events skipped as '
        'undecodable, so an updated build applies them',
        () {
          fakeAsync((async) {
            when(
              () => queue.resurrectByReason(any<String>()),
            ).thenAnswer((_) async => 0);
            final coordinator = QueuePipelineCoordinator(
              syncEventTrust: AdmittingSyncEventTrust(),
              syncDb: syncDb,
              settingsDb: settingsDb,
              sessionManager: sessionManager,
              roomManager: roomManager,
              logging: logging,
              queueOverride: queue,
              bridgeOverride: bridge,
              seederOverride: seeder,
            );
            addTearDown(() async => coordinator.stop());
            unawaited(coordinator.start());
            async.flushMicrotasks();

            verify(
              () => queue.resurrectByReason(undecodableReason),
            ).called(1);
          });
        },
      );

      test(
        'starting the pipeline re-checks events held from a device not '
        'trusted yet, and a failing check is logged without stopping it',
        () {
          fakeAsync((async) {
            when(
              () => queue.resurrectByReason(any<String>()),
            ).thenAnswer((_) async => 0);
            when(
              () => queue.readmitUntrusted(any()),
            ).thenThrow(StateError('ledger locked'));
            final coordinator = QueuePipelineCoordinator(
              syncEventTrust: AdmittingSyncEventTrust(),
              syncDb: syncDb,
              settingsDb: settingsDb,
              sessionManager: sessionManager,
              roomManager: roomManager,
              logging: logging,
              queueOverride: queue,
              bridgeOverride: bridge,
              seederOverride: seeder,
            );
            addTearDown(() async => coordinator.stop());
            unawaited(coordinator.start());
            async.flushMicrotasks();

            verify(() => queue.readmitUntrusted(any())).called(1);
            verify(
              () => logging.error(
                LogDomain.sync,
                any<Object>(that: isA<StateError>()),
                stackTrace: any<StackTrace?>(named: 'stackTrace'),
                subDomain: any(
                  named: 'subDomain',
                  that: endsWith('.readmitUntrusted'),
                ),
              ),
            ).called(1);
          });
        },
      );

      test(
        'a failed undecodable resurrection is logged and the pipeline '
        'still starts',
        () {
          fakeAsync((async) {
            when(
              () => queue.resurrectByReason(undecodableReason),
            ).thenThrow(StateError('ledger locked'));
            final coordinator = QueuePipelineCoordinator(
              syncEventTrust: AdmittingSyncEventTrust(),
              syncDb: syncDb,
              settingsDb: settingsDb,
              sessionManager: sessionManager,
              roomManager: roomManager,
              logging: logging,
              queueOverride: queue,
              bridgeOverride: bridge,
              seederOverride: seeder,
            );
            addTearDown(() async => coordinator.stop());
            var started = false;
            unawaited(coordinator.start().then((_) => started = true));
            async.flushMicrotasks();

            expect(started, isTrue);
            verify(
              () => logging.error(
                any<LogDomain>(),
                any<Object>(),
                stackTrace: any<StackTrace?>(named: 'stackTrace'),
                subDomain: any(
                  named: 'subDomain',
                  that: contains('resurrectUndecodable'),
                ),
              ),
            ).called(1);
          });
        },
      );
    });
  }

  void registerResurrectionErrors() {
    group('resurrection subscription error paths', () {
      test(
        'when resurrectByPaths throws on the debounced flush, the '
        'exception is logged under the resurrectByPaths subDomain — a '
        'broken queue must not silently drop resurrection signals',
        () async {
          final attachmentIndex = AttachmentIndex(logging: logging);
          addTearDown(attachmentIndex.dispose);
          when(
            () => queue.resurrectByPaths(any<Iterable<String>>()),
          ).thenThrow(StateError('queue gone'));

          final coordinator = QueuePipelineCoordinator(
            syncEventTrust: AdmittingSyncEventTrust(),
            syncDb: syncDb,
            settingsDb: settingsDb,
            sessionManager: sessionManager,
            roomManager: roomManager,
            logging: logging,
            attachmentIndex: attachmentIndex,
            queueOverride: queue,
            bridgeOverride: bridge,
            seederOverride: seeder,
          );
          await coordinator.start();

          final event = MockEvent();
          when(() => event.attachmentMimetype).thenReturn('audio/m4a');
          when(() => event.content).thenReturn({
            'relativePath': 'audio/2026-04-21/foo.m4a.json',
          });
          when(() => event.eventId).thenReturn(const EventId(r'$attachment'));
          attachmentIndex.record(event);
          await pumpEventQueue();
          await coordinator.flushPendingPathResurrectionsForTest();

          verify(
            () => logging.error(
              any<LogDomain>(),
              any<Object>(),
              stackTrace: any<StackTrace>(named: 'stackTrace'),
              subDomain: any<String>(
                named: 'subDomain',
                that: contains('resurrectByPaths'),
              ),
            ),
          ).called(1);

          await coordinator.stop();
        },
      );

      test(
        'an error on the AttachmentIndex.pathRecorded stream is routed to '
        'the subscription onError handler and logged under the pathRecorded '
        'subDomain — a faulting source must not take the pipeline down',
        () async {
          final attachmentIndex = _ErroringAttachmentIndex();
          addTearDown(attachmentIndex.dispose);

          final coordinator = QueuePipelineCoordinator(
            syncEventTrust: AdmittingSyncEventTrust(),
            syncDb: syncDb,
            settingsDb: settingsDb,
            sessionManager: sessionManager,
            roomManager: roomManager,
            logging: logging,
            attachmentIndex: attachmentIndex,
            queueOverride: queue,
            bridgeOverride: bridge,
            seederOverride: seeder,
          );
          await coordinator.start();

          attachmentIndex.errorCtl.addError(StateError('path source boom'));
          await pumpEventQueue();

          verify(
            () => logging.error(
              any<LogDomain>(),
              any<Object>(),
              stackTrace: any<StackTrace>(named: 'stackTrace'),
              subDomain: any<String>(
                named: 'subDomain',
                that: contains('pathRecorded'),
              ),
            ),
          ).called(1);
          // The subscription survives the error — the coordinator keeps
          // running rather than tearing down.
          expect(coordinator.isRunning, isTrue);

          await coordinator.stop();
        },
      );
    });
  }
}
