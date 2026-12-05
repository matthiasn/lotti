import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_cards.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_inline_action.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// One item of the plan as the Confirm card and the plan view read it: its
/// title — a link when it stands for a task or goal — and, for the must-do,
/// what it follows and its first step.
class _PlanItemText extends StatelessWidget {
  const new({
    required this.item,
    required this.isMustDo,
    required this.onOpenSource,
  });

  final EveningPlanItem item;
  final bool isMustDo;
  final ValueChanged<EveningPlanItem> onOpenSource;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final caption = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isMustDo)
          Text(messages.dailyOsEveningPlanMustDoLabel, style: caption),
        EveningPlanSourceTitle(
          title: item.title,
          onOpen: item.taskId != null || item.goalId != null
              ? () => onOpenSource(item)
              : null,
        ),
        if (isMustDo && item.hasStart)
          Text(
            messages.dailyOsEveningPlanStartSummary(
              item.startCue!,
              item.firstStep!,
            ),
            style: caption,
          ),
      ],
    );
  }
}

/// The whole plan, read back and still editable where it stands: an
/// estimate changes on its own chip, a further item comes out with one tap,
/// and one button saves it. Nothing is written before that button.
class EveningPlanConfirmCard extends StatefulWidget {
  const new({
    required this.plan,
    required this.day,
    required this.onEstimate,
    required this.onRemove,
    required this.onOpenSource,
    required this.onSave,
    super.key,
  });

  final EveningPlanData plan;

  /// The plan day's name, as the page titles it.
  final String day;
  final void Function(String itemId, int minutes) onEstimate;
  final ValueChanged<String> onRemove;
  final ValueChanged<EveningPlanItem> onOpenSource;
  final VoidCallback onSave;

  @override
  State<EveningPlanConfirmCard> createState() => _EveningPlanConfirmCardState();
}

class _EveningPlanConfirmCardState extends State<EveningPlanConfirmCard> {
  /// The item whose estimate chips are open.
  String? _estimating;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final plan = widget.plan;
    return EveningPlanCard(
      title: messages.dailyOsEveningPlanPageTitle(widget.day),
      children: [
        for (final (index, item) in plan.items.indexed)
          Column(
            key: ValueKey('evening_plan_confirm_${item.id}'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _PlanItemText(
                      item: item,
                      isMustDo: index == 0,
                      onOpenSource: widget.onOpenSource,
                    ),
                  ),
                  SizedBox(width: tokens.spacing.step3),
                  DsPill(
                    key: ValueKey('evening_plan_confirm_estimate_${item.id}'),
                    variant: DsPillVariant.outline,
                    color: tokens.colors.interactive.enabled,
                    label: formatMinutesCompact(item.estimateMinutes ?? 0),
                    selected: _estimating == item.id,
                    onTap: () => setState(
                      () =>
                          _estimating = _estimating == item.id ? null : item.id,
                    ),
                  ),
                  // The must-do changes on its own card, not by removal.
                  if (index > 0)
                    IconButton(
                      key: ValueKey('evening_plan_confirm_remove_${item.id}'),
                      icon: const Icon(LottiIcons.close),
                      tooltip: messages.dailyOsEveningPlanRemoveItem(
                        item.title,
                      ),
                      onPressed: () => widget.onRemove(item.id),
                    ),
                ],
              ),
              if (_estimating == item.id) ...[
                SizedBox(height: tokens.spacing.step2),
                EveningPlanEstimateChips(
                  selectedMinutes: item.estimateMinutes,
                  onPick: (minutes) {
                    setState(() => _estimating = null);
                    widget.onEstimate(item.id, minutes);
                  },
                ),
              ],
            ],
          ),
        EveningPlanBudgetMeter(
          plannedMinutes: eveningPlanPlannedMinutes(plan),
          freeMinutes: plan.freeMinutes,
        ),
        DesignSystemButton(
          key: const Key('evening_plan_save'),
          label: messages.dailyOsEveningPlanSave,
          fullWidth: true,
          onPressed: widget.onSave,
        ),
      ],
    );
  }
}

/// The confirmed plan, as the plan day reads it: every item with its three
/// outcomes one tap away, and the way back into the plan to change it.
class EveningPlanDayView extends StatelessWidget {
  const new({
    required this.plan,
    required this.day,
    required this.onOutcome,
    required this.onOpenSource,
    required this.onChange,
    super.key,
  });

  final EveningPlanData plan;
  final String day;
  final void Function(String itemId, EveningPlanItemOutcome outcome) onOutcome;
  final ValueChanged<EveningPlanItem> onOpenSource;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final outcomes = {
      EveningPlanItemOutcome.done: messages.dailyOsEveningPlanOutcomeDone,
      EveningPlanItemOutcome.moved: messages.dailyOsEveningPlanOutcomeMoved,
      EveningPlanItemOutcome.dropped: messages.dailyOsEveningPlanOutcomeDropped,
    };
    return EveningPlanCard(
      title: messages.dailyOsEveningPlanPageTitle(day),
      children: [
        for (final (index, item) in plan.items.indexed)
          Column(
            key: ValueKey('evening_plan_item_${item.id}'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _PlanItemText(
                      item: item,
                      isMustDo: index == 0,
                      onOpenSource: onOpenSource,
                    ),
                  ),
                  if (item.estimateMinutes case final minutes?) ...[
                    SizedBox(width: tokens.spacing.step3),
                    Text(
                      formatMinutesCompact(minutes),
                      style: tokens.typography.styles.others.caption.copyWith(
                        color: tokens.colors.text.mediumEmphasis,
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: tokens.spacing.step2),
              Wrap(
                spacing: tokens.spacing.step2,
                runSpacing: tokens.spacing.step2,
                children: [
                  for (final MapEntry(key: outcome, value: label)
                      in outcomes.entries)
                    DesignSystemChip(
                      key: ValueKey(
                        'evening_plan_outcome_${item.id}_${outcome.name}',
                      ),
                      label: label,
                      selected: item.outcome == outcome,
                      size: DesignSystemChipSize.compactPillTouch,
                      // The chosen outcome taps back to open.
                      onPressed: () => onOutcome(
                        item.id,
                        item.outcome == outcome
                            ? EveningPlanItemOutcome.open
                            : outcome,
                      ),
                    ),
                ],
              ),
            ],
          ),
        EveningPlanBudgetMeter(
          plannedMinutes: eveningPlanPlannedMinutes(plan),
          freeMinutes: plan.freeMinutes,
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: DesignSystemInlineAction(
            label: messages.dailyOsEveningPlanChangePlan,
            semanticsLabel: messages.dailyOsEveningPlanChangePlan,
            onTap: onChange,
          ),
        ),
      ],
    );
  }
}

/// Shown under a plan that was just saved, while the evening prompt is off:
/// the one place the app offers to make the session a routine.
class EveningPlanRemindOffer extends StatelessWidget {
  const new({required this.onAccept, super.key});

  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    return EveningPlanCard(
      title: messages.dailyOsEveningPlanRemindOfferTitle,
      subtitle: messages.dailyOsEveningPlanRemindOfferBody,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: DesignSystemButton(
            key: const Key('evening_plan_remind'),
            label: messages.dailyOsEveningPlanRemindOfferAction,
            variant: DesignSystemButtonVariant.secondary,
            onPressed: onAccept,
          ),
        ),
      ],
    );
  }
}
