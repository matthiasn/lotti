import 'package:clock/clock.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/ai/services/audio_transcription_service.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/services/day_audio_review_fence.dart';
import 'package:lotti/features/daily_os_next/services/day_audio_transcript_writer.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_outbox_processor.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_outbox_repair.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_outbox_repository.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_runtime.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_inference_providers.dart';
import 'package:lotti/features/daily_os_next/state/selected_date_provider.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/logging_domains.dart';
import 'package:lotti/utils/network_reachability.dart';

final Provider<DayProcessingOutboxRepository>
dayProcessingOutboxRepositoryProvider = Provider((ref) {
  return getIt<DayProcessingOutboxRepository>();
});

final Provider<DayProcessingOutboxProcessor>
dayProcessingOutboxProcessorProvider = Provider((ref) {
  final transcriber = ref.watch(audioTranscriptionServiceProvider);
  final writer = ref.watch(dayAudioTranscriptWriterProvider);
  Future<DailyOsTranscriptionTarget?> transcriptionTarget() async {
    try {
      return await ref.read(dailyOsTranscriptionTargetProvider.future);
    } catch (_) {
      // Profile resolution is best-effort; discovery still applies.
      return null;
    }
  }

  return DayProcessingOutboxProcessor(
    repository: ref.watch(dayProcessingOutboxRepositoryProvider),
    // Claim the day the user is actually looking at first. `ref.read`, not
    // `watch`: navigating between days must not tear down and rebuild the
    // long-lived runtime, and the resolver runs per claim so the current
    // selection is picked up on the next job either way.
    priority: () {
      final selected = ref.read(dailyOsNextSelectedDateProvider);
      final today = clock.now();
      return DayProcessingClaimPriority(
        dayIds: [
          dayAgentIdForDate(selected),
          dayAgentIdForDate(today),
          dayAgentIdForDate(today.add(const Duration(days: 1))),
        ],
        agingCutoff: today.subtract(dayProcessingPriorityAging),
      );
    },
    // Resolve the planner profile's transcription slot per attempt so a
    // configuration change between retries takes effect immediately;
    // discovery remains the fallback when no profile slot exists.
    transcribe: (audioPath) async => transcriber.transcribe(
      audioPath,
      target: await transcriptionTarget(),
    ),
    // Proposed here rather than with the words, so an attempt that resumes
    // from words already heard still asks the user about them.
    attachTranscript: (job, transcript) async => writer.attach(
      job: job,
      transcript: transcript,
      corrections: await proposeHeardCorrections(
        transcriber: transcriber,
        transcript: transcript,
        heardBy: await transcriptionTarget(),
        correctionTarget: () =>
            ref.read(dailyOsTranscriptCorrectionTargetProvider.future),
      ),
    ),
    isOnline: () => dayProcessingIsOnline(Connectivity().checkConnectivity),
  );
});

/// How long the connectivity preflight may take before processing stops
/// waiting for it.
const dayProcessingConnectivityTimeout = Duration(seconds: 5);

/// Whether a Daily OS job should attempt its network work now.
///
/// The preflight only saves a doomed attempt, so it fails **open**: when the
/// platform cannot answer — on Linux without NetworkManager the check throws
/// `DBusServiceUnknownException`, and a stalled D-Bus call never returns — the
/// job proceeds, and a real outage still surfaces from the request itself as
/// a classified network failure. Failing closed instead parked every
/// transcription on such a device behind a network it already had.
Future<bool> dayProcessingIsOnline(
  Future<List<ConnectivityResult>> Function() check, {
  Duration timeout = dayProcessingConnectivityTimeout,
}) async {
  try {
    return reachesNetwork(await check().timeout(timeout));
  } on Object {
    return true;
  }
}

final Provider<DayAudioTranscriptWriter> dayAudioTranscriptWriterProvider =
    Provider((ref) {
      return DayAudioTranscriptWriter(
        journalDb: getIt(),
        persistenceLogic: ref.read(persistenceLogicProvider),
      );
    });

/// Long-lived fence that terminalizes pending transcription jobs once their
/// recording carries user-reviewed text saved through the inline editor.
final Provider<DayAudioReviewFence> dayAudioReviewFenceProvider = Provider((
  ref,
) {
  final fence = DayAudioReviewFence(
    updates: getIt<UpdateNotifications>().updateStream,
    outbox: ref.watch(dayProcessingOutboxRepositoryProvider),
    journalDb: getIt(),
  )..start();
  ref.onDispose(fence.dispose);
  return fence;
});

final Provider<DayProcessingRuntime> dayProcessingRuntimeProvider = Provider((
  ref,
) {
  final processor = ref.watch(dayProcessingOutboxProcessorProvider);
  final outbox = ref.watch(dayProcessingOutboxRepositoryProvider);
  ref.watch(dayAudioReviewFenceProvider);
  final vectorClockService = ref.read(vectorClockServiceProvider);
  final runtime = DayProcessingRuntime(
    repository: outbox,
    drain: processor.drain,
    onRepairFailed: (error, stackTrace) => ref
        .read(domainLoggerProvider)
        .error(
          LogDomain.agentRuntime,
          error,
          stackTrace: stackTrace,
          message:
              'Daily OS outbox maintenance failed; retrying on the next pass',
          subDomain: 'dayProcessingRepair',
        ),
    // Retention (ADR 0044 decision 5) runs once per start rather than owning a
    // scheduler: terminal ledger rows past the window go, pending work never
    // does regardless of age. A partial prune is harmless — the remainder is
    // collected on the next start.
    prune: () => outbox.pruneTerminalBefore(
      clock.now().subtract(dayProcessingLedgerRetention),
    ),
    repair: () async {
      final currentHostId = await vectorClockService.getHost();
      return DayProcessingOutboxRepair(
        repository: outbox,
        journalDb: getIt(),
        assetRoot: getIt(),
        currentHostId: currentHostId,
      ).repair();
    },
  )..start();
  ref.onDispose(runtime.dispose);
  return runtime;
});
