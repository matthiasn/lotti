import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/agents/ui/widgets/ai_card_chrome.dart';
import 'package:lotti/features/design_system/components/glass_action_bar.dart';
import 'package:lotti/features/design_system/components/glass_strip.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/state/goal_checkin_panel_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/speech/ui/widgets/recording/action_bar_recording.dart';
import 'package:lotti/features/speech/ui/widgets/recording/glass_record_button.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/image_import.dart';
import 'package:material_ui/material_ui.dart';

/// Resolves the journal row and filing category for voice capture from
/// the goal bar or a question on Today. The shared recording strip owns
/// transport controls when capture starts outside the goal page.
Future<void> startGoalVoiceCheckIn(
  WidgetRef ref, {
  required String agentId,
  String? categoryId,
}) async {
  final target = await _goalCaptureTarget(
    ref,
    agentId: agentId,
    categoryId: categoryId,
  );
  if (target == null) return;
  await ref
      .read(entryCreationServiceProvider)
      .startRecording(linkedId: target.goalId, categoryId: target.categoryId);
}

/// Adds photos to the goal [agentId] coaches, from the picker or, with
/// [paste], from the clipboard. They land on its timeline under the day they
/// were taken.
///
/// No analysis trigger is passed, on purpose: a goal's photos are evidence
/// for the user, and nothing about them goes to a model.
Future<void> addGoalPhotos(
  WidgetRef ref, {
  required String agentId,
  bool paste = false,
}) async {
  final target = await _goalCaptureTarget(ref, agentId: agentId);
  if (target == null || !ref.context.mounted) return;
  if (paste) {
    await ref
        .read(entryCreationServiceProvider)
        .pasteImage(
          ref.context,
          linkedId: target.goalId,
          categoryId: target.categoryId,
        );
  } else {
    await importImagesForPlatform(
      ref.context,
      linkedId: target.goalId,
      categoryId: target.categoryId,
    );
  }
}

/// The goal row something new is linked to, and the category it is filed in.
/// Null when the row could not be read, which the user is told, or when the
/// page went away meanwhile.
Future<({String goalId, String? categoryId})?> _goalCaptureTarget(
  WidgetRef ref, {
  required String agentId,
  String? categoryId,
}) async {
  final context = ref.context;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final failed = context.messages.goalPageLoadFailed;
  String? target;
  try {
    target = await ref.read(goalCaptureTargetProvider(agentId).future);
  } on Object {
    target = null;
  }
  // The page may have gone while the goal row was read.
  if (!context.mounted) return null;
  if (target == null) {
    messenger?.showDesignSystemToast(
      tone: DesignSystemToastTone.error,
      title: failed,
    );
    return null;
  }

  var resolvedCategory = categoryId;
  if (resolvedCategory == null) {
    try {
      resolvedCategory = await ref.read(
        goalCategoryIdProvider(agentId).future,
      );
    } on Object {
      // Filed uncategorized rather than refusing the user's recording.
    }
    if (!context.mounted) return null;
  }
  return (goalId: target, categoryId: resolvedCategory);
}

/// Sticky action bar pinned to the bottom of a goal's page and of its
/// check-in history.
///
/// The goal counterpart of the task, event, entry and project bars: the same
/// glass strip and round buttons. Left to right:
///
/// * **Record a check-in** — the shared [GlassRecordButton]. While a take
///   linked to the goal runs, the mic becomes the Stop of the bar's
///   recording row ([ActionBarRecording]): beside the buttons when the bar
///   has the room, under them when not. The take is linked to the goal row
///   from [goalCaptureTargetProvider], never to the derived id, so it always
///   lands on the goal's timeline. Absent for a goal with the check-in
///   panel, which records in place.
/// * **Write a check-in** — opens the writing sheet ([onWrite]).
/// * **Add** — the rest ([onAdd]): log today, reflect on today. Absent when
///   there is nothing else to add.
///
/// Over the strip, in the agent's violet, floats the agent's open question
/// ([goalOpenQuestionProvider], ADR 0146), so the user answers it the way
/// they check in. It rides the bar's top edge, so it stays above the bar
/// however tall the recording row makes it. Anything the user says after it
/// — a check-in, a chat turn — answers it; the close button puts it away for
/// as long as the page is open, and a new question shows again.
///
/// The host page must use `Scaffold.extendBody: true` so the content paints
/// behind the strip, and keep its last content clear of it.
class GoalActionBar extends ConsumerStatefulWidget {
  const new({
    required this.agentId,
    required this.onWrite,
    this.onAdd,
    this.categoryId,
    super.key,
  });

  /// The agent coaching the goal.
  final String agentId;

  /// Opens the writing sheet.
  final VoidCallback onWrite;

  /// Opens the menu of everything else that can be added. Null hides **+**.
  final VoidCallback? onAdd;

  /// The goal's category, when the host already has it; otherwise the bar
  /// reads it from the goal row when a take starts.
  final String? categoryId;

  @visibleForTesting
  static const Key micKey = ValueKey('goal-action-bar-mic');

  @visibleForTesting
  static const Key writeKey = ValueKey('goal-action-bar-write');

  @visibleForTesting
  static const Key addKey = ValueKey('goal-action-bar-add');

  @visibleForTesting
  static const Key questionKey = ValueKey('goal-action-bar-question');

  @visibleForTesting
  static const Key questionDismissKey = ValueKey(
    'goal-action-bar-question-dismiss',
  );

  @override
  ConsumerState<GoalActionBar> createState() => _GoalActionBarState();
}

class _GoalActionBarState extends ConsumerState<GoalActionBar> {
  /// The id of the question the user put away; a new one shows again, even
  /// in the same words.
  String? _dismissed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final messages = context.messages;
    // Watched so the goal row is resolved, and kept, before the mic is
    // pressed: the tap then starts at once.
    ref.watch(goalCaptureTargetProvider(widget.agentId));
    final goalEntryId = ref.watch(goalEntryIdProvider(widget.agentId));
    final hasPanel = ref.watch(goalJournalProvider(widget.agentId)) != null;
    final question = ref.watch(goalOpenQuestionProvider(widget.agentId));
    final showQuestion =
        question != null &&
        question.text.trim().isNotEmpty &&
        question.id != _dismissed;
    final safeBottomInset = MediaQuery.paddingOf(context).bottom;

    Widget actions(BuildContext context, Widget? mic) => Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: spacing.step4,
      runSpacing: spacing.step4,
      children: [
        ?mic,
        DsGlassRoundButton(
          key: GoalActionBar.writeKey,
          icon: LottiIcons.edit,
          semanticLabel: messages.goalAddWriteCheckIn,
          onPressed: widget.onWrite,
        ),
        if (widget.onAdd case final onAdd?)
          DsGlassRoundButton(
            key: GoalActionBar.addKey,
            icon: LottiIcons.add,
            semanticLabel: messages.goalAddMenuTitle,
            onPressed: onAdd,
          ),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showQuestion)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: spacing.step5,
              end: spacing.step5,
              bottom: spacing.step4,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: kUnifiedGoalsContentMaxWidth,
              ),
              child: _QuestionBubble(
                question: question.text,
                onDismiss: () => setState(() => _dismissed = question.id),
              ),
            ),
          ),
        DesignSystemGlassStrip(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              spacing.step5,
              spacing.step4,
              spacing.step5,
              spacing.step4 + safeBottomInset,
            ),
            // No goal row reachable (the journal stack is down): nothing a
            // take could be linked to, so no mic. Nor for a goal whose
            // check-in panel records, under the name of the day.
            child: goalEntryId == null || hasPanel
                ? actions(context, null)
                : ActionBarRecording(
                    linkedId: goalEntryId,
                    mic: GlassRecordButton(
                      key: GoalActionBar.micKey,
                      linkedId: goalEntryId,
                      onPressed: () => startGoalVoiceCheckIn(
                        ref,
                        agentId: widget.agentId,
                        categoryId: widget.categoryId,
                      ),
                    ),
                    actions: actions,
                  ),
          ),
        ),
      ],
    );
  }
}

/// The agent's question, in the agent's own card — its violet, so the user
/// is never answering a prompt that looks like their own words (the Two
/// Voices rule) — with a way to put it away.
class _QuestionBubble extends StatelessWidget {
  const new({required this.question, required this.onDismiss});

  final String question;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    return DecoratedBox(
      key: GoalActionBar.questionKey,
      decoration: aiCardDecoration(context),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: spacing.cardPadding,
          top: spacing.step2,
          bottom: spacing.step2,
          end: spacing.step2,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                question,
                style: tokens.typography.styles.body.bodyMedium.copyWith(
                  color: tokens.colors.text.highEmphasis,
                ),
              ),
            ),
            IconButton(
              key: GoalActionBar.questionDismissKey,
              icon: const Icon(LottiIcons.close),
              color: tokens.colors.text.mediumEmphasis,
              tooltip: context.messages.goalQuestionDismiss,
              onPressed: onDismiss,
            ),
          ],
        ),
      ),
    );
  }
}
