import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/backfill/inference_backfill.dart';
import 'package:lotti/features/ai/backfill/inference_backfill_detector.dart';
import 'package:lotti/features/ai/services/profile_automation_service.dart';
import 'package:lotti/features/ai/services/skill_inference_runner.dart';
import 'package:lotti/features/ai/state/inference_status_controller.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';

const _subDomain = 'inferenceBackfill';

/// The detector over the app's journal and automation service.
final inferenceBackfillDetectorProvider = Provider<InferenceBackfillDetector>(
  (ref) => InferenceBackfillDetector(
    db: ref.watch(journalDbProvider),
    automation: ref.watch(profileAutomationServiceProvider),
  ),
  name: 'inferenceBackfillDetectorProvider',
);

/// Runs accepted backfill suggestions one at a time, in the order accepted.
///
/// The state is the set of candidate keys ([InferenceBackfillCandidate.key])
/// waiting or running, so a suggestion leaves the list the moment it is
/// accepted and cannot be accepted twice while its run is pending.
///
/// Sequential on purpose: "Confirm all" on a task with fifteen unprocessed
/// photos must not fire fifteen concurrent vision calls at one provider.
/// Each job decides at the moment it runs, not when it was accepted:
///
/// - an entry whose inference is running (an automatic trigger, the AI popup)
///   is skipped rather than run a second time;
/// - an entry whose inference has landed meanwhile is skipped;
/// - the model comes from resolving the task's profile now, so a profile
///   switched after the suggestion appeared is the one that runs, and a
///   category whose automatic inference was switched off runs nothing.
class InferenceBackfillQueue extends Notifier<Set<String>> {
  Future<void> _tail = Future<void>.value();

  @override
  Set<String> build() => const {};

  /// Completes once every job accepted so far has finished.
  Future<void> get idle => _tail;

  /// Queues [candidate] of [subjectId] — a task or an event. Returns false
  /// when it is already queued.
  bool enqueue({
    required String subjectId,
    required InferenceBackfillCandidate candidate,
  }) {
    if (state.contains(candidate.key)) return false;
    state = {...state, candidate.key};
    _tail = _tail.then((_) => _run(subjectId, candidate));
    return true;
  }

  /// Queues everything [subjectId]'s media is missing that its automation
  /// would run ([InferenceBackfillDetector.scan]), without asking — for a
  /// moment the user already said yes, such as assigning an agent to an
  /// event that holds photos and recordings from before it had one.
  ///
  /// Private entries count too: nothing here is shown, and the automatic
  /// triggers analyse a private photo as soon as it is added. With
  /// [entryId], only that entry is queued — a photo already in the journal,
  /// linked to [subjectId] again, catches up without the rest of
  /// [subjectId]'s media being queued along.
  ///
  /// Never throws: callers fire it and move on, so a failed scan is logged.
  Future<void> enqueueAllMissing(String subjectId, {String? entryId}) async {
    try {
      final scan = await ref
          .read(inferenceBackfillDetectorProvider)
          .scan(subjectId, includePrivate: true);
      for (final candidate in scan.candidates) {
        if (entryId != null && candidate.entryId != entryId) continue;
        enqueue(subjectId: subjectId, candidate: candidate);
      }
    } catch (exception, stackTrace) {
      ref
          .read(domainLoggerProvider)
          .error(
            LogDomain.ai,
            exception,
            stackTrace: stackTrace,
            subDomain: _subDomain,
          );
    }
  }

  Future<void> _run(
    String subjectId,
    InferenceBackfillCandidate candidate,
  ) async {
    final logger = ref.read(domainLoggerProvider);
    final entryId = DomainLogger.sanitizeId(candidate.entryId);
    void skip(String reason) => logger.log(
      LogDomain.ai,
      'Skipping ${candidate.kind.name} backfill for $entryId: $reason',
      subDomain: _subDomain,
    );

    try {
      if (_isRunning(candidate)) {
        skip('inference is already running');
        return;
      }
      final detector = ref.read(inferenceBackfillDetectorProvider);
      if (!await detector.isStillMissing(candidate)) {
        skip('it is no longer missing');
        return;
      }

      final automation = ref.read(profileAutomationServiceProvider);
      final result = await switch (candidate.kind) {
        InferenceBackfillKind.imageAnalysis => automation.tryAnalyzeImage(
          subjectId: subjectId,
        ),
        InferenceBackfillKind.transcription => automation.tryTranscribe(
          subjectId: subjectId,
        ),
        InferenceBackfillKind.audioSummary => automation.trySummarizeAudio(
          subjectId: subjectId,
        ),
      };
      if (!result.handled) {
        skip('automation no longer handles it for this subject');
        return;
      }

      await _dispatch(subjectId, candidate, result);
    } catch (exception, stackTrace) {
      logger.error(
        LogDomain.ai,
        exception,
        stackTrace: stackTrace,
        subDomain: _subDomain,
      );
    } finally {
      state = {...state}..remove(candidate.key);
    }
  }

  bool _isRunning(InferenceBackfillCandidate candidate) =>
      candidate.kind.busyResponseTypes.any(
        (type) =>
            ref.read(
              inferenceStatusControllerProvider((
                id: candidate.entryId,
                aiResponseType: type,
              )),
            ) ==
            InferenceStatus.running,
      );

  Future<void> _dispatch(
    String subjectId,
    InferenceBackfillCandidate candidate,
    AutomationResult result,
  ) async {
    final runner = ref.read(skillInferenceRunnerProvider);
    // An image run reads `linkedTaskId` as the subject that frames it, a task
    // or an event; a recording run files it as the spend's task, so a
    // non-task subject must not reach it there.
    Future<String?> taskId() async =>
        await ref.read(journalDbProvider).journalEntityById(subjectId) is Task
        ? subjectId
        : null;
    return switch (candidate.kind) {
      InferenceBackfillKind.imageAnalysis => runner.runImageAnalysis(
        imageEntryId: candidate.entryId,
        automationResult: result,
        linkedTaskId: subjectId,
      ),
      InferenceBackfillKind.transcription => runner.runTranscription(
        audioEntryId: candidate.entryId,
        automationResult: result,
        linkedTaskId: await taskId(),
      ),
      InferenceBackfillKind.audioSummary => runner.runAudioSummary(
        audioEntryId: candidate.entryId,
        automationResult: result,
        linkedTaskId: await taskId(),
      ),
    };
  }
}

final inferenceBackfillQueueProvider =
    NotifierProvider<InferenceBackfillQueue, Set<String>>(
      InferenceBackfillQueue.new,
      name: 'inferenceBackfillQueueProvider',
    );
