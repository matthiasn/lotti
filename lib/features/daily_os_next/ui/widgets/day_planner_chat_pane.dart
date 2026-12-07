import 'dart:async';

import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_reply_catalog.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_reply_surfaces.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/chat/agent_chat_view.dart';
import 'package:lotti/features/agents/ui/chat/agent_turn_failure_label.dart';
import 'package:lotti/features/ai/state/subject_dictation_providers.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_planner_chat_controller.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_chat_task_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/diff_row.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/typography_helpers.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';

/// One day's plan as a conversation with that day's planner: the front
/// chat's own [AgentChatView] over the day agent's turns. The planner
/// drafts the day, or proposes changes to a committed one, with its own
/// tools; a proposal waits under the thread for Accept or Reject, and
/// whatever lands shows in the agenda beside the chat.
class DayPlannerChatPane extends ConsumerWidget {
  const new({required this.day, this.onClose, super.key});

  /// The day being planned.
  final DateTime day;

  /// Closes the chat, when it can be closed from inside.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final composer = ref.watch(dayPlannerChatControllerProvider(day));
    final controller = ref.read(
      dayPlannerChatControllerProvider(day).notifier,
    );
    final diffs = ref.watch(pendingPlanDiffsProvider(day)).value ?? const [];
    // The planner's replies read aloud in the voice its profile names, as
    // the day briefing is — or the on-device one where that runs.
    final voice = TtsCloudRoute.fromProfile(
      ref
          .watch(agentResolvedSetupProvider(dailyOsPlannerAgentId))
          .value
          ?.profile,
      languageCode: Localizations.localeOf(context).languageCode,
    );
    final canSpeak = SummaryReadAloudButton.canSpeak(ref, voice);
    // The planner's replies that draw more than words: the tasks its turn
    // made, the replies it offers to tap.
    final agentId = perDayAgentIdForDate(day);
    final thread = ref.watch(agentChatProjectionProvider(agentId)).value;
    final latestReplyId = thread
        ?.lastWhereOrNull((message) => message.role == AgentChatRole.agent)
        ?.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: tokens.spacing.step5,
            end: tokens.spacing.step2,
            top: tokens.spacing.step3,
            bottom: tokens.spacing.step2,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  messages.dailyOsPlannerChatTitle,
                  style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                    color: tokens.colors.text.highEmphasis,
                  ),
                ),
              ),
              DesignSystemIconAction(
                key: const Key('day_planner_chat_internals'),
                tooltip: messages.aiInternalsTitle,
                icon: LottiIcons.reasoning,
                onPressed: () => AgentInternalsPanel.show(
                  context: context,
                  agentId: perDayAgentIdForDate(day),
                  agentName: messages.dailyOsPlannerChatTitle,
                ),
              ),
              if (onClose case final close?)
                IconButton(
                  key: const Key('day_planner_chat_close'),
                  tooltip: messages.dailyOsPlannerChatClose,
                  icon: const Icon(LottiIcons.close),
                  onPressed: close,
                ),
            ],
          ),
        ),
        Expanded(
          child: AgentReplySurfaces(
            catalogs: [agentReplyCatalog],
            surfaces: {
              for (final message in thread ?? const <AgentChatMessage>[])
                message.id: ?message.surface,
            },
            logger: ref.watch(domainLoggerProvider),
            // A reply the planner offered and the user tapped is their next
            // turn, in its own words.
            onQuickReply: (text) => controller.sendText(text).ignore(),
            child: AgentChatView(
              agentId: agentId,
              agentName: messages.dailyOsPlannerChatTitle,
              conversationId: 'day-planner:${dayAgentIdForDate(day)}',
              conversational: true,
              voiceFirst: true,
              // The words through the Settings default's transcription slot,
              // as heard — Voxtral on the shipped defaults. Left unset, the
              // recorder discovered a model and took a downloaded on-device
              // engine first, which kept the user waiting.
              resolveTranscriptionTarget: ref.watch(
                settingsDefaultDictationTargetProvider,
              ),
              contentMaxWidth: kProseMeasureWidth,
              draft: composer.draft,
              isSending: composer.isSending,
              hasFailedTurn: composer.failedMessage != null,
              failedTurnLabel: agentTurnFailureLabel(
                messages,
                composer.failureCause,
              ),
              onDraftChanged: controller.updateDraft,
              // A failed turn is kept in the controller's state for Retry.
              onSend: () => controller.send().ignore(),
              onRetry: () => controller.retry().ignore(),
              emptyMessage: messages.dailyOsPlannerChatEmpty,
              composerHint: messages.dailyOsPlannerChatHint,
              sendingLabel: messages.dailyOsPlannerChatSending,
              footer: _ProposedChanges(day: day, diffs: diffs),
              attachmentBuilder: canSpeak
                  ? (context, message) =>
                        message.role == AgentChatRole.agent &&
                            message.text.trim().isNotEmpty
                        ? Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: SummaryReadAloudButton(
                              key: ValueKey(
                                'day_planner_read_aloud:${message.id}',
                              ),
                              sourceId: 'day-planner-reply:${message.id}',
                              text: message.text,
                              cloudRoute: voice,
                              playLabel: messages.dailyOsPlannerChatReadAloud,
                            ),
                          )
                        : null
                  : null,
              replyBodyBuilder: (context, message, prose) =>
                  switch (AgentReplySurfaces.surfaceOf(context, message.id)) {
                    null => null,
                    final surface => AgentReplyScope(
                      surface: surface,
                      prose: prose,
                      canReply:
                          !composer.isSending && message.id == latestReplyId,
                      madeTask: (taskId) => DayChatTaskRow(taskId: taskId),
                      child: A2uiSurface(
                        key: ObjectKey(surface),
                        surface: surface,
                      ),
                    ),
                  },
            ),
          ),
        ),
      ],
    );
  }
}

/// The planning chat over the whole screen, where the window is too narrow
/// to keep it beside the day.
class DayPlannerChatPage extends StatelessWidget {
  const new({required this.day, super.key});

  final DateTime day;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.designTokens.colors.background.level01,
    body: SafeArea(
      child: DayPlannerChatPane(
        day: day,
        onClose: () => Navigator.of(context).maybePop(),
      ),
    ),
  );
}

/// The planner's proposals that wait for a verdict, one card per change.
/// Nothing when there are none.
class _ProposedChanges extends ConsumerStatefulWidget {
  const new({required this.day, required this.diffs});

  final DateTime day;
  final List<PlanDiff> diffs;

  @override
  ConsumerState<_ProposedChanges> createState() => _ProposedChangesState();
}

class _ProposedChangesState extends ConsumerState<_ProposedChanges> {
  String? _resolving;

  Future<void> _resolve(
    PlanDiff diff,
    int index, {
    required bool accept,
  }) async {
    final change = diff.changes[index];
    setState(() => _resolving = change.id);
    // The stored item's index: decided items before it keep their places.
    final itemIndices = [change.itemIndex ?? index];
    final agent = ref.read(dayAgentProvider);
    try {
      if (accept) {
        await agent.acceptDiff(diff, itemIndices: itemIndices);
      } else {
        await agent.revertDiff(
          diff: diff,
          originalPlan: diff.updatedPlan,
          itemIndices: itemIndices,
        );
      }
    } on Object {
      // The change stays offered; say it was not applied.
      if (mounted) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.changeSetConfirmError,
          replaceCurrent: true,
        );
      }
    } finally {
      ref
        ..invalidate(pendingPlanDiffsProvider(widget.day))
        ..invalidate(currentDraftPlanProvider(widget.day));
      if (mounted) setState(() => _resolving = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pending = [
      for (final diff in widget.diffs)
        for (var i = 0; i < diff.changes.length; i++)
          if (diff.changes[i].decision == PlanDiffChangeDecision.pending)
            (diff: diff, index: i),
    ];
    if (pending.isEmpty) return const SizedBox.shrink();
    final tokens = context.designTokens;
    return ConstrainedBox(
      // The thread keeps most of the pane however much is proposed.
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height / 3,
      ),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kProseMeasureWidth),
          child: ListView(
            key: const Key('day_planner_chat_proposals'),
            shrinkWrap: true,
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spacing.step5,
              vertical: tokens.spacing.step2,
            ),
            children: [
              Text(
                context.messages.dailyOsPlannerChatProposed,
                style: captionLabelStyle(
                  tokens,
                  color: tokens.colors.text.mediumEmphasis,
                ),
              ),
              for (final (:diff, :index) in pending)
                Padding(
                  key: ValueKey(diff.changes[index].id),
                  padding: EdgeInsets.only(top: tokens.spacing.step3),
                  child: DiffRow(
                    change: diff.changes[index],
                    decision: PlanDiffChangeDecision.pending,
                    resolving: _resolving == diff.changes[index].id,
                    onAccept: () =>
                        _resolve(diff, index, accept: true).ignore(),
                    onReject: () =>
                        _resolve(diff, index, accept: false).ignore(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
