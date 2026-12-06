import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_thread.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_controller.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_cards.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_glance_cards.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_summary_cards.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';

/// What each part of the planning chat shows and does, drawn from the plan
/// as it stands.
///
/// A step card is live only at its latest showing in the chat. There it is
/// open while its step is unanswered or opened again, and otherwise folds
/// to its answered line with the way back in. An earlier showing reads as
/// answered, without that way in, or shows nothing while unanswered.
class EveningPlanPartBuilder {
  const new({
    required this.state,
    required this.controller,
    required this.day,
    required this.onOpenSource,
  });

  final EveningPlanChatState state;
  final EveningPlanController controller;

  /// The planned day's name, as the chat says it.
  final String day;
  final ValueChanged<EveningPlanItem> onOpenSource;

  EveningPlanData get _plan => state.plan;

  List<EveningPlanItem> get _candidates =>
      eveningPlanCandidates(_plan, suggestions: state.context.suggestions);

  Set<String> get _suggestedIds => {
    for (final item in state.context.suggestions) item.id,
  };

  int _count(EveningCarryOverDecision decision) => _plan.carryOvers
      .where((carryOver) => carryOver.decision == decision)
      .length;

  /// The start cues offered: a few common ones and one per appointment. A
  /// set: two appointments of one title are one cue.
  List<String> _cues(BuildContext context) {
    final messages = context.messages;
    return {
      messages.dailyOsEveningPlanCueFirstThing,
      messages.dailyOsEveningPlanCueAfterCoffee,
      messages.dailyOsEveningPlanCueAfterLunch,
      for (final appointment in state.context.appointments)
        messages.dailyOsEveningPlanCueAfter(appointment.title),
    }.toList();
  }

  /// The words of turn [turn] as the chat shows them: the app's own
  /// question for an asked card, else what was said.
  String words(BuildContext context, EveningPlanTurn turn) {
    if (!turn.fromApp) return turn.text;
    final messages = context.messages;
    return switch (EveningPlanStep.values.asNameMap()[turn.step]) {
      EveningPlanStep.opener => messages.dailyOsEveningPlanOpener(day),
      EveningPlanStep.leftovers => messages.dailyOsEveningPlanLeftoversQuestion,
      EveningPlanStep.mustDo => messages.dailyOsEveningPlanMustDoQuestion,
      EveningPlanStep.furtherItems =>
        messages.dailyOsEveningPlanFurtherQuestion,
      EveningPlanStep.estimates => switch (_estimated(turn)) {
        final item? => messages.dailyOsEveningPlanEstimateQuestion(item.title),
        null => '',
      },
      EveningPlanStep.startCue => messages.dailyOsEveningPlanStartQuestion,
      EveningPlanStep.confirm => _readBack(context),
      EveningPlanStep.done || null => '',
    };
  }

  /// The item the estimate card of [turn] sizes.
  EveningPlanItem? _estimated(EveningPlanTurn turn) {
    for (final part in eveningPlanSurfaceParts(turn.surface)) {
      if (part['component'] == EveningPlanParts.estimate) {
        return _item(part[EveningPlanParts.itemProp]);
      }
    }
    return null;
  }

  EveningPlanItem? _item(Object? id) {
    for (final item in _plan.items) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// The plan in a few sentences, before the user says yes to it.
  String _readBack(BuildContext context) {
    final messages = context.messages;
    final mustDo = _plan.mustDo;
    if (mustDo == null) return '';
    final further = _plan.items.skip(1).map((item) => item.title).join(', ');
    final planned = formatMinutesCompact(eveningPlanPlannedMinutes(_plan));
    final free = _plan.freeMinutes;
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

  /// Part [part] of turn [turn].
  Widget build(BuildContext context, int turn, Map<String, Object?> part) {
    final name = part['component'];
    final key = eveningPlanCardKey(part);
    final latest =
        key == null || eveningPlanLatestShowing(_plan.turns, key) == turn;
    return switch (name) {
      EveningPlanParts.opener when latest && !_plan.openerDone => Align(
        key: const ValueKey('evening_plan_skip'),
        alignment: AlignmentDirectional.centerStart,
        child: DesignSystemButton(
          label: context.messages.dailyOsEveningPlanSkipToCards,
          variant: DesignSystemButtonVariant.secondary,
          onPressed: controller.skipOpener,
        ),
      ),
      EveningPlanParts.leftovers when _plan.carryOvers.isNotEmpty => _step(
        context,
        EveningPlanStep.leftovers,
        latest: latest,
        open: () => EveningPlanLeftoversCard(
          key: const ValueKey('evening_plan_card_leftovers'),
          planDate: _plan.planDate,
          carryOvers: _plan.carryOvers,
          onDecide: controller.decideCarryOver,
          onOpenTask: (taskId) => beamToNamed('/tasks/$taskId'),
          onDone: state.reopened == null ? null : controller.closeReopened,
        ),
      ),
      EveningPlanParts.mustDo => _step(
        context,
        EveningPlanStep.mustDo,
        latest: latest,
        open: () => EveningPlanMustDoCard(
          key: const ValueKey('evening_plan_card_must_do'),
          candidates: [?_plan.mustDo, ..._candidates],
          suggestedIds: _suggestedIds,
          selectedId: _plan.mustDo?.id,
          onChoose: controller.chooseMustDo,
          onOwn: controller.chooseOwnMustDo,
        ),
      ),
      EveningPlanParts.moreItems when _plan.mustDo != null => _step(
        context,
        EveningPlanStep.furtherItems,
        latest: latest,
        open: () => EveningPlanFurtherCard(
          key: const ValueKey('evening_plan_card_further'),
          plan: _plan,
          candidates: _candidates,
          suggestedIds: _suggestedIds,
          onDone: controller.chooseFurtherItems,
          onOwn: controller.addCandidate,
        ),
      ),
      EveningPlanParts.estimate => _estimate(
        context,
        _item(part[EveningPlanParts.itemProp]),
        latest: latest,
      ),
      EveningPlanParts.startCue when _plan.mustDo != null => _step(
        context,
        EveningPlanStep.startCue,
        latest: latest,
        open: () => EveningPlanStartCard(
          key: const ValueKey('evening_plan_card_start'),
          mustDo: _plan.mustDo!,
          cues: _cues(context),
          onDone: (cue, firstStep) =>
              controller.setStart(cue: cue, firstStep: firstStep),
        ),
      ),
      EveningPlanParts.review when latest && _plan.mustDo != null =>
        EveningPlanConfirmCard(
          key: const ValueKey('evening_plan_card_confirm'),
          plan: _plan,
          day: day,
          onEstimate: controller.setEstimate,
          onRemove: controller.removeItem,
          onOpenSource: onOpenSource,
          onSave: controller.confirm,
        ),
      EveningPlanParts.dayShape => EveningPlanDayShape(
        key: ValueKey('evening_plan_day_shape_turn_$turn'),
        day: day,
        appointments: state.context.appointments,
        workingDay: state.context.workingDay,
        freeMinutes: _plan.freeMinutes,
      ),
      EveningPlanParts.budget => DesignSystemSectionCard(
        key: ValueKey('evening_plan_budget_turn_$turn'),
        child: EveningPlanBudgetMeter(
          plannedMinutes: eveningPlanPlannedMinutes(_plan),
          freeMinutes: _plan.freeMinutes,
        ),
      ),
      EveningPlanParts.planSoFar when _plan.items.isNotEmpty =>
        EveningPlanSoFar(
          key: ValueKey('evening_plan_so_far_turn_$turn'),
          plan: _plan,
          day: day,
        ),
      _ => const SizedBox.shrink(),
    };
  }

  /// A step card at one showing: open, its answered line, or nothing.
  Widget _step(
    BuildContext context,
    EveningPlanStep step, {
    required bool latest,
    required Widget Function() open,
  }) {
    final answered = _answered(context, step);
    if (latest && (state.reopened == step || answered == null)) return open();
    if (answered == null) return const SizedBox.shrink();
    return EveningPlanAnsweredLine(
      key: ValueKey(
        'evening_plan_answered_${step.name}${latest ? '' : '_earlier'}',
      ),
      label: answered.$1,
      summary: answered.$2,
      onChange: latest ? () => controller.reopen(step) : null,
    );
  }

  /// The answered line of [step] — label and summary — or null while the
  /// step is unanswered.
  (String, String)? _answered(BuildContext context, EveningPlanStep step) {
    final messages = context.messages;
    final mustDo = _plan.mustDo;
    return switch (step) {
      EveningPlanStep.leftovers
          when _plan.carryOvers.every((carryOver) => carryOver.isDecided) =>
        (
          messages.dailyOsEveningPlanLeftoversTitle,
          messages.dailyOsEveningPlanLeftoversSummary(
            _count(EveningCarryOverDecision.tomorrow),
            _count(EveningCarryOverDecision.move),
            _count(EveningCarryOverDecision.drop),
          ),
        ),
      EveningPlanStep.mustDo when mustDo != null => (
        messages.dailyOsEveningPlanMustDoLabel,
        eveningPlanChoiceLabel(context, mustDo),
      ),
      EveningPlanStep.furtherItems when _plan.furtherItemsDone => (
        messages.dailyOsEveningPlanFurtherTitle,
        _plan.items.length > 1
            ? _plan.items.skip(1).map((item) => item.title).join(', ')
            : messages.dailyOsEveningPlanFurtherNone,
      ),
      EveningPlanStep.startCue when mustDo != null && mustDo.hasStart => (
        messages.dailyOsEveningPlanStartTitle,
        messages.dailyOsEveningPlanStartSummary(
          mustDo.startCue!,
          mustDo.firstStep!,
        ),
      ),
      _ => null,
    };
  }

  /// An estimate: chips at its latest showing until one is picked, then
  /// what was picked.
  Widget _estimate(
    BuildContext context,
    EveningPlanItem? item, {
    required bool latest,
  }) {
    if (item == null) return const SizedBox.shrink();
    // Once picked it folds like any card: the Review card changes it.
    if (latest && item.estimateMinutes == null) {
      return EveningPlanEstimateCard(
        key: ValueKey('evening_plan_card_estimate_${item.id}'),
        item: item,
        onPick: (minutes) => controller.setEstimate(item.id, minutes),
      );
    }
    final minutes = item.estimateMinutes;
    return minutes == null
        ? const SizedBox.shrink()
        : EveningPlanAnsweredLine(
            label: context.messages.dailyOsEveningPlanEstimateTitle,
            summary: '${item.title} · ${formatMinutesCompact(minutes)}',
          );
  }
}
