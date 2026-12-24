import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/ai/state/consts.dart';
import 'package:lotti/features/ai/state/inference_status_controller.dart';
import 'package:lotti/features/ai/ui/animation/ai_running_animation.dart';
import 'package:lotti/features/ai/ui/animation/ai_running_label.dart';
import 'package:material_ui/material_ui.dart';

/// The runs an event's bars show: what its photos and voice memos are put
/// through.
const Set<AiResponseType> _aiRunningTypes = {
  AiResponseType.imageAnalysis,
  AiResponseType.audioTranscription,
  AiResponseType.audioSummary,
};

/// The task bar's AI bars, or with [isLabel] their caption, for a run on
/// anything an event holds: a photo analysed, a voice memo transcribed.
class EventAiRunning extends ConsumerWidget {
  const new({
    required this.eventId,
    required this.entryIds,
    this.isLabel = false,
    super.key,
  });

  final String eventId;

  /// Whose runs count: each entry on the event — a recording's transcription is
  /// reported on the recording alone — besides the event, which an image
  /// analysis framed by it reports on too.
  final List<String> entryIds;
  final bool isLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The first with a run in flight, else the event itself. Every id is
    // watched on every build, so the subscriptions never depend on which runs.
    final running = [
      for (final id in [...entryIds, eventId])
        if (ref.watch(
          inferenceRunningControllerProvider((
            id: id,
            responseTypes: _aiRunningTypes,
          )),
        ))
          id,
    ];
    final entryId = running.firstOrNull ?? eventId;
    return isLabel
        ? AiRunningLabel(entryId: entryId, responseTypes: _aiRunningTypes)
        : AiRunningDecoderBars(
            entryId: entryId,
            isInteractive: true,
            responseTypes: _aiRunningTypes,
          );
  }
}
