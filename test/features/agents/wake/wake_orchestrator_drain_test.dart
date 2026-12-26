import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/features/agents/wake/agent_wake_coordinator.dart';
import 'package:lotti/features/agents/wake/project_update_slots.dart';
import 'package:lotti/features/agents/wake/wake_audit.dart';
import 'package:lotti/features/agents/wake/wake_budget.dart';
import 'package:lotti/features/agents/workflow/wake_result.dart';

import '../agent_test_device.dart';
import 'wake_orchestrator_test_harness.dart';

void main() {
  configureWakeOrchestratorTestSuite();

  // Owns drain execution, concurrency, completion events, and pre-wake hooks.
  group('WakeOrchestrator', () {
    group('processNext', () {
      test(
        'a background drain reports scheduler failures and keeps queued work',
        () async {
          final logger = MockDomainLogger();
          final failure = StateError('settings unavailable');
          final runtime = WakeOrchestrator(
            domainLogger: logger,
            repository: mockRepository,
            queue: queue,
            runner: runner,
            maxConcurrentWakes: () => throw failure,
          );
          addTearDown(runtime.stop);
          runtime.enqueueManualWake(agentId: 'agent-1', reason: 'retry');
          await pumpEventQueue();
          expect(queue.hasQueuedJobForAgent('agent-1'), isTrue);
          verify(
            () => logger.error(
              LogDomain.agentRuntime,
              failure,
              stackTrace: any(named: 'stackTrace', that: isNotNull),
              message: 'Background wake drain failed',
            ),
          ).called(1);
        },
      );

      test(
        'automatic task-agent wake is dropped when updates are off',
        () async {
          when(() => mockRepository.getEntity('agent-1')).thenAnswer(
            (_) async => makeTestIdentity(
              id: 'agent-1',
              agentId: 'agent-1',
              config: const AgentConfig(automaticUpdatesEnabled: false),
            ),
          );
          var executions = 0;
          orchestrator.wakeExecutor = (_, _, _, _) async {
            executions++;
            return null;
          };
          queue.enqueue(
            WakeJob(
              runKey: 'automatic-off',
              agentId: 'agent-1',
              reason: WakeReason.subscription.name,
              initiator: WakeInitiator.automation,
              triggerTokens: const {'task-1'},
              createdAt: DateTime(2024, 3, 15),
            ),
          );

          await orchestrator.processNext();

          expect(executions, 0);
          verifyNever(
            () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
          );
        },
      );

      test(
        'an unreadable policy refuses automatic work but not a user request',
        () async {
          when(
            () => mockRepository.getEntity('agent-1'),
          ).thenThrow(StateError('agent database unavailable'));
          final ran = <String>[];
          orchestrator.wakeExecutor = (_, runKey, _, _) async {
            ran.add(runKey);
            return null;
          };
          for (final (runKey, initiator) in [
            ('automatic-unreadable', WakeInitiator.automation),
            ('manual-unreadable', WakeInitiator.user),
          ]) {
            queue.enqueue(
              WakeJob(
                runKey: runKey,
                agentId: 'agent-1',
                reason: WakeReason.subscription.name,
                initiator: initiator,
                triggerTokens: const {'task-1'},
                createdAt: DateTime(2024, 3, 15),
              ),
            );
            await orchestrator.processNext();
          }

          // Before the fix a failed read allowed every wake: an unreadable
          // row licensed paid inference.
          expect(ran, ['manual-unreadable']);
        },
      );

      test(
        'an automatic project wake that is not an update slot is refused, '
        'a user request is not',
        () async {
          // ProjectWakeGovernor.tla, StaleDoesNotTriggerWork: a project agent
          // does automatic work only in an update slot. A subscription
          // match, a transcript, a restored intent — anything else that
          // queued automatic work for it — is refused here.
          when(() => mockRepository.getEntity('project-1')).thenAnswer(
            (_) async => makeTestIdentity(
              id: 'project-1',
              agentId: 'project-1',
              kind: 'project_agent',
              config: const AgentConfig(automaticUpdatesEnabled: true),
            ),
          );
          final ran = <String>[];
          orchestrator.wakeExecutor = (_, runKey, _, _) async {
            ran.add(runKey);
            return null;
          };
          final completions = <WakeRunCompletion>[];
          final sub = orchestrator.runCompletions.listen(completions.add);
          addTearDown(sub.cancel);
          for (final (runKey, initiator) in [
            ('subscription-wake', WakeInitiator.automation),
            ('user-wake', WakeInitiator.user),
          ]) {
            queue.enqueue(
              WakeJob(
                runKey: runKey,
                agentId: 'project-1',
                reason: WakeReason.subscription.name,
                initiator: initiator,
                triggerTokens: const {'PROJECT_ENTITY_UPDATE:p1'},
                createdAt: DateTime(2024, 3, 15),
              ),
            );
            await orchestrator.processNext();
          }

          expect(ran, ['user-wake']);
          expect(
            completions
                .singleWhere((c) => c.runKey == 'subscription-wake')
                .error,
            isA<WakeRefusedError>().having(
              (error) => error.cause,
              'cause',
              WakeDecisionCause.notAnUpdateSlot,
            ),
          );
        },
      );

      test(
        'a ledger that cannot be read before dispatch defers the budget '
        'decision to the claim instead of dropping the wake',
        () async {
          when(() => mockRepository.getEntity('project-1')).thenAnswer(
            (_) async => makeTestIdentity(
              id: 'project-1',
              agentId: 'project-1',
              kind: 'project_agent',
              config: const AgentConfig(automaticUpdatesEnabled: true),
            ),
          );
          when(
            () => mockRepository.getAgentState('project-1'),
          ).thenThrow(StateError('agent database busy'));
          final ran = <String>[];
          orchestrator.wakeExecutor = (_, runKey, _, _) async {
            ran.add(runKey);
            return null;
          };
          queue.enqueue(
            WakeJob(
              runKey: 'ledger-unreadable',
              agentId: 'project-1',
              reason: WakeReason.subscription.name,
              initiator: WakeInitiator.automation,
              triggerTokens: const {ProjectUpdateSlots.triggerToken},
              createdAt: DateTime(2024, 3, 15),
            ),
          );

          await orchestrator.processNext();

          // This orchestrator has no state writer, so the claim enforces
          // nothing and the wake runs; with one, the claim would decide.
          expect(ran, ['ledger-unreadable']);
        },
      );

      test(
        'user task-agent wake remains allowed when updates are off',
        () async {
          when(() => mockRepository.getEntity('agent-1')).thenAnswer(
            (_) async => makeTestIdentity(
              id: 'agent-1',
              agentId: 'agent-1',
              config: const AgentConfig(automaticUpdatesEnabled: false),
            ),
          );
          var executions = 0;
          orchestrator.wakeExecutor = (_, _, _, _) async {
            executions++;
            return null;
          };
          queue.enqueue(
            WakeJob(
              runKey: 'manual-off',
              agentId: 'agent-1',
              reason: WakeReason.reanalysis.name,
              initiator: WakeInitiator.user,
              triggerTokens: const {},
              createdAt: DateTime(2024, 3, 15),
            ),
          );

          await orchestrator.processNext();

          expect(executions, 1);
          verify(
            () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
          ).called(1);
        },
      );

      test(
        'automatic project-agent wake is dropped when updates are off',
        () async {
          when(() => mockRepository.getEntity('project-agent-1')).thenAnswer(
            (_) async => makeTestIdentity(
              id: 'project-agent-1',
              agentId: 'project-agent-1',
              kind: 'project_agent',
              config: const AgentConfig(automaticUpdatesEnabled: false),
            ),
          );
          var executions = 0;
          orchestrator.wakeExecutor = (_, _, _, _) async {
            executions++;
            return null;
          };
          queue.enqueue(
            WakeJob(
              runKey: 'project-automatic-off',
              agentId: 'project-agent-1',
              reason: WakeReason.scheduled.name,
              initiator: WakeInitiator.automation,
              triggerTokens: const {},
              createdAt: DateTime(2024, 3, 15),
            ),
          );

          await orchestrator.processNext();

          expect(executions, 0);
          verifyNever(
            () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
          );
        },
      );

      test(
        'user project-agent wake remains allowed when updates are off',
        () async {
          when(() => mockRepository.getEntity('project-agent-1')).thenAnswer(
            (_) async => makeTestIdentity(
              id: 'project-agent-1',
              agentId: 'project-agent-1',
              kind: 'project_agent',
              config: const AgentConfig(automaticUpdatesEnabled: false),
            ),
          );
          var executions = 0;
          orchestrator.wakeExecutor = (_, _, _, _) async {
            executions++;
            return null;
          };
          queue.enqueue(
            WakeJob(
              runKey: 'project-manual-off',
              agentId: 'project-agent-1',
              reason: WakeReason.reanalysis.name,
              initiator: WakeInitiator.user,
              triggerTokens: const {},
              createdAt: DateTime(2024, 3, 15),
            ),
          );

          await orchestrator.processNext();

          expect(executions, 1);
          verify(
            () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
          ).called(1);
        },
      );

      test(
        'automatic project wake is dropped when policy changes before inference',
        () async {
          var automaticUpdatesEnabled = true;
          when(() => mockRepository.getEntity('project-agent-1')).thenAnswer(
            (_) async => makeTestIdentity(
              id: 'project-agent-1',
              agentId: 'project-agent-1',
              kind: 'project_agent',
              config: AgentConfig(
                automaticUpdatesEnabled: automaticUpdatesEnabled,
              ),
            ),
          );
          var executions = 0;
          orchestrator = WakeOrchestrator(
            domainLogger: MockDomainLogger(),
            repository: mockRepository,
            queue: queue,
            runner: runner,
            onWakeStart: (agentId, runKey, threadId) async {
              automaticUpdatesEnabled = false;
            },
            wakeExecutor: (_, _, _, _) async {
              executions++;
              return null;
            },
          );
          queue.enqueue(
            WakeJob(
              runKey: 'project-policy-race',
              agentId: 'project-agent-1',
              reason: WakeReason.scheduled.name,
              initiator: WakeInitiator.automation,
              triggerTokens: const {ProjectUpdateSlots.triggerToken},
              createdAt: DateTime(2024, 3, 15),
            ),
          );

          await orchestrator.processNext();

          expect(executions, 0);
          verify(
            () => mockRepository.updateWakeRunStatus(
              'project-policy-race',
              WakeRunStatus.aborted.name,
              completedAt: any(named: 'completedAt'),
              errorMessage: any(named: 'errorMessage'),
            ),
          ).called(1);
        },
      );

      test(
        'repository policy lookup failure does not abort the wake',
        () async {
          when(
            () => mockRepository.getEntity('agent-1'),
          ).thenThrow(StateError('temporary read failure'));
          var executions = 0;
          orchestrator.wakeExecutor = (_, _, _, _) async {
            executions++;
            return null;
          };
          queue.enqueue(
            WakeJob(
              runKey: 'policy-read-failure',
              agentId: 'agent-1',
              reason: WakeReason.reanalysis.name,
              initiator: WakeInitiator.user,
              triggerTokens: const {},
              createdAt: DateTime(2024, 3, 15),
            ),
          );

          await orchestrator.processNext();

          expect(executions, 1);
          verify(
            () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
          ).called(1);
        },
      );

      test('disabled setup drops user task-agent wake too', () async {
        when(() => mockRepository.getEntity('agent-1')).thenAnswer(
          (_) async => makeTestIdentity(
            id: 'agent-1',
            agentId: 'agent-1',
            lifecycle: AgentLifecycle.dormant,
            config: const AgentConfig(
              inferenceSetup: AgentInferenceSetup(
                mode: AgentInferenceSetupMode.disabled,
                origin: AgentInferenceSetupOrigin.user,
              ),
            ),
          ),
        );
        orchestrator.wakeExecutor = noOpExecutor;
        queue.enqueue(
          WakeJob(
            runKey: 'manual-disabled',
            agentId: 'agent-1',
            reason: WakeReason.reanalysis.name,
            initiator: WakeInitiator.user,
            triggerTokens: const {},
            createdAt: DateTime(2024, 3, 15),
          ),
        );

        await orchestrator.processNext();

        verifyNever(
          () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
        );
      });

      test('a destroyed goal agent cannot execute a queued wake', () async {
        when(() => mockRepository.getEntity('goal-1')).thenAnswer(
          (_) async => makeTestIdentity(
            id: 'goal-1',
            agentId: 'goal-1',
            kind: 'goal_agent',
            lifecycle: AgentLifecycle.destroyed,
          ),
        );
        var executions = 0;
        orchestrator.wakeExecutor = (_, _, _, _) async {
          executions++;
          return null;
        };
        queue.enqueue(
          WakeJob(
            runKey: 'destroyed-goal',
            agentId: 'goal-1',
            reason: WakeReason.userMessage.name,
            initiator: WakeInitiator.user,
            triggerTokens: const {'goal-chat-message:message-1'},
            createdAt: DateTime(2024, 3, 15),
          ),
        );
        final completions = <WakeRunCompletion>[];
        final subscription = orchestrator.runCompletions.listen(
          completions.add,
        );
        addTearDown(subscription.cancel);

        await orchestrator.processNext();
        await Future<void>.value();

        expect(executions, 0);
        expect(
          completions,
          contains(
            isA<WakeRunCompletion>()
                .having((event) => event.runKey, 'runKey', 'destroyed-goal')
                .having(
                  (event) => event.status,
                  'status',
                  WakeRunStatus.aborted,
                ),
          ),
        );
        verifyNever(
          () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
        );
      });

      glados.Glados(
        glados.any.wakeDrainScenario,
        glados.ExploreConfig(numRuns: 180),
      ).test(
        'matches generated drain persistence, content gates, and requeueing',
        (scenario) {
          fakeAsync((async) {
            final generatedRepository = MockAgentRepository();
            final generatedQueue = WakeQueue();
            final generatedRunner = WakeRunner();
            final entries = <WakeRunLogData>[];
            final statusUpdates = <ObservedWakeDrainStatusUpdate>[];
            final executions = <ObservedWakeDrainExecution>[];
            final upsertedStates = <AgentStateEntity>[];
            final stateByAgent = <String, AgentStateEntity>{};
            final contentSlotByTaskId =
                <String, GeneratedWakeDrainContentSlot>{};

            for (final slot in GeneratedWakeDrainAgentSlot.values) {
              final contentSlot = scenario.contentFor(slot);
              if (contentSlot == GeneratedWakeDrainContentSlot.notAwaiting) {
                continue;
              }

              final taskId =
                  contentSlot == GeneratedWakeDrainContentSlot.awaitingNoTask
                  ? null
                  : generatedWakeDrainTaskId(slot);
              if (taskId != null) {
                contentSlotByTaskId[taskId] = contentSlot;
              }
              final agentId = generatedWakeDrainAgentId(slot);
              stateByAgent[agentId] = makeTestState(
                id: 'generated-drain-state-${slot.name}',
                agentId: agentId,
                awaitingContent: true,
                slots: AgentSlots(activeTaskId: taskId),
              );
            }

            when(
              () => generatedRepository.getAgentState(any()),
            ).thenAnswer((invocation) async {
              final agentId = invocation.positionalArguments.single as String;
              return stateByAgent[agentId];
            });
            when(
              () => generatedRepository.getEntity(any()),
            ).thenAnswer((_) async => null);
            when(
              () => generatedRepository.upsertEntity(any()),
            ).thenAnswer((invocation) async {
              final entity =
                  invocation.positionalArguments.single as AgentDomainEntity;
              if (entity is AgentStateEntity) {
                stateByAgent[entity.agentId] = entity;
                upsertedStates.add(entity);
              }
            });
            when(
              () => generatedRepository.insertWakeRun(
                entry: any(named: 'entry'),
              ),
            ).thenAnswer((invocation) async {
              final entry = invocation.namedArguments[#entry] as WakeRunLogData;
              entries.add(entry);
              final spec = scenario.specForRunKey(entry.runKey)!;
              if (spec.insertThrows) {
                throw StateError('generated insert failure');
              }
            });
            when(
              () => generatedRepository.updateWakeRunStatus(
                any(),
                any(),
                completedAt: any(named: 'completedAt'),
                errorMessage: any(named: 'errorMessage'),
              ),
            ).thenAnswer((invocation) async {
              statusUpdates.add(
                ObservedWakeDrainStatusUpdate(
                  runKey: invocation.positionalArguments[0] as String,
                  status: invocation.positionalArguments[1] as String,
                  errorMessage:
                      invocation.namedArguments[#errorMessage] as String?,
                ),
              );
            });

            final generatedOrchestrator = WakeOrchestrator(
              domainLogger: MockDomainLogger(),
              repository: generatedRepository,
              queue: generatedQueue,
              runner: generatedRunner,
              taskContentChecker: (taskId) async {
                final contentSlot = contentSlotByTaskId[taskId];
                if (contentSlot ==
                    GeneratedWakeDrainContentSlot.checkerThrows) {
                  throw StateError('generated content check failure');
                }
                return contentSlot ==
                    GeneratedWakeDrainContentSlot.awaitingHasContent;
              },
              wakeExecutor: (agentId, runKey, triggers, threadId) async {
                executions.add(
                  ObservedWakeDrainExecution(
                    agentId: agentId,
                    runKey: runKey,
                    triggers: Set<String>.from(triggers),
                    threadId: threadId,
                  ),
                );
                final spec = scenario.specForRunKey(runKey)!;
                if (spec.executorThrows) {
                  throw StateError('generated executor failure');
                }
                if (spec.executorMutates) {
                  return {
                    'generated-mutation-$runKey': const VectorClock({
                      'generated-node': 1,
                    }),
                  };
                }
                return null;
              },
            );

            for (var index = 0; index < scenario.jobs.length; index += 1) {
              generatedQueue.enqueue(scenario.jobs[index].job(index));
            }

            final busyAgentId = scenario.busyAgentId;
            if (busyAgentId != null) {
              generatedRunner.tryAcquire(busyAgentId);
              async.flushMicrotasks();
            }

            generatedOrchestrator.processNext();
            async.flushMicrotasks();

            final expected = scenario.expectedModel();
            expect(
              entries.map((entry) => entry.runKey).toList(),
              unorderedEquals(expected.insertRunKeys),
              reason: '$scenario',
            );
            for (final entry in entries) {
              final spec = scenario.specForRunKey(entry.runKey)!;
              final index = int.parse(entry.runKey.split('-').last);
              expect(entry.agentId, spec.agentId, reason: '$scenario');
              expect(entry.reason, spec.reason, reason: '$scenario');
              expect(entry.threadId, entry.runKey, reason: '$scenario');
              expect(
                entry.createdAt,
                generatedWakeDrainCreatedAt(index),
                reason: '$scenario',
              );
              expect(entry.status, WakeRunStatus.running.name);
            }

            expect(
              executions.map((execution) => execution.runKey).toList(),
              unorderedEquals(expected.executedRunKeys),
              reason: '$scenario',
            );
            for (final execution in executions) {
              final spec = scenario.specForRunKey(execution.runKey)!;
              final index = int.parse(execution.runKey.split('-').last);
              expect(execution.agentId, spec.agentId, reason: '$scenario');
              expect(execution.threadId, execution.runKey, reason: '$scenario');
              expect(
                execution.triggers,
                spec.job(index).triggerTokens,
                reason: '$scenario',
              );
            }

            expect(statusUpdates, hasLength(expected.statusUpdates.length));
            final expectedStatusByRunKey = {
              for (final update in expected.statusUpdates)
                update.runKey: update,
            };
            for (final actual in statusUpdates) {
              final expectedUpdate = expectedStatusByRunKey[actual.runKey]!;
              expect(actual.runKey, expectedUpdate.runKey, reason: '$scenario');
              expect(actual.status, expectedUpdate.status, reason: '$scenario');
              if (expectedUpdate.status == WakeRunStatus.failed.name) {
                expect(actual.errorMessage, isNotNull, reason: '$scenario');
              } else {
                expect(actual.errorMessage, isNull, reason: '$scenario');
              }
            }

            final remainingRunKeys = <String>[];
            while (!generatedQueue.isEmpty) {
              remainingRunKeys.add(generatedQueue.dequeue()!.runKey);
            }
            expect(
              remainingRunKeys,
              expected.requeuedRunKeys,
              reason: '$scenario',
            );

            for (final agentId in expected.clearedAgentIds) {
              expect(
                stateByAgent[agentId]?.awaitingContent,
                isFalse,
                reason: '$scenario',
              );
              expect(
                upsertedStates.any(
                  (state) => state.agentId == agentId && !state.awaitingContent,
                ),
                isTrue,
                reason: '$scenario',
              );
            }

            for (final slot in GeneratedWakeDrainAgentSlot.values) {
              final agentId = generatedWakeDrainAgentId(slot);
              expect(
                generatedRunner.isRunning(agentId),
                agentId == busyAgentId,
                reason: '$scenario',
              );
            }

            generatedOrchestrator.stop();
            async.flushMicrotasks();
            if (busyAgentId != null) {
              generatedRunner.release(busyAgentId);
            }
          });
        },
        tags: 'glados',
      );

      test('does nothing when queue is empty', () {
        fakeAsync((async) {
          orchestrator.processNext();
          async.flushMicrotasks();

          // No repository calls should have been made
          verifyNever(
            () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
          );
        });
      });

      test('acquires runner lock, persists run, and releases lock', () {
        fakeAsync((async) {
          when(
            () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
          ).thenAnswer((_) async {});

          queue.enqueue(makeJob(reasonId: 'sub-1'));

          orchestrator.processNext();
          async.flushMicrotasks();

          verify(
            () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
          ).called(1);

          // Lock should be released after processNext completes
          expect(runner.isRunning('agent-1'), isFalse);
        });
      });

      test('re-enqueues job when agent is already running', () {
        fakeAsync((async) {
          // Pre-lock the agent
          runner.tryAcquire('agent-1');
          async.flushMicrotasks();

          queue.enqueue(makeJob());

          orchestrator.processNext();
          async.flushMicrotasks();

          // Job should be back in the queue (deferred by the loop)
          expect(queue.isEmpty, isFalse);
          expect(queue.dequeue()!.runKey, 'rk-1');

          // No DB call since we couldn't acquire
          verifyNever(
            () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
          );

          runner.release('agent-1');
        });
      });

      test('persisted entry has correct fields from job', () {
        // Fix the clock so the entry's startedAt (stamped via clock.now() in
        // _executeJob) is deterministic and can be asserted exactly, rather
        // than via a presence-only isNotNull check.
        final startedAt = DateTime(2024, 3, 15, 11);
        withClock(Clock.fixed(startedAt), () {
          fakeAsync((async) {
            final capturedEntries = stubInsertCapture(mockRepository);

            final createdAt = DateTime(2024, 3, 15, 10, 30);
            queue.enqueue(
              makeJob(
                runKey: 'rk-test',
                agentId: 'agent-42',
                reason: 'timer',
                reasonId: 'timer-7',
                createdAt: createdAt,
              ),
            );

            orchestrator.processNext();
            async.flushMicrotasks();

            expect(capturedEntries, hasLength(1));
            final capturedEntry = capturedEntries.first;
            expect(capturedEntry.runKey, 'rk-test');
            expect(capturedEntry.agentId, 'agent-42');
            expect(capturedEntry.reason, 'timer');
            expect(capturedEntry.reasonId, 'timer-7');
            expect(capturedEntry.threadId, 'rk-test');
            expect(capturedEntry.status, 'running');
            expect(capturedEntry.createdAt, createdAt);
            // startedAt is stamped from the (fixed) execution clock — not just
            // present, but exactly the wall-clock at job execution.
            expect(capturedEntry.startedAt, startedAt);
          });
        });
      });

      test('marks run as failed when wakeExecutor is null', () {
        fakeAsync((async) {
          // orchestrator created without wakeExecutor (default null)
          queue.enqueue(makeJob(runKey: 'rk-null'));

          orchestrator.processNext();
          async.flushMicrotasks();

          verify(
            () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
          ).called(1);

          verify(
            () => mockRepository.updateWakeRunStatus(
              'rk-null',
              'failed',
              errorMessage: 'No wake executor registered',
            ),
          ).called(1);

          expect(runner.isRunning('agent-1'), isFalse);
        });
      });

      test('processes multiple agents in one processNext loop', () {
        fakeAsync((async) {
          orchestrator.wakeExecutor = noOpExecutor;

          queue
            ..enqueue(makeJob())
            ..enqueue(
              makeJob(
                runKey: 'rk-2',
                agentId: 'agent-2',
                triggerTokens: {'tok-b'},
              ),
            );

          orchestrator.processNext();
          async.flushMicrotasks();

          // Both jobs processed in one call — no starvation.
          final captured = captureWakeRuns(mockRepository);
          expect(captured.length, equals(2));
          expect(
            captured.map((e) => e.agentId).toSet(),
            containsAll(['agent-1', 'agent-2']),
          );
        });
      });

      test('runs three agents concurrently by default and queues a fourth', () {
        fakeAsync((async) {
          final gates = <String, Completer<Map<String, VectorClock>?>>{
            for (var index = 1; index <= 4; index++)
              'agent-$index': Completer<Map<String, VectorClock>?>(),
          };
          final started = <String>[];
          orchestrator.wakeExecutor = (agentId, runKey, triggers, threadId) {
            started.add(agentId);
            return gates[agentId]!.future;
          };
          for (var index = 1; index <= 4; index++) {
            queue.enqueue(
              makeJob(
                runKey: 'rk-$index',
                agentId: 'agent-$index',
                reason: 'test',
              ),
            );
          }

          unawaited(orchestrator.processNext());
          async.flushMicrotasks();

          expect(started, ['agent-1', 'agent-2', 'agent-3']);
          expect(runner.activeAgentIds, hasLength(3));
          expect(queue.length, 1);

          gates['agent-1']!.complete(null);
          async.flushMicrotasks();

          expect(started, ['agent-1', 'agent-2', 'agent-3', 'agent-4']);
          expect(runner.activeAgentIds, hasLength(3));

          for (final agentId in ['agent-2', 'agent-3', 'agent-4']) {
            gates[agentId]!.complete(null);
          }
          async.flushMicrotasks();
          expect(runner.activeAgentIds, isEmpty);
        });
      });

      test('configured concurrency one preserves sequential execution', () {
        fakeAsync((async) {
          final firstGate = Completer<Map<String, VectorClock>?>();
          final started = <String>[];
          orchestrator = WakeOrchestrator(
            domainLogger: MockDomainLogger(),
            repository: mockRepository,
            queue: queue,
            runner: runner,
            maxConcurrentWakes: () => 1,
            wakeExecutor: (agentId, runKey, triggers, threadId) {
              started.add(agentId);
              return agentId == 'agent-1' ? firstGate.future : Future.value();
            },
          );
          queue
            ..enqueue(makeJob(reason: 'test'))
            ..enqueue(
              makeJob(
                runKey: 'rk-2',
                agentId: 'agent-2',
                reason: 'test',
              ),
            );

          unawaited(orchestrator.processNext());
          async.flushMicrotasks();

          expect(started, ['agent-1']);
          expect(queue.length, 1);

          firstGate.complete(null);
          async.flushMicrotasks();

          expect(started, ['agent-1', 'agent-2']);
          expect(queue.isEmpty, isTrue);
        });
      });

      test('configured higher concurrency starts four agents together', () {
        fakeAsync((async) {
          final gates = <String, Completer<Map<String, VectorClock>?>>{
            for (var index = 1; index <= 4; index++)
              'agent-$index': Completer<Map<String, VectorClock>?>(),
          };
          final started = <String>[];
          orchestrator = WakeOrchestrator(
            domainLogger: MockDomainLogger(),
            repository: mockRepository,
            queue: queue,
            runner: runner,
            maxConcurrentWakes: () => 4,
            wakeExecutor: (agentId, runKey, triggers, threadId) {
              started.add(agentId);
              return gates[agentId]!.future;
            },
          );
          for (var index = 1; index <= 4; index++) {
            queue.enqueue(
              makeJob(
                runKey: 'rk-$index',
                agentId: 'agent-$index',
                reason: 'test',
              ),
            );
          }

          unawaited(orchestrator.processNext());
          async.flushMicrotasks();

          expect(started, ['agent-1', 'agent-2', 'agent-3', 'agent-4']);
          expect(runner.activeAgentIds, hasLength(4));
          expect(queue.isEmpty, isTrue);

          for (final gate in gates.values) {
            gate.complete(null);
          }
          async.flushMicrotasks();
          expect(runner.activeAgentIds, isEmpty);
        });
      });

      test('global concurrency keeps each agent single-flight', () {
        fakeAsync((async) {
          final firstAgentGate = Completer<Map<String, VectorClock>?>();
          final otherAgentGate = Completer<Map<String, VectorClock>?>();
          final startedRunKeys = <String>[];
          orchestrator.wakeExecutor = (agentId, runKey, triggers, threadId) {
            startedRunKeys.add(runKey);
            return switch (runKey) {
              'rk-1' => firstAgentGate.future,
              'rk-2' => Future.value(),
              _ => otherAgentGate.future,
            };
          };
          queue
            ..enqueue(makeJob(reason: 'test'))
            ..enqueue(
              makeJob(
                runKey: 'rk-2',
                reason: 'test',
              ),
            )
            ..enqueue(
              makeJob(
                runKey: 'rk-3',
                agentId: 'agent-2',
                reason: 'test',
              ),
            );

          unawaited(orchestrator.processNext());
          async.flushMicrotasks();

          expect(startedRunKeys, ['rk-1', 'rk-3']);
          expect(queue.length, 1);

          firstAgentGate.complete(null);
          async.flushMicrotasks();

          expect(startedRunKeys, ['rk-1', 'rk-3', 'rk-2']);
          otherAgentGate.complete(null);
          async.flushMicrotasks();
          expect(runner.activeAgentIds, isEmpty);
        });
      });

      test('requeues a job when its agent starts during policy lookup', () {
        fakeAsync((async) {
          final policyLookup = Completer<AgentDomainEntity?>();
          when(
            () => mockRepository.getEntity('agent-1'),
          ).thenAnswer((_) => policyLookup.future);
          var executions = 0;
          orchestrator.wakeExecutor = (agentId, runKey, triggers, threadId) {
            executions++;
            return Future.value();
          };
          queue.enqueue(makeJob(reason: 'test'));

          unawaited(orchestrator.processNext());
          async.flushMicrotasks();
          expect(queue.isEmpty, isTrue);

          var acquired = false;
          unawaited(
            runner.tryAcquire('agent-1').then((value) => acquired = value),
          );
          async.flushMicrotasks();
          expect(acquired, isTrue);

          policyLookup.complete(null);
          async.flushMicrotasks();

          expect(executions, 0);
          expect(queue.length, 1);
          expect(queue.dequeue()!.agentId, 'agent-1');
          runner.release('agent-1');
        });
      });

      test('defers a subscription throttled during policy lookup', () {
        fakeAsync((async) {
          final policyLookup = Completer<AgentDomainEntity?>();
          when(
            () => mockRepository.getEntity('agent-1'),
          ).thenAnswer((_) => policyLookup.future);
          var executions = 0;
          orchestrator.wakeExecutor = (agentId, runKey, triggers, threadId) {
            executions++;
            return Future.value();
          };
          queue.enqueue(
            makeJob(reason: WakeReason.subscription.name),
          );

          unawaited(orchestrator.processNext());
          async.flushMicrotasks();
          expect(queue.isEmpty, isTrue);

          orchestrator.setThrottleDeadline(
            'agent-1',
            clock.now().add(WakeOrchestrator.throttleWindow),
          );
          policyLookup.complete(null);
          async.flushMicrotasks();

          expect(executions, 0);
          expect(runner.isRunning('agent-1'), isFalse);
          expect(queue.length, 1);
          expect(queue.dequeue()!.agentId, 'agent-1');
        });
      });

      test('defers busy agent job and processes others', () {
        fakeAsync((async) {
          orchestrator.wakeExecutor = noOpExecutor;

          // Pre-lock agent-1
          runner.tryAcquire('agent-1');
          async.flushMicrotasks();

          queue
            ..enqueue(makeJob())
            ..enqueue(
              makeJob(
                runKey: 'rk-2',
                agentId: 'agent-2',
                triggerTokens: {'tok-b'},
              ),
            );

          orchestrator.processNext();
          async.flushMicrotasks();

          // Only agent-2 processed; agent-1 deferred back to queue.
          final captured = captureWakeRuns(mockRepository);
          expect(captured.length, equals(1));
          expect(captured.first.agentId, 'agent-2');

          // agent-1 job is still in queue
          expect(queue.isEmpty, isFalse);
          expect(queue.dequeue()!.agentId, 'agent-1');

          runner.release('agent-1');
        });
      });

      test('clears history only when queue fully drained', () {
        fakeAsync((async) {
          orchestrator.wakeExecutor = noOpExecutor;

          // Pre-lock agent-1 so its job gets deferred
          runner.tryAcquire('agent-1');
          async.flushMicrotasks();

          queue
            ..enqueue(makeJob())
            ..enqueue(
              makeJob(
                runKey: 'rk-2',
                agentId: 'agent-2',
                triggerTokens: {'tok-b'},
              ),
            );

          orchestrator.processNext();
          async.flushMicrotasks();

          // Queue is not empty (agent-1 deferred), so history not cleared.
          // Re-enqueueing rk-1 should fail (key still seen).
          final reEnqueued = queue.enqueue(makeJob());
          // The deferred job was re-enqueued internally, so rk-1 is already
          // in the queue. A second enqueue with the same key should be rejected.
          expect(reEnqueued, isFalse);

          runner.release('agent-1');
        });
      });

      test('clears mutation history when wake produces no mutations', () {
        fakeAsync((async) {
          // Pre-record mutations, executor returns null (no mutations)
          orchestrator
            ..recordMutatedEntities('agent-1', {
              'entity-1': const VectorClock({'node-1': 1}),
            })
            ..wakeExecutor = noOpExecutor;

          queue.enqueue(makeJob());

          orchestrator.processNext();
          async.flushMicrotasks();

          // Now entity-1 should no longer be suppressed for agent-1
          orchestrator.addSubscription(makeSub());

          // Clear verify history to isolate the next assertion.
          clearInteractions(mockRepository);
          restubWakeRunMethods(mockRepository);

          // Clear throttle set by the first subscription wake so the
          // second notification is not blocked by the cooldown.
          orchestrator.clearThrottle('agent-1');

          final controller = StreamController<Set<String>>.broadcast();
          orchestrator.start(controller.stream);
          emitAndDrain(async, controller, agentWrite({'entity-1'}));

          // Wake should NOT be suppressed since mutation history was cleared.
          verify(
            () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
          ).called(1);

          controller.close();
        });
      });

      test('removeSubscriptions also clears mutation history', () {
        fakeAsync((async) {
          orchestrator
            ..addSubscription(makeSub())
            ..recordMutatedEntities('agent-1', {
              'entity-1': const VectorClock({'node-1': 1}),
            })
            ..removeSubscriptions('agent-1')
            // Re-add subscription after removal
            ..addSubscription(makeSub(id: 'sub-1b'));

          final controller = StreamController<Set<String>>.broadcast();
          orchestrator.start(controller.stream);
          emitAndDrain(async, controller, agentWrite({'entity-1'}));

          // Wake should NOT be suppressed — mutation history was cleared
          // when subscriptions were removed.
          verify(
            () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
          ).called(1);

          controller.close();
        });
      });

      test("the runner names the executing wake's thread until it ends", () {
        fakeAsync((async) {
          final gate = Completer<Map<String, VectorClock>?>();
          String? executingRunKey;
          String? executingThreadId;
          orchestrator.wakeExecutor = (agentId, runKey, triggers, threadId) {
            executingRunKey = runKey;
            executingThreadId = threadId;
            return gate.future;
          };

          final job = makeJob();
          queue.enqueue(job);
          orchestrator.processNext();
          async.flushMicrotasks();

          expect(executingRunKey, job.runKey);
          expect(executingThreadId, job.runKey);
          expect(runner.runKeyFor(job.agentId), job.runKey);

          gate.complete(null);
          async.flushMicrotasks();

          expect(runner.isRunning(job.agentId), isFalse);
          expect(runner.runKeyFor(job.agentId), isNull);
        });
      });

      test('mid-execution signals are queued but suppressed during drain '
          'when they match self-mutations', () {
        fakeAsync((async) {
          // Use a completer to pause the executor mid-flight so we can
          // inject a notification that would match the agent's subscription.
          final gate = Completer<Map<String, VectorClock>?>();

          orchestrator
            ..addSubscription(makeSub())
            ..wakeExecutor = (agentId, runKey, triggers, threadId) {
              return gate.future;
            };

          // Start execution via direct enqueue (bypasses _onBatch deferral).
          queue.enqueue(makeJob(triggerTokens: {'entity-1'}));
          orchestrator.processNext();
          async.flushMicrotasks();

          // Executor is now paused on `gate`. Fire a notification for the
          // same entity while the agent is executing.
          final controller = StreamController<Set<String>>.broadcast();
          orchestrator.start(controller.stream);
          emitTokens(async, controller, agentWrite({'entity-1'}));

          // The notification is NOT suppressed by _onBatch (so external
          // signals during execution are preserved). Instead it is queued
          // and will be suppressed during the drain re-check using the
          // pre-registered suppression data.
          expect(queue.isEmpty, isFalse);

          // Complete the executor — returns the mutation set confirming
          // entity-1 was self-written.
          gate.complete({
            'entity-1': const VectorClock({'node-1': 1}),
          });
          async.elapse(WakeOrchestrator.throttleWindow);

          // The queued job should have been suppressed during drain
          // re-check (pre-registered suppression covers entity-1).
          // Only one wake run should have been persisted (the original).
          verify(
            () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
          ).called(1);

          controller.close();
        });
      });

      test(
        'external signal for different entity during execution '
        'is NOT suppressed after execution completes (only actual '
        'mutations are recorded)',
        () {
          fakeAsync((async) {
            final gate = Completer<Map<String, VectorClock>?>();
            var executionCount = 0;

            orchestrator
              ..addSubscription(
                makeSub(matchEntityIds: {'entity-1', 'entity-2'}),
              )
              ..wakeExecutor = (agentId, runKey, triggers, threadId) {
                executionCount++;
                if (executionCount == 1) return gate.future;
                return Future.value();
              };

            when(
              () => mockRepository.getAgentState('agent-1'),
            ).thenAnswer((_) async => null);

            // Start execution via direct enqueue (bypasses _onBatch deferral).
            queue.enqueue(makeJob(triggerTokens: {'entity-1'}));
            orchestrator.processNext();
            async.flushMicrotasks();
            expect(executionCount, 1);

            // While executing, an external change to entity-2 arrives.
            // Since _onBatch sets throttle on first non-throttled match,
            // this will enqueue and set throttle + deferred drain.
            final controller = StreamController<Set<String>>.broadcast();
            orchestrator.start(controller.stream);
            emitTokens(async, controller, {'entity-2'});

            // The signal should be queued.
            expect(queue.isEmpty, isFalse);

            // Complete first execution — only entity-1 was mutated.
            // Only actual mutations (entity-1) are recorded in the
            // confirmed suppression record; entity-2 is NOT suppressed.
            gate.complete({
              'entity-1': const VectorClock({'node-1': 1}),
            });
            async.flushMicrotasks();

            // Only the first wake should have run so far (throttle gate).
            expect(executionCount, 1);

            // After the throttle window expires, the deferred drain fires.
            // entity-2 is NOT in the confirmed suppression set (only
            // entity-1 was mutated), so the queued job proceeds.
            async
              ..elapse(WakeOrchestrator.throttleWindow)
              ..flushMicrotasks();
            expect(executionCount, 2);

            controller.close();
          });
        },
      );

      test('only actual mutations are suppressed after execution '
          '(non-mutated subscribed IDs are not suppressed)', () {
        fakeAsync((async) {
          // Executor mutates entity-1 but not entity-2.
          // Only entity-1 should be in the confirmed suppression record.
          orchestrator
            ..addSubscription(
              makeSub(matchEntityIds: {'entity-1', 'entity-2'}),
            )
            ..wakeExecutor = (agentId, runKey, triggers, threadId) async {
              // Only entity-1 was actually mutated.
              return {
                'entity-1': const VectorClock({'node-1': 1}),
              };
            };

          // Trigger the first execution.
          queue.enqueue(makeJob(triggerTokens: {'entity-1'}));
          orchestrator.processNext();
          async.flushMicrotasks();

          clearInteractions(mockRepository);
          restubWakeRunMethods(mockRepository);

          // Clear throttle set by the first subscription wake so the
          // second notification is not blocked by the cooldown.
          orchestrator.clearThrottle('agent-1');

          // entity-2 was NOT mutated, so it is NOT suppressed — the
          // notification should enqueue a wake job immediately.
          final controller = StreamController<Set<String>>.broadcast();
          orchestrator.start(controller.stream);
          emitAndDrain(async, controller, agentWrite({'entity-2'}));
          verify(
            () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
          ).called(1);

          controller.close();
        });
      });

      test(
        'catches insertWakeRun failure, releases lock, and continues drain',
        () {
          fakeAsync((async) {
            var insertCallCount = 0;
            when(
              () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
            ).thenAnswer((_) async {
              insertCallCount++;
              if (insertCallCount == 1) throw Exception('DB failure');
            });

            // Enqueue two jobs for different agents.
            queue
              ..enqueue(makeJob(runKey: 'rk-fail'))
              ..enqueue(
                makeJob(
                  runKey: 'rk-ok',
                  agentId: 'agent-2',
                  triggerTokens: {'tok-b'},
                ),
              );

            // processNext should NOT throw — the error is caught internally.
            orchestrator.processNext();
            async.flushMicrotasks();

            // Both locks should be released.
            expect(runner.isRunning('agent-1'), isFalse);
            expect(runner.isRunning('agent-2'), isFalse);

            // The second job should still have been processed despite the
            // first one failing.
            expect(insertCallCount, 2);
          });
        },
      );

      test(
        'suppresses deferred subscription job that becomes self-mutated',
        () {
          fakeAsync((async) {
            // Agent-1 is busy (pre-locked). A subscription job is enqueued and
            // deferred because the agent is running. While deferred, the
            // orchestrator records mutations that cover all trigger tokens.
            // When the deferred job is re-processed, the drain suppression
            // re-check should skip it.

            final gate = Completer<Map<String, VectorClock>?>();
            orchestrator
              ..addSubscription(makeSub())
              ..wakeExecutor = (agentId, runKey, triggers, threadId) {
                if (runKey.contains('manual')) {
                  return gate.future;
                }
                return Future.value();
              };

            // Enqueue a manual wake that will hold the lock.
            queue.enqueue(
              makeJob(runKey: 'manual-rk', reason: 'manual', triggerTokens: {}),
            );
            orchestrator.processNext();
            async.flushMicrotasks();

            // Agent-1 is now busy executing the manual job.
            // Enqueue a subscription job that will be deferred.
            queue.enqueue(
              makeJob(runKey: 'sub-rk', triggerTokens: {'entity-1'}),
            );
            orchestrator.processNext();
            async.flushMicrotasks();

            // Complete the manual job with mutations covering entity-1.
            gate.complete({
              'entity-1': const VectorClock({'node-1': 1}),
            });
            async.flushMicrotasks();

            // The deferred subscription job should now be suppressed because
            // entity-1 was self-mutated by the manual execution.
            // Only the manual run's insertWakeRun should have been called.
            final captured = captureWakeRuns(mockRepository);

            // Only the manual wake run should have been persisted;
            // the subscription job should have been suppressed at re-check.
            expect(captured.length, 1);
            expect(captured.first.reason, 'manual');
          });
        },
      );

      test('a workflow-reported failure logs its kind and reason', () {
        // The PII-safe error log keeps only the message and the error type,
        // so the reason must ride in the message or the report shows a bare
        // `errorType=…` for every failed wake.
        fakeAsync((async) {
          final logger = MockDomainLogger();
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
              any(),
              message: any(named: 'message'),
              subDomain: any(named: 'subDomain'),
              stackTrace: any(named: 'stackTrace'),
            ),
          ).thenReturn(null);

          WakeOrchestrator(
            repository: mockRepository,
            queue: WakeQueue()..enqueue(makeJob()),
            runner: WakeRunner(),
            domainLogger: logger,
            wakeExecutor: (_, _, _, _) async => throw const WakeFailedException(
              kind: 'task',
              reason: 'No template assigned to agent',
            ),
          ).processNext();
          async.flushMicrotasks();

          verify(
            () => logger.error(
              LogDomain.agentRuntime,
              any(that: isA<WakeFailedException>()),
              message: any(
                named: 'message',
                that: allOf(
                  startsWith('wake failed in '),
                  contains('kind=task reason=No template assigned to agent'),
                ),
              ),
              subDomain: any(named: 'subDomain'),
              stackTrace: any(named: 'stackTrace'),
            ),
          ).called(1);
        });
      });

      test('continues drain when an unexpected execution error escapes', () {
        fakeAsync((async) {
          final logger = MockDomainLogger();
          var executionLogCount = 0;
          when(
            () => logger.log(
              any(),
              any(),
              subDomain: any(named: 'subDomain'),
              level: any(named: 'level'),
            ),
          ).thenAnswer((invocation) {
            final message = invocation.positionalArguments[1] as String;
            if (message.startsWith('executing runKey=')) {
              executionLogCount++;
              if (executionLogCount == 1) {
                throw StateError('unexpected logger failure');
              }
            }
          });
          when(
            () => logger.error(
              any(),
              any(),
              message: any(named: 'message'),
              subDomain: any(named: 'subDomain'),
              stackTrace: any(named: 'stackTrace'),
            ),
          ).thenReturn(null);

          final localQueue = WakeQueue();
          final localRunner = WakeRunner();
          final executedAgentIds = <String>[];
          final localOrchestrator = WakeOrchestrator(
            repository: mockRepository,
            queue: localQueue,
            runner: localRunner,
            domainLogger: logger,
            wakeExecutor: (agentId, runKey, triggers, threadId) async {
              executedAgentIds.add(agentId);
              return null;
            },
          );

          localQueue
            ..enqueue(makeJob())
            ..enqueue(
              makeJob(
                runKey: 'rk-2',
                agentId: 'agent-2',
                triggerTokens: {'tok-b'},
              ),
            );

          localOrchestrator.processNext();
          async.flushMicrotasks();

          expect(executedAgentIds, ['agent-2']);
          expect(localRunner.activeAgentIds, isEmpty);
          expect(localQueue, hasLength(0));
          verify(
            () => logger.error(
              LogDomain.agentRuntime,
              any(that: isA<StateError>()),
              message: any(
                named: 'message',
                that: contains('unexpected wake execution failure'),
              ),
              subDomain: any(named: 'subDomain'),
              stackTrace: any(named: 'stackTrace'),
            ),
          ).called(1);

          localOrchestrator.stop();
          localRunner.dispose();
        });
      });

      test('continues drain when updateWakeRunStatus throws on completion', () {
        fakeAsync((async) {
          var executorCallCount = 0;
          orchestrator.wakeExecutor =
              (agentId, runKey, triggers, threadId) async {
                executorCallCount++;
                return null;
              };

          // Make updateWakeRunStatus throw on the first call (completion
          // status update for agent-1) but succeed on the second (agent-2).
          var updateCallCount = 0;
          when(
            () => mockRepository.updateWakeRunStatus(
              any(),
              any(),
              completedAt: any(named: 'completedAt'),
              errorMessage: any(named: 'errorMessage'),
            ),
          ).thenAnswer((_) async {
            updateCallCount++;
            if (updateCallCount == 1) throw Exception('DB write failed');
          });

          queue
            ..enqueue(makeJob())
            ..enqueue(
              makeJob(
                runKey: 'rk-2',
                agentId: 'agent-2',
                triggerTokens: {'tok-b'},
              ),
            );

          orchestrator.processNext();
          async.flushMicrotasks();

          // Both executors should have run despite the status update failure.
          expect(executorCallCount, 2);
          // Both locks should be released.
          expect(runner.isRunning('agent-1'), isFalse);
          expect(runner.isRunning('agent-2'), isFalse);
        });
      });

      test('continues drain when updateWakeRunStatus throws on failure', () {
        fakeAsync((async) {
          // Executor throws for agent-1; the subsequent updateWakeRunStatus
          // ('failed') also throws. Agent-2 should still be processed.
          orchestrator.wakeExecutor =
              (agentId, runKey, triggers, threadId) async {
                if (agentId == 'agent-1') throw Exception('Executor error');
                return null;
              };

          var updateCallCount = 0;
          when(
            () => mockRepository.updateWakeRunStatus(
              any(),
              any(),
              completedAt: any(named: 'completedAt'),
              errorMessage: any(named: 'errorMessage'),
            ),
          ).thenAnswer((_) async {
            updateCallCount++;
            // First update is for agent-1's 'failed' status — throw.
            if (updateCallCount == 1) throw Exception('DB write failed');
          });

          queue
            ..enqueue(makeJob())
            ..enqueue(
              makeJob(
                runKey: 'rk-2',
                agentId: 'agent-2',
                triggerTokens: {'tok-b'},
              ),
            );

          orchestrator.processNext();
          async.flushMicrotasks();

          // Both locks should be released.
          expect(runner.isRunning('agent-1'), isFalse);
          expect(runner.isRunning('agent-2'), isFalse);
          // Agent-2's status update should have succeeded.
          expect(updateCallCount, 2);
        });
      });

      test('active drain fills available concurrency with newly queued work', () {
        fakeAsync((async) {
          // Use a completer to pause the first job mid-execution so we can
          // enqueue a second job while the drain is in-flight.
          final gate = Completer<Map<String, VectorClock>?>();
          var executionCount = 0;

          orchestrator.wakeExecutor = (agentId, runKey, triggers, threadId) {
            executionCount++;
            if (executionCount == 1) return gate.future;
            return Future.value();
          };

          // Enqueue and start draining the first job.
          queue.enqueue(makeJob(reason: 'test'));
          orchestrator.processNext();
          async.flushMicrotasks();

          // Drain is blocked on gate. Enqueue a second job for a different
          // agent and call processNext again — the guard should defer it.
          queue.enqueue(
            makeJob(
              runKey: 'rk-2',
              agentId: 'agent-2',
              reason: 'test',
              triggerTokens: {'tok-b'},
            ),
          );
          orchestrator.processNext();
          async.flushMicrotasks();

          // The second agent can start immediately because the default global
          // concurrency is three, while the per-agent lock remains independent.
          expect(executionCount, 2);

          // Complete the first job — the drain should pick up the second.
          gate.complete(null);
          async.flushMicrotasks();

          expect(executionCount, 2);
        });
      });
    });
    group('pre-wake hook (fork healing)', () {
      test('runs onWakeStart before the executor, with the wake context', () {
        fakeAsync((async) {
          final order = <String>[];
          orchestrator = WakeOrchestrator(
            domainLogger: MockDomainLogger(),
            repository: mockRepository,
            queue: queue,
            runner: runner,
            onWakeStart: (agentId, runKey, threadId) async {
              order.add('hook:$agentId:$runKey:$threadId');
            },
            wakeExecutor: (agentId, runKey, triggers, threadId) async {
              order.add('executor');
              return null;
            },
          );

          queue.enqueue(makeJob());
          orchestrator.processNext();
          async.flushMicrotasks();

          // The hook ran first, with agentId + runKey + threadId (= runKey).
          expect(order, ['hook:agent-1:rk-1:rk-1', 'executor']);
        });
      });

      test('a throwing onWakeStart is non-fatal — the wake still executes and '
          'completes', () {
        fakeAsync((async) {
          var executed = false;
          orchestrator = WakeOrchestrator(
            domainLogger: MockDomainLogger(),
            repository: mockRepository,
            queue: queue,
            runner: runner,
            onWakeStart: (agentId, runKey, threadId) async {
              throw StateError('fork-heal boom');
            },
            wakeExecutor: (agentId, runKey, triggers, threadId) async {
              executed = true;
              return null;
            },
          );

          queue.enqueue(makeJob());
          orchestrator.processNext();
          async.flushMicrotasks();

          // Healing is an optimization — its failure must not abort the wake.
          expect(executed, isTrue);
          verify(
            () => mockRepository.updateWakeRunStatus(
              'rk-1',
              WakeRunStatus.completed.name,
              completedAt: any(named: 'completedAt'),
              errorMessage: any(named: 'errorMessage'),
            ),
          ).called(1);
        });
      });

      test(
        'a hanging onWakeStart is bounded by its timeout — wake proceeds',
        () {
          fakeAsync((async) {
            var executed = false;
            orchestrator = WakeOrchestrator(
              domainLogger: MockDomainLogger(),
              repository: mockRepository,
              queue: queue,
              runner: runner,
              // Never completes — must be bounded by wakeStartHookTimeout.
              onWakeStart: (agentId, runKey, threadId) =>
                  Completer<void>().future,
              wakeExecutor: (agentId, runKey, triggers, threadId) async {
                executed = true;
                return null;
              },
            );

            queue.enqueue(makeJob());
            orchestrator.processNext();
            async.flushMicrotasks();
            expect(executed, isFalse); // blocked awaiting the hook

            async
              ..elapse(WakeOrchestrator.wakeStartHookTimeout)
              ..flushMicrotasks();
            expect(executed, isTrue); // timeout fired, the wake ran anyway
          });
        },
      );
    });
    group('runCompletions (ADR 0032 phase 1)', () {
      test(
        'enqueueManualWake returns the run key that a completed wake reports '
        'back on',
        () {
          fakeAsync((async) {
            orchestrator = WakeOrchestrator(
              domainLogger: MockDomainLogger(),
              repository: mockRepository,
              queue: queue,
              runner: runner,
              wakeExecutor: noOpExecutor,
            );
            WakeRunCompletion? received;
            orchestrator.runCompletions.listen((event) => received = event);

            final runKey = orchestrator.enqueueManualWake(
              agentId: 'agent-1',
              reason: 'creation',
              triggerTokens: {'task-1'},
            );
            async.flushMicrotasks();

            expect(received, isNotNull);
            expect(received!.runKey, runKey);
            expect(received!.status, WakeRunStatus.completed);
            // Run keys are opaque hashes, so agent-scoped listeners (the
            // read card's failure line) depend on the event naming its agent.
            expect(received!.agentId, 'agent-1');
            expect(received!.startedAt, isNotNull);
            expect(received!.finishedAt, isNotNull);
            expect(received!.error, isNull);
          });
        },
      );

      test('a throwing executor emits a failed completion with the error', () {
        fakeAsync((async) {
          final thrown = StateError('boom');
          orchestrator = WakeOrchestrator(
            domainLogger: MockDomainLogger(),
            repository: mockRepository,
            queue: queue,
            runner: runner,
            wakeExecutor: (agentId, runKey, triggers, threadId) async =>
                throw thrown,
          );
          WakeRunCompletion? received;
          orchestrator.runCompletions.listen((event) => received = event);

          orchestrator.enqueueManualWake(
            agentId: 'agent-1',
            reason: 'creation',
          );
          async.flushMicrotasks();

          expect(received!.status, WakeRunStatus.failed);
          expect(received!.agentId, 'agent-1');
          expect(received!.error, thrown);
        });
      });

      test('an aborted wake emits an aborted completion', () {
        fakeAsync((async) {
          final gate = Completer<Map<String, VectorClock>?>();
          orchestrator = WakeOrchestrator(
            domainLogger: MockDomainLogger(),
            repository: mockRepository,
            queue: queue,
            runner: runner,
            wakeExecutor: (agentId, runKey, triggers, threadId) => gate.future,
          );
          WakeRunCompletion? received;
          orchestrator.runCompletions.listen((event) => received = event);

          queue.enqueue(makeJob());
          unawaited(orchestrator.processNext());
          async.flushMicrotasks();

          orchestrator.abortRunningWake('agent-1');
          async.flushMicrotasks();

          expect(received!.status, WakeRunStatus.aborted);
          gate.complete(const {});
          async.flushMicrotasks();
        });
      });

      test('no executor registered emits a failed completion', () {
        fakeAsync((async) {
          WakeRunCompletion? received;
          orchestrator.runCompletions.listen((event) => received = event);

          orchestrator.enqueueManualWake(
            agentId: 'agent-1',
            reason: 'creation',
          );
          async.flushMicrotasks();

          expect(received!.status, WakeRunStatus.failed);
        });
      });

      test('stopped and started again, as initialization does when it '
          'rebuilds, it still reports every run', () {
        fakeAsync((async) {
          var done = false;
          WakeRunCompletion? received;
          orchestrator.runCompletions.listen(
            (event) => received = event,
            onDone: () => done = true,
          );

          unawaited(orchestrator.stop());
          async.flushMicrotasks();
          final notifications = StreamController<Set<String>>();
          addTearDown(notifications.close);
          unawaited(orchestrator.start(notifications.stream));
          orchestrator.enqueueManualWake(
            agentId: 'agent-1',
            reason: 'creation',
          );
          async.flushMicrotasks();

          expect(done, isFalse);
          expect(received, isNotNull);
        });
      });

      test('dispose() closes the stream so late listeners see it end', () {
        fakeAsync((async) {
          var done = false;
          orchestrator.runCompletions.listen(null, onDone: () => done = true);

          unawaited(orchestrator.dispose());
          async.flushMicrotasks();

          expect(done, isTrue);
        });
      });
    });

    // Cross-device coordination (specs/tla/AgentWakeCoordination.tla): the
    // drain asks the coordinator before it runs a job.
    // The daily wake budget is enforced at the drain's last policy check,
    // which every wake path reaches. These run the real orchestrator over a
    // real in-memory agent database per device, so the claim is what the
    // state transaction actually commits and what sync actually carries.
    group('daily wake budget', () {
      final today = DateTime(2026, 10, 2, 10);
      const agentId = 'project-agent-budget';

      AgentIdentityEntity budgetIdentity({
        int? maxWakesPerDay,
        bool automatic = true,
        AgentLifecycle lifecycle = AgentLifecycle.active,
      }) => makeTestIdentity(
        id: agentId,
        agentId: agentId,
        kind: AgentKinds.projectAgent,
        lifecycle: lifecycle,
        currentStateId: 'state-$agentId',
        config: AgentConfig(
          automaticUpdatesEnabled: automatic,
          maxWakesPerDay: maxWakesPerDay,
        ),
      );

      Future<AgentTestDevice> seededDevice(
        String host,
        AgentIdentityEntity identity,
      ) async {
        final device = AgentTestDevice(host);
        addTearDown(device.close);
        await device.repository.upsertEntity(identity);
        // Stale, as every slot is armed over a stale report; a run's
        // executor here writes no freshness, so it stays stale.
        await device.repository.upsertEntity(
          makeTestState(
            id: 'state-$agentId',
            agentId: agentId,
          ).copyWith(reportStaleAt: DateTime(2024, 3, 15)),
        );
        return device;
      }

      /// A real orchestrator on [device] whose executor counts its runs.
      ({WakeOrchestrator orchestrator, List<String> ran}) budgetRuntime(
        AgentTestDevice device,
      ) {
        final ran = <String>[];
        final runtime =
            WakeOrchestrator(
                domainLogger: MockDomainLogger(),
                repository: device.repository,
                queue: WakeQueue(),
                runner: WakeRunner(),
                syncAgentStateUpdater: device.sync.updateAgentState,
                localHostId: () async => device.host,
              )
              ..wakeExecutor = (_, runKey, _, _) async {
                ran.add(runKey);
                return null;
              };
        addTearDown(runtime.stop);
        return (orchestrator: runtime, ran: ran);
      }

      /// Queues one wake and drains it, returning how it completed.
      Future<WakeRunCompletion> wake(
        WakeOrchestrator runtime,
        String runKey, {
        WakeInitiator initiator = WakeInitiator.automation,
      }) async {
        final completion = runtime.runCompletions.firstWhere(
          (event) => event.runKey == runKey,
        );
        if (initiator == WakeInitiator.automation) {
          // A slot is armed only over a stale report, and a completed run
          // marks it fresh: re-mark it stale, as the next change would.
          final state = (await runtime.repository.getAgentState(agentId))!;
          await runtime.repository.upsertEntity(
            state.copyWith(
              reportStaleAt: state.reportFreshAt ?? state.reportStaleAt,
            ),
          );
        }
        runtime.queue.enqueue(
          WakeJob(
            runKey: runKey,
            agentId: agentId,
            reason: initiator == WakeInitiator.user
                ? WakeReason.reanalysis.name
                : WakeReason.scheduled.name,
            initiator: initiator,
            // Automatic project work is always an update slot.
            triggerTokens: initiator == WakeInitiator.user
                ? const {}
                : const {ProjectUpdateSlots.triggerToken},
            createdAt: today,
          ),
        );
        await runtime.processNext();
        return completion;
      }

      Future<int> usedToday(AgentTestDevice device) async {
        final state = await device.repository.getAgentState(agentId);
        return wakesUsedOn(state!.dailyWakes, wakeBudgetDay(today));
      }

      test('automatic wakes stop at the budget and every claim is synced '
          'before its run', () async {
        await withClock(Clock.fixed(today), () async {
          final device = await seededDevice(
            'host-a',
            budgetIdentity(maxWakesPerDay: 2),
          );
          final runtime = budgetRuntime(device);

          final first = await wake(runtime.orchestrator, 'auto-1');
          final second = await wake(runtime.orchestrator, 'auto-2');
          final third = await wake(runtime.orchestrator, 'auto-3');

          expect(runtime.ran, ['auto-1', 'auto-2']);
          expect(first.status, WakeRunStatus.completed);
          expect(second.status, WakeRunStatus.completed);
          expect(third.status, WakeRunStatus.aborted);
          expect(
            third.error,
            isA<WakeRefusedError>().having(
              (error) => error.cause,
              'cause',
              WakeDecisionCause.budgetExhausted,
            ),
          );
          expect(await usedToday(device), 2);
          // Refused before dispatch, from the ledger alone: no run row is
          // written, so a suppressed storm costs no storage either.
          expect(
            await device.repository.getWakeRunByThreadId(agentId, 'auto-3'),
            isNull,
          );
          // Each claim left the device as a state write, so peers count it.
          final sentLedgers = device.sentEntities
              .whereType<AgentStateEntity>()
              .map((state) => wakesUsedOn(state.dailyWakes, '2026-10-02'))
              .toList();
          expect(sentLedgers, [1, 2]);
        });
      });

      test('an explicit request runs past the budget until twice it', () async {
        await withClock(Clock.fixed(today), () async {
          final device = await seededDevice(
            'host-a',
            budgetIdentity(maxWakesPerDay: 1),
          );
          final runtime = budgetRuntime(device);

          await wake(runtime.orchestrator, 'auto-1');
          final automatic = await wake(runtime.orchestrator, 'auto-2');
          final manual = await wake(
            runtime.orchestrator,
            'manual-1',
            initiator: WakeInitiator.user,
          );
          final pastCeiling = await wake(
            runtime.orchestrator,
            'manual-2',
            initiator: WakeInitiator.user,
          );

          expect(runtime.ran, ['auto-1', 'manual-1']);
          expect(
            (automatic.error! as WakeRefusedError).cause,
            WakeDecisionCause.budgetExhausted,
          );
          expect(manual.status, WakeRunStatus.completed);
          expect(
            (pastCeiling.error! as WakeRefusedError).cause,
            WakeDecisionCause.hardCeilingReached,
          );
          expect(await usedToday(device), 2);
        });
      });

      test('a slot over a fresh report is refused before the budget is '
          'claimed; Update now still runs', () async {
        await withClock(Clock.fixed(today), () async {
          final device = await seededDevice(
            'host-a',
            budgetIdentity(maxWakesPerDay: 1),
          );
          // "Update now" or a peer's run freshened the report after the slot
          // was armed.
          final state = (await device.repository.getAgentState(agentId))!;
          await device.repository.upsertEntity(
            state.copyWith(
              reportFreshAt: state.reportStaleAt!.add(
                const Duration(minutes: 1),
              ),
            ),
          );
          final runtime = budgetRuntime(device);
          final completion = runtime.orchestrator.runCompletions.firstWhere(
            (event) => event.runKey == 'fresh-slot',
          );
          runtime.orchestrator.queue.enqueue(
            WakeJob(
              runKey: 'fresh-slot',
              agentId: agentId,
              reason: WakeReason.scheduled.name,
              initiator: WakeInitiator.automation,
              triggerTokens: const {ProjectUpdateSlots.triggerToken},
              createdAt: today,
            ),
          );
          await runtime.orchestrator.processNext();

          expect(
            (await completion).error,
            isA<WakeRefusedError>().having(
              (error) => error.cause,
              'cause',
              WakeDecisionCause.reportAlreadyFresh,
            ),
          );
          expect(runtime.ran, isEmpty);
          // It cost nothing of the day's allowance.
          expect(await usedToday(device), 0);

          final manual = await wake(
            runtime.orchestrator,
            'update-now',
            initiator: WakeInitiator.user,
          );
          expect(manual.status, WakeRunStatus.completed);
          expect(await usedToday(device), 1);
        });
      });

      test('a new day starts a fresh budget', () async {
        final device = await withClock(
          Clock.fixed(today),
          () => seededDevice('host-a', budgetIdentity(maxWakesPerDay: 1)),
        );
        final runtime = budgetRuntime(device);
        await withClock(
          Clock.fixed(today),
          () => wake(runtime.orchestrator, 'day-1'),
        );
        final tomorrow = await withClock(
          Clock.fixed(today.add(const Duration(days: 1))),
          () => wake(runtime.orchestrator, 'day-2'),
        );

        expect(tomorrow.status, WakeRunStatus.completed);
        expect(runtime.ran, ['day-1', 'day-2']);
      });

      test('two offline devices each stay within the budget, and once synced '
          'neither runs automatic work past it', () async {
        await withClock(Clock.fixed(today), () async {
          final identity = budgetIdentity(maxWakesPerDay: 2);
          final a = await seededDevice('host-a', identity);
          final b = await seededDevice('host-b', identity);
          final onA = budgetRuntime(a);
          final onB = budgetRuntime(b);

          // Partitioned: each device sees only its own claims, so together
          // they run at most devices × budget — the documented offline bound.
          for (var i = 0; i < 3; i++) {
            await wake(onA.orchestrator, 'a-$i');
            await wake(onB.orchestrator, 'b-$i');
          }
          expect(onA.ran, ['a-0', 'a-1']);
          expect(onB.ran, ['b-0', 'b-1']);

          // The partition heals: each device receives the other's last state.
          await b.receiveEntity(
            a.sentEntities.whereType<AgentStateEntity>().last,
          );
          await a.receiveEntity(
            b.sentEntities.whereType<AgentStateEntity>().last,
          );

          // The concurrent resolver joined the ledgers: four wakes counted
          // on both devices, none lost to last-writer-wins.
          expect(await usedToday(a), 4);
          expect(await usedToday(b), 4);
          final afterHealA = await wake(onA.orchestrator, 'a-after');
          final afterHealB = await wake(onB.orchestrator, 'b-after');
          expect(afterHealA.status, WakeRunStatus.aborted);
          expect(afterHealB.status, WakeRunStatus.aborted);
          expect(onA.ran, hasLength(2));
          expect(onB.ran, hasLength(2));
        });
      });

      test(
        'a paused agent runs nothing, not even an explicit request',
        () async {
          await withClock(Clock.fixed(today), () async {
            final device = await seededDevice(
              'host-a',
              budgetIdentity(lifecycle: AgentLifecycle.dormant),
            );
            final runtime = budgetRuntime(device);

            final manual = await wake(
              runtime.orchestrator,
              'manual-paused',
              initiator: WakeInitiator.user,
            );

            expect(runtime.ran, isEmpty);
            expect(manual.status, WakeRunStatus.aborted);
            // Refused before any claim: pausing does not spend budget.
            expect(await usedToday(device), 0);
          });
        },
      );

      test('a claim that cannot be written refuses the wake rather than '
          'running it unaccounted', () async {
        await withClock(Clock.fixed(today), () async {
          final device = await seededDevice('host-a', budgetIdentity());
          final runtime = WakeOrchestrator(
            domainLogger: MockDomainLogger(),
            repository: device.repository,
            queue: WakeQueue(),
            runner: WakeRunner(),
            syncAgentStateUpdater: (_, _) async =>
                throw StateError('agent database locked'),
            localHostId: () async => device.host,
          );
          addTearDown(runtime.stop);
          var executions = 0;
          runtime.wakeExecutor = (_, _, _, _) async {
            executions++;
            return null;
          };

          final completion = await wake(runtime, 'unclaimable');

          expect(executions, 0);
          expect(
            (completion.error! as WakeRefusedError).cause,
            WakeDecisionCause.budgetClaimFailed,
          );
        });
      });
    });

    group('cross-device coordination', () {
      /// The task this device's wake reads was last written as its own
      /// counter [counter]; its watermark holds exactly that.
      WakeInputs inputsAt(int counter) => WakeInputs(
        clocks: {
          'entry:task-1': VectorClock({'this-device': counter}),
        },
        readsPrivate: false,
        definitions: 'sha256-v1:definitions',
      );

      late int counter;
      Completer<WakeInputs?>? heldInputs;
      late List<SyncAgentWakeCoordination> sent;
      late AgentWakeCoordinator coordinator;
      late int executions;

      /// Runs [body] in fake time with the coordinator wired as
      /// agentInitialization wires it. Built inside the fake zone, so its
      /// broadcasts run on fake microtasks.
      void coordinated(void Function(FakeAsync async) body) {
        fakeAsync((async) {
          counter = 3;
          heldInputs = null;
          sent = [];
          executions = 0;
          coordinator = AgentWakeCoordinator(
            domainLogger: MockDomainLogger(),
            readInputs: (_) {
              final held = heldInputs;
              heldInputs = null;
              return held?.future ?? Future.syncValue(inputsAt(counter));
            },
            readWatermark: (_) async => {'this-device': counter},
            send: (message) async =>
                sent.add(message as SyncAgentWakeCoordination),
            localHostId: () async => 'this-device',
          )..onPeerStateChanged = orchestrator.onPeerWakeStateChanged;
          orchestrator
            ..coordinator = coordinator
            ..wakeExecutor = (_, _, _, _) async {
              executions++;
              return null;
            };
          try {
            body(async);
          } finally {
            coordinator.dispose();
          }
        });
      }

      void enqueueAutomaticWake({
        WakeInitiator initiator = WakeInitiator.automation,
        String runKey = 'run-1',
      }) {
        queue.enqueue(
          WakeJob(
            runKey: runKey,
            agentId: 'agent-1',
            reason: initiator == WakeInitiator.user
                ? WakeReason.reanalysis.name
                : WakeReason.subscription.name,
            initiator: initiator,
            triggerTokens: const {'task-1'},
            createdAt: DateTime(2024, 3, 15),
          ),
        );
      }

      /// A message from a peer whose run holds this device's writes up to
      /// counter 3.
      void peer(AgentWakeCoordinationKind kind, {bool reportUpdated = true}) {
        coordinator.onMessage(
          SyncMessage.agentWakeCoordination(
            agentId: 'agent-1',
            kind: kind,
            watermark: const {'this-device': 3},
            readsPrivate: false,
            definitionsDigest: 'sha256-v1:definitions',
            runKey: 'peer-run',
            hostId: 'peer-device',
            sentAt: clock.now(),
            reportUpdated: reportUpdated,
          ) as SyncAgentWakeCoordination,
        );
      }

      void drain(FakeAsync async) {
        unawaited(orchestrator.processNext());
        async.flushMicrotasks();
      }

      /// The agent's persisted state, as the pending-wakes row and the
      /// report's outdated label read it: stale since a local edit, counting
      /// down to its wake.
      late AgentStateEntity state;

      /// A queued automatic wake whose throttle countdown is running, over a
      /// report the edit made outdated.
      void countingDown(FakeAsync async) {
        final deadline = clock.now().add(WakeOrchestrator.throttleWindow);
        state = makeTestState(
          agentId: 'agent-1',
          nextWakeAt: deadline,
        ).copyWith(reportStaleAt: clock.now());
        when(
          () => mockRepository.getAgentState('agent-1'),
        ).thenAnswer((_) async => state);
        when(() => mockRepository.upsertEntity(any())).thenAnswer((
          invocation,
        ) async {
          final entity = invocation.positionalArguments.single;
          if (entity is AgentStateEntity) state = entity;
        });
        orchestrator.setThrottleDeadline('agent-1', deadline);
        enqueueAutomaticWake();
        drain(async);
        expect(queue.length, 1, reason: 'held back by the countdown');
      }

      test("a peer's covering done ends the countdown and marks the report "
          'fresh at once', () {
        coordinated((async) {
          countingDown(async);
          async.elapse(const Duration(seconds: 30));
          final coveredAt = clock.now();

          peer(AgentWakeCoordinationKind.done);
          async.flushMicrotasks();

          expect(queue.isEmpty, isTrue);
          expect(state.nextWakeAt, isNull, reason: 'no countdown row');
          expect(state.reportFreshAt, coveredAt, reason: 'not outdated');

          // Nothing fires later either: the wake is gone, not postponed.
          async.elapse(WakeOrchestrator.throttleWindow);
          drain(async);
          expect(executions, 0);
        });
      });

      test('a covering run that did not refresh its report still ends the '
          'countdown, but the report stays outdated', () {
        coordinated((async) {
          countingDown(async);

          peer(AgentWakeCoordinationKind.done, reportUpdated: false);
          async.flushMicrotasks();

          expect(queue.isEmpty, isTrue);
          expect(state.nextWakeAt, isNull);
          expect(state.reportFreshAt, isNull);
          expect(state.reportStaleAt, isNotNull);
        });
      });

      test('a countdown cancelled while the peer check reads its inputs '
          'stays cancelled, and nothing is marked fresh', () {
        coordinated((async) {
          countingDown(async);
          final held = heldInputs = Completer<WakeInputs?>();
          peer(AgentWakeCoordinationKind.done);
          async.flushMicrotasks();

          orchestrator.cancelPendingWakes('agent-1');
          held.complete(inputsAt(3));
          async.flushMicrotasks();

          expect(queue.isEmpty, isTrue);
          expect(executions, 0);
          expect(state.reportFreshAt, isNull);
        });
      });

      test('a drain superseded while the peer check reads its inputs hands '
          'the job on, and the next drain drops it as covered', () {
        coordinated((async) {
          countingDown(async);
          final held = heldInputs = Completer<WakeInputs?>();
          peer(AgentWakeCoordinationKind.done);
          // The stuck drain is force-reset after its progress timeout.
          async
            ..flushMicrotasks()
            ..elapse(const Duration(minutes: 13));
          unawaited(orchestrator.processNext());
          async.flushMicrotasks();

          held.complete(inputsAt(3));
          async.flushMicrotasks();

          expect(queue.isEmpty, isTrue);
          expect(executions, 0);
          expect(sent, isEmpty);
        });
      });

      test('a done that does not cover leaves the countdown running', () {
        coordinated((async) {
          counter = 4;
          countingDown(async);

          peer(AgentWakeCoordinationKind.done);
          async.flushMicrotasks();

          expect(queue.length, 1);
          expect(executions, 0);

          async.elapse(WakeOrchestrator.throttleWindow);
          drain(async);
          expect(executions, 1);
        });
      });

      test('a run claims its state and announces completion', () {
        coordinated((async) {
          enqueueAutomaticWake();
          drain(async);

          expect(executions, 1);
          expect(sent.map((m) => (m.kind, m.runKey)), [
            (AgentWakeCoordinationKind.claim, 'run-1'),
            (AgentWakeCoordinationKind.done, 'run-1'),
          ]);
          expect(sent.map((m) => m.watermark), [
            {'this-device': 3},
            {'this-device': 3},
          ]);
        });
      });

      test('a failed run releases its claim', () {
        coordinated((async) {
          orchestrator.wakeExecutor = (_, _, _, _) async =>
              throw StateError('inference failed');
          enqueueAutomaticWake();
          drain(async);

          expect(sent.map((m) => m.kind), [
            AgentWakeCoordinationKind.claim,
            AgentWakeCoordinationKind.release,
          ]);
        });
      });

      test("a peer's covering claim ends the countdown at once; its done "
          'then marks the report fresh', () {
        coordinated((async) {
          countingDown(async);

          peer(AgentWakeCoordinationKind.claim);
          async.flushMicrotasks();

          expect(queue.isEmpty, isTrue);
          expect(executions, 0);
          expect(state.nextWakeAt, isNull, reason: 'no countdown row');
          expect(
            state.reportFreshAt,
            isNull,
            reason: 'the peer has not finished yet',
          );
          verifyNever(
            () => mockRepository.insertWakeRun(entry: any(named: 'entry')),
          );

          async.elapse(const Duration(seconds: 40));
          final doneAt = clock.now();
          peer(AgentWakeCoordinationKind.done);
          async.flushMicrotasks();

          expect(state.reportFreshAt, doneAt);
          expect(executions, 0);
        });
      });

      // The peer's done may land at any point while the hand-over is being
      // recorded; wherever it lands, it must mark the report fresh.
      for (var delay = 0; delay <= 12; delay++) {
        test("a peer's done landing $delay microtasks into the hand-over still "
            'marks the report fresh', () {
          coordinated((async) {
            countingDown(async);
            final held = heldInputs = Completer<WakeInputs?>();
            peer(AgentWakeCoordinationKind.claim);
            async.flushMicrotasks();

            final doneAt = clock.now();
            held.complete(inputsAt(3));
            void deliverAfter(int microtasks) => microtasks == 0
                ? peer(AgentWakeCoordinationKind.done)
                : scheduleMicrotask(() => deliverAfter(microtasks - 1));
            deliverAfter(delay);
            async.flushMicrotasks();

            expect(queue.isEmpty, isTrue);
            expect(state.reportFreshAt, doneAt);
          });
        });
      }

      test('a job reaching dispatch while a peer runs a covering wake is '
          'dropped', () {
        coordinated((async) {
          peer(AgentWakeCoordinationKind.claim);
          enqueueAutomaticWake();
          drain(async);

          expect(executions, 0);
          expect(queue.length, 0);
          expect(orchestrator.hasPendingOrActiveWake('agent-1'), isFalse);
          expect(sent, isEmpty);
        });
      });

      test('a released claim runs nothing here and leaves the report '
          "outdated until the peer's retry completes", () {
        coordinated((async) {
          countingDown(async);
          peer(AgentWakeCoordinationKind.claim);
          async.flushMicrotasks();

          peer(AgentWakeCoordinationKind.release);
          async
            ..flushMicrotasks()
            ..elapse(WakeOrchestrator.throttleWindow);
          drain(async);

          expect(executions, 0);
          expect(state.reportFreshAt, isNull);
          expect(state.reportStaleAt, isNotNull);

          // The failed run stayed owed on the peer; its retry completes.
          final retriedAt = clock.now();
          peer(AgentWakeCoordinationKind.done);
          async.flushMicrotasks();
          expect(state.reportFreshAt, retriedAt);
        });
      });

      test('a claim that goes silent lapses without re-running the wake, and '
          'the report stays outdated', () {
        coordinated((async) {
          countingDown(async);
          peer(AgentWakeCoordinationKind.claim);
          async
            ..flushMicrotasks()
            ..elapse(AgentWakeCoordinator.coordinationTimeout * 2);
          drain(async);

          expect(executions, 0);
          expect(state.reportFreshAt, isNull);
        });
      });

      test('a job over a newer state runs beside the peer', () {
        coordinated((async) {
          counter = 4;
          peer(AgentWakeCoordinationKind.claim);
          enqueueAutomaticWake();
          drain(async);

          expect(executions, 1);
          expect(sent.first.watermark, {'this-device': 4});
        });
      });

      test('a job over a state a peer already completed never runs, and its '
          'report is fresh', () {
        coordinated((async) {
          countingDown(async);
          peer(AgentWakeCoordinationKind.done);
          async.flushMicrotasks();
          // The same, reached when the countdown runs out rather than early.
          state = state.copyWith(reportFreshAt: null);
          enqueueAutomaticWake(runKey: 'run-2');
          drain(async);

          expect(executions, 0);
          expect(queue.length, 0);
          expect(sent, isEmpty);
          expect(state.reportFreshAt, clock.now());
        });
      });

      test('a job cancelled while its inputs are read never runs', () {
        coordinated((async) {
          final held = heldInputs = Completer<WakeInputs?>();
          enqueueAutomaticWake();
          drain(async);

          orchestrator.cancelPendingWakes('agent-1');
          held.complete(inputsAt(3));
          async.flushMicrotasks();

          expect(executions, 0);
          expect(queue.length, 0);
          expect(sent, isEmpty);
        });
      });

      test(
        'a drain superseded while its inputs are read hands the job to '
        'the next drain',
        () {
          coordinated((async) {
            final held = heldInputs = Completer<WakeInputs?>();
            enqueueAutomaticWake();
            drain(async);

            // The stuck drain is force-reset after its progress timeout.
            async.elapse(const Duration(minutes: 13));
            unawaited(orchestrator.processNext());
            async.flushMicrotasks();
            expect(executions, 0);

            held.complete(inputsAt(3));
            async.flushMicrotasks();

            expect(executions, 1);
            expect(sent.map((m) => m.kind), [
              AgentWakeCoordinationKind.claim,
              AgentWakeCoordinationKind.done,
            ]);
          });
        },
      );

      test('a wake the user asked for runs despite a peer claim', () {
        coordinated((async) {
          peer(AgentWakeCoordinationKind.claim);
          enqueueAutomaticWake(initiator: WakeInitiator.user);
          drain(async);

          expect(executions, 1);
          expect(sent.first.kind, AgentWakeCoordinationKind.claim);
        });
      });
    });

    group("a user's change around a run that wrote to the task", () {
      const agentId = 'agent-1';
      const taskId = 'task-1';
      const audioId = 'audio-1';
      const imageId = 'image-1';
      final audioAdded = {
        audioId,
        audioNotification,
        taskId,
        propagatedNotification(taskId),
      };
      final imageAdded = {imageId, imageNotification, taskId, linkNotification};
      // What `SkillInferenceRunner` announces: no image id, only the task.
      final imageAnalysed = {
        taskId,
        propagatedNotification(taskId),
        imageAnalysisNotification(taskId),
      };

      late AgentStateEntity state;
      late UpdateNotifications notifications;
      late List<Set<String>> runs;
      late Completer<void> firstRun;

      /// Starts the wake a finished transcript asks for. It writes to the
      /// task, links an entry the way `createLink` announces it, and stays
      /// open until [firstRun] completes.
      void startRecordingWake(FakeAsync async, {bool automatic = true}) {
        state = makeTestState(agentId: agentId);
        when(
          () => mockRepository.getAgentState(agentId),
        ).thenAnswer((_) async => state);
        when(() => mockRepository.upsertEntity(any())).thenAnswer((call) async {
          state = call.positionalArguments.single as AgentStateEntity;
        });
        notifications = UpdateNotifications();
        runs = [];
        firstRun = Completer<void>();
        orchestrator
          ..addSubscription(
            makeSub(matchEntityIds: {taskId}, deferPropagatedMatches: false),
          )
          ..wakeExecutor = (agentId, runKey, triggers, threadId) async {
            runs.add({...triggers});
            if (runs.length > 1) return null;
            notifications.notify({taskId, 'entry-1', linkNotification});
            await firstRun.future;
            return {taskId: const VectorClock({})};
          };
        if (!automatic) orchestrator.disableAutomaticUpdatesRuntime(agentId);
        orchestrator
          ..start(notifications.localUpdateStream)
          // Stale from before, so that the run is what makes it fresh.
          ..markReportStale(agentId);
        async.elapse(const Duration(seconds: 1));
        if (automatic) {
          orchestrator.requestContentWake(
            agentId: agentId,
            reason: WakeReason.transcriptionComplete.name,
            triggerTokens: {taskId, audioId},
          );
        } else {
          orchestrator.enqueueManualWake(
            agentId: agentId,
            reason: WakeReason.reanalysis.name,
            triggerTokens: {taskId, audioId},
          );
        }
        async.elapse(const Duration(seconds: 1));
        expect(runs, hasLength(1));
      }

      void finishRun(FakeAsync async) {
        firstRun.complete();
        async.elapse(const Duration(seconds: 1));
      }

      void stop(FakeAsync async) {
        orchestrator.stop();
        notifications.dispose();
        async.flushMicrotasks();
      }

      final changes = {
        'a recording': [audioAdded],
        'an image': [imageAdded],
        'an image analysis': [imageAnalysed],
        'a recording and an image together': [
          audioAdded,
          imageAdded,
          imageAnalysed,
        ],
      };

      for (final MapEntry(key: name, value: batches) in changes.entries) {
        test('$name during the run is read by a run after it', () {
          fakeAsync((async) {
            startRecordingWake(async);
            batches.forEach(notifications.notify);
            async.elapse(const Duration(seconds: 1));

            finishRun(async);

            expect(runs, hasLength(2));
            expect(runs.last, contains(taskId));
            stop(async);
          });
        });

        test('$name just after the run schedules the next one', () {
          fakeAsync((async) {
            startRecordingWake(async);
            finishRun(async);
            expect(state.isReportBehindAt(clock.now()), isFalse);

            batches.forEach(notifications.notify);
            async.elapse(const Duration(seconds: 1));

            expect(state.isReportBehindAt(clock.now()), isTrue);
            async.elapse(WakeOrchestrator.throttleWindow);
            expect(runs, hasLength(2));
            stop(async);
          });
        });

        test('$name during a run the user asked for leaves the report stale '
            'while automatic updates are off', () {
          fakeAsync((async) {
            startRecordingWake(async, automatic: false);
            batches.forEach(notifications.notify);
            async.elapse(const Duration(seconds: 1));

            finishRun(async);

            expect(runs, hasLength(1));
            expect(state.isReportStale, isTrue);
            stop(async);
          });
        });
      }

      test("a stopped timer in the same batch as the run's own write is read "
          'by a run after it', () {
        fakeAsync((async) {
          startRecordingWake(async);
          // Same 100 ms batch: the run's write announces the bare id, the
          // user only the marker.
          runZoned(
            () => notifications.notify({taskId}),
            zoneValues: {agentExecutionZoneKey: true},
          );
          notifications.notify({wakeFlushNotification(taskId)});
          async.elapse(const Duration(seconds: 1));

          finishRun(async);

          expect(runs, hasLength(2));
          stop(async);
        });
      });

      for (final automatic in [true, false]) {
        test("the run's own writes neither wake it again nor mark its report "
            'stale (automatic updates: $automatic)', () {
          fakeAsync((async) {
            startRecordingWake(async, automatic: automatic);
            finishRun(async);
            async.elapse(WakeOrchestrator.throttleWindow);

            expect(runs, hasLength(1));
            expect(state.isReportBehindAt(clock.now()), isFalse);
            stop(async);
          });
        });
      }
    });
  });
}
