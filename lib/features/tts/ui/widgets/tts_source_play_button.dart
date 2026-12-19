import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/features/tts/ui/widgets/tts_play_button.dart';
import 'package:material_ui/material_ui.dart';

/// A [TtsPlayButton] bound to the app-wide [TtsPlaybackController] for one
/// [sourceId]: it shows preparing or playing, with progress, only while that
/// source holds the utterance, so controls for other content never animate
/// for it. A tap while idle calls [onPlay], first stopping whatever other
/// source holds the voice; any other tap stops.
///
/// It watches the playback itself, so the progress ring repaints this button
/// rather than whatever hosts it.
class TtsSourcePlayButton extends ConsumerWidget {
  const new({
    required this.sourceId,
    required this.onPlay,
    this.playLabel,
    this.idleIcon,
    super.key,
  });

  final String sourceId;

  /// The idle glyph, when the speaker would be mistaken for a control
  /// beside it; see [TtsPlayButton.idleIcon].
  final IconData? idleIcon;

  /// What the idle control says it plays; a summary when null.
  final String? playLabel;

  /// Starts the utterance, typically `controller.speak(sourceId: …)`.
  final void Function(TtsPlaybackController controller) onPlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playback = ref.watch(ttsPlaybackControllerProvider);
    final active = playback.isActiveFor(sourceId);
    final mode = !active
        ? TtsButtonMode.idle
        : switch (playback.status) {
            TtsPlaybackStatus.downloadingModel ||
            TtsPlaybackStatus.synthesizing => TtsButtonMode.preparing,
            // Paused by another control (the stage's transport): this one
            // still stops it.
            TtsPlaybackStatus.playing ||
            TtsPlaybackStatus.paused => TtsButtonMode.playing,
            _ => TtsButtonMode.idle,
          };
    final durationMs = playback.duration.inMilliseconds;
    final progress = (mode == TtsButtonMode.playing && durationMs > 0)
        ? playback.position.inMilliseconds / durationMs
        : null;
    final controller = ref.read(ttsPlaybackControllerProvider.notifier);
    return TtsPlayButton(
      mode: mode,
      progress: progress,
      playLabel: playLabel,
      idleIcon: idleIcon,
      onPlay: () async {
        // `speak` ignores a request while another source holds the voice:
        // this tap takes it over.
        if (ref.read(ttsPlaybackControllerProvider).isBusy) {
          await controller.stop();
          // The surface may have closed while the voice was stopping.
          if (!context.mounted) return;
        }
        onPlay(controller);
      },
      onStop: controller.stop,
    );
  }
}
