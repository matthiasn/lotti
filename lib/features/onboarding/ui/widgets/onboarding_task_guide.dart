import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/onboarding_event.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/onboarding/model/onboarding_task_guide_phase.dart';
import 'package:lotti/features/onboarding/state/onboarding_task_guide_providers.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_companion.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_speech_bubble.dart';
import 'package:lotti/features/tasks/ui/widgets/task_page_guide.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The last step of onboarding, on the real task page: the companion beside
/// a few words about the task she and the user are looking at.
///
/// It is the only thing onboarding adds to the page. The task is a task like
/// any other, and everything the guide talks about — the microphone in the
/// action bar, the recorder, the title the task agent writes — is the page's
/// own. The guide follows along ([onboardingTaskGuidePhaseProvider]): she
/// points at the first action while the task is empty, listens while a take
/// runs, thinks while the recording becomes a task and celebrates once it
/// has a title, where "Got it" sends her away. The close button does the
/// same at any point, and leaves the task as it is.
///
/// Stood on the page through [TaskPageGuide] by [showOnboardingTaskGuide].
class OnboardingTaskGuide extends ConsumerStatefulWidget {
  const new({
    required this.taskId,
    this.onEvent,
    super.key,
  });

  final String taskId;

  /// Receives each funnel event the task's progress stands for, once
  /// ([OnboardingTaskGuideFunnel]). Null where nothing is measured.
  final void Function(OnboardingEventName event)? onEvent;

  /// The figure's box: the bust framing is square.
  @visibleForTesting
  static const figureKey = ValueKey<String>('onboarding-task-guide-figure');

  @override
  ConsumerState<OnboardingTaskGuide> createState() =>
      _OnboardingTaskGuideState();
}

class _OnboardingTaskGuideState extends ConsumerState<OnboardingTaskGuide> {
  String get taskId => widget.taskId;

  @override
  void initState() {
    super.initState();
    // Counted on arrival too: the page may have been away while the task
    // moved on.
    _record();
  }

  @override
  Widget build(BuildContext context) {
    // Counted off the task as a whole, not the phase alone: a title can
    // land while a take runs, and what is linked under a task that has just
    // come back resolves after its phase does.
    ref
      ..listen(onboardingTaskGuidePhaseProvider(taskId), (_, _) => _record())
      ..listen(onboardingTaskHasTitleProvider(taskId), (_, _) => _record())
      ..listen(
        onboardingTaskHasRecordingProvider(taskId),
        (_, _) => _record(),
      );
    final phase = ref.watch(onboardingTaskGuidePhaseProvider(taskId));
    final messages = context.messages;
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final title = _title(messages, phase);
    final text = _text(messages, phase);

    void dismiss() => ref.read(taskPageGuideProvider.notifier).dismiss(taskId);

    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.colors.background.level02,
          borderRadius: BorderRadius.circular(tokens.radii.l),
          border: Border.all(color: tokens.colors.decorative.level01),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: spacing.step4,
            top: spacing.step2,
            bottom: spacing.step4,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: spacing.step3),
                child: SizedBox.square(
                  key: OnboardingTaskGuide.figureKey,
                  dimension: spacing.step11,
                  child: OnboardingCompanion(
                    beat: OnboardingCompanionBeat.of(phase),
                    // Nothing while a take runs, so she never talks into
                    // the recording.
                    line: phase == OnboardingTaskGuidePhase.listening
                        ? null
                        : '$title $text',
                    framing: CompanionFraming.bust,
                  ),
                ),
              ),
              SizedBox(width: spacing.step4),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: spacing.step3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: tokens.typography.styles.subtitle.subtitle1
                            .copyWith(color: tokens.colors.text.highEmphasis),
                      ),
                      SizedBox(height: spacing.step2),
                      Text(
                        text,
                        style: OnboardingSpeechBubble.bodyStyle(tokens),
                      ),
                      if (phase == OnboardingTaskGuidePhase.created) ...[
                        SizedBox(height: spacing.step3),
                        DesignSystemButton(
                          label: messages.onboardingTaskGuideDismiss,
                          onPressed: dismiss,
                          variant: DesignSystemButtonVariant.secondary,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: dismiss,
                iconSize: spacing.step5,
                color: tokens.colors.text.mediumEmphasis,
                icon: const Icon(LottiIcons.close),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Hands on the funnel events the task's state now stands for.
  void _record() {
    ref
        .read(onboardingTaskGuideFunnelProvider(taskId))
        .advance(
          ref.read(onboardingTaskGuidePhaseProvider(taskId)),
          hasTitle: ref.read(onboardingTaskHasTitleProvider(taskId)),
          hasRecording: ref.read(onboardingTaskHasRecordingProvider(taskId)),
        )
        .forEach(widget.onEvent ?? (_) {});
  }

  String _title(AppLocalizations messages, OnboardingTaskGuidePhase phase) =>
      switch (phase) {
        OnboardingTaskGuidePhase.invite =>
          messages.onboardingTaskGuideInviteTitle,
        OnboardingTaskGuidePhase.listening =>
          messages.onboardingTaskGuideListeningTitle,
        OnboardingTaskGuidePhase.thinking => messages.onboardingCaptureThinking,
        OnboardingTaskGuidePhase.created =>
          messages.onboardingFirstTaskCreatedTitle,
      };

  String _text(
    AppLocalizations messages,
    OnboardingTaskGuidePhase phase,
  ) => switch (phase) {
    // Points at the action bar's microphone: the one way to record that
    // every task has, with or without an agent on it.
    OnboardingTaskGuidePhase.invite => messages.onboardingTaskGuideInviteText,
    OnboardingTaskGuidePhase.listening =>
      messages.onboardingTaskGuideListeningText,
    OnboardingTaskGuidePhase.thinking =>
      messages.onboardingTaskGuideThinkingText,
    OnboardingTaskGuidePhase.created => messages.onboardingTaskGuideCreatedText,
  };
}

/// Stands onboarding's guide on [taskId]'s page, where it stays until it is
/// dismissed or the app is closed.
void showOnboardingTaskGuide(
  TaskPageGuideController guides, {
  required String taskId,
  void Function(OnboardingEventName event)? onEvent,
}) => guides.show(
  taskId: taskId,
  builder: (_) => OnboardingTaskGuide(taskId: taskId, onEvent: onEvent),
);
