import 'package:lotti/features/daily_os_next/state/capture_controller.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Circular voice button that anchors the capture surfaces.
///
/// Visual states, driven by [CapturePhase]:
/// - **idle / error** — solid teal disc + mic glyph, resting
///   concentric frames.
/// - **listening** — the filled disc drops away and the stop square is
///   drawn in the button's own teal (an inverted stop mark) inside a ring
///   frame (tap = stop recording). The ring, and the core where the host
///   paints one, swell with the live voice level.
/// - **transcribing** — dimmed button while the recording is converted to
///   text; tapping is a no-op at the controller level.
/// - **captured** — mic glyph again (tap = discard and re-record).
///
/// Presses scale the core down and release it with a slight overshoot, the
/// ink ripple is painted *above* the fill so it is actually visible, and
/// glyph changes cross-fade.
///
/// Pure presentation. The parent calls [onTap] which delegates to
/// `CaptureController.toggle()`.
class VoiceButton extends StatefulWidget {
  const VoiceButton({
    required this.phase,
    required this.onTap,
    required this.semanticLabel,
    this.size = 96,
    this.dbfs = CaptureState.defaultDbfs,
    this.dbfsFloor = CaptureState.defaultDbfs,
    this.listeningCoreColor,
    super.key,
  });

  @visibleForTesting
  static const coreButtonKey = ValueKey<String>('daily-os-voice-button-core');

  @visibleForTesting
  static const fieldKey = ValueKey<String>('daily-os-voice-button-field');

  @visibleForTesting
  static const listeningFrameKey = ValueKey<String>(
    'daily-os-voice-button-listening-frame',
  );

  @visibleForTesting
  static const restingFrameKey = ValueKey<String>(
    'daily-os-voice-button-resting-frame',
  );

  /// Key on the [AnimatedScale] that carries the press feedback, so tests
  /// can assert the pressed scale.
  @visibleForTesting
  static const pressScaleKey = ValueKey<String>(
    'daily-os-voice-button-press-scale',
  );

  @visibleForTesting
  static const listeningFrameSizeScale = 1.42;

  @visibleForTesting
  static const restingFrameSizeScale = 1.34;

  /// Scale applied to the core while pressed.
  @visibleForTesting
  static const pressedScale = 0.9;

  /// Resting scale of the core while listening: the disc steps back inside
  /// its frame and swells from here with the voice level.
  @visibleForTesting
  static const listeningCoreScale = 0.86;

  /// How far the core swells from [listeningCoreScale] at full voice
  /// level.
  @visibleForTesting
  static const listeningSwellSpan = 0.10;

  /// The layout field reserves the listening frame plus a little clearance.
  static double fieldSizeFor(double buttonSize) =>
      listeningFrameSizeFor(buttonSize) + 16;

  @visibleForTesting
  static double listeningFrameSizeFor(double buttonSize) =>
      buttonSize * listeningFrameSizeScale;

  @visibleForTesting
  static double restingFrameSizeFor(double buttonSize) =>
      buttonSize * restingFrameSizeScale;

  /// The current Capture phase. Drives the glyph and the listening frame.
  final CapturePhase phase;

  final VoidCallback? onTap;

  /// Used by screen readers; the button has no visible label.
  final String semanticLabel;

  /// Diameter of the tappable record button in logical pixels.
  final double size;

  /// Latest recorder amplitude in dBFS. Drives the core's swell while
  /// listening.
  final double dbfs;

  /// Floor used to normalize [dbfs] into the core's swell.
  final double dbfsFloor;

  /// Optional host surface behind the inverted stop mark while listening.
  ///
  /// Capture and Refine leave the center transparent so the surrounding page
  /// shows through. The light onboarding panel supplies its raised surface
  /// token so the otherwise-white center remains visibly button-shaped.
  final Color? listeningCoreColor;

  @override
  State<VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends State<VoiceButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  /// Voice-coupled core scale. While listening the disc rests at
  /// [VoiceButton.listeningCoreScale] and swells toward
  /// `listeningCoreScale + listeningSwellSpan` with the live dBFS, so the
  /// core never reads dead while recording. 1.0 in every other phase.
  double get _voiceScale {
    if (widget.phase != CapturePhase.listening) return 1;
    final floor = widget.dbfsFloor;
    final norm = floor >= 0
        ? 0.0
        : ((widget.dbfs - floor) / -floor).clamp(0.0, 1.0);
    return VoiceButton.listeningCoreScale +
        VoiceButton.listeningSwellSpan * norm;
  }

  IconData get _glyph => switch (widget.phase) {
    CapturePhase.listening => LottiIcons.stop,
    CapturePhase.idle ||
    CapturePhase.error ||
    CapturePhase.transcribing ||
    CapturePhase.captured => LottiIcons.mic,
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final teal = tokens.colors.interactive.enabled;
    final onTeal = tokens.colors.text.onInteractiveAlert;
    final size = widget.size;
    final fieldSize = VoiceButton.fieldSizeFor(size);
    final listeningFrameSize = VoiceButton.listeningFrameSizeFor(size);
    final restingFrameSize = VoiceButton.restingFrameSizeFor(size);
    final showRestingFrame =
        widget.phase == CapturePhase.idle || widget.phase == CapturePhase.error;
    final dimmed = widget.phase == CapturePhase.transcribing;
    // After capture the button is demoted to an outline: talking is no longer
    // the primary action (the advance CTA is), so the full teal fill would
    // shout over it.
    final outlined = widget.phase == CapturePhase.captured;
    // While listening the filled disc drops away and the stop glyph carries
    // the button's own teal — an inverted stop mark inside its frame, rather
    // than a light glyph punched out of a teal disc.
    final listening = widget.phase == CapturePhase.listening;
    final glyphColor = outlined || listening ? teal : onTeal;
    // Without the disc behind it the inverted stop mark reads small, so it is
    // drawn larger than the mic glyph (about halfway to filling the button); the
    // core's circular clip is dropped while listening so the larger square's
    // corners are not shaved.
    final glyphSize = size * (listening ? 0.57 : 0.38);
    final coreDecoration = outlined
        ? BoxDecoration(
            shape: BoxShape.circle,
            color: teal.withValues(alpha: 0.08),
            border: Border.all(color: teal.withValues(alpha: 0.55), width: 1.5),
          )
        : listening
        ? BoxDecoration(
            shape: BoxShape.circle,
            color: widget.listeningCoreColor,
          )
        : BoxDecoration(
            shape: BoxShape.circle,
            // Flat brand disc — the one gradient in the system read as a
            // different material from everything else, especially in the
            // light theme.
            color: teal,
            boxShadow: const [
              BoxShadow(
                color: Color(0x24000000),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          );

    final interactive = widget.onTap != null;
    return Semantics(
      button: interactive,
      enabled: interactive,
      label: widget.semanticLabel,
      child: SizedBox(
        key: VoiceButton.fieldKey,
        width: fieldSize,
        height: fieldSize,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (widget.phase == CapturePhase.listening)
              ExcludeSemantics(
                child: _ListeningFrame(
                  // The ring swells with the voice level up to its full
                  // size, so the level stays visible on hosts whose core
                  // is transparent.
                  diameter:
                      listeningFrameSize *
                      _voiceScale /
                      (VoiceButton.listeningCoreScale +
                          VoiceButton.listeningSwellSpan),
                  color: teal,
                ),
              ),
            if (showRestingFrame)
              ExcludeSemantics(
                child: _RestingFrame(
                  diameter: restingFrameSize,
                  color: teal,
                ),
              ),
            // Press + swell feedback, all SIZE-based: the disc's painted
            // diameter animates (crisp anti-aliased circle at every size)
            // instead of raster-scaling a fixed circle via a transform,
            // which shimmered at the edges. The implicit tween carries press
            // dips and the dBFS voice swell (each tick re-targets it with a
            // short ease — no overshoot there, back-curves jitter under the
            // amplitude stream). The glyph keeps a fixed size — the disc
            // swells around it.
            TweenAnimationBuilder<double>(
              key: VoiceButton.pressScaleKey,
              tween: Tween<double>(
                end: (_pressed ? VoiceButton.pressedScale : 1.0) * _voiceScale,
              ),
              duration: _pressed
                  ? const Duration(milliseconds: 90)
                  : widget.phase == CapturePhase.listening
                  ? const Duration(milliseconds: 130)
                  : const Duration(milliseconds: 240),
              curve: _pressed || widget.phase == CapturePhase.listening
                  ? Curves.easeOutCubic
                  : Curves.easeOutBack,
              builder: (context, target, inner) {
                final diameter = size * target;
                return SizedBox(
                  width: diameter,
                  height: diameter,
                  child: inner,
                );
              },
              child: AnimatedOpacity(
                opacity: dimmed ? 0.55 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Material(
                  color: Colors.transparent,
                  shape: const CircleBorder(),
                  clipBehavior: listening ? Clip.none : Clip.antiAlias,
                  child: Ink(
                    decoration: coreDecoration,
                    child: InkWell(
                      key: VoiceButton.coreButtonKey,
                      onTap: widget.onTap,
                      onTapDown: interactive ? (_) => _setPressed(true) : null,
                      onTapCancel: interactive
                          ? () => _setPressed(false)
                          : null,
                      onTapUp: interactive ? (_) => _setPressed(false) : null,
                      customBorder: const CircleBorder(),
                      splashColor: (outlined || listening ? teal : onTeal)
                          .withValues(alpha: 0.22),
                      highlightColor: (outlined || listening ? teal : onTeal)
                          .withValues(alpha: 0.08),
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                                opacity: animation,
                                child: ScaleTransition(
                                  scale: Tween<double>(
                                    begin: 0.7,
                                    end: 1,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                          child: Icon(
                            _glyph,
                            key: ValueKey<IconData>(_glyph),
                            size: glyphSize,
                            color: glyphColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListeningFrame extends StatelessWidget {
  const _ListeningFrame({
    required this.diameter,
    required this.color,
  });

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: diameter),
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => DecoratedBox(
        key: VoiceButton.listeningFrameKey,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: color.withValues(alpha: color.a * 0.36),
            width: 1.5,
          ),
        ),
        child: SizedBox.square(dimension: value),
      ),
    );
  }
}

class _RestingFrame extends StatelessWidget {
  const _RestingFrame({
    required this.diameter,
    required this.color,
  });

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      key: VoiceButton.restingFrameKey,
      dimension: diameter,
      child: Stack(
        alignment: Alignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: color.withValues(alpha: color.a * 0.16),
              ),
            ),
            child: SizedBox.square(dimension: diameter),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: color.withValues(alpha: color.a * 0.08),
              ),
            ),
            child: SizedBox.square(dimension: diameter * 0.78),
          ),
        ],
      ),
    );
  }
}
