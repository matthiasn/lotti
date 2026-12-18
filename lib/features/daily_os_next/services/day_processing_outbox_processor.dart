import 'dart:async';
import 'dart:io';

import 'package:lotti/features/ai/repository/transcription_exception.dart';
import 'package:lotti/features/ai/services/audio_transcription_service.dart'
    show AttributedTranscriptionException;
import 'package:lotti/features/ai/util/ai_error_utils.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_job.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_outbox_repository.dart';

enum DayProcessingRunResult { idle, succeeded, deferred, failed }

typedef DayAudioTranscribe = Future<String> Function(String audioPath);
typedef DayTranscriptAttach = Future<bool> Function(
  DayProcessingJob job,
  String transcript,
);

/// Claims and executes device-local Daily OS derived work.
class DayProcessingOutboxProcessor {
  new({
    required this.repository,
    required this.transcribe,
    required this.attachTranscript,
    this.priority,
    Future<bool> Function()? isOnline,
    double Function()? randomUnit,
  }) : _isOnline = isOnline ?? (() async => true),
       _randomUnit = randomUnit ?? (() => 0.5);

  final DayProcessingOutboxRepository repository;
  final DayAudioTranscribe transcribe;
  final DayTranscriptAttach attachTranscript;

  /// Supplies the current day-ordering preference, re-evaluated per claim so
  /// navigating to another day takes effect on the very next job rather than
  /// after the drain finishes.
  final DayProcessingClaimPriority Function()? priority;

  final Future<bool> Function() _isOnline;
  final double Function() _randomUnit;

  /// Claims and executes the next due job, optionally restricted to [kinds].
  Future<DayProcessingRunResult> processNext({
    Set<DayProcessingJobKind>? kinds,
  }) async {
    final claim = await repository.claimNext(
      kinds: kinds,
      priority: priority?.call(),
    );
    if (claim == null) return DayProcessingRunResult.idle;
    return switch (claim.job.kind) {
      DayProcessingJobKind.transcribeAudio => _processTranscription(claim),
    };
  }

  Future<DayProcessingRunResult> _processTranscription(
    DayProcessingClaim claim,
  ) async {
    var job = claim.job;
    try {
      final audioPath = job.audioPath;
      if (audioPath == null || !File(audioPath).existsSync()) {
        await repository.markFailure(
          jobId: job.id,
          claimToken: claim.token,
          failureClass: DayProcessingFailureClass.missingAsset,
          error: 'Saved audio is not available locally yet',
        );
        return DayProcessingRunResult.deferred;
      }
      if (!await _isOnline()) {
        await repository.markFailure(
          jobId: job.id,
          claimToken: claim.token,
          failureClass: DayProcessingFailureClass.network,
          error: 'Offline',
        );
        return DayProcessingRunResult.deferred;
      }

      var transcript = job.resultTranscript;
      if (transcript == null || transcript.trim().isEmpty) {
        transcript = (await transcribe(audioPath)).trim();
        if (transcript.isEmpty) {
          throw const FormatException('Transcription returned no text');
        }
        job = await repository.markTranscriptReady(
          jobId: job.id,
          claimToken: claim.token,
          transcript: transcript,
        );
      }

      final attached = await attachTranscript(job, transcript);
      if (!attached) {
        await repository.markFailure(
          jobId: job.id,
          claimToken: claim.token,
          failureClass: DayProcessingFailureClass.local,
          error: 'Journal transcript commit was not accepted',
          retryDelay: const Duration(seconds: 1),
        );
        return DayProcessingRunResult.deferred;
      }
      await repository.markSucceeded(jobId: job.id, claimToken: claim.token);
      return DayProcessingRunResult.succeeded;
    } catch (error) {
      final failure = classifyDayProcessingFailure(error);
      try {
        await repository.markFailure(
          jobId: job.id,
          claimToken: claim.token,
          failureClass: failure.failureClass,
          error: error.toString(),
          retryAfter: failure.retryAfter,
          retryDelay: _retryDelay(job.attempts),
        );
      } on DayProcessingClaimRevokedException {
        // User-reviewed text satisfied the job, or the recording was deleted
        // and the job cancelled, while this attempt ran. The durable terminal
        // state wins over this attempt's outcome.
        return DayProcessingRunResult.deferred;
      }
      return failure.failureClass == DayProcessingFailureClass.deterministic ||
              failure.failureClass == DayProcessingFailureClass.setupRequired ||
              failure.failureClass == DayProcessingFailureClass.missingAsset
          ? DayProcessingRunResult.failed
          : DayProcessingRunResult.deferred;
    }
  }

  /// Drains due jobs of [kinds] (or every kind when omitted) up to
  /// [maxJobs].
  Future<int> drain({
    int maxJobs = 32,
    Set<DayProcessingJobKind>? kinds,
  }) async {
    var processed = 0;
    while (processed < maxJobs) {
      final result = await processNext(kinds: kinds);
      if (result == DayProcessingRunResult.idle) break;
      processed += 1;
    }
    return processed;
  }

  Duration _retryDelay(int attempts) {
    const baseMilliseconds = 5000;
    const capMilliseconds = 15 * 60 * 1000;
    final exponent = attempts.clamp(0, 20);
    final maximum = (baseMilliseconds * (1 << exponent)).clamp(
      baseMilliseconds,
      capMilliseconds,
    );
    final unit = _randomUnit().clamp(0.0, 1.0);
    return Duration(milliseconds: (maximum * unit).round());
  }
}

typedef DayProcessingFailure = ({
  DayProcessingFailureClass failureClass,
  Duration? retryAfter,
});

DayProcessingFailure classifyDayProcessingFailure(Object error) {
  // Attribution wraps the real provider failure; classify the cause.
  if (error is AttributedTranscriptionException) {
    return classifyDayProcessingFailure(error.cause);
  }
  // An empty provider balance before any status reading: OpenAI and Melious
  // send it as a 429, which would otherwise read as a busy provider and be
  // retried every few minutes. Only a top-up fixes it.
  if (AiErrorUtils.isOutOfCredit(error)) {
    return (
      failureClass: DayProcessingFailureClass.setupRequired,
      retryAfter: null,
    );
  }
  if (error is SocketException) {
    return (
      failureClass: DayProcessingFailureClass.network,
      retryAfter: null,
    );
  }
  if (error is TimeoutException) {
    return (
      failureClass: DayProcessingFailureClass.timeout,
      retryAfter: null,
    );
  }
  if (error is FormatException) {
    return (
      failureClass: DayProcessingFailureClass.deterministic,
      retryAfter: null,
    );
  }
  if (error is TranscriptionException) {
    if (error.originalError case final SocketException _) {
      return (
        failureClass: DayProcessingFailureClass.network,
        retryAfter: null,
      );
    }
    final status = error.statusCode;
    if (status == 401 || status == 403) {
      return (
        failureClass: DayProcessingFailureClass.setupRequired,
        retryAfter: null,
      );
    }
    if (status == 429) {
      return (
        failureClass: DayProcessingFailureClass.providerBusy,
        retryAfter: null,
      );
    }
    if (status == 408 ||
        status == 409 ||
        status == 425 ||
        (status != null && status >= 500)) {
      return (
        failureClass: DayProcessingFailureClass.timeout,
        retryAfter: null,
      );
    }
    if (status != null && status >= 400) {
      return (
        failureClass: DayProcessingFailureClass.deterministic,
        retryAfter: null,
      );
    }
  }
  // A refused key reaches here as a plain exception: Gemini's audio path
  // reports its HTTP failures as text, not as a TranscriptionException with
  // a status. Read as a timeout it was retried every few minutes for as long
  // as the key stayed revoked; only Settings can fix it.
  if (AiErrorUtils.isAuthenticationFailure(error)) {
    return (
      failureClass: DayProcessingFailureClass.setupRequired,
      retryAfter: null,
    );
  }
  // Model/provider configuration gaps surface as plain exceptions from
  // model resolution, before any HTTP status exists — waiting for the
  // network cannot fix them, only Settings can.
  final lower = error.toString().toLowerCase();
  if (lower.contains('no audio-capable model') ||
      lower.contains('provider not found') ||
      lower.contains('not configured') ||
      lower.contains('credential')) {
    return (
      failureClass: DayProcessingFailureClass.setupRequired,
      retryAfter: null,
    );
  }
  return (
    failureClass: DayProcessingFailureClass.timeout,
    retryAfter: null,
  );
}
