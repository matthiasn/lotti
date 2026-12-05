import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/day_agent_trigger_tokens.dart';
import 'package:lotti/database/day_processing_db.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart';
import 'package:lotti/features/agents/workflow/wake_result.dart';
import 'package:lotti/features/ai/repository/inference_http_exception.dart';
import 'package:lotti/features/daily_os_next/agents/workflow/day_agent_workflow_models.dart';
import 'package:lotti/features/daily_os_next/services/day_agent_job_executor.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_job.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_outbox_processor.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_outbox_repository.dart';

import 'day_processing_test_db.dart';

part 'day_agent_job_executor_model_conformance.dart';

void main() {
  _registerModelConformance();

  final requestedAt = DateTime.utc(2026, 7, 22, 8);
  const dayId = 'dayplan-2026-07-22';
  const agentId = 'day_agent:dayplan-2026-07-22';

  DayProcessingJob draftJob({
    DateTime? requested,
    List<String> runKeys = const [],
  }) => DayProcessingJob(
    id: 'draft_$dayId',
    status: DayProcessingJobStatus.queued,
    dayId: dayId,
    payload: const DraftPlanPayload(),
    createdAt: requested ?? requestedAt,
    updatedAt: requested ?? requestedAt,
    requestedAt: requested ?? requestedAt,
    nextAttemptAt: requested ?? requestedAt,
    attempts: 0,
    generation: 0,
    runKeys: runKeys,
  );

  DayProcessingJob parseJob() => DayProcessingJob(
    id: 'parse_cap-1',
    status: DayProcessingJobStatus.queued,
    dayId: dayId,
    payload: const ParseCapturePayload(captureId: 'cap-1'),
    createdAt: requestedAt,
    updatedAt: requestedAt,
    requestedAt: requestedAt,
    nextAttemptAt: requestedAt,
    attempts: 0,
    generation: 0,
  );

  DayProcessingJob transcribeJob() => DayProcessingJob(
    id: 'transcribe_rec-1',
    status: DayProcessingJobStatus.queued,
    dayId: dayId,
    payload: const TranscribeAudioPayload(
      activityEntryId: 'entry-1',
      recordingSessionId: 'rec-1',
      audioId: 'audio-1',
      audioPath: '/tmp/rec-1.m4a',
    ),
    createdAt: requestedAt,
    updatedAt: requestedAt,
    requestedAt: requestedAt,
    nextAttemptAt: requestedAt,
    attempts: 0,
    generation: 0,
  );

  DayProcessingJob refineJob() => DayProcessingJob(
    id: 'refine_${dayId}_abc',
    status: DayProcessingJobStatus.queued,
    dayId: dayId,
    payload: const RefinePlanPayload(transcriptCaptureId: 'cap-refine'),
    createdAt: requestedAt,
    updatedAt: requestedAt,
    requestedAt: requestedAt,
    nextAttemptAt: requestedAt,
    attempts: 0,
    generation: 0,
  );

  DayAgentJobExecutor buildExecutor({
    Future<String> Function(String dayId)? resolveAgentId,
    String Function(DayAgentJobWakeRequest request)? enqueueWake,
    Stream<WakeRunCompletion>? runCompletions,
    Future<({DateTime updatedAt, String? runKey})?> Function(
      String agentId,
      String dayId,
    )?
    draftPlanUpdatedAt,
    Future<String?> Function(String agentId, String dayId, DateTime since)?
    pendingDiffCreatedSince,
    Future<String?> Function(String agentId, String dayId, Set<String> runKeys)?
    pendingDiffForRuns,
    Future<void> Function(String jobId, String runKey)? recordRunKey,
    Future<bool> Function(String captureId)? hasCompletedCaptureParse,
    Future<bool> Function(String dayId)? hasPendingDraftWork,
    String? Function(DayProcessingJob job)? liveWakeRunKey,
    Duration wakeTimeout = const Duration(seconds: 1),
    int maxAttempts = 5,
    DayAgentJobExecutions? executions,
  }) => DayAgentJobExecutor(
    executions: executions,
    resolveAgentId: resolveAgentId ?? (_) async => agentId,
    enqueueWake: enqueueWake ?? (request) => 'run-key-1',
    runCompletions: runCompletions ?? const Stream.empty(),
    draftPlanUpdatedAt: draftPlanUpdatedAt ?? (_, _) async => null,
    pendingDiffCreatedSince: pendingDiffCreatedSince ?? (_, _, _) async => null,
    pendingDiffForRuns: pendingDiffForRuns ?? (_, _, _) async => null,
    recordRunKey: recordRunKey ?? (_, _) async {},
    hasCompletedCaptureParse: hasCompletedCaptureParse ?? (_) async => false,
    hasPendingDraftWork: hasPendingDraftWork ?? (_) async => false,
    liveWakeRunKey: liveWakeRunKey ?? (_) => null,
    wakeTimeout: wakeTimeout,
    maxAttempts: maxAttempts,
  );

  test('a thrown attempt is evicted so its request can retry', () async {
    var parsed = false;
    var enqueued = 0;
    final executor = buildExecutor(
      hasCompletedCaptureParse: (_) async => parsed,
      enqueueWake: (_) {
        enqueued++;
        return 'run-1';
      },
      recordRunKey: (_, _) async => throw StateError('storage unavailable'),
    );
    await expectLater(executor.execute(parseJob()), throwsStateError);
    parsed = true;
    expect(await executor.execute(parseJob()), isA<DayAgentJobSucceeded>());
    expect(enqueued, 1, reason: 'the retry finds the completed artifact');
  });

  test('a new request timestamp is independent of an older attempt', () async {
    final executions = DayAgentJobExecutions();
    final first = Completer<DayAgentJobOutcome>();
    final job = parseJob();
    final oldRequest = executions.run(job, () => first.future);
    final newRequest = executions.run(
      job.copyWith(requestedAt: requestedAt.add(const Duration(minutes: 1))),
      () async => const DayAgentJobSucceeded(resultEntityId: 'new-result'),
    );
    expect(
      (await newRequest as DayAgentJobSucceeded).resultEntityId,
      'new-result',
      reason: 'a new request must not wait for or adopt the old result',
    );
    first.complete(const DayAgentJobSucceeded(resultEntityId: 'old-result'));
    expect(
      (await oldRequest as DayAgentJobSucceeded).resultEntityId,
      'old-result',
    );
  });

  group('artifact pre-check (idempotency)', () {
    test(
      'parseCapture short-circuits when a completed parse already exists',
      () async {
        var wakeEnqueued = false;
        final executor = buildExecutor(
          hasCompletedCaptureParse: (captureId) async => captureId == 'cap-1',
          enqueueWake: (request) {
            wakeEnqueued = true;
            return 'run-key';
          },
        );

        final outcome = await executor.execute(parseJob());

        expect(outcome, isA<DayAgentJobSucceeded>());
        expect(wakeEnqueued, isFalse);
      },
    );

    test(
      'draftPlan short-circuits when the plan was already updated at/after '
      'requestedAt',
      () async {
        var wakeEnqueued = false;
        final executor = buildExecutor(
          draftPlanUpdatedAt: (agentId, dayId) async => (
            updatedAt: requestedAt.add(const Duration(seconds: 1)),
            runKey: null,
          ),
          enqueueWake: (request) {
            wakeEnqueued = true;
            return 'run-key';
          },
        );

        final outcome = await executor.execute(draftJob());

        expect(outcome, isA<DayAgentJobSucceeded>());
        expect(wakeEnqueued, isFalse);
      },
    );

    test(
      'draftPlan does NOT short-circuit on a stale plan (updated before '
      'requestedAt)',
      () async {
        var wakeEnqueued = false;
        final completions = StreamController<WakeRunCompletion>.broadcast();
        addTearDown(completions.close);
        final executor = buildExecutor(
          draftPlanUpdatedAt: (agentId, dayId) async => (
            updatedAt: requestedAt.subtract(const Duration(minutes: 1)),
            runKey: null,
          ),
          enqueueWake: (request) {
            wakeEnqueued = true;
            return 'run-key';
          },
          runCompletions: completions.stream,
        );

        unawaited(
          Future<void>.delayed(Duration.zero, () {
            completions.add(
              const WakeRunCompletion(
                runKey: 'run-key',
                status: WakeRunStatus.completed,
              ),
            );
          }),
        );
        await executor.execute(draftJob());

        expect(wakeEnqueued, isTrue);
      },
    );

    test(
      'refinePlan short-circuits when a pending diff matches one of the '
      "job's recorded wake run keys",
      () async {
        Set<String>? consultedRunKeys;
        final executor = buildExecutor(
          draftPlanUpdatedAt: (agentId, dayId) async =>
              (updatedAt: requestedAt, runKey: null),
          pendingDiffForRuns: (agentId, dayId, runKeys) async {
            consultedRunKeys = runKeys;
            return runKeys.contains('recorded-key') ? 'diff-1' : null;
          },
        );
        final job = refineJob().copyWith(runKeys: const ['recorded-key']);

        final outcome = await executor.execute(job);

        expect(outcome, isA<DayAgentJobSucceeded>());
        expect((outcome as DayAgentJobSucceeded).resultEntityId, 'diff-1');
        expect(consultedRunKeys, {'recorded-key'});
      },
    );

    test(
      "a never-attempted refine job ignores a sibling refine's diff in its "
      'time window and runs its own wake (provenance regression)',
      () async {
        var wakeEnqueued = false;
        var timeWindowConsulted = false;
        final completions = StreamController<WakeRunCompletion>.broadcast();
        addTearDown(completions.close);
        final executor = buildExecutor(
          draftPlanUpdatedAt: (agentId, dayId) async =>
              (updatedAt: requestedAt, runKey: null),
          // A sibling refine's diff sits in the window — the old time-based
          // check would have returned it and dropped this job's transcript.
          pendingDiffCreatedSince: (agentId, dayId, since) async {
            timeWindowConsulted = true;
            return 'diff-of-sibling';
          },
          pendingDiffForRuns: (agentId, dayId, runKeys) async => null,
          enqueueWake: (request) {
            wakeEnqueued = true;
            return 'run-key';
          },
          runCompletions: completions.stream,
          wakeTimeout: const Duration(milliseconds: 10),
        );

        final outcome = await executor.execute(refineJob());

        expect(timeWindowConsulted, isFalse);
        expect(wakeEnqueued, isTrue);
        // No completion arrives in this test; the point is the wake ran
        // instead of the sibling's diff satisfying the job.
        expect(outcome, isA<DayAgentJobFailed>());
      },
    );

    test(
      'a legacy attempted refine job (no recorded run keys) still falls '
      'back to the time-window check',
      () async {
        final executor = buildExecutor(
          draftPlanUpdatedAt: (agentId, dayId) async =>
              (updatedAt: requestedAt, runKey: null),
          pendingDiffCreatedSince: (agentId, dayId, since) async => 'diff-1',
        );
        final job = refineJob().copyWith(attempts: 1);

        final outcome = await executor.execute(job);

        expect(outcome, isA<DayAgentJobSucceeded>());
        expect((outcome as DayAgentJobSucceeded).resultEntityId, 'diff-1');
      },
    );

    test(
      'refinePlan records the enqueued wake run key and matches the diff '
      'it produced on completion',
      () async {
        final recorded = <(String, String)>[];
        final completions = StreamController<WakeRunCompletion>.broadcast();
        addTearDown(completions.close);
        final executor = buildExecutor(
          draftPlanUpdatedAt: (agentId, dayId) async =>
              (updatedAt: requestedAt, runKey: null),
          recordRunKey: (jobId, runKey) async => recorded.add((jobId, runKey)),
          pendingDiffForRuns: (agentId, dayId, runKeys) async =>
              runKeys.contains('run-key-1') ? 'diff-from-this-wake' : null,
          runCompletions: completions.stream,
        );
        unawaited(
          Future<void>.delayed(Duration.zero, () {
            completions.add(
              const WakeRunCompletion(
                runKey: 'run-key-1',
                status: WakeRunStatus.completed,
              ),
            );
          }),
        );

        final outcome = await executor.execute(refineJob());

        expect(recorded, [('refine_${dayId}_abc', 'run-key-1')]);
        expect(outcome, isA<DayAgentJobSucceeded>());
        expect(
          (outcome as DayAgentJobSucceeded).resultEntityId,
          'diff-from-this-wake',
        );
      },
    );
  });

  test(
    'refinePlan defers while a pending draft job can still produce a plan',
    () async {
      final executor = buildExecutor(
        draftPlanUpdatedAt: (agentId, dayId) async => null,
        hasPendingDraftWork: (jobDayId) async => jobDayId == dayId,
      );

      final outcome = await executor.execute(refineJob());

      expect(outcome, isA<DayAgentJobFailed>());
      final failed = outcome as DayAgentJobFailed;
      expect(failed.failureClass, DayProcessingFailureClass.local);
      expect(failed.retryAfter, isNotNull);
    },
  );

  test('refinePlan fails deterministically when no plan exists and no draft '
      'job is pending — a local defer would loop forever', () async {
    final executor = buildExecutor(
      draftPlanUpdatedAt: (agentId, dayId) async => null,
    );

    final outcome = await executor.execute(refineJob());

    expect(outcome, isA<DayAgentJobFailed>());
    final failed = outcome as DayAgentJobFailed;
    expect(failed.failureClass, DayProcessingFailureClass.deterministic);
    expect(failed.retryAfter, isNull);
  });

  test('resolveAgentId throwing maps to setupRequired', () async {
    final executor = buildExecutor(
      resolveAgentId: (_) async => throw StateError('no template'),
    );

    final outcome = await executor.execute(parseJob());

    expect(outcome, isA<DayAgentJobFailed>());
    expect(
      (outcome as DayAgentJobFailed).failureClass,
      DayProcessingFailureClass.setupRequired,
    );
  });

  test(
    'resolveAgentId throwing a transient (non-setup) error is routed '
    'through the same classifier as a wake failure, not a blanket '
    'setupRequired',
    () async {
      final executor = buildExecutor(
        resolveAgentId: (_) async =>
            throw StateError('day agent lookup timed out'),
      );

      final outcome = await executor.execute(parseJob());

      expect(outcome, isA<DayAgentJobFailed>());
      expect(
        (outcome as DayAgentJobFailed).failureClass,
        isNot(DayProcessingFailureClass.setupRequired),
      );
    },
  );

  test(
    'enqueueWake receives the resolved agent id and the job',
    () async {
      DayAgentJobWakeRequest? captured;
      final completions = StreamController<WakeRunCompletion>.broadcast();
      addTearDown(completions.close);
      final executor = buildExecutor(
        resolveAgentId: (dayId) async => 'resolved-$dayId',
        enqueueWake: (request) {
          captured = request;
          return 'run-key';
        },
        runCompletions: completions.stream,
        hasCompletedCaptureParse: (_) async => false,
      );
      unawaited(
        Future<void>.delayed(Duration.zero, () {
          completions.add(
            const WakeRunCompletion(
              runKey: 'run-key',
              status: WakeRunStatus.completed,
            ),
          );
        }),
      );

      await executor.execute(parseJob());

      expect(captured!.agentId, 'resolved-$dayId');
      expect(captured!.dayId, dayId);
      expect(captured!.job.id, 'parse_cap-1');
    },
  );

  test(
    'a wake that times out is classified as a timeout failure',
    () async {
      // A never-closed, never-emitting stream — unlike Stream.empty(), this
      // exercises the timeout path rather than firstWhere's immediate
      // "no element" completion.
      final neverCompletes = StreamController<WakeRunCompletion>.broadcast();
      addTearDown(neverCompletes.close);
      final executor = buildExecutor(
        runCompletions: neverCompletes.stream,
        wakeTimeout: const Duration(milliseconds: 10),
      );

      final outcome = await executor.execute(parseJob());

      expect(outcome, isA<DayAgentJobFailed>());
      expect(
        (outcome as DayAgentJobFailed).failureClass,
        DayProcessingFailureClass.timeout,
      );
    },
  );

  test(
    'a completed wake without the expected artifact counts the spent '
    'inference as an attempt (providerBusy, not local)',
    () async {
      final completions = StreamController<WakeRunCompletion>.broadcast();
      addTearDown(completions.close);
      final executor = buildExecutor(
        runCompletions: completions.stream,
        hasCompletedCaptureParse: (_) async => false,
      );
      unawaited(
        Future<void>.delayed(Duration.zero, () {
          completions.add(
            const WakeRunCompletion(
              runKey: 'run-key-1',
              status: WakeRunStatus.completed,
            ),
          );
        }),
      );

      final outcome = await executor.execute(parseJob());

      expect(outcome, isA<DayAgentJobFailed>());
      expect(
        (outcome as DayAgentJobFailed).failureClass,
        DayProcessingFailureClass.providerBusy,
      );
    },
  );

  test(
    'a completed wake without the expected artifact is downgraded to '
    'deterministic at maxAttempts instead of re-inferring forever',
    () async {
      final completions = StreamController<WakeRunCompletion>.broadcast();
      addTearDown(completions.close);
      final executor = buildExecutor(
        runCompletions: completions.stream,
        hasCompletedCaptureParse: (_) async => false,
        maxAttempts: 3,
      );
      unawaited(
        Future<void>.delayed(Duration.zero, () {
          completions.add(
            const WakeRunCompletion(
              runKey: 'run-key-1',
              status: WakeRunStatus.completed,
            ),
          );
        }),
      );
      final job = parseJob().copyWith(attempts: 2);

      final outcome = await executor.execute(job);

      expect(outcome, isA<DayAgentJobFailed>());
      final failed = outcome as DayAgentJobFailed;
      expect(failed.failureClass, DayProcessingFailureClass.deterministic);
      expect(failed.error, contains('Gave up after 3 attempts'));
    },
  );

  test(
    'a transcribeAudio-shaped job (never actually claimed by this executor '
    'in production) never short-circuits the artifact pre-check',
    () async {
      final completions = StreamController<WakeRunCompletion>.broadcast();
      addTearDown(completions.close);
      final executor = buildExecutor(runCompletions: completions.stream);
      unawaited(
        Future<void>.delayed(Duration.zero, () {
          completions.add(
            const WakeRunCompletion(
              runKey: 'run-key-1',
              status: WakeRunStatus.completed,
            ),
          );
        }),
      );

      final outcome = await executor.execute(transcribeJob());

      expect(outcome, isA<DayAgentJobFailed>());
      expect(
        (outcome as DayAgentJobFailed).failureClass,
        DayProcessingFailureClass.providerBusy,
      );
    },
  );

  group('failure classification', () {
    test(
      'MissingDraftDayPlanException-shaped errors classify as providerBusy',
      () async {
        final completions = StreamController<WakeRunCompletion>.broadcast();
        addTearDown(completions.close);
        final executor = buildExecutor(runCompletions: completions.stream);
        unawaited(
          Future<void>.delayed(Duration.zero, () {
            completions.add(
              WakeRunCompletion(
                runKey: 'run-key-1',
                status: WakeRunStatus.failed,
                error: MissingDraftDayPlanException(),
              ),
            );
          }),
        );

        final outcome = await executor.execute(draftJob());

        expect(outcome, isA<DayAgentJobFailed>());
        expect(
          (outcome as DayAgentJobFailed).failureClass,
          DayProcessingFailureClass.providerBusy,
        );
      },
    );

    test(
      'a retryable failure that hits maxAttempts is downgraded to '
      'deterministic instead of retrying forever',
      () async {
        final completions = StreamController<WakeRunCompletion>.broadcast();
        addTearDown(completions.close);
        final executor = buildExecutor(
          runCompletions: completions.stream,
          maxAttempts: 3,
        );
        unawaited(
          Future<void>.delayed(Duration.zero, () {
            completions.add(
              WakeRunCompletion(
                runKey: 'run-key-1',
                status: WakeRunStatus.failed,
                error: TimeoutException('slow'),
              ),
            );
          }),
        );
        final job = draftJob().copyWith(attempts: 2);

        final outcome = await executor.execute(job);

        expect(outcome, isA<DayAgentJobFailed>());
        expect(
          (outcome as DayAgentJobFailed).failureClass,
          DayProcessingFailureClass.deterministic,
        );
      },
    );
  });

  group('classifyDayAgentJobFailure', () {
    test('classifies representative error shapes', () {
      expect(
        classifyDayAgentJobFailure(const SocketException('offline')),
        DayProcessingFailureClass.network,
      );
      expect(
        classifyDayAgentJobFailure(TimeoutException('slow')),
        DayProcessingFailureClass.timeout,
      );
      expect(
        classifyDayAgentJobFailure(StateError('ambiguous day')),
        DayProcessingFailureClass.deterministic,
      );
      expect(
        classifyDayAgentJobFailure(StateError('template not configured')),
        DayProcessingFailureClass.setupRequired,
      );
      expect(
        classifyDayAgentJobFailure(null),
        DayProcessingFailureClass.local,
      );
    });

    // Regression: a refused key or an empty account read as a timeout and
    // was retried, though only the user can fix either.
    test('a failure only the user can fix needs setup, whether the provider '
        'exception was rethrown or carried as the wake cause', () {
      expect(
        classifyDayAgentJobFailure(
          const WakeFailedException(
            kind: 'day',
            reason: 'Day agent workflow failed (InferenceHttpException)',
            cause: InferenceHttpException(
              'Insufficient credits',
              provider: 'OpenRouter',
              statusCode: 402,
            ),
          ),
        ),
        DayProcessingFailureClass.setupRequired,
      );
      expect(
        classifyDayAgentJobFailure(Exception('HTTP 401 Unauthorized')),
        DayProcessingFailureClass.setupRequired,
      );
    });

    test('classifies output-ceiling failures as retryable provider work', () {
      const error = DayAgentOutputLimitExceededException(
        wakeKind: DayAgentWakeKind.draft,
        maxCompletionTokens: 8192,
      );

      expect(
        classifyDayAgentJobFailure(error),
        DayProcessingFailureClass.providerBusy,
      );
      expect(
        classifyDayAgentJobFailure(StateError(error.toString())),
        DayProcessingFailureClass.providerBusy,
        reason:
            'Wake completion errors cross a serialization boundary in the '
            'durable outbox and can arrive wrapped as text.',
      );
    });
  });

  group('draft artifact provenance', () {
    test("a concurrent wake's plan does not satisfy this job", () async {
      // The defect a bare time window cannot see: another wake wrote the
      // day's plan inside this job's window, so `updatedAt >= requestedAt`
      // holds, but that plan does not carry this job's instruction.
      var wakeEnqueued = false;
      final completions = StreamController<WakeRunCompletion>.broadcast();
      addTearDown(completions.close);
      final executor = buildExecutor(
        draftPlanUpdatedAt: (agentId, dayId) async => (
          updatedAt: requestedAt.add(const Duration(seconds: 1)),
          runKey: 'someone-elses-run',
        ),
        runCompletions: completions.stream,
        enqueueWake: (request) {
          wakeEnqueued = true;
          return 'run-key';
        },
      );

      final future = executor.execute(draftJob(runKeys: const ['my-run']));
      await pumpEventQueue();
      completions.add(
        const WakeRunCompletion(
          runKey: 'run-key',
          status: WakeRunStatus.completed,
        ),
      );
      await future;

      expect(
        wakeEnqueued,
        isTrue,
        reason: "a sibling's plan must not satisfy this job",
      );
    });

    test('a plan written by this job satisfies it without a wake', () async {
      var wakeEnqueued = false;
      final executor = buildExecutor(
        // Deliberately *older* than requestedAt: provenance decides, so a
        // timestamp that would fail the window check is irrelevant.
        draftPlanUpdatedAt: (agentId, dayId) async => (
          updatedAt: requestedAt.subtract(const Duration(minutes: 5)),
          runKey: 'my-run',
        ),
        enqueueWake: (request) {
          wakeEnqueued = true;
          return 'run-key';
        },
      );

      final outcome = await executor.execute(
        draftJob(runKeys: const ['my-run']),
      );

      expect(outcome, isA<DayAgentJobSucceeded>());
      expect(wakeEnqueued, isFalse, reason: 'no inference should be spent');
    });

    test('falls back to the window when the plan predates the field', () async {
      var wakeEnqueued = false;
      final executor = buildExecutor(
        draftPlanUpdatedAt: (agentId, dayId) async => (
          updatedAt: requestedAt.add(const Duration(seconds: 1)),
          runKey: null,
        ),
        enqueueWake: (request) {
          wakeEnqueued = true;
          return 'run-key';
        },
      );

      final outcome = await executor.execute(
        draftJob(runKeys: const ['my-run']),
      );

      expect(outcome, isA<DayAgentJobSucceeded>());
      expect(wakeEnqueued, isFalse);
    });
  });

  // DayProcessingJob.tla: the claim's lease and the wait are both three
  // minutes and the lease is never renewed, while a wake can wait behind its
  // agent's single flight far longer. Every attempt that re-claimed the job
  // then enqueued a second inference for the same request.
  group('a wake of the same request that is still live', () {
    WakeRunCompletion completed(String runKey) =>
        WakeRunCompletion(runKey: runKey, status: WakeRunStatus.completed);

    test('is awaited instead of enqueueing a second inference', () {
      // The trace: attempt 1 claims, enqueues run-1, records it and waits;
      // its lease lapses; attempt 2 claims the row and checks.
      fakeAsync((async) {
        final completions = StreamController<WakeRunCompletion>.broadcast();
        final enqueued = <String>[];
        final checkedRuns = <Set<String>>[];
        final executor = buildExecutor(
          runCompletions: completions.stream,
          draftPlanUpdatedAt: (agentId, dayId) async =>
              (updatedAt: requestedAt, runKey: null),
          liveWakeRunKey: (job) => 'run-1',
          enqueueWake: (request) {
            enqueued.add(request.job.id);
            return 'run-2';
          },
          pendingDiffForRuns: (agentId, dayId, runKeys) async {
            checkedRuns.add(runKeys);
            return checkedRuns.length > 1 && runKeys.contains('run-1')
                ? 'diff-of-run-1'
                : null;
          },
        );

        DayAgentJobOutcome? outcome;
        unawaited(
          executor
              .execute(refineJob().copyWith(runKeys: const ['run-1']))
              .then((value) => outcome = value),
        );
        async.flushMicrotasks();
        expect(outcome, isNull, reason: 'still awaiting run-1');
        completions.add(completed('run-1'));
        async.flushMicrotasks();

        expect(enqueued, isEmpty);
        expect(outcome, isA<DayAgentJobSucceeded>());
        expect(
          (outcome! as DayAgentJobSucceeded).resultEntityId,
          'diff-of-run-1',
        );
        unawaited(completions.close());
      });
    });

    for (final rebuilt in [false, true]) {
      test(
        'overlapping attempts share a wake even if one finishes during reads (rebuilt=$rebuilt)',
        () {
          fakeAsync((async) {
            final completions = StreamController<WakeRunCompletion>.broadcast();
            final firstLookup = Completer<String>();
            var lookups = 0;
            var enqueued = 0;
            var parsed = false;
            final executions = DayAgentJobExecutions();
            DayAgentJobExecutor makeExecutor() => buildExecutor(
              executions: executions,
              runCompletions: completions.stream,
              resolveAgentId: (_) {
                if (++lookups == 1) return firstLookup.future;
                return Future.syncValue(agentId);
              },
              hasCompletedCaptureParse: (_) async => parsed,
              enqueueWake: (_) {
                final key = 'run-${++enqueued}';
                parsed = true;
                completions.add(completed(key));
                return key;
              },
            );
            final executor = makeExecutor();
            final outcomes = <DayAgentJobOutcome>[];
            unawaited(executor.execute(parseJob()).then(outcomes.add));
            async.flushMicrotasks();
            // A retry/reclaim arrives while the first attempt has passed its
            // artifact check but is still looking up the agent.
            final retryExecutor = rebuilt ? makeExecutor() : executor;
            unawaited(retryExecutor.execute(parseJob()).then(outcomes.add));
            async.flushMicrotasks();
            firstLookup.complete(agentId);
            async.flushMicrotasks();

            expect(outcomes, hasLength(2));
            expect(outcomes, everyElement(isA<DayAgentJobSucceeded>()));
            expect(
              enqueued,
              1,
              reason: 'one request must spend only one inference',
            );
            unawaited(completions.close());
          });
        },
      );
    }

    test('enqueued by another attempt during the reads is awaited too', () {
      // A retry tap revoked this attempt's claim after its live-wake check,
      // and the new claim's attempt enqueued run-1 while this one awaited
      // the artifact read and the agent lookup.
      fakeAsync((async) {
        final completions = StreamController<WakeRunCompletion>.broadcast();
        String? live;
        final enqueued = <String>[];
        final executor = buildExecutor(
          runCompletions: completions.stream,
          liveWakeRunKey: (job) => live,
          resolveAgentId: (dayId) async {
            live = 'run-1';
            return agentId;
          },
          enqueueWake: (request) {
            enqueued.add(request.job.id);
            return 'run-2';
          },
          hasCompletedCaptureParse: (_) async => false,
        );

        DayAgentJobOutcome? outcome;
        unawaited(
          executor.execute(parseJob()).then((value) => outcome = value),
        );
        async.flushMicrotasks();
        expect(enqueued, isEmpty);
        expect(outcome, isNull, reason: 'awaiting run-1');
        completions.add(completed('run-1'));
        async.flushMicrotasks();
        expect(outcome, isA<DayAgentJobFailed>());
        unawaited(completions.close());
      });
    });

    test('whose artifact already landed satisfies the job at once', () {
      fakeAsync((async) {
        final executor = buildExecutor(
          liveWakeRunKey: (job) => 'run-1',
          pendingDiffForRuns: (agentId, dayId, runKeys) async =>
              runKeys.contains('run-1') ? 'diff-of-run-1' : null,
        );

        DayAgentJobOutcome? outcome;
        unawaited(
          executor.execute(refineJob()).then((value) => outcome = value),
        );
        async.flushMicrotasks();

        expect(outcome, isA<DayAgentJobSucceeded>());
      });
    });

    test('defers a timed-out wait without counting an attempt', () {
      fakeAsync((async) {
        final completions = StreamController<WakeRunCompletion>.broadcast();
        String? live;
        final executor = buildExecutor(
          runCompletions: completions.stream,
          liveWakeRunKey: (job) => live,
          enqueueWake: (request) => live = 'run-1',
          wakeTimeout: const Duration(minutes: 3),
        );

        DayAgentJobOutcome? outcome;
        unawaited(
          executor.execute(parseJob()).then((value) => outcome = value),
        );
        async
          ..flushMicrotasks()
          ..elapse(const Duration(minutes: 3));

        final failed = outcome! as DayAgentJobFailed;
        expect(failed.failureClass, DayProcessingFailureClass.local);
        expect(failed.error, 'Wake still running');
        unawaited(completions.close());
      });
    });

    test('once settled, a timed-out wait counts toward maxAttempts', () {
      fakeAsync((async) {
        final completions = StreamController<WakeRunCompletion>.broadcast();
        final executor = buildExecutor(
          runCompletions: completions.stream,
          wakeTimeout: const Duration(minutes: 3),
        );

        DayAgentJobOutcome? outcome;
        unawaited(
          executor
              .execute(parseJob().copyWith(attempts: 4))
              .then((value) => outcome = value),
        );
        async
          ..flushMicrotasks()
          ..elapse(const Duration(minutes: 3));

        final failed = outcome! as DayAgentJobFailed;
        expect(failed.failureClass, DayProcessingFailureClass.deterministic);
        expect(failed.error, contains('Gave up after 5 attempts'));
        unawaited(completions.close());
      });
    });
  });
}

class MissingDraftDayPlanException implements Exception {
  @override
  String toString() => 'MissingDraftDayPlanException: no tool call';
}
