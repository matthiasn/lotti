import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/features/agents/wake/wake_queue.dart';

import 'wake_queue_test_helpers.dart';

extension on WakeQueue {
  WakeJob? dequeue() => dequeueFirstWhere((_) => true);
}

void main() {
  late WakeQueue queue;

  final testDate = DateTime(2024, 3, 15, 10, 30);

  WakeJob makeJob({
    String runKey = 'run-key-1',
    String agentId = 'agent-1',
    String reason = 'subscription',
    Set<String>? triggerTokens,
    String? reasonId,
    String? workspaceKey,
    DateTime? createdAt,
    WakeInitiator? initiator,
    bool drainImmediately = false,
  }) {
    return WakeJob(
      runKey: runKey,
      agentId: agentId,
      reason: reason,
      triggerTokens: triggerTokens ?? {'tok-a'},
      reasonId: reasonId,
      workspaceKey: workspaceKey,
      createdAt: createdAt ?? testDate,
      initiator: initiator,
      drainImmediately: drainImmediately,
    );
  }

  setUp(() {
    queue = WakeQueue();
  });

  group('WakeJob', () {
    test('stores all fields correctly', () {
      final tokens = {'tok-a', 'tok-b'};
      final job = WakeJob(
        runKey: 'rk-1',
        agentId: 'agent-1',
        reason: 'timer',
        triggerTokens: tokens,
        reasonId: 'timer-1',
        createdAt: testDate,
      );

      expect(job.runKey, 'rk-1');
      expect(job.agentId, 'agent-1');
      expect(job.reason, 'timer');
      expect(job.triggerTokens, tokens);
      expect(job.reasonId, 'timer-1');
      expect(job.createdAt, testDate);
      expect(job.initiator, WakeInitiator.automation);
    });

    test('reasonId is optional and defaults to null', () {
      final job = makeJob();

      expect(job.reasonId, isNull);
    });

    test('reanalysis defaults to user and explicit initiator wins', () {
      final userJob = makeJob(reason: WakeReason.reanalysis.name);
      final forcedAutomation = makeJob(
        runKey: 'forced',
        reason: WakeReason.reanalysis.name,
        initiator: WakeInitiator.automation,
      );

      expect(userJob.initiator, WakeInitiator.user);
      expect(forcedAutomation.initiator, WakeInitiator.automation);
    });
  });

  group('WakeQueue', () {
    group('enqueue', () {
      test('adds job and returns true on first enqueue', () {
        final result = queue.enqueue(makeJob());

        expect(result, isTrue);
        expect(queue.length, 1);
        expect(queue.isEmpty, isFalse);
      });

      test('rejects duplicate run key and returns false', () {
        queue.enqueue(makeJob(runKey: 'rk-1'));
        final result = queue.enqueue(makeJob(runKey: 'rk-1'));

        expect(result, isFalse);
        expect(queue.length, 1);
      });

      test('allows different run keys', () {
        queue.enqueue(makeJob(runKey: 'rk-1'));
        final result = queue.enqueue(makeJob(runKey: 'rk-2'));

        expect(result, isTrue);
        expect(queue.length, 2);
      });
    });

    group('dequeue', () {
      test('returns null when queue is empty', () {
        expect(queue.dequeue(), isNull);
      });

      test('returns jobs in FIFO order', () {
        queue
          ..enqueue(makeJob(runKey: 'rk-1', agentId: 'first'))
          ..enqueue(makeJob(runKey: 'rk-2', agentId: 'second'))
          ..enqueue(makeJob(runKey: 'rk-3', agentId: 'third'));

        expect(queue.dequeue()!.agentId, 'first');
        expect(queue.dequeue()!.agentId, 'second');
        expect(queue.dequeue()!.agentId, 'third');
        expect(queue.dequeue(), isNull);
      });

      test('decrements length after dequeue', () {
        queue
          ..enqueue(makeJob(runKey: 'rk-1'))
          ..enqueue(makeJob(runKey: 'rk-2'));

        expect(queue.length, 2);
        queue.dequeue();
        expect(queue.length, 1);
        queue.dequeue();
        expect(queue.length, 0);
        expect(queue.isEmpty, isTrue);
      });
    });

    group('dequeueFirstWhere', () {
      test('takes the first matching job and preserves skipped FIFO order', () {
        queue
          ..enqueue(makeJob(runKey: 'rk-1', agentId: 'busy'))
          ..enqueue(makeJob(runKey: 'rk-2', agentId: 'ready'))
          ..enqueue(makeJob(runKey: 'rk-3', agentId: 'busy'));

        final ready = queue.dequeueFirstWhere(
          (job) => job.agentId == 'ready',
        );

        expect(ready?.runKey, 'rk-2');
        expect(queue.dequeue()?.runKey, 'rk-1');
        expect(queue.dequeue()?.runKey, 'rk-3');
      });

      test('returns null without changing the queue when no job matches', () {
        queue.enqueue(makeJob(runKey: 'rk-1', agentId: 'busy'));

        expect(
          queue.dequeueFirstWhere((job) => job.agentId == 'ready'),
          isNull,
        );
        expect(queue.dequeue()?.runKey, 'rk-1');
      });
    });

    group('mergeTokens', () {
      test('merges tokens into first matching job and returns true', () {
        final job = makeJob(
          runKey: 'rk-1',
          triggerTokens: {'tok-a'},
        );
        queue.enqueue(job);

        final result = queue.mergeTokens('agent-1', {'tok-b', 'tok-c'});

        expect(result, isTrue);
        final dequeued = queue.dequeue()!;
        expect(
          dequeued.triggerTokens,
          containsAll(['tok-a', 'tok-b', 'tok-c']),
        );
      });

      test('returns false when no matching agent is queued', () {
        queue.enqueue(makeJob());

        final result = queue.mergeTokens('agent-99', {'tok-x'});

        expect(result, isFalse);
      });

      test('returns false on empty queue', () {
        final result = queue.mergeTokens('agent-1', {'tok-x'});

        expect(result, isFalse);
      });

      test('merges into the first matching job only', () {
        final job1 = makeJob(
          runKey: 'rk-1',
          triggerTokens: {'tok-a'},
        );
        final job2 = makeJob(
          runKey: 'rk-2',
          triggerTokens: {'tok-b'},
        );
        queue
          ..enqueue(job1)
          ..enqueue(job2)
          ..mergeTokens('agent-1', {'tok-c'});

        final first = queue.dequeue()!;
        final second = queue.dequeue()!;
        expect(first.triggerTokens, containsAll(['tok-a', 'tok-c']));
        expect(second.triggerTokens, equals({'tok-b'}));
      });
    });

    group('isEmpty and length', () {
      test('reports empty on fresh queue', () {
        expect(queue.isEmpty, isTrue);
        expect(queue.length, 0);
      });

      test('reports non-empty after enqueue', () {
        queue.enqueue(makeJob());

        expect(queue.isEmpty, isFalse);
        expect(queue.length, 1);
      });
    });

    group('clearHistory', () {
      test('allows previously seen run key to be re-enqueued', () {
        queue
          ..enqueue(makeJob(runKey: 'rk-1'))
          ..dequeue();

        // Before clearing, re-enqueue is rejected
        expect(queue.enqueue(makeJob(runKey: 'rk-1')), isFalse);

        queue.clearHistory();

        // After clearing, re-enqueue succeeds
        expect(queue.enqueue(makeJob(runKey: 'rk-1')), isTrue);
        expect(queue.length, 1);
      });

      test('asserts when called with pending jobs', () {
        queue
          ..enqueue(makeJob(runKey: 'rk-1'))
          ..enqueue(makeJob(runKey: 'rk-2'));

        // Calling clearHistory with pending jobs is a programming error.
        expect(queue.clearHistory, throwsA(isA<AssertionError>()));
      });
    });

    group('deduplication survives dequeue', () {
      test('dequeued run key is still in seen history', () {
        queue
          ..enqueue(makeJob(runKey: 'rk-1'))
          ..dequeue();

        // The run key is still "seen" even after dequeue
        final result = queue.enqueue(makeJob(runKey: 'rk-1'));

        expect(result, isFalse);
        expect(queue.isEmpty, isTrue);
      });
    });

    group('requeue', () {
      test('adds job back without dedup check', () {
        final job = makeJob(runKey: 'rk-1');
        queue.enqueue(job);
        final dequeued = queue.dequeue()!;

        // Normal enqueue would be rejected (key already seen)
        expect(queue.enqueue(makeJob(runKey: 'rk-1')), isFalse);

        // Requeue bypasses dedup
        queue.requeue(dequeued);
        expect(queue.isEmpty, isFalse);
        expect(queue.dequeue()!.runKey, 'rk-1');
      });

      test('requeued job preserves original fields', () {
        final job = makeJob(runKey: 'rk-1', agentId: 'agent-42');
        queue
          ..enqueue(job)
          ..dequeue()
          ..requeue(job);

        final result = queue.dequeue()!;
        expect(result.runKey, 'rk-1');
        expect(result.agentId, 'agent-42');
      });
    });

    group('removeByAgentWhere', () {
      test('removes automation while preserving user and other-agent jobs', () {
        queue
          ..enqueue(
            makeJob(
              runKey: 'automatic',
              initiator: WakeInitiator.automation,
            ),
          )
          ..enqueue(
            makeJob(
              runKey: 'user',
              initiator: WakeInitiator.user,
            ),
          )
          ..enqueue(
            makeJob(
              runKey: 'other-agent',
              agentId: 'agent-2',
              initiator: WakeInitiator.automation,
            ),
          );

        final removed = queue.removeByAgentWhere(
          'agent-1',
          (job) => job.initiator == WakeInitiator.automation,
        );

        expect(removed.map((job) => job.runKey), ['automatic']);
        expect(queue.dequeue()?.runKey, 'user');
        expect(queue.dequeue()?.runKey, 'other-agent');
      });
    });

    group('removeByAgent', () {
      test('removes all jobs for the given agent', () {
        queue
          ..enqueue(makeJob(runKey: 'r1'))
          ..enqueue(makeJob(runKey: 'r2', agentId: 'agent-2'))
          ..enqueue(makeJob(runKey: 'r3'));

        final removed = queue.removeByAgent('agent-1');

        expect(removed, hasLength(2));
        expect(removed.map((j) => j.runKey), containsAll(['r1', 'r3']));
        expect(queue.length, 1);
        expect(queue.dequeue()!.agentId, 'agent-2');
      });

      test('returns empty list when no jobs match', () {
        queue.enqueue(makeJob(runKey: 'r1'));

        final removed = queue.removeByAgent('agent-99');

        expect(removed, isEmpty);
        expect(queue.length, 1);
      });

      test('returns empty list on empty queue', () {
        final removed = queue.removeByAgent('agent-1');
        expect(removed, isEmpty);
      });
    });

    group('workspace partitioning (ADR 0022)', () {
      const dayA = 'day:dayplan-2026-05-18';
      const dayB = 'day:dayplan-2026-05-19';

      test(
        'a day-B manual wake does not drop a queued day-A draft job',
        () {
          queue
            ..enqueue(
              makeJob(runKey: 'a-draft', workspaceKey: dayA),
            )
            ..enqueue(
              makeJob(runKey: 'b-capture', workspaceKey: dayB),
            );

          // Superseding a day-B wake removes only day-B jobs.
          final removed = queue.removeByAgent('agent-1', workspaceKey: dayB);

          expect(removed.map((j) => j.runKey), ['b-capture']);
          expect(queue.length, 1);
          expect(queue.dequeue()!.runKey, 'a-draft');
        },
      );

      test('a same-workspace manual wake still supersedes its own day', () {
        queue
          ..enqueue(makeJob(runKey: 'a-draft-old', workspaceKey: dayA))
          ..enqueue(makeJob(runKey: 'b-draft', workspaceKey: dayB));

        final removed = queue.removeByAgent('agent-1', workspaceKey: dayA);

        expect(removed.map((j) => j.runKey), ['a-draft-old']);
        expect(queue.dequeue()!.runKey, 'b-draft');
      });

      test('mergeTokens only merges into the matching workspace', () {
        queue
          ..enqueue(
            makeJob(
              runKey: 'a',
              workspaceKey: dayA,
              triggerTokens: {'tok-a'},
            ),
          )
          ..enqueue(
            makeJob(
              runKey: 'b',
              workspaceKey: dayB,
              triggerTokens: {'tok-b'},
            ),
          );

        final merged = queue.mergeTokens(
          'agent-1',
          {'tok-x'},
          workspaceKey: dayB,
        );

        expect(merged, isTrue);
        final first = queue.dequeue()!;
        final second = queue.dequeue()!;
        expect(first.triggerTokens, {'tok-a'});
        expect(second.triggerTokens, containsAll(['tok-b', 'tok-x']));
      });

      test('null workspace partitions only with null', () {
        queue
          ..enqueue(makeJob(runKey: 'null-job'))
          ..enqueue(makeJob(runKey: 'day-job', workspaceKey: dayA));

        // A null-workspace supersede (e.g. a task agent) never touches a
        // day-scoped planner job.
        final removed = queue.removeByAgent('agent-1');
        expect(removed.map((j) => j.runKey), ['null-job']);
        expect(queue.dequeue()!.runKey, 'day-job');
      });

      test('allWorkspaces removes every job for the agent', () {
        queue
          ..enqueue(makeJob(runKey: 'null-job'))
          ..enqueue(makeJob(runKey: 'a-job', workspaceKey: dayA))
          ..enqueue(makeJob(runKey: 'b-job', workspaceKey: dayB));

        final removed = queue.removeByAgent('agent-1', allWorkspaces: true);

        expect(removed, hasLength(3));
        expect(queue.isEmpty, isTrue);
      });

      test(
        'hasQueuedJobFor and hasDirectQueuedJobFor are workspace-scoped',
        () {
          queue.enqueue(makeJob(runKey: 'a', workspaceKey: dayA));

          expect(queue.hasQueuedJobFor('agent-1', workspaceKey: dayA), isTrue);
          expect(queue.hasQueuedJobFor('agent-1', workspaceKey: dayB), isFalse);
          expect(queue.hasQueuedJobFor('agent-1'), isFalse);
          expect(
            queue.hasDirectQueuedJobFor('agent-1', workspaceKey: dayA),
            isTrue,
          );
        },
      );
    });

    test('mergeTokens(isExternal) marks a job as holding a change of someone '
        "else's, and a later echo does not unmark it", () {
      final job = makeJob(triggerTokens: {'tok-a'});
      final queue = WakeQueue()..enqueue(job);
      expect(job.hasExternalChange, isFalse);

      queue.mergeTokens(job.agentId, {'tok-b'}, isExternal: true);
      expect(job.hasExternalChange, isTrue);

      queue.mergeTokens(job.agentId, {'tok-c'});
      expect(job.hasExternalChange, isTrue);
      expect(job.triggerTokens, {'tok-a', 'tok-b', 'tok-c'});
    });

    group('immediate-drain job policy', () {
      test('hasImmediateQueuedJobFor and hasDeferredQueuedJobFor split a '
          'mixed queue by job policy, not by agent', () {
        queue
          ..enqueue(makeJob(runKey: 'a', drainImmediately: true))
          ..enqueue(makeJob(runKey: 'b'));

        expect(queue.hasImmediateQueuedJobFor('agent-1'), isTrue);
        expect(queue.hasDeferredQueuedJobFor('agent-1'), isTrue);

        // Workspace scoping matches the other predicates.
        expect(
          queue.hasImmediateQueuedJobFor('agent-1', workspaceKey: 'day:x'),
          isFalse,
        );
      });

      test('an immediate-only queue reports no deferred job — the post-run '
          'path must not arm a countdown for it', () {
        queue.enqueue(makeJob(runKey: 'a', drainImmediately: true));

        expect(queue.hasImmediateQueuedJobFor('agent-1'), isTrue);
        expect(queue.hasDeferredQueuedJobFor('agent-1'), isFalse);
      });

      test('mergeTokens(markImmediate) upgrades a deferred job monotonically '
          '— a later deferred merge cannot downgrade it', () {
        queue.enqueue(makeJob(runKey: 'a'));
        expect(queue.hasImmediateQueuedJobFor('agent-1'), isFalse);

        expect(
          queue.mergeTokens('agent-1', {'tok-b'}, markImmediate: true),
          isTrue,
        );
        expect(queue.hasImmediateQueuedJobFor('agent-1'), isTrue);

        expect(queue.mergeTokens('agent-1', {'tok-c'}), isTrue);
        expect(
          queue.hasImmediateQueuedJobFor('agent-1'),
          isTrue,
          reason: 'the upgrade is monotonic, like hasDirectMatch',
        );
      });
    });

    glados.Glados(
      glados.any.wakeQueueScenario,
      glados.ExploreConfig(numRuns: 160),
    ).test('matches generated operation sequence semantics', (scenario) {
      final generatedQueue = WakeQueue();
      final model = GeneratedWakeQueueModel();
      WakeJob? lastDequeued;

      for (final (index, operation) in scenario.operations.indexed) {
        switch (operation.kind) {
          case GeneratedWakeQueueOperationKind.enqueue:
            final expectedAccepted = model.seenRunKeys.add(operation.runKey);
            if (expectedAccepted) {
              model.queue.add(
                GeneratedWakeQueueModelJob(
                  runKey: operation.runKey,
                  agentId: operation.agentId,
                  triggerTokens: {operation.token},
                  workspaceKey: operation.workspaceKey,
                ),
              );
            }

            final accepted = generatedQueue.enqueue(
              WakeJob(
                runKey: operation.runKey,
                agentId: operation.agentId,
                reason: 'subscription',
                triggerTokens: {operation.token},
                workspaceKey: operation.workspaceKey,
                createdAt: generatedWakeQueueBase.add(
                  Duration(seconds: index),
                ),
              ),
            );

            expect(accepted, expectedAccepted, reason: '$scenario');

          case GeneratedWakeQueueOperationKind.dequeue:
            final expected = model.queue.isEmpty
                ? null
                : model.queue.removeAt(0);
            model.lastDequeued = expected;

            final actual = generatedQueue.dequeue();
            lastDequeued = actual;

            expect(actual?.runKey, expected?.runKey, reason: '$scenario');
            expect(actual?.agentId, expected?.agentId, reason: '$scenario');
            expect(
              actual?.triggerTokens,
              expected?.triggerTokens,
              reason: '$scenario',
            );

          case GeneratedWakeQueueOperationKind.mergeTokens:
            // Merge partitions by (agentId, workspaceKey): only a job in the
            // same workspace coalesces.
            final expected = model.queue
                .where(
                  (job) =>
                      job.agentId == operation.agentId &&
                      job.workspaceKey == operation.workspaceKey,
                )
                .firstOrNull;
            expected?.triggerTokens.add(operation.token);

            final merged = generatedQueue.mergeTokens(
              operation.agentId,
              {operation.token},
              workspaceKey: operation.workspaceKey,
            );

            expect(merged, expected != null, reason: '$scenario');

          case GeneratedWakeQueueOperationKind.removeByAgent:
            // Remove partitions by (agentId, workspaceKey): a day-A wake must
            // not drop another day's queued work under one identity.
            final removed = <GeneratedWakeQueueModelJob>[];
            model.queue.removeWhere((job) {
              if (job.agentId == operation.agentId &&
                  job.workspaceKey == operation.workspaceKey) {
                removed.add(job);
                return true;
              }
              return false;
            });

            final actual = generatedQueue.removeByAgent(
              operation.agentId,
              workspaceKey: operation.workspaceKey,
            );

            expect(
              actual.map((job) => job.runKey).toList(),
              removed.map((job) => job.runKey).toList(),
              reason: '$scenario',
            );

          case GeneratedWakeQueueOperationKind.requeueLastDequeued:
            final expected = model.lastDequeued;
            if (expected != null && lastDequeued != null) {
              model.queue.add(expected);
              generatedQueue.requeue(lastDequeued);
            }

          case GeneratedWakeQueueOperationKind.clearHistoryWhenEmpty:
            if (model.queue.isEmpty) {
              model.seenRunKeys.clear();
              generatedQueue.clearHistory();
            }
        }

        expect(generatedQueue.length, model.queue.length, reason: '$scenario');
        expect(
          generatedQueue.isEmpty,
          model.queue.isEmpty,
          reason: '$scenario',
        );
      }

      final drained = <WakeJob>[];
      WakeJob? next;
      while ((next = generatedQueue.dequeue()) != null) {
        drained.add(next!);
      }

      expect(
        drained.map((job) => job.runKey).toList(),
        model.queue.map((job) => job.runKey).toList(),
        reason: '$scenario',
      );
      expect(
        drained.map((job) => job.agentId).toList(),
        model.queue.map((job) => job.agentId).toList(),
        reason: '$scenario',
      );
      expect(
        drained.map((job) => job.triggerTokens).toList(),
        model.queue.map((job) => job.triggerTokens).toList(),
        reason: '$scenario',
      );
    }, tags: 'glados');
  });
}
