import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/features/ai/state/active_inference_controller.dart';
import 'package:lotti/features/ai/state/inference_error_controller.dart';
import 'package:lotti/features/ai/state/inference_status_controller.dart';
import 'package:lotti/features/ai/state/settings/ai_config_by_type_controller.dart';
import 'package:lotti/features/ai/ui/animation/ai_state_shader_animation.dart';
import 'package:lotti/features/ai/ui/unified_ai_progress_view.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

void _listenForInferenceErrors({
  required BuildContext context,
  required WidgetRef ref,
  required String entryId,
  required Set<AiResponseType> responseTypes,
}) {
  for (final responseType in responseTypes) {
    final provider = inferenceErrorControllerProvider((
      id: entryId,
      aiResponseType: responseType,
    ));
    ref.listen<String?>(provider, (previous, next) {
      final detail = next?.trim();
      if (detail == null ||
          detail.isEmpty ||
          detail == previous ||
          !context.mounted) {
        return;
      }
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: context.messages.commonError,
        description: detail,
        duration: const Duration(seconds: 12),
        replaceCurrent: true,
      );
      Future.microtask(() {
        if (context.mounted) {
          ref.read(provider.notifier).setError(null);
        }
      });
    });
  }
}

/// The shader-based "AI is thinking" decoder bars, gated per entry.
///
/// Watches the inference-running signal for [entryId] / [responseTypes] and
/// drives [AiThinkingShaderPresence] (which owns the fade/scale-in, exit, and
/// collapse-to-zero envelope). When [isInteractive] is true the bars are a
/// button that opens the AI progress view; what is running is said by
/// `AiRunningLabel`, under the host's controls, never over the bars. The
/// `default*` statics expose the shared shader defaults so other surfaces
/// can match this look.
class AiRunningDecoderBars extends ConsumerWidget {
  const AiRunningDecoderBars({
    required this.entryId,
    required this.responseTypes,
    this.height = defaultHeight,
    this.isInteractive = false,
    super.key,
  });

  static const defaultHeight = 34.0;
  static const defaultSpeed = 3.6;
  static const defaultRandomness = 1.0;
  static const defaultAmplitude = 0.7;
  static const defaultPulse = 0.6;
  static const defaultLineCount = 5;
  static const transitionDuration = Duration(milliseconds: 340);

  @visibleForTesting
  static const Key indicatorKey = ValueKey('ai-running-decoder-bars');

  @visibleForTesting
  static double resolveShaderWidth(BoxConstraints constraints, Size mediaSize) {
    if (constraints.hasBoundedWidth) {
      return constraints.maxWidth;
    }

    return mediaSize.width;
  }

  final String entryId;
  final Set<AiResponseType> responseTypes;
  final double height;
  final bool isInteractive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    _listenForInferenceErrors(
      context: context,
      ref: ref,
      entryId: entryId,
      responseTypes: responseTypes,
    );
    // The presence envelope (fade/scale in & out, collapse to zero) lives in
    // [AiThinkingShaderPresence]; here we only feed it the entry's
    // inference-running signal and, when interactive, the tap-to-progress
    // affordance.
    final isRunning = ref.watch(
      inferenceRunningControllerProvider((
        id: entryId,
        responseTypes: responseTypes,
      )),
    );

    final bars = AiThinkingShaderPresence(
      isRunning: isRunning,
      height: height,
      indicatorKey: indicatorKey,
    );

    if (!isInteractive) {
      return bars;
    }

    return Semantics(
      button: true,
      label: context.messages.aiRunningActivityOpenProgress,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => openAiRunningProgress(
          context: context,
          ref: ref,
          entryId: entryId,
          responseTypes: responseTypes,
        ),
        child: bars,
      ),
    );
  }
}

/// Holds back the entry of every [AiThinkingShaderPresence] under it while
/// [held]: bars that are out, or on their way out, stay so until the hold
/// lifts, then grow in; bars in, or on their way in, keep going. A host whose own motion would run into the
/// bars' growth — the task bar's Stop flying home — holds them for it.
class AiRunningHold extends InheritedWidget {
  const AiRunningHold({required this.held, required super.child, super.key});

  final bool held;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AiRunningHold>()?.held ??
      false;

  @override
  bool updateShouldNotify(AiRunningHold oldWidget) => held != oldWidget.held;
}

/// Reusable presence/fade envelope around [AiThinkingLineShader].
///
/// Renders nothing while [isRunning] is false and the exit animation has
/// finished; on `isRunning` → true it fades and scales the shader in over
/// [transitionDuration], and reverses on the way out before collapsing to
/// zero reserved height. The shader amplitude, pulse, and opacity are
/// scaled by the eased presence progress so entry/exit read as a single
/// motion.
///
/// Extracted from [AiRunningDecoderBars] so surfaces that aren't tied to
/// the per-entry inference provider — e.g. the day-planning modal action
/// bar — can show the same "AI is thinking" shader driven by their own
/// busy signal.
class AiThinkingShaderPresence extends StatefulWidget {
  const AiThinkingShaderPresence({
    required this.isRunning,
    this.height = AiRunningDecoderBars.defaultHeight,
    this.speed = AiRunningDecoderBars.defaultSpeed,
    this.amplitude = AiRunningDecoderBars.defaultAmplitude,
    this.randomness = AiRunningDecoderBars.defaultRandomness,
    this.pulse = AiRunningDecoderBars.defaultPulse,
    this.lineCount = AiRunningDecoderBars.defaultLineCount,
    this.transitionDuration = AiRunningDecoderBars.transitionDuration,
    this.primaryColor,
    this.secondaryColor,
    this.indicatorKey,
    super.key,
  });

  final bool isRunning;
  final double height;
  final double speed;
  final double amplitude;
  final double randomness;
  final double pulse;
  final int lineCount;
  final Duration transitionDuration;

  /// Defaults to `tokens.colors.interactive.enabled` when null.
  final Color? primaryColor;

  /// Defaults to `tokens.colors.text.highEmphasis` when null.
  final Color? secondaryColor;

  /// Optional key placed on the animated reserved-height box so hosts can
  /// assert presence/absence in tests.
  final Key? indicatorKey;

  @override
  State<AiThinkingShaderPresence> createState() =>
      _AiThinkingShaderPresenceState();
}

class _AiThinkingShaderPresenceState extends State<AiThinkingShaderPresence>
    with SingleTickerProviderStateMixin {
  late final AnimationController _presenceController;

  bool _buildBars = false;

  /// Whether an [AiRunningHold] above holds the entry back.
  bool _held = false;

  @override
  void initState() {
    super.initState();
    _presenceController = AnimationController(
      vsync: this,
      duration: widget.transitionDuration,
    );
    _presenceController.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && mounted) {
        setState(() => _buildBars = false);
      }
    });

    // Seed the presence for a busy signal that is already true when this
    // widget first mounts — fully shown, without an entry animation.
    if (widget.isRunning) {
      _buildBars = true;
      _presenceController.value = 1;
    }
  }

  /// Reads the [AiRunningHold] above; true when it has just lifted.
  bool _readHold() {
    final wasHeld = _held;
    _held = AiRunningHold.of(context);
    return wasHeld && !_held;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_readHold()) _syncPresence(widget.isRunning);
  }

  @override
  void didUpdateWidget(covariant AiThinkingShaderPresence oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.transitionDuration != oldWidget.transitionDuration) {
      _presenceController.duration = widget.transitionDuration;
    }
    // Read here too: a hold that comes in the same frame as the run would
    // otherwise reach didChangeDependencies only after the bars set off.
    if (_readHold() || widget.isRunning != oldWidget.isRunning) {
      _syncPresence(widget.isRunning);
    }
  }

  @override
  void dispose() {
    _presenceController.dispose();
    super.dispose();
  }

  void _syncPresence(bool isRunning) {
    final presence = _presenceController;
    if (isRunning) {
      if (presence.isForwardOrCompleted) return;
      // Out, or on the way out, and held: the entry waits for the hold.
      if (_held) return;
      if (!_buildBars) {
        setState(() => _buildBars = true);
      }
      presence.forward();
      return;
    }

    // By direction, not value: a run that started and ended within a frame
    // is still at 0 going forward, and must turn back.
    if (presence.isForwardOrCompleted) presence.reverse();
  }

  double get _presenceProgress {
    final value = _presenceController.value.clamp(0.0, 1.0);
    return Curves.easeInOutCubic.transform(value);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final bottomGap = spacing.step2;
    final primary = widget.primaryColor ?? tokens.colors.interactive.enabled;
    final secondary = widget.secondaryColor ?? tokens.colors.text.highEmphasis;

    return AnimatedBuilder(
      animation: _presenceController,
      builder: (context, _) {
        final progress = _presenceProgress;
        final shaderHeight = widget.height * progress;
        if (!_buildBars || shaderHeight < 1) {
          return const SizedBox.shrink();
        }

        return SizedBox(
          key: widget.indicatorKey,
          height: (widget.height + bottomGap) * progress,
          width: double.infinity,
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              height: shaderHeight,
              width: double.infinity,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = AiRunningDecoderBars.resolveShaderWidth(
                    constraints,
                    MediaQuery.sizeOf(context),
                  );
                  return AiThinkingLineShader(
                    width: width,
                    height: shaderHeight,
                    speed: widget.speed,
                    amplitude: widget.amplitude * progress,
                    randomness: widget.randomness,
                    lineCount: widget.lineCount,
                    pulse: widget.pulse * progress,
                    opacity: progress,
                    primaryColor: primary,
                    secondaryColor: secondary,
                    backgroundColor: Colors.transparent,
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Opens the progress view of the run in flight for [entryId], if one of
/// [responseTypes] is running — what a tap on the AI-running bars or on
/// their label does.
Future<void> openAiRunningProgress({
  required BuildContext context,
  required WidgetRef ref,
  required String entryId,
  required Set<AiResponseType> responseTypes,
}) async {
  ActiveInferenceData? activeInference;

  for (final responseType in responseTypes) {
    final inference = ref.read(
      activeInferenceControllerProvider((
        entityId: entryId,
        aiResponseType: responseType,
      )),
    );
    if (inference != null) {
      activeInference = inference;
      break;
    }
  }

  if (activeInference == null) return;

  final prompt = await ref.read(
    aiConfigByIdProvider(activeInference.promptId).future,
  );

  if (prompt == null || prompt is! AiConfigPrompt) return;

  final entityId = activeInference.entityId;
  if (!context.mounted) return;

  await ModalUtils.showSingleSliverPageModal<void>(
    context: context,
    builder: (ctx) => UnifiedAiProgressUtils.progressPage(
      context: ctx,
      prompt: prompt,
      entityId: entityId,
      onTapBack: () => Navigator.of(ctx).pop(),
      showExisting: true,
    ),
  );
}
