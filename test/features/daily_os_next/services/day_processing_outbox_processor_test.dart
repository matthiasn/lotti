import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/repository/transcription_exception.dart';
import 'package:lotti/features/ai/services/audio_transcription_service.dart'
    show AttributedTranscriptionException, TranscriptionEvidenceState;
import 'package:lotti/features/daily_os_next/services/day_processing_job.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_outbox_processor.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_outbox_repository.dart';
import 'package:path/path.dart' as path;

import 'day_processing_test_db.dart';

void main() {
  late Directory root;
  late File audio;
  late DateTime now;
  late DayProcessingOutboxRepository repository;

  setUp(() async {
    root = Directory.systemTemp.createTempSync('day-processor-test-');
    audio = File(path.join(root.path, 'audio.wav'));
    await audio.writeAsBytes(<int>[1, 2, 3], flush: true);
    now = DateTime.utc(2026, 7, 18, 8);
    repository = DayProcessingOutboxRepository(
      db: createTestDayProcessingDb(),
      now: () => now,
      tokenFactory: () => 'claim-token',
    );
    await repository.enqueueTranscription(
      dayId: 'dayplan-2026-07-18',
      activityEntryId: 'activity-1',
      recordingSessionId: 'session-1',
      audioId: 'audio-1',
      audioPath: audio.path,
      capturedAt: now,
    );
  });

  tearDown(() async {
    await repository.dispose();
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  test('persists provider output, commits it, then marks success', () async {
    DayProcessingJob? attachedJob;
    final processor = DayProcessingOutboxProcessor(
      repository: repository,
      transcribe: (_) async => 'Gym first, then the proposal.',
      attachTranscript: (job, transcript) async {
        attachedJob = job;
        expect(transcript, 'Gym first, then the proposal.');
        return true;
      },
    );

    final result = await processor.processNext();
    final saved = await repository.getById('transcribe_session-1');

    expect(result, DayProcessingRunResult.succeeded);
    expect(attachedJob!.resultTranscript, 'Gym first, then the proposal.');
    expect(saved!.status, DayProcessingJobStatus.succeeded);
    expect(saved.attempts, 1);
  });

  test('journal retry reuses durable provider output', () async {
    var transcribeCalls = 0;
    var attachCalls = 0;
    final processor = DayProcessingOutboxProcessor(
      repository: repository,
      transcribe: (_) async {
        transcribeCalls += 1;
        return 'Recovered text';
      },
      attachTranscript: (_, _) async {
        attachCalls += 1;
        return attachCalls > 1;
      },
    );

    expect(await processor.processNext(), DayProcessingRunResult.deferred);
    now = now.add(const Duration(seconds: 1));
    expect(await processor.processNext(), DayProcessingRunResult.succeeded);

    expect(transcribeCalls, 1);
    expect(attachCalls, 2);
  });

  test('offline preflight waits without invoking inference', () async {
    var transcribeCalls = 0;
    final processor = DayProcessingOutboxProcessor(
      repository: repository,
      isOnline: () async => false,
      transcribe: (_) async {
        transcribeCalls += 1;
        return 'unreachable';
      },
      attachTranscript: (_, _) async => true,
    );

    final result = await processor.processNext();
    final saved = await repository.getById('transcribe_session-1');

    expect(result, DayProcessingRunResult.deferred);
    expect(transcribeCalls, 0);
    expect(saved!.status, DayProcessingJobStatus.waitingForNetwork);
    expect(saved.attempts, 0);
  });

  test('retryable provider failure uses deterministic full jitter', () async {
    final processor = DayProcessingOutboxProcessor(
      repository: repository,
      randomUnit: () => 0.5,
      transcribe: (_) async => throw TimeoutException('slow'),
      attachTranscript: (_, _) async => true,
    );

    final result = await processor.processNext();
    final saved = await repository.getById('transcribe_session-1');

    expect(result, DayProcessingRunResult.deferred);
    expect(saved!.attempts, 1);
    expect(saved.nextAttemptAt, now.add(const Duration(milliseconds: 2500)));
  });

  test('default jitter and bounded drain process available work', () async {
    final processor = DayProcessingOutboxProcessor(
      repository: repository,
      transcribe: (_) async => throw TimeoutException('slow'),
      attachTranscript: (_, _) async => true,
    );

    expect(await processor.drain(maxJobs: 1), 1);
    final saved = await repository.getById('transcribe_session-1');
    expect(saved!.nextAttemptAt, now.add(const Duration(milliseconds: 2500)));
  });

  test(
    'missing saved audio remains queued for automatic recovery retry',
    () async {
      await audio.delete();
      final processor = DayProcessingOutboxProcessor(
        repository: repository,
        transcribe: (_) async => 'never',
        attachTranscript: (_, _) async => true,
      );

      final result = await processor.processNext();
      final saved = await repository.getById('transcribe_session-1');

      expect(result, DayProcessingRunResult.deferred);
      expect(saved!.attempts, 0);
      expect(saved.status, DayProcessingJobStatus.queued);
      expect(saved.nextAttemptAt, now.add(const Duration(seconds: 5)));
      expect(saved.lastFailureClass, DayProcessingFailureClass.missingAsset);
    },
  );

  test(
    'a claim revoked mid-flight defers instead of escaping as an error',
    () async {
      final processor = DayProcessingOutboxProcessor(
        repository: repository,
        transcribe: (_) async {
          // Reviewed text satisfied the job while the provider call ran; the
          // claim token is gone by the time this attempt reports back.
          await repository.satisfyWithReviewedText(
            'transcribe_session-1',
            'User reviewed wording',
          );
          throw TimeoutException('slow provider');
        },
        attachTranscript: (_, _) async => true,
      );

      final result = await processor.processNext();
      final saved = await repository.getById('transcribe_session-1');

      expect(result, DayProcessingRunResult.deferred);
      expect(saved!.status, DayProcessingJobStatus.succeeded);
      expect(saved.resultTranscript, 'User reviewed wording');
    },
  );

  test(
    'failure classifier separates setup, retryable, and terminal errors',
    () {
      final cases = <(Object, DayProcessingFailureClass)>[
        (
          TranscriptionException('unauthorized', statusCode: 401),
          DayProcessingFailureClass.setupRequired,
        ),
        (
          TranscriptionException('busy', statusCode: 429),
          DayProcessingFailureClass.providerBusy,
        ),
        // Regression: an empty account sent as a 429 read as a busy
        // provider and was retried every few minutes; only a top-up fixes it.
        (
          TranscriptionException(
            'busy',
            statusCode: 429,
            originalError: Exception('insufficient_quota'),
          ),
          DayProcessingFailureClass.setupRequired,
        ),
        (
          TranscriptionException('server', statusCode: 503),
          DayProcessingFailureClass.timeout,
        ),
        (
          TranscriptionException('unsupported', statusCode: 422),
          DayProcessingFailureClass.deterministic,
        ),
        (
          const FormatException('empty'),
          DayProcessingFailureClass.deterministic,
        ),
        (const SocketException('offline'), DayProcessingFailureClass.network),
      ];

      for (final (error, expected) in cases) {
        expect(
          classifyDayProcessingFailure(error).failureClass,
          expected,
          reason: error.toString(),
        );
      }

      for (final message in [
        'No audio-capable model is available',
        'Audio model not configured',
        'Missing provider credential',
      ]) {
        expect(
          classifyDayProcessingFailure(
            TranscriptionException(message),
          ).failureClass,
          DayProcessingFailureClass.setupRequired,
        );
        // Model resolution throws plain exceptions before any HTTP status
        // exists; they must land on setup, not retry-forever timeout.
        expect(
          classifyDayProcessingFailure(Exception(message)).failureClass,
          DayProcessingFailureClass.setupRequired,
        );
      }

      // Attribution wraps the provider failure; the cause decides the class.
      expect(
        classifyDayProcessingFailure(
          const AttributedTranscriptionException(
            cause: SocketException('offline'),
            evidenceState: TranscriptionEvidenceState.uncertain,
          ),
        ).failureClass,
        DayProcessingFailureClass.network,
      );
      expect(
        classifyDayProcessingFailure(
          AttributedTranscriptionException(
            cause: Exception('No audio-capable models configured'),
            evidenceState: TranscriptionEvidenceState.uncertain,
          ),
        ).failureClass,
        DayProcessingFailureClass.setupRequired,
      );

      // Regression: Gemini reports a refused key as plain text, which fell
      // through to `timeout` and was retried every few minutes, forever.
      expect(
        classifyDayProcessingFailure(
          AttributedTranscriptionException(
            cause: Exception(
              'Gemini error 400: API key not valid. Please pass a valid API '
              'key.',
            ),
            evidenceState: TranscriptionEvidenceState.uncertain,
          ),
        ).failureClass,
        DayProcessingFailureClass.setupRequired,
      );
    },
  );
}
