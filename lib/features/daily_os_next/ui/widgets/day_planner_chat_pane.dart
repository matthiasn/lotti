import 'dart:async';

import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_reply_catalog.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_reply_surfaces.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/chat/agent_chat_view.dart';
import 'package:lotti/features/agents/ui/chat/agent_turn_failure_label.dart';
import 'package:lotti/features/agents/wake/wake_audit.dart';
import 'package:lotti/features/ai/state/subject_dictation_providers.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_planner_chat_service.dart';
import 'package:lotti/features/daily_os_next/agents/workflow/day_agent_workflow_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goal_offer_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_missed_work_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_planner_chat_controller.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_chat_proposal.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_chat_task_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_plan_card.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_planner_briefing.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_planner_opener.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/typography_helpers.dart';
import 'package:lotti/features/tasks/state/task_preview_provider.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/features/tts/ui/playback_failure_toast.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';

/// One day's plan as a conversation with that day's planner: the front
/// chat's own [AgentChatView] over the day agent's turns. The planner
/// drafts the day, or proposes changes to a live plan, with its own tools;
/// what it wants to do waits on a card in its reply until the user saves it
/// ([DayPlanCard]), drawn as an outline on the day beside the chat.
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
    // The planner's replies that draw more than words: the changes its turn
    // proposed, the tasks it made, the replies it offers to tap.
    final agentId = perDayAgentIdForDate(day);
    final thread = ref.watch(agentChatProjectionProvider(agentId)).value;
    final latestReplyId = thread
        ?.lastWhereOrNull((message) => message.role == AgentChatRole.agent)
        ?.id;
    final pastDay = localDay(day).isBefore(localDay(clock.now()));
    // Work whose time went by since the last word is asked about under the
    // thread; what was said after it has dealt with it.
    final lastWord = thread?.lastOrNull?.createdAt;
    final missedSince = ref
        .watch(dayMissedWorkProvider(day))
        .map((task) => task.block.end)
        .maxOrNull;
    final asksForMissed =
        lastWord != null &&
        missedSince != null &&
        !lastWord.isAfter(missedSince) &&
        !composer.isSending;
    // A goal that is behind is offered there too, once the planner's last
    // reply has no replies to tap. A question in its words does not count:
    // most replies end in "Anything else?". Watched with an empty thread as
    // well, where the opener makes the offer.
    final goalOffer = ref.watch(dayGoalOfferProvider(day));
    final offersGoal =
        goalOffer != null &&
        !composer.isSending &&
        composer.failedMessage == null &&
        thread?.lastOrNull?.role == AgentChatRole.agent &&
        !(thread!.last.surface?.hasQuickReplies ?? false);
    final surfaces = [
      for (final message in thread ?? const <AgentChatMessage>[])
        ?message.surface,
    ];
    // Read while the chat is open, so a row scrolled back into view draws
    // its task at once instead of collapsing while it loads again.
    for (final surface in surfaces) {
      for (final id in surface.idsOf(AgentReplyComponents.madeTasks)) {
        ref.watch(taskPreviewProvider(id));
      }
    }
    // A proposal a reply carries is decided in that reply's cards — read
    // here too, so a card scrolled back into view draws at once instead of
    // collapsing while it loads again.
    final carried = {
      for (final surface in surfaces)
        ...surface.idsOf(AgentReplyComponents.proposals),
    };
    for (final id in carried) {
      if (isDayTaskProposalId(id)) {
        final created = ref
            .watch(taskProposalProvider((day, id)))
            .value
            ?.createdTaskId;
        if (created != null) ref.watch(taskPreviewProvider(created));
      } else {
        ref.watch(planDiffProvider((day, id)));
      }
    }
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
        // Large while the planner speaks first; the words alone, small, once
        // the conversation has the room. It scrolls within its
        // part of a short screen.
        if (!pastDay && thread != null)
          Flexible(
            flex: 0,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 2 / 5,
              ),
              child: SingleChildScrollView(
                child: DayPlannerBriefing(
                  day: day,
                  compact: thread.isNotEmpty || composer.isSending,
                ),
              ),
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
              onSpokenTake: controller.addTake,
              contentMaxWidth: kProseMeasureWidth,
              // The size a task's own text is written in.
              replyTextStyle: tokens.typography.styles.body.bodySmall,
              draft: composer.draft,
              isSending: composer.isSending,
              hasFailedTurn: composer.failedMessage != null,
              failedTurnLabel: _failedTurnLabel(
                messages,
                composer.failureCause,
              ),
              onDraftChanged: controller.updateDraft,
              // A failed turn is kept in the controller's state for Retry.
              onSend: () => controller.send().ignore(),
              onRetry: () => controller.retry().ignore(),
              emptyMessage: messages.dailyOsPlannerChatEmpty,
              // Today and the days ahead open with the planner speaking
              // first, from what the day holds.
              emptyState: pastDay
                  ? null
                  : DayPlannerOpener(
                      day: day,
                      onReply: (text) => controller.sendText(text).ignore(),
                      onDraft: controller.updateDraft,
                    ),
              composerHint: messages.dailyOsPlannerChatHint,
              sendingLabel: messages.dailyOsPlannerChatSending,
              footer: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (asksForMissed || offersGoal)
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: kProseMeasureWidth,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: tokens.spacing.step5,
                          vertical: tokens.spacing.step3,
                        ),
                        child: asksForMissed
                            ? DayPlannerMissedWork(
                                day: day,
                                onReply: (text) =>
                                    controller.sendText(text).ignore(),
                                replanOnly: true,
                              )
                            : DayPlannerGoalOffer(day: day, offer: goalOffer!),
                      ),
                    ),
                  _ProposedChanges(
                    day: day,
                    diffs: [
                      for (final diff in diffs)
                        if (!carried.contains(diff.id)) diff,
                    ],
                  ),
                ],
              ),
              replyBodyBuilder: (context, message, prose) {
                final speaks = canSpeak && message.text.trim().isNotEmpty;
                Widget words(String markdown) => speaks
                    ? _SpokenReply(
                        message: message,
                        voice: voice,
                        child: prose(markdown),
                      )
                    : prose(markdown);
                return switch (AgentReplySurfaces.surfaceOf(
                  context,
                  message.id,
                )) {
                  null => speaks ? words(message.text) : null,
                  final surface => AgentReplyScope(
                    surface: surface,
                    prose: words,
                    canReply:
                        !composer.isSending && message.id == latestReplyId,
                    // Answered, or overtaken by a later reply: what could
                    // have been tapped is no longer worth the room.
                    showQuickReplies: message.id == thread?.lastOrNull?.id,
                    madeTask: (taskId) => DayChatTaskRow(taskId: taskId),
                    proposal: (id) => DayChatProposal(day: day, proposalId: id),
                    child: A2uiSurface(
                      key: ObjectKey(surface),
                      surface: surface,
                    ),
                  ),
                };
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

/// A planner reply's words with the control that reads them aloud beside
/// them, and a toast when the voice fails for that reply.
class _SpokenReply extends ConsumerWidget {
  const new({
    required this.message,
    required this.voice,
    required this.child,
  });

  final AgentChatMessage message;
  final TtsCloudRoute? voice;

  /// The reply's words, drawn.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sourceId = dayPlannerReplySourceId(message.id);
    listenForPlaybackFailure(ref, context, sourceId);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: child),
        SummaryReadAloudButton(
          key: ValueKey('day_planner_read_aloud:${message.id}'),
          sourceId: sourceId,
          text: message.text,
          cloudRoute: voice,
          playLabel: context.messages.dailyOsPlannerChatReadAloud,
        ),
      ],
    );
  }
}

/// The planner's proposals that wait for the user and no reply carries —
/// made outside the chat — one card each. Nothing when there are none.
class _ProposedChanges extends StatelessWidget {
  const new({required this.day, required this.diffs});

  final DateTime day;
  final List<PlanDiff> diffs;

  @override
  Widget build(BuildContext context) {
    if (diffs.isEmpty) return const SizedBox.shrink();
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
              for (final diff in diffs) ...[
                SizedBox(height: tokens.spacing.step3),
                DayPlanCard(key: ValueKey(diff.id), day: day, diff: diff),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Why a turn was not answered, where the user can act on it: what the
/// planner itself ran into, else what every agent chat says.
String? _failedTurnLabel(AppLocalizations messages, Object? cause) =>
    switch (cause) {
      MissingChatReplyException() || DayAgentOutputLimitExceededException() =>
        messages.dailyOsPlannerChatFailedNoAnswer,
      DayAgentNoModelException() => messages.dailyOsPlannerChatFailedNoModel,
      WakeRefusedError(cause: WakeDecisionCause.agentInactive) =>
        messages.dailyOsPlannerChatFailedInactive,
      DayHasNoChatException() => messages.dailyOsPlannerChatFailedNoChat,
      _ => agentTurnFailureLabel(messages, cause),
    };
