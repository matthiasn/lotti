import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_timer_pill.dart';
import 'package:lotti/features/design_system/components/glass_strip.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recorder_state.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/features/speech/ui/widgets/recording/inline_recorder.dart';
import 'package:lotti/features/speech/ui/widgets/recording/recording_controls.dart';
import 'package:lotti/features/speech/ui/widgets/recording/recording_failure.dart';
import 'package:lotti/features/speech/ui/widgets/recording/strip/recording_strip_leading.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The recording strip: one slim glass band across the bottom edge, on
/// every page away from where the take lives, while a take runs — the
/// leading glyph ([RecordingStripLeading]: the way back, or the live dot),
/// the live level filling the room between it and the controls, discard ✕
/// (asked first), pause, and Stop carrying the running time.
///
/// It wears the sticky action bar's glass ([DesignSystemGlassStrip]), edge
/// to edge with no capsule around it: a shrunk action bar, not a card. No
/// words: the level says the take is live.
///
/// Stop always saves. The row's body — anywhere outside its buttons — takes
/// the user back to where the take started, if there is somewhere to go.
class RecordingStrip extends ConsumerWidget {
  const new({super.key});

  static const Key stripKey = ValueKey('recording-strip');
  static const Key rowKey = ValueKey('recording-strip-row');
  static const Key barsKey = ValueKey('recording-strip-bars');
  static const Key discardKey = ValueKey('recording-strip-discard');
  static const Key pauseKey = ValueKey('recording-strip-pause');
  static const Key stopKey = ValueKey('recording-strip-stop');

  /// The strip's height: room for the controls with `spacing.step2` above
  /// and below — 56 at the default text size — growing with the text scale
  /// the way the island's capsule does, so a caption over a title never
  /// clips.
  static double height(BuildContext context) {
    final tokens = context.designTokens;
    final scaler = MediaQuery.textScalerOf(context);
    final lines = tokens.typography.lineHeight;
    final text =
        scaler.scale(lines.caption).ceilToDouble() +
        scaler.scale(lines.bodySmall).ceilToDouble();
    return math.max(tokens.spacing.step9, text) + tokens.spacing.step2 * 2;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final safe = MediaQuery.paddingOf(context);

    Future<void> back() async {
      final origin = ref.read(audioRecorderControllerProvider).origin;
      final route = ref.read(navServiceProvider).activeRoute;
      if (origin == null || isOnRecordingOrigin(route, origin)) return;
      await ref.read(recordingSessionProvider).returnToOrigin(origin);
    }

    return DesignSystemGlassStrip(
      key: stripKey,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: back,
        child: Padding(
          // The safe areas inside the glass, as the action bar has them:
          // the glass runs into the home indicator's inset and a landscape
          // notch's, the row clear of them.
          padding: EdgeInsets.only(
            left: safe.left + tokens.spacing.step5,
            right: safe.right + tokens.spacing.step5,
            bottom: safe.bottom,
          ),
          child: const RecordingStripRow(),
        ),
      ),
    );
  }

  /// The strip's whole height on screen: its hairline, its row, and the
  /// bottom safe area it reaches into.
  static double extent(BuildContext context) =>
      DesignSystemGlassStrip.hairlineHeight +
      height(context) +
      MediaQuery.paddingOf(context).bottom;
}

/// The strip's one row, with nothing around it: the leading glyph, the
/// level over all the room it leaves, discard, pause, and Stop carrying the
/// running time — [RecordingStrip.height] tall and at most the prose measure
/// wide, centred.
///
/// It watches the recorder through selectors: the status and the running
/// time in whole seconds. The level samples feed only the bars, so a level
/// tick never rebuilds the row.
class RecordingStripRow extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final status = ref.watch(
      audioRecorderControllerProvider.select((state) => state.status),
    );
    // Whole seconds, which is all Stop shows: the recorder advances the
    // progress with every level sample, and the row must not rebuild for
    // each of them.
    final progress = Duration(
      seconds: ref.watch(
        audioRecorderControllerProvider.select(
          (state) => state.progress.inSeconds,
        ),
      ),
    );
    final paused = status == AudioRecorderStatus.paused;
    final gap = SizedBox(width: tokens.spacing.step3);
    final session = ref.read(recordingSessionProvider);
    // The buttons at their own size, which a small phone at a large text size
    // has no room for: the row then shrinks to fit, so Stop is never cut off.
    final fixedWidth =
        tokens.spacing.step9 * 3 +
        tokens.spacing.step3 * 4 +
        DesignSystemTimerPill.heldWidth(
          context,
          DesignSystemTimerPill.elapsedWidthTemplate,
        );
    // At most the prose measure wide, centred: on a wide window the glass
    // runs edge to edge, but the row stays one reading width, under the
    // action bar's centred buttons.
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kProseMeasureWidth),
        child: SizedBox(
          key: RecordingStrip.rowKey,
          height: RecordingStrip.height(context),
          child: LayoutBuilder(
            builder: (context, constraints) => FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: math.max(constraints.maxWidth, fixedWidth),
                height: constraints.maxHeight,
                child: Row(
                  children: [
                    const RecordingStripLeading(),
                    gap,
                    const Expanded(
                      child: RecordingStripBars(key: RecordingStrip.barsKey),
                    ),
                    gap,
                    RecordingRingButton(
                      key: RecordingStrip.discardKey,
                      label: messages.checkInDiscardRecording,
                      icon: LottiIcons.close,
                      onTap: () =>
                          confirmDiscardRecording(context, session.discard),
                    ),
                    gap,
                    const RecordingPauseRing(key: RecordingStrip.pauseKey),
                    gap,
                    RecordingStopPill(
                      key: RecordingStrip.stopKey,
                      paused: paused,
                      progress: progress,
                      progressSemanticsLabel: spokenClockLabel(
                        messages,
                        progress,
                      ),
                      onTap: session.stop,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The strip's level: the recorder's own level line over all the room the
/// row leaves it, held still while the take is paused. The one part of the
/// strip — and of a task bar's recording row — that watches every sample.
class RecordingStripBars extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(audioRecorderControllerProvider);
    return LayoutBuilder(
      builder: (context, constraints) =>
          RecordingLevelLine(state: state, width: constraints.maxWidth),
    );
  }
}

/// Pause, or resume while the take is paused — then the filled accent disc,
/// the one thing to press. The strip's row and a task bar's recording row
/// both carry it.
class RecordingPauseRing extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final paused = ref.watch(
      audioRecorderControllerProvider.select(
        (state) => state.status == AudioRecorderStatus.paused,
      ),
    );
    final recorder = ref.read(audioRecorderControllerProvider.notifier);
    return RecordingRingButton(
      emphasized: paused,
      label: paused
          ? messages.audioRecordingResume
          : messages.audioRecordingPause,
      icon: paused ? LottiIconsFilled.play : LottiIconsFilled.pause,
      solid: true,
      onTap: () => paused ? recorder.resume() : recorder.pause(),
    );
  }
}
