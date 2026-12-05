import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/agents/ui/evolution/widgets/evolution_chat_bubble.dart';
import 'package:lotti/features/ai_consumption/state/consumption_providers.dart';
import 'package:lotti/features/ai_consumption/ui/widgets/ai_cost_indicator.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/state/capture_state.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_controller.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_prompt_providers.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_composer.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_cards.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_summary_cards.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_inline_action.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:material_ui/material_ui.dart';

/// The evening planning chat for one plan day, and — once the plan is saved
/// — that day's plan.
///
/// The thread is not stored as such: the agent's questions are fixed copy,
/// an answered card folds to one line, and the one unanswered card is open.
/// Only what was said outside the cards is in the record, and shows where it
/// was said. So a draft opens exactly where it was left.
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
            ? _EveningPlanChat(planDate: planDate, day: day, state: state)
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

class _EveningPlanChat extends ConsumerWidget {
  const new({
    required this.planDate,
    required this.day,
    required this.state,
  });

  final DateTime planDate;
  final String day;
  final EveningPlanChatState state;

  void _openSource(EveningPlanItem item) {
    final taskId = item.taskId;
    final goalId = item.goalId;
    if (taskId != null) {
      beamToNamed('/tasks/$taskId');
    } else if (goalId != null) {
      beamToNamed(goalDetailPath(goalId));
    }
  }

  /// What the day already holds, as the agent says it before the must-do.
  String _space(BuildContext context) {
    final messages = context.messages;
    final appointments = state.context.appointments;
    final free = state.plan.freeMinutes;
    return [
      if (appointments.isEmpty)
        messages.dailyOsEveningPlanSpaceNoAppointments(day)
      else
        messages.dailyOsEveningPlanSpaceAppointments(
          day,
          [
            for (final appointment in appointments)
              [
                formatClockRange(context, appointment.start, appointment.end),
                appointment.title,
              ].join(' '),
          ].join(', '),
        ),
      if (free != null)
        messages.dailyOsEveningPlanSpaceFree(formatMinutesCompact(free)),
    ].join(' ');
  }

  /// The plan in three sentences, before the user says yes to it.
  String _readBack(BuildContext context) {
    final messages = context.messages;
    final plan = state.plan;
    final mustDo = plan.mustDo!;
    final further = plan.items.skip(1).map((item) => item.title).join(', ');
    final planned = formatMinutesCompact(eveningPlanPlannedMinutes(plan));
    final free = plan.freeMinutes;
    return [
      messages.dailyOsEveningPlanReadBackMustDo(
        mustDo.title,
        mustDo.startCue ?? '',
        mustDo.firstStep ?? '',
      ),
      if (further.isNotEmpty)
        messages.dailyOsEveningPlanReadBackFurther(further),
      if (free == null)
        messages.dailyOsEveningPlanBudgetNoFree(planned)
      else
        messages.dailyOsEveningPlanReadBackTotal(
          planned,
          formatMinutesCompact(free),
        ),
    ].join(' ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final controller = ref.read(
      eveningPlanControllerProvider(planDate).notifier,
    );
    final plan = state.plan;
    final step = state.step;
    final settled = eveningPlanStep(plan);
    final mustDo = plan.mustDo;
    final suggestedIds = {
      for (final item in state.context.suggestions) item.id,
    };
    final candidates = eveningPlanCandidates(
      plan,
      suggestions: state.context.suggestions,
    );

    Widget agent(String id, String text) => EvolutionChatBubble(
      key: ValueKey('evening_plan_agent_$id'),
      text: text,
      role: 'assistant',
      animate: false,
    );
    // What was said outside the cards, where it was said.
    List<Widget> said(EveningPlanStep at) => [
      for (final (index, turn) in plan.turns.indexed)
        if (turn.step == at.name)
          EvolutionChatBubble(
            key: ValueKey('evening_plan_turn_$index'),
            text: turn.text,
            role: turn.fromUser ? 'user' : 'assistant',
            animate: false,
          ),
    ];
    Widget answered(EveningPlanStep of, String label, String summary) =>
        EveningPlanAnsweredLine(
          key: ValueKey('evening_plan_answered_${of.name}'),
          label: label,
          summary: summary,
          onChange: () => controller.reopen(of),
        );

    final showsPlan = plan.isConfirmed && state.reopened == null;
    final List<Widget> thread;
    if (showsPlan) {
      final remind = ref.watch(eveningPlanSettingsProvider).value;
      thread = [
        EveningPlanDayView(
          key: const ValueKey('evening_plan_day_view'),
          plan: plan,
          day: day,
          onOutcome: controller.setOutcome,
          onOpenSource: _openSource,
          onChange: () => controller.reopen(EveningPlanStep.confirm),
        ),
        ...said(EveningPlanStep.done),
        if (remind != null && !remind.enabled)
          EveningPlanRemindOffer(
            key: const ValueKey('evening_plan_remind_offer'),
            onAccept: () => ref
                .read(eveningPlanSettingsProvider.notifier)
                .setEnabled(enabled: true),
          ),
      ];
    } else {
      final toEstimate = eveningPlanItemToEstimate(plan);
      thread = [
        agent('opener', messages.dailyOsEveningPlanOpener(day)),
        ...said(EveningPlanStep.opener),
        if (settled == EveningPlanStep.opener)
          Align(
            key: const ValueKey('evening_plan_skip'),
            alignment: AlignmentDirectional.centerStart,
            child: DesignSystemButton(
              label: messages.dailyOsEveningPlanSkipToCards,
              variant: DesignSystemButtonVariant.secondary,
              onPressed: controller.skipOpener,
            ),
          ),
        if (plan.openerDone) ...[
          if (plan.carryOvers.isNotEmpty) ...[
            agent('leftovers', messages.dailyOsEveningPlanLeftoversQuestion),
            ...said(EveningPlanStep.leftovers),
            if (step == EveningPlanStep.leftovers)
              EveningPlanLeftoversCard(
                key: const ValueKey('evening_plan_card_leftovers'),
                planDate: plan.planDate,
                carryOvers: plan.carryOvers,
                onDecide: controller.decideCarryOver,
                onOpenTask: (taskId) => beamToNamed('/tasks/$taskId'),
                onDone: state.reopened == null
                    ? null
                    : controller.closeReopened,
              )
            else
              answered(
                EveningPlanStep.leftovers,
                messages.dailyOsEveningPlanLeftoversTitle,
                messages.dailyOsEveningPlanLeftoversSummary(
                  _count(EveningCarryOverDecision.tomorrow),
                  _count(EveningCarryOverDecision.move),
                  _count(EveningCarryOverDecision.drop),
                ),
              ),
          ],
          if (settled.index > EveningPlanStep.leftovers.index) ...[
            agent('space', _space(context)),
            agent('must_do', messages.dailyOsEveningPlanMustDoQuestion),
            ...said(EveningPlanStep.mustDo),
            if (step == EveningPlanStep.mustDo)
              EveningPlanMustDoCard(
                key: const ValueKey('evening_plan_card_must_do'),
                candidates: [?mustDo, ...candidates],
                suggestedIds: suggestedIds,
                selectedId: mustDo?.id,
                onChoose: controller.chooseMustDo,
                onOwn: controller.chooseOwnMustDo,
              )
            else if (mustDo != null)
              answered(
                EveningPlanStep.mustDo,
                messages.dailyOsEveningPlanMustDoLabel,
                eveningPlanChoiceLabel(context, mustDo),
              ),
          ],
          if (mustDo?.estimateMinutes != null) ...[
            agent('further', messages.dailyOsEveningPlanFurtherQuestion),
            ...said(EveningPlanStep.furtherItems),
            if (step == EveningPlanStep.furtherItems)
              EveningPlanFurtherCard(
                key: const ValueKey('evening_plan_card_further'),
                plan: plan,
                candidates: candidates,
                suggestedIds: suggestedIds,
                onDone: controller.chooseFurtherItems,
                onOwn: controller.addCandidate,
              )
            else if (plan.furtherItemsDone)
              answered(
                EveningPlanStep.furtherItems,
                messages.dailyOsEveningPlanFurtherTitle,
                plan.items.length > 1
                    ? plan.items.skip(1).map((item) => item.title).join(', ')
                    : messages.dailyOsEveningPlanFurtherNone,
              ),
          ],
          if (mustDo != null &&
              (step == EveningPlanStep.startCue ||
                  settled.index >= EveningPlanStep.startCue.index)) ...[
            agent('start', messages.dailyOsEveningPlanStartQuestion),
            ...said(EveningPlanStep.startCue),
            if (step == EveningPlanStep.startCue)
              EveningPlanStartCard(
                key: const ValueKey('evening_plan_card_start'),
                mustDo: mustDo,
                // A set: two appointments of one title are one cue.
                cues: {
                  messages.dailyOsEveningPlanCueFirstThing,
                  messages.dailyOsEveningPlanCueAfterCoffee,
                  messages.dailyOsEveningPlanCueAfterLunch,
                  for (final appointment in state.context.appointments)
                    messages.dailyOsEveningPlanCueAfter(appointment.title),
                }.toList(),
                onDone: (cue, firstStep) =>
                    controller.setStart(cue: cue, firstStep: firstStep),
              )
            else if (mustDo.hasStart)
              answered(
                EveningPlanStep.startCue,
                messages.dailyOsEveningPlanStartTitle,
                messages.dailyOsEveningPlanStartSummary(
                  mustDo.startCue!,
                  mustDo.firstStep!,
                ),
              ),
          ],
          ...said(EveningPlanStep.estimates),
          if (step == EveningPlanStep.estimates && toEstimate != null) ...[
            agent(
              'estimate_${toEstimate.id}',
              messages.dailyOsEveningPlanEstimateQuestion(toEstimate.title),
            ),
            EveningPlanEstimateCard(
              key: ValueKey('evening_plan_card_estimate_${toEstimate.id}'),
              item: toEstimate,
              onPick: (minutes) =>
                  controller.setEstimate(toEstimate.id, minutes),
            ),
          ],
          if (mustDo != null &&
              settled.index >= EveningPlanStep.confirm.index) ...[
            agent('confirm', _readBack(context)),
            ...said(EveningPlanStep.confirm),
            ...said(EveningPlanStep.done),
            if (step == EveningPlanStep.confirm)
              EveningPlanConfirmCard(
                key: const ValueKey('evening_plan_card_confirm'),
                plan: plan,
                day: day,
                onEstimate: controller.setEstimate,
                onRemove: controller.removeItem,
                onOpenSource: _openSource,
                onSave: controller.confirm,
              ),
          ],
        ],
      ];
    }

    final failure = switch (state.failure) {
      EveningPlanFailure.noModel => messages.dailyOsEveningPlanFailureNoModel,
      EveningPlanFailure.notUnderstood =>
        messages.dailyOsEveningPlanFailureNotUnderstood,
      EveningPlanFailure.notSaved => messages.dailyOsEveningPlanFailureNotSaved,
      null => null,
    };
    final caption = tokens.typography.styles.others.caption;
    return Column(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: kActionListContentMaxWidth,
              ),
              child: SingleChildScrollView(
                // A chat keeps its newest line in view; the saved plan reads
                // from its must-do down.
                reverse: !showsPlan,
                padding: EdgeInsets.all(tokens.spacing.step5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: tokens.spacing.step4,
                  children: [
                    ...thread,
                    if (state.thinking)
                      EvolutionChatBubble(
                        key: const ValueKey('evening_plan_thinking'),
                        text: messages.aiSummaryThinkingLabel,
                        role: 'system',
                        animate: false,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        DayComposer(
          day: planDate,
          barKey: const Key('evening_plan_composer'),
          intent: AudioCaptureIntent.eveningPlan,
          clearOnSubmit: true,
          enabled: !state.thinking,
          hintText: messages.dailyOsEveningPlanComposerHint,
          header: state.capReached
              ? Row(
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
                )
              : failure == null
              ? null
              : Text(
                  failure,
                  key: const Key('evening_plan_failure'),
                  style: caption.copyWith(
                    color: tokens.colors.alert.error.ink,
                  ),
                ),
          onSubmit: (words, {audioId}) async {
            if (!await controller.say(words)) {
              throw const DayComposerWordsNotTaken();
            }
          },
        ),
      ],
    );
  }

  int _count(EveningCarryOverDecision decision) => state.plan.carryOvers
      .where((carryOver) => carryOver.decision == decision)
      .length;
}
