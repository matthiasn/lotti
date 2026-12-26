import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/glass_strip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/speech/state/recording_homes.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/features/speech/ui/widgets/recording/strip/recording_strip.dart';
import 'package:material_ui/material_ui.dart';

/// What the recording strip's place shows.
enum RecordingStripContent {
  /// Nothing records, nothing was just saved.
  none,

  /// The slim strip of a running take.
  strip,

  /// A take on the strip being stopped and saved: the strip's place held,
  /// inert, until it is saved.
  saving,
}

/// What the strip's place shows now — the one rule the layer draws and the
/// shell reserves room by.
///
/// The strip's place held while a take on it is saved first; then the strip,
/// while a take runs that nothing draws in place — no check-in, and no home of its subject on screen
/// ([takeAwayFromHome]).
final recordingStripContentProvider = Provider<RecordingStripContent>((ref) {
  if (ref.watch(recordingSavingProvider)) return RecordingStripContent.saving;
  // A recorder that could not be built counts as nothing recording, so it
  // never takes the shell down.
  return takeAwayFromHome(ref.watch)
      ? RecordingStripContent.strip
      : RecordingStripContent.none;
}, name: 'recordingStripContentProvider');

/// The shell's one entry point to the recording strip: it shows the strip or
/// nothing, arriving and leaving in the motion tokens' rhythm — at once under
/// reduced motion.
///
/// The shell puts it on the bottom edge — of the phone shell, or of the
/// desktop content column — and pads the pages by [lift]. The strip, and
/// the place it holds while its take saves, run edge to edge with the
/// bottom safe area inside them, like a sticky action bar.
///
/// [showsTake] false draws nothing: the desktop sidebar's activity carries
/// the running take.
class RecordingStripLayer extends ConsumerWidget {
  const new({this.showsTake = true, super.key});

  /// Whether the strip, and its held place while a take saves, are drawn.
  final bool showsTake;

  static const Key layerKey = ValueKey('recording-strip-layer');

  /// How long the strip takes to rise or fall.
  static const Duration motion = MotionDurations.medium1;

  /// The bottom inset the pages keep clear while the place shows [content]:
  /// the strip's whole extent, safe area included, or zero when nothing shows.
  static double lift(BuildContext context, RecordingStripContent content) =>
      content == RecordingStripContent.none
      ? 0
      : RecordingStrip.extent(context);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = showsTake
        ? ref.watch(recordingStripContentProvider)
        : RecordingStripContent.none;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : motion;
    final child = switch (content) {
      RecordingStripContent.none => const SizedBox.shrink(
        key: ValueKey('recording-strip-none'),
      ),
      RecordingStripContent.strip => const RecordingStrip(
        key: ValueKey('recording-strip-content-strip'),
      ),
      // Held, inert and empty, so nothing moves under a second tap.
      RecordingStripContent.saving => AbsorbPointer(
        key: const ValueKey('recording-strip-content-saving'),
        child: DesignSystemGlassStrip(
          child: SizedBox(
            height:
                RecordingStrip.height(context) +
                MediaQuery.paddingOf(context).bottom,
          ),
        ),
      ),
    };
    // Its own Material: the shell puts the strip above the Scaffold, where
    // text would otherwise fall back to the debug underline.
    return Material(
      key: layerKey,
      type: MaterialType.transparency,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: MotionCurves.emphasizedDecelerate,
        switchOutCurve: MotionCurves.standard,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.bottomCenter,
          children: [...previous, ?current],
        ),
        // Inert until it has fully risen: a second tap meant for what was
        // there must not land on what replaced it.
        transitionBuilder: (child, animation) => AnimatedBuilder(
          animation: animation,
          builder: (context, child) => IgnorePointer(
            ignoring: animation.status != AnimationStatus.completed,
            child: child,
          ),
          child: FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.4),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
        ),
        child: child,
      ),
    );
  }
}
