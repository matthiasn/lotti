import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/database/day_processing_db.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_job.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_outbox_repository.dart';
import 'package:path/path.dart' as path;
import 'package:uuid/uuid.dart';

import 'day_processing_test_db.dart';

void main() {
  late Directory root;
  late DateTime now;
  late DayProcessingDb db;
  late DayProcessingOutboxRepository repository;
  var tokenCounter = 0;

  setUp(() {
    root = Directory.systemTemp.createTempSync('day-processing-outbox-test-');
    now = DateTime.utc(2026, 7, 18, 7, 42);
    tokenCounter = 0;
    db = createTestDayProcessingDb();
    repository = DayProcessingOutboxRepository(
      db: db,
      now: () => now,
      tokenFactory: () => 'claim-${++tokenCounter}',
    );
  });

  tearDown(() async {
    await repository.dispose();
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  Future<DayProcessingJob> enqueue() => repository.enqueueTranscription(
    dayId: 'dayplan-2026-07-18',
    activityEntryId: 'activity-1',
    recordingSessionId: 'session-1',
    audioId: 'audio-1',
    audioPath: path.join(root.path, 'audio.wav'),
    capturedAt: DateTime.utc(2026, 7, 18, 7, 40),
  );

  Future<List<DayProcessingJob>> allJobs() => allDayProcessingJobs(db);

  test('enqueue is durable across repository restart and idempotent', () async {
    final first = await enqueue();
    final duplicate = await enqueue();
    await repository.dispose();
    repository = DayProcessingOutboxRepository(
      db: db,
      now: () => now,
      tokenFactory: () => 'restart-claim',
    );

    final restored = await allJobs();

    expect(duplicate.id, first.id);
    expect(restored, hasLength(1));
    expect(restored.single.id, 'transcribe_session-1');
    expect(restored.single.audioId, 'audio-1');
    expect(restored.single.status, DayProcessingJobStatus.queued);
  });

  test(
    'deterministic job reuse rejects conflicting immutable intent',
    () async {
      await enqueue();

      final conflict = repository.enqueueTranscription(
        dayId: 'dayplan-2026-07-19',
        activityEntryId: 'activity-1',
        recordingSessionId: 'session-1',
        audioId: 'audio-1',
        audioPath: path.join(root.path, 'audio.wav'),
        capturedAt: DateTime.utc(2026, 7, 18, 7, 40),
      );
      await expectLater(conflict, throwsA(isA<DayProcessingIntentConflict>()));
      await conflict.catchError((Object error) {
        expect(
          error.toString(),
          contains('immutable fields differ for transcribe_session-1'),
        );
        return enqueue();
      });
      expect((await allJobs()).single.dayId, 'dayplan-2026-07-18');
    },
  );

  test(
    'same dayId and kind but a differing payload also rejects as a '
    'conflicting immutable intent',
    () async {
      await enqueue();

      final conflict = repository.enqueueTranscription(
        dayId: 'dayplan-2026-07-18',
        activityEntryId: 'activity-1',
        recordingSessionId: 'session-1',
        audioId: 'audio-1',
        audioPath: path.join(root.path, 'a-different-file.wav'),
        capturedAt: DateTime.utc(2026, 7, 18, 7, 40),
      );

      await expectLater(conflict, throwsA(isA<DayProcessingIntentConflict>()));
      expect((await allJobs()).single.dayId, 'dayplan-2026-07-18');
    },
  );

  test('default claim tokens are UUIDs', () async {
    await repository.dispose();
    repository = DayProcessingOutboxRepository(
      db: db,
      now: () => now,
    );

    await enqueue();
    final claim = await repository.claimNext();

    expect(claim, isNotNull);
    expect(Uuid.isValidUUID(fromString: claim!.token), isTrue);
  });

  test('interactive enqueue validates an existing immutable intent', () async {
    await enqueue();

    final claim = await repository.enqueueAndClaimTranscription(
      dayId: 'dayplan-2026-07-18',
      activityEntryId: 'activity-1',
      recordingSessionId: 'session-1',
      audioId: 'audio-1',
      audioPath: path.join(root.path, 'audio.wav'),
      capturedAt: DateTime.utc(2026, 7, 18, 7, 40),
    );

    expect(claim?.job.id, 'transcribe_session-1');
    expect(claim?.token, 'claim-1');
  });

  test(
    'repair restores missing pending and completed intents idempotently',
    () async {
      final pending = await repository.restoreTranscriptionIntent(
        dayId: 'dayplan-2026-07-18',
        activityEntryId: 'activity-repaired',
        recordingSessionId: 'session-repaired',
        audioId: 'audio-repaired',
        audioPath: path.join(root.path, 'repaired.wav'),
        capturedAt: now,
      );
      final completed = await repository.restoreTranscriptionIntent(
        dayId: 'dayplan-2026-07-18',
        activityEntryId: 'activity-complete',
        recordingSessionId: 'session-complete',
        audioId: 'audio-complete',
        audioPath: path.join(root.path, 'complete.wav'),
        capturedAt: now,
        completedTranscript: 'Already transcribed',
      );
      final duplicate = await repository.restoreTranscriptionIntent(
        dayId: 'dayplan-2026-07-18',
        activityEntryId: 'activity-repaired',
        recordingSessionId: 'session-repaired',
        audioId: 'audio-repaired',
        audioPath: path.join(root.path, 'repaired.wav'),
        capturedAt: now,
      );

      expect(pending, isTrue);
      expect(completed, isTrue);
      expect(duplicate, isFalse);
      expect(
        (await repository.getById('transcribe_session-repaired'))!.status,
        DayProcessingJobStatus.queued,
      );
      final receipt = await repository.getById('transcribe_session-complete');
      expect(receipt!.status, DayProcessingJobStatus.succeeded);
      expect(receipt.resultTranscript, 'Already transcribed');
    },
  );

  test('repair receipt upgrades an existing pending intent', () async {
    await enqueue();

    final restored = await repository.restoreTranscriptionIntent(
      dayId: 'dayplan-2026-07-18',
      activityEntryId: 'activity-1',
      recordingSessionId: 'session-1',
      audioId: 'audio-1',
      audioPath: path.join(root.path, 'audio.wav'),
      capturedAt: DateTime.utc(2026, 7, 18, 7, 40),
      completedTranscript: 'Receipt survived elsewhere',
    );

    final job = await repository.getById('transcribe_session-1');
    expect(restored, isTrue);
    expect(job!.status, DayProcessingJobStatus.succeeded);
    expect(job.resultTranscript, 'Receipt survived elsewhere');
  });

  test('claim uses a lease and fenced completion', () async {
    await enqueue();

    final claim = await repository.claimNext();
    final completed = await repository.markSucceeded(
      jobId: claim!.job.id,
      claimToken: claim.token,
    );

    expect(claim.token, 'claim-1');
    expect(claim.job.leaseUntil, now.add(const Duration(minutes: 3)));
    expect(completed.status, DayProcessingJobStatus.succeeded);
    expect(completed.completedAt, now);
    expect(completed.claimToken, isNull);
    await expectLater(
      repository.markSucceeded(
        jobId: completed.id,
        claimToken: claim.token,
      ),
      throwsA(
        isA<DayProcessingClaimRevokedException>().having(
          (error) => error.toString(),
          'message',
          contains(completed.id),
        ),
      ),
    );
  });

  test('interactive claim targets the requested immutable job', () async {
    await enqueue();

    final missing = await repository.claimById('missing-job');
    final claim = await repository.claimById('transcribe_session-1');

    expect(missing, isNull);
    expect(claim!.job.id, 'transcribe_session-1');
    // The returned token is the one actually stamped on the row — asserted by
    // round-trip rather than by name, because a claim that matches no row
    // still consumes a token from the factory.
    expect(claim.token, isNotEmpty);
    expect(
      (await repository.getById(claim.job.id))!.claimToken,
      claim.token,
    );
    expect(await repository.claimById(claim.job.id), isNull);
  });

  test('provider output is durable before journal completion', () async {
    await enqueue();
    final claim = await repository.claimNext();

    final ready = await repository.markTranscriptReady(
      jobId: claim!.job.id,
      claimToken: claim.token,
      transcript: '  Gym first, then the proposal.  ',
    );
    await repository.markFailure(
      jobId: ready.id,
      claimToken: claim.token,
      failureClass: DayProcessingFailureClass.local,
      error: 'database busy',
    );

    await repository.dispose();
    repository = DayProcessingOutboxRepository(
      db: db,
      now: () => now,
    );
    final restored = await repository.getById(ready.id);
    expect(restored!.resultTranscript, 'Gym first, then the proposal.');
    expect(restored.attempts, 1);
  });

  test('rejects blank output and unknown claimed jobs', () async {
    await enqueue();
    final claim = await repository.claimNext();

    await expectLater(
      repository.markTranscriptReady(
        jobId: claim!.job.id,
        claimToken: claim.token,
        transcript: '   ',
      ),
      throwsArgumentError,
    );
    await expectLater(
      repository.markSucceeded(
        jobId: 'missing-job',
        claimToken: claim.token,
      ),
      throwsStateError,
    );
  });

  test('reviewed text satisfies pending inference work', () async {
    await enqueue();

    final satisfied = await repository.satisfyWithReviewedText(
      'transcribe_session-1',
      '  User-reviewed text ',
    );

    expect(satisfied!.status, DayProcessingJobStatus.succeeded);
    expect(satisfied.resultTranscript, 'User-reviewed text');
    expect(await repository.claimNext(), isNull);
  });

  test('expired running work is reclaimed with a new token', () async {
    await enqueue();
    final first = await repository.claimNext();
    now = now.add(const Duration(minutes: 4));

    final reclaimed = await repository.claimNext();

    expect(first, isNotNull);
    expect(reclaimed, isNotNull);
    expect(reclaimed!.job.id, first!.job.id);
    expect(reclaimed.token, 'claim-2');
  });

  test(
    'offline failure preserves attempt count until connectivity returns',
    () async {
      await enqueue();
      final claim = await repository.claimNext();
      final waiting = await repository.markFailure(
        jobId: claim!.job.id,
        claimToken: claim.token,
        failureClass: DayProcessingFailureClass.network,
        error: 'offline',
      );

      expect(waiting.status, DayProcessingJobStatus.waitingForNetwork);
      expect(waiting.attempts, 0);

      now = now.add(const Duration(seconds: 1));
      await repository.signalConnectivityRestored();
      final retried = await repository.getById(waiting.id);
      expect(retried!.status, DayProcessingJobStatus.queued);
      expect(retried.nextAttemptAt, now);
    },
  );

  test('provider request increments attempts and honors Retry-After', () async {
    await enqueue();
    final claim = await repository.claimNext();
    final busy = await repository.markFailure(
      jobId: claim!.job.id,
      claimToken: claim.token,
      failureClass: DayProcessingFailureClass.providerBusy,
      error: 'HTTP 429',
      retryAfter: const Duration(minutes: 2),
    );

    expect(busy.status, DayProcessingJobStatus.queued);
    expect(busy.attempts, 1);
    expect(busy.retryNotBefore, now.add(const Duration(minutes: 2)));
    expect(await repository.claimNext(), isNull);

    now = now.add(const Duration(minutes: 2));
    expect(await repository.claimNext(), isNotNull);
  });

  test(
    'a successful retry preserves the classified cause of the prior attempt',
    () async {
      await enqueue();
      final firstClaim = await repository.claimNext();
      await repository.markFailure(
        jobId: firstClaim!.job.id,
        claimToken: firstClaim.token,
        failureClass: DayProcessingFailureClass.timeout,
        error: 'draft inference stalled for 30s',
        retryDelay: Duration.zero,
      );

      final retryClaim = await repository.claimNext();
      final succeeded = await repository.markSucceeded(
        jobId: retryClaim!.job.id,
        claimToken: retryClaim.token,
      );

      expect(succeeded.status, DayProcessingJobStatus.succeeded);
      expect(succeeded.attempts, 1);
      expect(succeeded.lastFailureClass, DayProcessingFailureClass.timeout);
      expect(succeeded.lastError, 'draft inference stalled for 30s');
    },
  );

  test('orders ready work by due time and then stable job id', () async {
    await enqueue();
    final claim = await repository.claimNext();
    await repository.markFailure(
      jobId: claim!.job.id,
      claimToken: claim.token,
      failureClass: DayProcessingFailureClass.providerBusy,
      error: 'later',
      retryDelay: const Duration(minutes: 1),
    );
    for (final session in ['session-b', 'session-a']) {
      await repository.enqueueTranscription(
        dayId: 'dayplan-2026-07-18',
        activityEntryId: 'activity-$session',
        recordingSessionId: session,
        audioId: 'audio-$session',
        audioPath: path.join(root.path, '$session.wav'),
        capturedAt: now,
      );
    }

    expect((await allJobs()).map((job) => job.id), [
      'transcribe_session-1',
      'transcribe_session-a',
      'transcribe_session-b',
    ]);
    expect((await repository.claimNext())!.job.id, 'transcribe_session-a');
  });

  test('manual retry cannot bypass a hard provider boundary', () async {
    await enqueue();
    final claim = await repository.claimNext();
    final busy = await repository.markFailure(
      jobId: claim!.job.id,
      claimToken: claim.token,
      failureClass: DayProcessingFailureClass.providerBusy,
      error: 'busy',
      retryAfter: const Duration(minutes: 2),
    );

    final retried = await repository.retryNow(busy.id);

    expect(retried!.nextAttemptAt, now.add(const Duration(minutes: 2)));
    expect(await repository.claimNext(), isNull);
  });

  test(
    'cancel terminalizes a pending job and no-ops on terminal ones',
    () async {
      final job = await enqueue();
      final cancelled = await repository.cancel(job.id);

      expect(cancelled!.status, DayProcessingJobStatus.cancelled);
      expect(cancelled.completedAt, isNotNull);
      expect(cancelled.isTerminal, isTrue);
      // A terminal job stays exactly as it is.
      final again = await repository.cancel(job.id);
      expect(again!.status, DayProcessingJobStatus.cancelled);
      expect(again.generation, cancelled.generation);
    },
  );

  test(
    'cancel notifies the changes stream like every other mutator — '
    'awaiters and providers must observe the cancellation',
    () async {
      final job = await enqueue();
      var events = 0;
      final subscription = repository.changes.listen((_) => events++);
      addTearDown(subscription.cancel);

      await repository.cancel(job.id);
      await pumpEventQueue();

      expect(events, 1);
    },
  );

  group('durable agent jobs (ADR 0032 phase 1)', () {});

  group('bounded queries (ADR 0044)', () {
    Future<DayProcessingJob> transcriptionFor(
      String sessionId, {
      String dayId = 'dayplan-2026-07-18',
    }) => repository.enqueueTranscription(
      dayId: dayId,
      activityEntryId: 'activity-$sessionId',
      recordingSessionId: sessionId,
      audioId: 'audio-$sessionId',
      audioPath: path.join(root.path, '$sessionId.m4a'),
      capturedAt: now,
    );

    test('getForDay with an empty kind set matches nothing', () async {
      await transcriptionFor('session-1');

      expect(
        await repository.getForDay('dayplan-2026-07-18', kinds: const {}),
        isEmpty,
      );
    });

    test('getForDay keeps terminal rows — Activity reads the ledger', () async {
      await transcriptionFor('session-1');
      final claim = await repository.claimNext();
      await repository.markSucceeded(
        jobId: claim!.job.id,
        claimToken: claim.token,
      );

      final jobs = await repository.getForDay('dayplan-2026-07-18');

      expect(jobs.single.status, DayProcessingJobStatus.succeeded);
    });

    test(
      'getPendingByKind keeps parked work the fence can still act on',
      () async {
        await transcriptionFor('session-1');
        final claim = await repository.claimNext();
        await repository.markFailure(
          jobId: claim!.job.id,
          claimToken: claim.token,
          failureClass: DayProcessingFailureClass.deterministic,
          error: 'bad audio',
        );

        final pending = await repository.getPendingByKind(
          DayProcessingJobKind.transcribeAudio,
        );

        expect(pending.single.status, DayProcessingJobStatus.failed);
      },
    );

    test('getSchedulable drops terminal and non-drainable rows', () async {
      await transcriptionFor('session-queued');
      await transcriptionFor('session-failed');
      await transcriptionFor('session-done');

      final failing = await repository.claimById('transcribe_session-failed');
      await repository.markFailure(
        jobId: failing!.job.id,
        claimToken: failing.token,
        failureClass: DayProcessingFailureClass.deterministic,
        error: 'nope',
      );
      final done = await repository.claimById('transcribe_session-done');
      await repository.markSucceeded(
        jobId: done!.job.id,
        claimToken: done.token,
      );

      final schedulable = await repository.getSchedulable();

      expect(schedulable.map((job) => job.id), ['transcribe_session-queued']);
    });

    test(
      'getSchedulable keeps a running job so its lease can expire',
      () async {
        await transcriptionFor('session-1');
        await repository.claimNext();

        final schedulable = await repository.getSchedulable();

        expect(schedulable.single.status, DayProcessingJobStatus.running);
      },
    );
  });

  group('ledger retention (ADR 0044)', () {
    Future<DayProcessingJob> terminalJob(String sessionId) async {
      await repository.enqueueTranscription(
        dayId: 'dayplan-2026-07-18',
        activityEntryId: 'activity-$sessionId',
        recordingSessionId: sessionId,
        audioId: 'audio-$sessionId',
        audioPath: path.join(root.path, '$sessionId.m4a'),
        capturedAt: now,
      );
      final claim = await repository.claimById('transcribe_$sessionId');
      return repository.markSucceeded(
        jobId: claim!.job.id,
        claimToken: claim.token,
      );
    }

    test('prunes terminal rows completed before the cutoff', () async {
      await terminalJob('session-old');
      now = now.add(const Duration(days: 100));
      await terminalJob('session-new');

      final pruned = await repository.pruneTerminalBefore(
        now.subtract(dayProcessingLedgerRetention),
      );

      expect(pruned, 1);
      expect(
        (await allJobs()).map((job) => job.id),
        ['transcribe_session-new'],
      );
    });

    test('never prunes pending work, however old', () async {
      // Outstanding user intent that retryNow or a re-enqueue can still
      // resurrect: age alone must not delete it.
      await repository.enqueueTranscription(
        dayId: 'dayplan-2026-07-18',
        activityEntryId: 'activity-1',
        recordingSessionId: 'session-1',
        audioId: 'audio-1',
        audioPath: path.join(root.path, 'session-1.m4a'),
        capturedAt: now,
      );
      final claim = await repository.claimNext();
      await repository.markFailure(
        jobId: claim!.job.id,
        claimToken: claim.token,
        failureClass: DayProcessingFailureClass.setupRequired,
        error: 'needs setup',
      );
      now = now.add(const Duration(days: 3650));

      final pruned = await repository.pruneTerminalBefore(now);

      expect(pruned, 0);
      expect(
        (await allJobs()).single.status,
        DayProcessingJobStatus.waitingForUser,
      );
    });

    test('announces a prune so Activity refreshes', () async {
      await terminalJob('session-old');
      var events = 0;
      final subscription = repository.changes.listen((_) => events++);
      addTearDown(subscription.cancel);

      await repository.pruneTerminalBefore(
        now.add(const Duration(days: 1)),
      );
      await pumpEventQueue();

      expect(events, 1);
    });

    test('stays quiet when nothing was eligible', () async {
      await terminalJob('session-recent');
      var events = 0;
      final subscription = repository.changes.listen((_) => events++);
      addTearDown(subscription.cancel);

      final pruned = await repository.pruneTerminalBefore(
        now.subtract(dayProcessingLedgerRetention),
      );
      await pumpEventQueue();

      expect(pruned, 0);
      expect(events, 0);
    });
  });

  group('priority-aware claiming (head-of-line blocking)', () {
    /// Enqueues a transcription for [dayId], one recording per [sessionId].
    Future<DayProcessingJob> queueFor(String dayId, String sessionId) =>
        repository.enqueueTranscription(
          dayId: dayId,
          activityEntryId: 'activity-$sessionId',
          recordingSessionId: sessionId,
          audioId: 'audio-$sessionId',
          audioPath: path.join(root.path, '$sessionId.wav'),
          capturedAt: DateTime.utc(2026, 7, 18, 7, 40),
        );

    DayProcessingClaimPriority priorityFor(
      List<String> dayIds, {
      Duration aging = dayProcessingPriorityAging,
    }) => DayProcessingClaimPriority(
      dayIds: dayIds,
      agingCutoff: now.subtract(aging),
    );

    test('claims the viewed day ahead of an older unrelated day', () async {
      // The unrelated day is enqueued first, so plain FIFO would take it.
      await queueFor('dayplan-2026-07-25', 'cap-far');
      now = now.add(const Duration(minutes: 1));
      await queueFor('dayplan-2026-07-18', 'cap-viewed');

      final claim = await repository.claimNext(
        priority: priorityFor(['dayplan-2026-07-18']),
      );

      expect(claim!.job.id, 'transcribe_cap-viewed');
    });

    test('falls through the tiers in order', () async {
      await queueFor('dayplan-2026-08-01', 'cap-other');
      await queueFor('dayplan-2026-07-19', 'cap-tomorrow');
      await queueFor('dayplan-2026-07-18', 'cap-today');
      await queueFor('dayplan-2026-07-22', 'cap-viewed');

      final order = <String>[];
      for (var i = 0; i < 4; i++) {
        final claim = await repository.claimNext(
          priority: priorityFor([
            'dayplan-2026-07-22',
            'dayplan-2026-07-18',
            'dayplan-2026-07-19',
          ]),
        );
        order.add(claim!.job.id);
        await repository.markSucceeded(
          jobId: claim.job.id,
          claimToken: claim.token,
        );
      }

      expect(order, [
        'transcribe_cap-viewed',
        'transcribe_cap-today',
        'transcribe_cap-tomorrow',
        'transcribe_cap-other',
      ]);
    });

    test(
      'a job that waited past the aging cutoff outranks the viewed day',
      () async {
        await queueFor('dayplan-2026-08-01', 'cap-stale');
        now = now.add(dayProcessingPriorityAging + const Duration(minutes: 1));
        await queueFor('dayplan-2026-07-18', 'cap-viewed');

        final claim = await repository.claimNext(
          priority: priorityFor(['dayplan-2026-07-18']),
        );

        expect(
          claim!.job.id,
          'transcribe_cap-stale',
          reason: 'a busy foreground must not starve another day forever',
        );
      },
    );

    test('an empty priority list is plain FIFO', () async {
      await queueFor('dayplan-2026-08-01', 'cap-first');
      now = now.add(const Duration(minutes: 1));
      await queueFor('dayplan-2026-07-18', 'cap-second');

      final claim = await repository.claimNext(
        priority: DayProcessingClaimPriority(
          dayIds: const [],
          agingCutoff: now,
        ),
      );

      expect(claim!.job.id, 'transcribe_cap-first');
    });

    test('priority does not widen what is claimable', () async {
      // A viewed-day job that is not due stays unclaimed; priority only
      // reorders candidates, it never promotes one into the candidate set.
      final job = await queueFor('dayplan-2026-07-18', 'cap-viewed');
      final claim = await repository.claimById(job.id);
      await repository.markFailure(
        jobId: claim!.job.id,
        claimToken: claim.token,
        failureClass: DayProcessingFailureClass.providerBusy,
        error: 'busy',
        retryDelay: const Duration(minutes: 10),
      );
      await queueFor('dayplan-2026-08-01', 'cap-other');

      final next = await repository.claimNext(
        priority: priorityFor(['dayplan-2026-07-18']),
      );

      expect(next!.job.id, 'transcribe_cap-other');
    });
  });

  test('startup repair accepts a recording captured at a real local, '
      'sub-millisecond wall-clock time', () async {
    // What the capture screen passes: `clock.now()` at recording start —
    // local time, microsecond precision. The outbox stores it as UTC epoch
    // milliseconds, so the repair's restore of the same recording must not
    // compare the two with exact DateTime equality, or every Daily OS
    // recording ever made throws DayProcessingIntentConflict and the repair
    // (which runs before every drain) never completes.
    final capturedAt = DateTime(2026, 11, 4, 16, 20, 48, 123, 456);
    final audioPath = path.join(root.path, 'check-in.m4a');
    final claim = await repository.enqueueAndClaimTranscription(
      dayId: 'dayplan-2026-11-05',
      activityEntryId: 'activity-1',
      recordingSessionId: 'session-local',
      audioId: 'audio-1',
      audioPath: audioPath,
      capturedAt: capturedAt,
    );
    await repository.markSucceeded(
      jobId: claim!.job.id,
      claimToken: claim.token,
    );

    final restored = await repository.restoreTranscriptionIntent(
      dayId: 'dayplan-2026-11-05',
      activityEntryId: 'activity-1',
      recordingSessionId: 'session-local',
      audioId: 'audio-1',
      audioPath: audioPath,
      capturedAt: capturedAt,
      completedTranscript: 'Plan the penguin census.',
    );

    expect(restored, isFalse, reason: 'already succeeded: nothing to restore');
  });
}
