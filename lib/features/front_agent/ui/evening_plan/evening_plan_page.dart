import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/agents/ui/chat/agent_chat_view.dart';
import 'package:lotti/features/ai/state/subject_dictation_providers.dart';
import 'package:lotti/features/ai_consumption/state/consumption_providers.dart';
import 'package:lotti/features/ai_consumption/ui/widgets/ai_cost_indicator.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_controller.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_prompt_providers.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_parts.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_summary_cards.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_inline_action.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/front_agent/model/front_reply_surface.dart';
import 'package:lotti/features/front_agent/ui/a2ui/front_reply_catalog.dart';
import 'package:lotti/features/front_agent/ui/a2ui/front_reply_surfaces.dart';
import 'package:lotti/features/front_agent/ui/evening_plan/evening_plan_catalog.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:material_ui/material_ui.dart';

/// The evening planning chat for one plan day, and — once the plan is saved
/// — that day's plan.
///
/// The chat is the front chat's own: the same [AgentChatView], composer and
/// reply surfaces. Its turns come from the plan's record, each with the
/// planning cards it showed, drawn live from the plan as it stands.
class EveningPlanPage extends ConsumerWidget {
  const new({required this.planDate, super.key});

  final DateTime planDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final provider = eveningPlanControllerProvider(planDate);
    final session = ref.watch(provider);
    final state = session.value;
    // "Stop for now": the draft is stored, so the page just leaves.
    ref.listen(provider.select((s) => s.value?.stopped ?? false), (_, stopped) {
      if (stopped) Navigator.of(context).maybePop();
    });
    final day = DateFormat.EEEE(
      Localizations.localeOf(context).toString(),
    ).format(planDate);
    final sessionId = state?.plan.sessionId;
    final cost = sessionId == null
        ? null
        : ref
              .watch(
                agentRunConsumptionTotalsProvider((
                  agentId: dailyOsPlannerAgentId,
                  runKey: sessionId,
                )),
              )
              .value;
    return Scaffold(
      backgroundColor: tokens.colors.background.level01,
      appBar: AppBar(
        backgroundColor: tokens.colors.background.level01,
        elevation: 0,
        title: Text(
          messages.dailyOsEveningPlanPageTitle(day),
          style: tokens.typography.styles.subtitle.subtitle1.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
        leading: IconButton(
          icon: const Icon(LottiIcons.back),
          tooltip: messages.dailyOsNextDayBack,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: [
          if (cost != null)
            Padding(
              padding: EdgeInsetsDirectional.only(end: tokens.spacing.step5),
              child: Center(child: AiCostIndicator(totals: cost)),
            ),
        ],
      ),
      body: SafeArea(
        child: state != null
            ? state.plan.isConfirmed && state.reopened == null
                  ? _SavedPlan(planDate: planDate, day: day, state: state)
                  : _EveningPlanChat(planDate: planDate, day: day, state: state)
            : session.hasError
            ? Center(
                child: Text(
                  messages.dailyOsNextGenericError,
                  style: tokens.typography.styles.body.bodyMedium.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
              )
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

void _openSource(EveningPlanItem item) {
  final taskId = item.taskId;
  final goalId = item.goalId;
  if (taskId != null) {
    beamToNamed('/tasks/$taskId');
  } else if (goalId != null) {
    beamToNamed(goalDetailPath(goalId));
  }
}

/// The saved plan: the day's plan to check off, and the reminder offer.
class _SavedPlan extends ConsumerWidget {
  const new({required this.planDate, required this.day, required this.state});

  final DateTime planDate;
  final String day;
  final EveningPlanChatState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final controller = ref.read(
      eveningPlanControllerProvider(planDate).notifier,
    );
    final remind = ref.watch(eveningPlanSettingsProvider).value;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kProseMeasureWidth),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(tokens.spacing.step5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: tokens.spacing.step4,
            children: [
              EveningPlanDayView(
                key: const ValueKey('evening_plan_day_view'),
                plan: state.plan,
                day: day,
                onOutcome: controller.setOutcome,
                onOpenSource: _openSource,
                onChange: () => controller.reopen(EveningPlanStep.confirm),
              ),
              if (remind != null && !remind.enabled)
                EveningPlanRemindOffer(
                  key: const ValueKey('evening_plan_remind_offer'),
                  onAccept: () => ref
                      .read(eveningPlanSettingsProvider.notifier)
                      .setEnabled(enabled: true),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The id of the chat message turn [index] is shown as.
String _messageId(int index) => 'evening_plan_turn_$index';

class _EveningPlanChat extends ConsumerStatefulWidget {
  const new({
    required this.planDate,
    required this.day,
    required this.state,
  });

  final DateTime planDate;
  final String day;
  final EveningPlanChatState state;

  @override
  ConsumerState<_EveningPlanChat> createState() => _EveningPlanChatState();
}

class _EveningPlanChatState extends ConsumerState<_EveningPlanChat> {
  var _draft = '';

  /// Sends the words in the field; they stay there when the turn is not
  /// taken, so nothing said is lost.
  Future<void> _send() async {
    final words = _draft.trim();
    if (words.isEmpty) return;
    final taken = await ref
        .read(eveningPlanControllerProvider(widget.planDate).notifier)
        .say(words);
    if (taken && mounted) setState(() => _draft = '');
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final state = widget.state;
    final plan = state.plan;
    final controller = ref.read(
      eveningPlanControllerProvider(widget.planDate).notifier,
    );
    final parts = EveningPlanPartBuilder(
      state: state,
      controller: controller,
      day: widget.day,
      onOpenSource: _openSource,
    );

    // A turn is a message when it says something or shows cards; the
    // planned day stands in for the time, which a conversation never shows.
    final turns = plan.turns;
    final history = [
      for (final (index, turn) in turns.indexed)
        if (parts.words(context, turn) case final words
            when words.isNotEmpty || turn.surface != null)
          AgentChatMessage(
            id: _messageId(index),
            role: turn.fromUser ? AgentChatRole.user : AgentChatRole.agent,
            text: words,
            createdAt: plan.planDate,
          ),
    ];
    final surfaces = {
      for (final (index, turn) in turns.indexed)
        if (turn.surface case final surface?)
          _messageId(index): FrontReplySurface(surface),
    };
    final latestId = _messageId(turns.length - 1);

    final failure = switch (state.failure) {
      EveningPlanFailure.noModel => messages.dailyOsEveningPlanFailureNoModel,
      EveningPlanFailure.notUnderstood =>
        messages.dailyOsEveningPlanFailureNotUnderstood,
      EveningPlanFailure.notSaved => messages.dailyOsEveningPlanFailureNotSaved,
      null => null,
    };
    final caption = tokens.typography.styles.others.caption;

    return FrontReplySurfaces(
      surfaces: surfaces,
      catalogs: [eveningPlanCatalog],
      logger: ref.watch(domainLoggerProvider),
      // A reply the agent offered and the user tapped is their next turn,
      // in its own words — as in the front chat.
      onQuickReply: controller.say,
      child: AgentChatView(
        agentId: dailyOsPlannerAgentId,
        agentName: messages.frontChatTitle,
        conversationId: 'evening-plan:${plan.planDate.toIso8601String()}',
        history: AsyncValue.data(history),
        conversational: true,
        voiceFirst: true,
        contentMaxWidth: kProseMeasureWidth,
        composerHint: messages.dailyOsEveningPlanComposerHint,
        sendingLabel: messages.frontChatResponding,
        draft: _draft,
        isSending: state.thinking,
        onDraftChanged: (draft) => setState(() => _draft = draft),
        onSend: _send,
        onSendSpoken: _send,
        hasFailedTurn: failure != null,
        failedTurnLabel: failure,
        onRetry: _send,
        resolveTranscriptionTarget: ref.watch(
          settingsDefaultDictationTargetProvider,
        ),
        // Past the soft cap the chat asks before another model call, just
        // above the field, where the failure line sits.
        footer: state.capReached
            ? Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.spacing.step5,
                  vertical: tokens.spacing.step2,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        messages.dailyOsEveningPlanCapReached,
                        style: caption.copyWith(
                          color: tokens.colors.text.mediumEmphasis,
                        ),
                      ),
                    ),
                    DesignSystemInlineAction(
                      label: messages.dailyOsEveningPlanCapContinue,
                      semanticsLabel: messages.dailyOsEveningPlanCapContinue,
                      onTap: controller.continuePastCap,
                    ),
                  ],
                ),
              )
            : null,
        // The words, then the cards the turn showed, drawn live from the
        // plan: the front chat's reply scope gives them its quick replies.
        replyBodyBuilder: (context, message, prose) {
          final surface = FrontReplySurfaces.surfaceOf(context, message.id);
          if (surface == null) return null;
          final index = int.parse(message.id.split('_').last);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: tokens.spacing.step4,
            children: [
              if (message.text.isNotEmpty) prose(message.text),
              FrontReplyScope(
                surface: surface,
                prose: prose,
                onOpen: (_) {},
                onOpenTask: (id) => beamToNamed('/tasks/$id'),
                canReply: !state.thinking && message.id == latestId,
                child: EveningPlanPartScope(
                  turn: index,
                  build: parts.build,
                  child: A2uiSurface(key: ObjectKey(surface), surface: surface),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
