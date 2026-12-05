import 'dart:async';
import 'dart:collection';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/features/sync/matrix/key_verification_runner.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:matrix/encryption/utils/key_verification.dart';
import 'package:matrix/matrix.dart';
// No internal SDK controllers in tests
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import 'key_verification_runner_test_helpers.dart';

// ignore_for_file: cascade_invocations

void main() {
  group('KeyVerificationRunner', () {
    test(
      'publishes emoji state changes and stops when verification completes',
      () {
        final controller = runnerController();

        fakeAsync((async) {
          final verification = MockKeyVerification();
          final steps = Queue<String?>.from([
            null,
            'm.key.verification.key',
            EventTypes.KeyVerificationDone,
          ]);
          String? lastStep;
          when(() => verification.lastStep).thenAnswer((_) {
            if (steps.isNotEmpty) {
              lastStep = steps.removeFirst();
            }
            return lastStep;
          });
          final doneStates = Queue<bool>.from([false, false, true]);
          var lastDone = false;
          when(() => verification.isDone).thenAnswer((_) {
            if (doneStates.isNotEmpty) {
              lastDone = doneStates.removeFirst();
            }
            return lastDone;
          });
          when(
            () => verification.sasEmojis,
          ).thenReturn([KeyVerificationEmoji(3)]);

          final emitted = <KeyVerificationRunner>[];
          controller.stream.listen(emitted.add);

          final runner = KeyVerificationRunner(
            verification,
            direction: SyncVerificationDirection.outgoing,
            controller: controller,
            name: 'Test runner',
            domainLogger: MockDomainLogger(),
          );

          expect(runner.lastStep, '');
          expect(emitted, isNotEmpty);

          async.elapse(const Duration(milliseconds: 100));
          expect(runner.lastStep, 'm.key.verification.key');
          expect(runner.emojis?.first.number, 3);

          async.elapse(const Duration(milliseconds: 100));
          expect(runner.lastStep, EventTypes.KeyVerificationDone);
          expect(async.periodicTimerCount, 0);

          final emissionCount = emitted.length;
          clearInteractions(verification);
          async.elapse(const Duration(milliseconds: 500));
          expect(emitted.length, emissionCount);
          verifyNever(() => verification.lastStep);
          verifyNever(() => verification.isDone);
          runner.stopTimer();
        });
      },
    );

    test(
      'invokes completion callback exactly once when done state changes',
      () {
        final controller = runnerController();

        fakeAsync((async) {
          final verification = MockKeyVerification();
          when(
            () => verification.lastStep,
          ).thenReturn('m.key.verification.key');
          final doneStates = Queue<bool>.from([false, true, true, true]);
          var currentDone = false;
          var currentState = KeyVerificationState.waitingAccept;
          when(() => verification.state).thenAnswer((_) => currentState);
          when(() => verification.isDone).thenAnswer((_) {
            if (doneStates.isNotEmpty) {
              currentDone = doneStates.removeFirst();
            }
            // A real success also reaches `state == done`; `isDone` alone is
            // ambiguous, since a cancel sets it too.
            if (currentDone) {
              currentState = KeyVerificationState.done;
            }
            return currentDone;
          });

          var callbackCount = 0;
          final runner = KeyVerificationRunner(
            verification,
            direction: SyncVerificationDirection.outgoing,
            controller: controller,
            name: 'Completion runner',
            domainLogger: MockDomainLogger(),
            onCompleted: (_) async {
              callbackCount++;
            },
          );

          expect(callbackCount, 0);
          async.elapse(const Duration(milliseconds: 150));
          async.flushMicrotasks();
          expect(callbackCount, 1);

          async.elapse(const Duration(milliseconds: 500));
          async.flushMicrotasks();
          expect(callbackCount, 1);

          runner.stopTimer();
        });
      },
    );

    glados.Glados(
      glados.any.verificationScenario,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'generated SDK updates publish only real state changes and restore '
      'the previous handler at terminal states',
      (scenario) {
        final controller = runnerController();

        fakeAsync((async) {
          final verification = MockKeyVerification();
          String? currentStep;
          var currentDone = false;
          var currentCanceled = false;
          var currentState = KeyVerificationState.waitingAccept;
          var currentEmojis = [KeyVerificationEmoji(1)];
          void Function()? assignedOnUpdate;
          var previousCalls = 0;
          void previousOnUpdate() {
            previousCalls++;
          }

          assignedOnUpdate = previousOnUpdate;
          when(() => verification.lastStep).thenAnswer((_) => currentStep);
          when(() => verification.isDone).thenAnswer((_) => currentDone);
          when(() => verification.canceled).thenAnswer((_) => currentCanceled);
          when(() => verification.state).thenAnswer((_) => currentState);
          when(() => verification.sasEmojis).thenAnswer((_) => currentEmojis);
          when(() => verification.onUpdate).thenAnswer((_) => assignedOnUpdate);
          when(() => verification.onUpdate = any()).thenAnswer((invocation) {
            assignedOnUpdate =
                invocation.positionalArguments.first as void Function()?;
            return null;
          });

          final emittedSteps = <String>[];
          controller.stream.listen(
            (runner) => emittedSteps.add(runner.lastStep),
          );
          final completions = <String>[];
          final runner = KeyVerificationRunner(
            verification,
            direction: SyncVerificationDirection.outgoing,
            controller: controller,
            name: 'Generated runner',
            domainLogger: MockDomainLogger(),
            onCompleted: (source) {
              completions.add(source);
              return Future<void>.value();
            },
          );

          final expectedSteps = <String>[''];
          var modelStep = '';
          var modelDone = false;
          var stopped = false;
          KeyVerificationEmoji? expectedEmoji;
          var expectedPreviousCalls = 0;
          var expectedCompletions = 0;

          for (final transition in scenario.transitions) {
            if (stopped) break;

            currentStep = transition.sdkStep;
            currentDone = transition.isDone;
            currentEmojis = [transition.emoji];
            currentCanceled = transition.canceled;
            currentState = transition.state;

            final oldStep = modelStep;
            assignedOnUpdate?.call();
            expectedPreviousCalls++;

            final changed =
                transition.runnerStep != modelStep ||
                transition.isDone != modelDone;
            if (changed) {
              modelStep = transition.runnerStep;
              modelDone = transition.isDone;
              expectedSteps.add(modelStep);
              if (oldStep != modelStep &&
                  modelStep == 'm.key.verification.key') {
                expectedEmoji = transition.emoji;
              }
            }

            // Success only. `isDone` is true for a cancelled ceremony too, and
            // firing completion there ran updateUserDeviceKeys + forceRescan
            // for a device that was never verified.
            if (transition.outcome == KeyVerificationOutcome.success &&
                expectedCompletions == 0) {
              expectedCompletions = 1;
            }

            if (transition.isTerminal) {
              stopped = true;
            }
          }

          expect(emittedSteps, expectedSteps, reason: '$scenario');
          expect(runner.lastStep, modelStep, reason: '$scenario');
          expect(previousCalls, expectedPreviousCalls, reason: '$scenario');
          expect(completions, hasLength(expectedCompletions));
          if (expectedCompletions == 1) {
            expect(completions.single, 'Generated runner');
          }

          if (expectedEmoji != null) {
            expect(runner.emojis, hasLength(1));
            expect(runner.emojis!.single.number, expectedEmoji.number);
          } else {
            expect(runner.emojis, isNull);
          }

          if (stopped) {
            expect(identical(assignedOnUpdate, previousOnUpdate), isTrue);
          } else {
            expect(identical(assignedOnUpdate, previousOnUpdate), isFalse);
            runner.stopTimer();
          }

          async.flushMicrotasks();
        });
      },
      tags: 'glados',
    );

    test(
      'delegates accept and cancel actions to the key verification object',
      () {
        final controller = runnerController();

        fakeAsync((async) {
          final verification = MockKeyVerification();
          when(
            verification.acceptVerification,
          ).thenAnswer((_) => Future<void>.value());
          when(
            verification.acceptSas,
          ).thenAnswer((_) => Future<void>.value());
          when(
            verification.cancel,
          ).thenAnswer((_) => Future<void>.value());
          when(() => verification.isDone).thenReturn(false);

          var callCount = 0;
          final steps = ['initial', 'step-1', 'step-2'];
          when(() => verification.lastStep).thenAnswer((_) {
            final index = callCount;
            callCount++;
            if (index < steps.length) {
              return steps[index];
            }
            return steps.last;
          });

          final runner = KeyVerificationRunner(
            verification,
            direction: SyncVerificationDirection.outgoing,
            controller: controller,
            name: 'Action runner',
            domainLogger: MockDomainLogger(),
          );

          runner.acceptVerification();
          runner.acceptEmojiVerification();

          final callCountBeforeCancel = callCount;
          runner.cancelVerification();

          verifyInOrder([
            verification.acceptVerification,
            verification.acceptSas,
            verification.cancel,
          ]);

          async.elapse(const Duration(milliseconds: 300));
          expect(callCount, callCountBeforeCancel);
          runner.stopTimer();
        });
      },
    );
  });

  group('listenForKeyVerificationRequestsWithSubscription', () {
    late MockMatrixService service;
    late MockDomainLogger loggingService;
    late MockMatrixClient client;
    late StreamController<KeyVerificationRunner> runnerController;
    late StreamController<KeyVerification> requestController;
    late StreamController<KeyVerification> requestCachedController;

    setUp(() {
      service = MockMatrixService();
      loggingService = MockDomainLogger();
      client = MockMatrixClient();
      runnerController = StreamController<KeyVerificationRunner>.broadcast(
        sync: true,
      );
      requestController = StreamController<KeyVerification>.broadcast(
        sync: true,
      );

      when(
        () => loggingService.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace?>(named: 'stackTrace'),
          subDomain: any<String>(named: 'subDomain'),
        ),
      ).thenAnswer((_) async {});

      when(() => service.client).thenReturn(client);
      requestCachedController = StreamController<KeyVerification>.broadcast(
        sync: true,
      );
      when(
        () => client.onKeyVerificationRequest.stream,
      ).thenAnswer((_) => requestCachedController.stream);
      when(
        () => service.incomingKeyVerificationRunnerController,
      ).thenReturn(runnerController);
      when(
        () => service.incomingKeyVerificationController,
      ).thenReturn(requestController);
    });

    tearDown(() async {
      await runnerController.close();
      await requestController.close();
      await requestCachedController.close();
    });

    test('creates runners and forwards incoming requests', () async {
      final emittedRunners = <KeyVerificationRunner>[];
      runnerController.stream.listen(emittedRunners.add);

      KeyVerificationRunner? assignedRunner;
      when(() => service.incomingKeyVerificationRunner = any()).thenAnswer(
        (invocation) {
          assignedRunner =
              invocation.positionalArguments.first as KeyVerificationRunner;
          return null;
        },
      );

      await listenForKeyVerificationRequestsWithSubscription(
        service: service,
        loggingService: loggingService,
        requests: requestCachedController.stream,
      );

      final request = MockKeyVerification();
      when(() => request.lastStep).thenReturn(null);
      when(() => request.sasEmojis).thenReturn([]);
      when(() => request.deviceId).thenReturn(const DeviceId('device-123'));
      when(() => request.isDone).thenReturn(false);

      requestCachedController.add(request);
      await Future<void>.delayed(Duration.zero);

      expect(assignedRunner, isNotNull);
      expect(assignedRunner!.name, 'Incoming KeyVerificationRunner');
      expect(emittedRunners, isNotEmpty);

      final collectedRequests = <KeyVerification>[];
      requestController.stream.listen(collectedRequests.add);
      requestCachedController.add(request);
      await Future<void>.delayed(Duration.zero);
      expect(collectedRequests, isNotEmpty);

      assignedRunner?.stopTimer();
    });

    test('an incoming ceremony that completes reports success to the '
        "service under the incoming runner's name", () async {
      KeyVerificationRunner? assignedRunner;
      when(() => service.incomingKeyVerificationRunner = any()).thenAnswer((
        invocation,
      ) {
        assignedRunner =
            invocation.positionalArguments.first as KeyVerificationRunner;
        return null;
      });
      when(
        () => service.onVerificationCompleted(source: any(named: 'source')),
      ).thenAnswer((_) async {});

      final subscription =
          await listenForKeyVerificationRequestsWithSubscription(
            service: service,
            loggingService: loggingService,
            requests: requestCachedController.stream,
          );
      addTearDown(() async {
        assignedRunner?.stopTimer();
        await subscription?.cancel();
      });

      final request = MockKeyVerification();
      when(() => request.lastStep).thenReturn('m.key.verification.done');
      when(() => request.canceled).thenReturn(false);
      when(() => request.sasEmojis).thenReturn([]);
      when(() => request.deviceId).thenReturn(const DeviceId('device-123'));
      when(() => request.isDone).thenReturn(true);

      // The request controller is synchronous, so the listener has run by
      // the time add returns.
      requestCachedController.add(request);

      verify(
        () => service.onVerificationCompleted(
          source: 'Incoming KeyVerificationRunner',
        ),
      ).called(1);
    });

    test('logs exceptions when listener wiring fails', () async {
      when(() => service.client).thenThrow(Exception('unavailable'));

      await listenForKeyVerificationRequestsWithSubscription(
        service: service,
        loggingService: loggingService,
      );

      verify(
        () => loggingService.error(
          LogDomain.sync,
          any<Object>(),
          stackTrace: any<StackTrace?>(named: 'stackTrace'),
          subDomain: 'listen',
        ),
      ).called(1);
    });
  });

  group('KeyVerificationRunner - SDK onUpdate forwarding', () {
    test('forwards SDK onUpdate to the previous handler', () {
      final controller = runnerController();

      fakeAsync((async) {
        final verification = MockKeyVerification();
        void Function()? capturedOnUpdate;
        void Function()? storedOnUpdate;
        when(() => verification.lastStep).thenReturn(null);
        when(() => verification.isDone).thenReturn(false);
        when(() => verification.onUpdate).thenAnswer((_) => storedOnUpdate);

        var previousCalled = false;
        storedOnUpdate = () {
          previousCalled = true;
        };

        // Capture the onUpdate that KeyVerificationRunner sets
        when(() => verification.onUpdate = any()).thenAnswer((invocation) {
          final next = invocation.positionalArguments.first as void Function()?;
          capturedOnUpdate = next;
          storedOnUpdate = next;
          return null;
        });

        final runner = KeyVerificationRunner(
          verification,
          direction: SyncVerificationDirection.outgoing,
          controller: controller,
          name: 'Forward test',
          domainLogger: MockDomainLogger(),
        );

        // Simulate SDK calling onUpdate
        capturedOnUpdate?.call();

        expect(previousCalled, isTrue);
        runner.stopTimer();
      });
    });

    test('a late update after its stream closed publishes nothing and does '
        'not throw', () async {
      final controller = StreamController<KeyVerificationRunner>.broadcast();
      final verification = MockKeyVerification();
      when(() => verification.lastStep).thenReturn(null);
      when(() => verification.isDone).thenReturn(false);
      final runner = KeyVerificationRunner(
        verification,
        direction: SyncVerificationDirection.outgoing,
        controller: controller,
        name: 'Closed stream test',
        domainLogger: MockDomainLogger(),
      );
      addTearDown(runner.stopTimer);
      await controller.close();

      // An SDK callback can still land while the service tears down.
      expect(runner.publishState, returnsNormally);
    });

    test('cancel step stops the timer', () {
      final controller = runnerController();

      fakeAsync((async) {
        final verification = MockKeyVerification();
        final steps = Queue<String?>.from([
          null,
          'm.key.verification.cancel',
        ]);
        String? lastStep;
        when(() => verification.lastStep).thenAnswer((_) {
          if (steps.isNotEmpty) {
            lastStep = steps.removeFirst();
          }
          return lastStep;
        });
        when(() => verification.isDone).thenReturn(false);

        final emitted = <KeyVerificationRunner>[];
        controller.stream.listen(emitted.add);

        final runner = KeyVerificationRunner(
          verification,
          direction: SyncVerificationDirection.outgoing,
          controller: controller,
          name: 'Cancel test',
          domainLogger: MockDomainLogger(),
        );

        async.elapse(const Duration(milliseconds: 100));
        expect(runner.lastStep, 'm.key.verification.cancel');
        expect(async.periodicTimerCount, 0);

        // No timer or SDK polling may survive a terminal state.
        final emissionCount = emitted.length;
        clearInteractions(verification);
        async.elapse(const Duration(milliseconds: 500));
        expect(emitted.length, emissionCount);
        verifyNever(() => verification.lastStep);
        verifyNever(() => verification.isDone);

        runner.stopTimer();
      });
    });
  });

  group('verifyMatrixDevice', () {
    test('starts verification and publishes runner state', () async {
      final service = MockMatrixService();
      final deviceKeys = MockDeviceKeys();
      final verification = MockKeyVerification();
      final runnerController =
          StreamController<KeyVerificationRunner>.broadcast(sync: true);

      when(
        () => service.keyVerificationController,
      ).thenReturn(runnerController);
      KeyVerificationRunner? latestRunner;
      when(() => service.keyVerificationRunner = any()).thenAnswer(
        (invocation) {
          latestRunner =
              invocation.positionalArguments.first as KeyVerificationRunner;
          return null;
        },
      );
      when(
        deviceKeys.startVerification,
      ).thenAnswer((_) async => verification);
      when(() => verification.lastStep).thenReturn(null);
      when(() => verification.sasEmojis).thenReturn([]);
      when(() => verification.isDone).thenReturn(false);

      final emittedRunners = <KeyVerificationRunner>[];
      runnerController.stream.listen(emittedRunners.add);

      await verifyMatrixDevice(
        deviceKeys: deviceKeys,
        service: service,
        loggingService: MockDomainLogger(),
      );

      verify(deviceKeys.startVerification).called(1);
      expect(emittedRunners, isNotEmpty);

      final runner = emittedRunners.first;
      expect(runner.name, 'Outgoing KeyVerificationRunner');
      runner.stopTimer();
      latestRunner?.stopTimer();

      await runnerController.close();
    });

    test('a ceremony that completes reports success to the service under '
        "the outgoing runner's name", () async {
      final service = MockMatrixService();
      final deviceKeys = MockDeviceKeys();
      final verification = MockKeyVerification();
      final runnerController =
          StreamController<KeyVerificationRunner>.broadcast(sync: true);
      addTearDown(runnerController.close);

      when(
        () => service.keyVerificationController,
      ).thenReturn(runnerController);
      KeyVerificationRunner? latestRunner;
      when(() => service.keyVerificationRunner = any()).thenAnswer((
        invocation,
      ) {
        latestRunner =
            invocation.positionalArguments.first as KeyVerificationRunner;
        return null;
      });
      when(
        () => service.onVerificationCompleted(source: any(named: 'source')),
      ).thenAnswer((_) async {});
      when(
        deviceKeys.startVerification,
      ).thenAnswer((_) async => verification);
      when(
        () => verification.lastStep,
      ).thenReturn('m.key.verification.done');
      when(() => verification.canceled).thenReturn(false);
      when(() => verification.sasEmojis).thenReturn([]);
      when(() => verification.isDone).thenReturn(true);

      await verifyMatrixDevice(
        deviceKeys: deviceKeys,
        service: service,
        loggingService: MockDomainLogger(),
      );
      addTearDown(() => latestRunner?.stopTimer());

      verify(
        () => service.onVerificationCompleted(
          source: 'Outgoing KeyVerificationRunner',
        ),
      ).called(1);
    });
  });

  group('outcome', () {
    KeyVerificationRunner makeRunner(
      MockKeyVerification verification, {
      void Function(String source)? onCompleted,
    }) {
      when(() => verification.onUpdate).thenReturn(null);
      when(() => verification.onUpdate = any()).thenReturn(null);
      final runner = KeyVerificationRunner(
        verification,
        direction: SyncVerificationDirection.outgoing,
        controller: runnerController(),
        name: 'Outcome runner',
        domainLogger: MockDomainLogger(),
        onCompleted: onCompleted == null
            ? null
            : (source) async => onCompleted(source),
      );
      addTearDown(runner.stopTimer);
      return runner;
    }

    test('reports success only for a ceremony that verified', () {
      final verification = MockKeyVerification();
      when(() => verification.state).thenReturn(KeyVerificationState.done);
      when(
        () => verification.lastStep,
      ).thenReturn(EventTypes.KeyVerificationDone);
      when(() => verification.isDone).thenReturn(true);

      expect(makeRunner(verification).outcome, KeyVerificationOutcome.success);
    });

    test('reports cancelled when the other side cancels', () {
      // The SDK reports `isDone == true` here, which is what made the modal
      // render the green success shield for a ceremony that never verified.
      final verification = MockKeyVerification();
      when(() => verification.canceled).thenReturn(true);
      when(() => verification.state).thenReturn(KeyVerificationState.error);
      when(
        () => verification.lastStep,
      ).thenReturn(EventTypes.KeyVerificationCancel);
      when(() => verification.isDone).thenReturn(true);

      final runner = makeRunner(verification);
      expect(runner.keyVerification.isDone, isTrue);
      expect(runner.outcome, KeyVerificationOutcome.cancelled);
    });

    test('a cancel outranks a done step it arrives alongside', () {
      // `canceled` is set without clearing an earlier state, so the two can be
      // true at once. Claiming success is the worse of the two errors.
      final verification = MockKeyVerification();
      when(() => verification.canceled).thenReturn(true);
      when(() => verification.state).thenReturn(KeyVerificationState.done);
      when(
        () => verification.lastStep,
      ).thenReturn(EventTypes.KeyVerificationDone);
      when(() => verification.isDone).thenReturn(true);

      expect(
        makeRunner(verification).outcome,
        KeyVerificationOutcome.cancelled,
      );
    });

    test('is pending while the ceremony is still running', () {
      final verification = MockKeyVerification();
      when(() => verification.lastStep).thenReturn('m.key.verification.key');
      when(() => verification.isDone).thenReturn(false);

      expect(makeRunner(verification).outcome, KeyVerificationOutcome.pending);
    });

    test('does not fire onCompleted for a cancelled ceremony', () {
      // onCompleted runs updateUserDeviceKeys + forceRescan. Firing it on a
      // cancel told the rest of the app a device had just been verified.
      final verification = MockKeyVerification();
      when(() => verification.canceled).thenReturn(true);
      when(() => verification.state).thenReturn(KeyVerificationState.error);
      when(
        () => verification.lastStep,
      ).thenReturn(EventTypes.KeyVerificationCancel);
      when(() => verification.isDone).thenReturn(true);

      final completions = <String>[];
      fakeAsync((async) {
        makeRunner(verification, onCompleted: completions.add);
        async
          ..elapse(const Duration(milliseconds: 500))
          ..flushMicrotasks();
      });

      expect(completions, isEmpty);
    });
  });

  group('plain state (ADR 0142)', () {
    KeyVerificationRunner makeRunner(
      MockKeyVerification verification, {
      SyncVerificationDirection direction = SyncVerificationDirection.outgoing,
    }) {
      when(() => verification.onUpdate).thenReturn(null);
      when(() => verification.onUpdate = any()).thenReturn(null);
      final runner = KeyVerificationRunner(
        verification,
        direction: direction,
        controller: runnerController(),
        name: 'State runner',
        domainLogger: MockDomainLogger(),
      );
      addTearDown(runner.stopTimer);
      return runner;
    }

    test('verificationIdOf prefers the SDK transaction id and otherwise mints '
        'one stable per ceremony', () {
      final withId = MockKeyVerification();
      when(() => withId.transactionId).thenReturn('txn-1');
      final withoutId = MockKeyVerification();
      when(() => withoutId.transactionId).thenReturn(null);

      expect(verificationIdOf(withId), 'txn-1');
      expect(verificationIdOf(withoutId), startsWith('local-'));
      expect(verificationIdOf(withoutId), verificationIdOf(withoutId));
      expect(
        verificationIdOf(withoutId),
        isNot(verificationIdOf(MockKeyVerification())),
      );
    });

    test(
      'toState carries the id, direction, peer, step, emoji and outcome',
      () {
        final verification = MockKeyVerification();
        when(() => verification.transactionId).thenReturn('txn-1');
        when(() => verification.userId)
            .thenReturn(const UserId('@alice:example.com'));
        when(() => verification.deviceId).thenReturn(const DeviceId('PHONE'));
        when(
          () => verification.lastStep,
        ).thenReturn('m.key.verification.key');
        when(() => verification.isDone).thenReturn(false);
        when(() => verification.sasEmojis).thenReturn([
          KeyVerificationEmoji(0),
          KeyVerificationEmoji(1),
        ]);

        final runner = makeRunner(
          verification,
          direction: SyncVerificationDirection.incoming,
        )..readEmojis();
        final state = runner.toState();

        expect(state.id, 'txn-1');
        expect(state.direction, SyncVerificationDirection.incoming);
        expect(state.peerUserId, '@alice:example.com');
        expect(state.peerDeviceId, 'PHONE');
        expect(state.lastStep, 'm.key.verification.key');
        expect(state.outcome, KeyVerificationOutcome.pending);
        expect(state.isPending, isTrue);
        expect(state.peerIdentity, '@alice:example.com|PHONE');
        expect(
          state.emojis!.map((e) => (e.emoji, e.name)),
          [
            (KeyVerificationEmoji(0).emoji, KeyVerificationEmoji(0).name),
            (KeyVerificationEmoji(1).emoji, KeyVerificationEmoji(1).name),
          ],
        );
      },
    );

    test('toState reports no emoji before the key step and the outcome once '
        'the ceremony ends', () {
      final verification = MockKeyVerification();
      when(() => verification.transactionId).thenReturn('txn-2');
      when(() => verification.userId)
          .thenReturn(const UserId('@bob:example.com'));
      when(() => verification.deviceId).thenReturn(null);
      when(() => verification.canceled).thenReturn(true);
      when(() => verification.state).thenReturn(KeyVerificationState.error);
      when(
        () => verification.lastStep,
      ).thenReturn(EventTypes.KeyVerificationCancel);
      when(() => verification.isDone).thenReturn(true);

      final state = makeRunner(verification).toState();

      expect(state.emojis, isNull);
      expect(state.outcome, KeyVerificationOutcome.cancelled);
      expect(state.isPending, isFalse);
      expect(state.peerDeviceId, isNull);
      expect(state.peerIdentity, '@bob:example.com|');
    });
  });
}
