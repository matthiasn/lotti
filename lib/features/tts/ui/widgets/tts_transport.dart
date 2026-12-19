import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/buttons/ds_ai_disc_button.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/components/progress_bars/audio_progress_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/model/tts_settings.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/features/tts/state/tts_settings_controller.dart';
import 'package:lotti/features/tts/ui/widgets/tts_speed_selector.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// How far the skip controls jump.
const ttsSkipStep = Duration(seconds: 15);

/// Where a [TtsTransport] stands: [rail] fits a card's header, [dock] sits
/// under the read-along text on the companion's stage with a scrub bar.
enum TtsTransportLayout { rail, dock }

/// The controls for reading [sourceId] aloud, bound to the app-wide
/// [TtsPlaybackController].
///
/// Idle, it is one control that starts the reading ([onPlay]) and says how
/// long it runs ([estimate]), or offers it again right after it finished.
/// Once [sourceId] holds the voice it shows back and forward by 15 seconds,
/// pause and continue with the progress ring, the speed and the time. A
/// reading still being made has skips disabled, and its play control
/// cancels it; while the clip is still growing the length is an estimate,
/// marked with "~".
class TtsTransport extends ConsumerWidget {
  const new({
    required this.sourceId,
    required this.onPlay,
    required this.estimate,
    this.layout = TtsTransportLayout.rail,
    super.key,
  });

  final String sourceId;

  /// Starts the reading, typically `controller.speak(sourceId: …)`.
  final void Function(TtsPlaybackController controller) onPlay;

  /// About how long the reading runs, for the idle control.
  final Duration estimate;

  final TtsTransportLayout layout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playback = ref.watch(ttsPlaybackControllerProvider);
    final controller = ref.read(ttsPlaybackControllerProvider.notifier);
    final active = playback.isActiveFor(sourceId);
    Future<void> start() async {
      // `speak` ignores a request while another source holds the voice: this
      // tap takes it over, and the reading it replaces is forgotten.
      if (ref.read(ttsPlaybackControllerProvider).isBusy) {
        await controller.stop();
        if (!context.mounted) return;
      }
      onPlay(controller);
    }

    if (!active && layout == TtsTransportLayout.rail) {
      return _StartPill(
        again: playback.finishedSourceId == sourceId,
        estimate: estimate,
        onTap: start,
      );
    }
    final preparing =
        active &&
        (playback.status == TtsPlaybackStatus.synthesizing ||
            playback.status == TtsPlaybackStatus.downloadingModel);
    final playing = active && playback.status == TtsPlaybackStatus.playing;
    final paused = active && playback.status == TtsPlaybackStatus.paused;
    final canSkip = playing || paused;
    final duration = playback.duration;
    final position = playback.position;
    final progress = canSkip && duration > Duration.zero
        ? position.inMilliseconds / duration.inMilliseconds
        : null;

    final messages = context.messages;
    final dock = layout == TtsTransportLayout.dock;
    // Solid marks, as media controls are; a reading being made shows the
    // stop its tap does, the spinning ring saying it is being made.
    final main = _PlayPause(
      large: dock,
      icon: preparing
          ? LottiIconsFilled.square
          : playing
          ? LottiIconsFilled.pause
          : LottiIconsFilled.play,
      label: preparing
          ? messages.aiSummaryPreparingTooltip
          : playing
          ? messages.readAloudPause
          : paused
          ? messages.readAloudContinue
          : (playback.finishedSourceId == sourceId
                ? messages.readAloudPlayAgain
                : messages.aiSummaryPlayTooltip),
      preparing: preparing,
      // The dock's scrub bar already says how far it is.
      progress: dock ? null : progress,
      onPressed: preparing
          ? controller.stop
          : playing
          ? controller.pause
          : paused
          ? controller.resume
          : start,
    );
    final back = _SkipButton(
      large: dock,
      forward: false,
      onPressed: canSkip ? () => controller.skip(-ttsSkipStep) : null,
    );
    final forward = _SkipButton(
      large: dock,
      forward: true,
      onPressed: canSkip ? () => controller.skip(ttsSkipStep) : null,
    );
    const speed = TtsSpeedChip();
    final spacing = context.designTokens.spacing;

    if (layout == TtsTransportLayout.rail) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: spacing.step1,
        children: [
          back,
          main,
          forward,
          speed,
          _TimeText(playback: playback, active: canSkip),
        ],
      );
    }
    final style = context.designTokens.typography.styles.others.caption
        .copyWith(
          color: context.designTokens.colors.aiCard.metaText,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    final remaining = duration > position ? duration - position : Duration.zero;
    final estimated = canSkip && !playback.durationIsFinal ? '~' : '';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AudioProgressBar(
          progress: canSkip ? position : Duration.zero,
          buffered: canSkip ? playback.available ?? duration : Duration.zero,
          total: canSkip ? duration : Duration.zero,
          onSeek: controller.seekTo,
          enabled: canSkip,
          semanticLabel: messages.readAloudPosition,
        ),
        Row(
          children: [
            _SteadyText(
              _clock(canSkip ? position : Duration.zero),
              widest: _widest(canSkip ? duration : estimate),
              style: style,
              alignment: AlignmentDirectional.centerStart,
            ),
            const Spacer(),
            speed,
            const Spacer(),
            _SteadyText(
              canSkip
                  ? '−$estimated${_clock(remaining)}'
                  : '~${_clock(estimate)}',
              widest: '−~${_widest(canSkip ? duration : estimate)}',
              style: style,
              alignment: AlignmentDirectional.centerEnd,
            ),
          ],
        ),
        SizedBox(height: spacing.step2),
        // Scaled down rather than overflowing in a narrow pane.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: spacing.step4,
            children: [back, main, forward],
          ),
        ),
      ],
    );
  }
}

/// `m:ss`, or `h:mm:ss` past an hour.
String _clock(Duration d) {
  final s = d.inSeconds;
  final mmss = '${(s ~/ 60) % 60}:${(s % 60).toString().padLeft(2, '0')}';
  if (s < 3600) return mmss;
  return '${s ~/ 3600}:${mmss.padLeft(5, '0')}';
}

/// [d] as [_clock] writes it, every digit a zero: with tabular figures, as
/// wide as any time up to [d].
String _widest(Duration d) => _clock(d).replaceAll(RegExp(r'\d'), '0');

/// [text], kept as wide as [widest] would be, so a time that gains a digit
/// never moves what stands beside it.
class _SteadyText extends StatelessWidget {
  const new(
    this.text, {
    required this.widest,
    required this.style,
    required this.alignment,
  });

  final String text;
  final String widest;
  final TextStyle style;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: alignment,
    children: [
      Visibility(
        visible: false,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: Text(widest, style: style),
      ),
      Text(text, style: style),
    ],
  );
}

/// "0:42 / 2:10" on the rail, with "~" before an estimated length.
class _TimeText extends StatelessWidget {
  const new({required this.playback, required this.active});

  final TtsPlaybackState playback;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final estimated = playback.durationIsFinal ? '' : '~';
    final longest = playback.position > playback.duration
        ? playback.position
        : playback.duration;
    return Padding(
      padding: EdgeInsets.only(left: tokens.spacing.step1),
      child: _SteadyText(
        active
            ? '${_clock(playback.position)} / '
                  '$estimated${_clock(playback.duration)}'
            : '…',
        widest: '${_widest(longest)} / ~${_widest(longest)}',
        style: tokens.typography.styles.others.caption.copyWith(
          color: tokens.colors.aiCard.metaText,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        alignment: AlignmentDirectional.centerStart,
      ),
    );
  }
}

/// The idle rail: "Listen · about 2 min", or "Play again" right after the
/// reading finished.
class _StartPill extends StatelessWidget {
  const new({
    required this.again,
    required this.estimate,
    required this.onTap,
  });

  final bool again;
  final Duration estimate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final minutes = (estimate.inSeconds / 60).ceil().clamp(1, 999);
    final label = again
        ? context.messages.readAloudPlayAgain
        : context.messages.readAloudListen(minutes);
    return Semantics(
      button: true,
      label: label,
      // Its own tap: the excluded ink would otherwise take it along.
      onTap: onTap,
      excludeSemantics: true,
      child: DsQuietInk(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        builder: (context, highlighted) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DsAiDiscButton.hitSize),
          child: Center(
            widthFactor: 1,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: ai.subtleWash,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: highlighted ? ai.border : ai.subtleBorder,
                  ),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.spacing.step3,
                  vertical: tokens.spacing.step2,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: tokens.spacing.step2,
                  children: [
                    Icon(
                      again ? LottiIcons.replay : LottiIcons.volume,
                      size: IconSizes.s,
                      color: highlighted ? ai.bodyText : ai.metaText,
                    ),
                    Text(
                      label,
                      style: tokens.typography.styles.others.caption.copyWith(
                        color: highlighted ? ai.bodyText : ai.metaText,
                      ),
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

/// Pause or continue: the only violet on the transport, with the reading's
/// progress as its ring. [large] is the stage's 60 px control.
class _PlayPause extends StatelessWidget {
  const new({
    required this.large,
    required this.icon,
    required this.label,
    required this.preparing,
    required this.progress,
    required this.onPressed,
  });

  final bool large;
  final IconData icon;
  final String label;
  final bool preparing;
  final double? progress;
  final VoidCallback onPressed;

  /// The stage's play control, larger than the 44 px rail so it leads.
  static const double _largeSize = 60;

  @override
  Widget build(BuildContext context) {
    final ai = context.designTokens.colors.aiCard;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final ring = CircularProgressIndicator(
      strokeWidth: BorderWidths.emphasis,
      value: preparing ? (reduceMotion ? 1.0 : null) : (progress ?? 0),
      color: ai.accent,
      backgroundColor: ai.borderSoft,
    );
    if (!large) {
      return DsAiDiscButton(
        icon: icon,
        label: label,
        onPressed: onPressed,
        active: true,
        ring: ring,
      );
    }
    // The ring only while the reading is made: playing, the bar says where.
    const ringSize = _largeSize + 2 * BorderWidths.emphasis;
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: DsQuietInk(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          builder: (context, highlighted) => SizedBox.square(
            dimension: ringSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (preparing)
                  SizedBox.square(dimension: ringSize, child: ring),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: highlighted ? ai.border : ai.accent,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(
                    dimension: _largeSize,
                    child: _Glyph(
                      icon,
                      size: IconSizes.l,
                      color: ai.background,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Back or forward by [ttsSkipStep]: the turn arrow with "15" beside it,
/// as no glyph says it alone. Disabled while [onPressed] is null.
class _SkipButton extends StatelessWidget {
  const new({
    required this.large,
    required this.forward,
    required this.onPressed,
  });

  /// The stage's dock, where the arrow matches the larger play control.
  final bool large;
  final bool forward;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final label = forward
        ? context.messages.readAloudForward
        : context.messages.readAloudBack;
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: DsQuietInk(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          builder: (context, highlighted) {
            final color = !enabled
                ? ai.faintMeta
                : (highlighted ? ai.bodyText : ai.metaText);
            // The step beside the arrow, not inside it: the arrow's barb
            // turns into the ring and would touch it.
            final arrow = Transform.flip(
              flipX: forward,
              child: Icon(
                LottiIcons.replay,
                size: large ? IconSizes.m : IconSizes.s,
                color: color,
              ),
            );
            final step = Text(
              '${ttsSkipStep.inSeconds}',
              style: tokens.typography.styles.others.caption.copyWith(
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            );
            return ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: DsAiDiscButton.hitSize,
                minHeight: DsAiDiscButton.hitSize,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: tokens.spacing.step1,
                children: forward ? [step, arrow] : [arrow, step],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The reading speed, "1×"; a tap steps through [kTtsSpeedSequence] and
/// wraps around after the fastest.
class TtsSpeedChip extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final speed = ref.watch(
      ttsSettingsControllerProvider.select((s) => s.speed),
    );
    final text = '${TtsSpeedSelector.formatSpeed(speed)}×';
    final label = context.messages.readAloudSpeed(
      TtsSpeedSelector.formatSpeed(speed),
    );
    final index = kTtsSpeedSequence.indexOf(speed);
    final next = kTtsSpeedSequence[(index + 1) % kTtsSpeedSequence.length];
    void cycle() =>
        ref.read(ttsSettingsControllerProvider.notifier).setSpeed(next);
    return Semantics(
      button: true,
      label: label,
      onTap: cycle,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: DsQuietInk(
          customBorder: const StadiumBorder(),
          onTap: cycle,
          builder: (context, highlighted) => ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: DsAiDiscButton.hitSize,
              minHeight: DsAiDiscButton.hitSize,
            ),
            // Quietly outlined, like the Listen pill: a setting to tap.
            child: Center(
              widthFactor: 1,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: highlighted ? ai.border : ai.subtleBorder,
                    ),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: tokens.spacing.step3,
                    vertical: tokens.spacing.step1,
                  ),
                  child: Text(
                    text,
                    style: tokens.typography.styles.others.caption.copyWith(
                      color: highlighted ? ai.bodyText : ai.metaText,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// [icon] at [size], the play triangle moved right to its optical centre:
/// its mass sits left of the glyph's box.
class _Glyph extends StatelessWidget {
  const new(this.icon, {required this.size, required this.color});

  final IconData icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final glyph = Icon(icon, size: size, color: color);
    if (icon != LottiIconsFilled.play) return glyph;
    // Lucide's play spans x 5–20 of 24, its centroid about 2 units left of
    // centre.
    return Transform.translate(offset: Offset(size / 12, 0), child: glyph);
  }
}
