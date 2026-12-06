import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_inline_action.dart';
import 'package:lotti/features/design_system/components/calendar_pickers/design_system_date_picker_modal.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/inputs/design_system_text_input.dart';
import 'package:lotti/features/design_system/components/progress_bars/design_system_progress_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The frame every open card of the planning chat shares: a title and the
/// card's own controls under it.
class EveningPlanCard extends StatelessWidget {
  const new({
    required this.title,
    required this.children,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final subtitle = this.subtitle;
    return DesignSystemSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: tokens.typography.styles.subtitle.subtitle2.copyWith(
              color: tokens.colors.text.highEmphasis,
            ),
          ),
          if (subtitle != null) ...[
            SizedBox(height: tokens.spacing.step1),
            Text(
              subtitle,
              style: tokens.typography.styles.body.bodySmall.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
          ],
          for (final child in children) ...[
            SizedBox(height: tokens.spacing.step4),
            child,
          ],
        ],
      ),
    );
  }
}

/// An answered card, folded to one line: what was asked, what was answered,
/// and the way back in.
class EveningPlanAnsweredLine extends StatelessWidget {
  const new({
    required this.label,
    required this.summary,
    this.onChange,
    super.key,
  });

  final String label;
  final String summary;

  /// Opens the card again; null on an earlier showing of a card the chat
  /// shows again further down, which is where it is changed.
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final body = tokens.typography.styles.body.bodySmall;
    return DesignSystemSectionCard(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.step4,
        vertical: tokens.spacing.step3,
      ),
      child: Row(
        children: [
          Icon(
            LottiIcons.confirm,
            size: tokens.spacing.step5,
            color: tokens.colors.interactive.enabled,
          ),
          SizedBox(width: tokens.spacing.step3),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: body.copyWith(
                      color: tokens.colors.text.highEmphasis,
                      fontWeight: tokens
                          .typography
                          .styles
                          .subtitle
                          .subtitle2
                          .fontWeight,
                    ),
                  ),
                  TextSpan(text: ' · $summary'),
                ],
              ),
              style: body.copyWith(color: tokens.colors.text.mediumEmphasis),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onChange case final onChange?) ...[
            SizedBox(width: tokens.spacing.step3),
            DesignSystemInlineAction(
              label: context.messages.dailyOsEveningPlanChange,
              semanticsLabel:
                  '${context.messages.dailyOsEveningPlanChange}: $label',
              onTap: onChange,
            ),
          ],
        ],
      ),
    );
  }
}

/// A title that opens the task or goal it stands for; plain text without one.
class EveningPlanSourceTitle extends StatelessWidget {
  const new({required this.title, this.onOpen, super.key});

  final String title;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final onOpen = this.onOpen;
    final label = Text(
      title,
      style: tokens.typography.styles.body.bodyMedium.copyWith(
        color: tokens.colors.text.highEmphasis,
      ),
    );
    if (onOpen == null) {
      // The inset and row height of the linked form, so titles line up down
      // a card whether or not they open something.
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: tokens.spacing.step8),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step2),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: label,
          ),
        ),
      );
    }
    return DesignSystemInlineAction(
      labelWidget: label,
      semanticsLabel:
          '${context.messages.dailyOsEveningPlanOpenSource}: $title',
      ink: tokens.colors.text.highEmphasis,
      trailingIcon: LottiIcons.link,
      onTap: onOpen,
    );
  }
}

/// "Something else": a dashed pill that opens a field for the user's own
/// words. What is typed there goes into the plan as typed — no model reads
/// it.
class EveningPlanOwnAnswer extends StatefulWidget {
  const new({required this.onSubmit, super.key});

  final ValueChanged<String> onSubmit;

  @override
  State<EveningPlanOwnAnswer> createState() => _EveningPlanOwnAnswerState();
}

class _EveningPlanOwnAnswerState extends State<EveningPlanOwnAnswer> {
  final _controller = TextEditingController();
  bool _open = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    setState(() => _open = false);
    widget.onSubmit(text);
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    if (!_open) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: DsPill(
          key: const Key('evening_plan_something_else'),
          variant: DsPillVariant.muted,
          label: messages.dailyOsEveningPlanSomethingElse,
          onTap: () => setState(() => _open = true),
        ),
      );
    }
    return DesignSystemTextInput(
      key: const Key('evening_plan_own_answer'),
      controller: _controller,
      size: DesignSystemTextInputSize.small,
      hintText: messages.dailyOsEveningPlanSomethingElseHint,
      autofocus: true,
      textCapitalization: TextCapitalization.sentences,
      trailingIcon: LottiIcons.add,
      onTrailingIconTap: _submit,
      trailingIconTooltip: messages.dailyOsEveningPlanAdd,
      onSubmitted: (_) => _submit(),
    );
  }
}

/// What a choice chip reads: the item, its estimate when it has one, and a
/// mark for a task that is due or a goal that needs attention.
String eveningPlanChoiceLabel(
  BuildContext context,
  EveningPlanItem item, {
  bool suggested = false,
}) {
  final messages = context.messages;
  final minutes = item.estimateMinutes;
  return [
    item.title,
    if (minutes != null) formatMinutesCompact(minutes),
    if (suggested && item.goalId != null)
      messages.dailyOsEveningPlanChipGoal
    else if (suggested && item.taskId != null)
      messages.dailyOsEveningPlanChipDue,
  ].join(' · ');
}

/// One decision per item left unfinished: tomorrow, another day, or not at
/// all. The three read alike on purpose — dropping is a decision, not a
/// failure.
class EveningPlanLeftoversCard extends StatelessWidget {
  const new({
    required this.planDate,
    required this.carryOvers,
    required this.onDecide,
    required this.onOpenTask,
    this.onDone,
    super.key,
  });

  final DateTime planDate;
  final List<EveningCarryOver> carryOvers;
  final void Function(
    String id,
    EveningCarryOverDecision decision, {
    DateTime? movedTo,
  })
  onDecide;
  final ValueChanged<String> onOpenTask;

  /// Closes a card that was opened again; null while it is first answered,
  /// when the last decision closes it.
  final VoidCallback? onDone;

  Future<void> _move(BuildContext context, EveningCarryOver carryOver) async {
    final first = DateTime(planDate.year, planDate.month, planDate.day + 1);
    final picked = await showDesignSystemDatePicker(
      context: context,
      title: context.messages.dailyOsNextShutdownCarryoverPickDate,
      initialDate: carryOver.movedTo ?? first,
      firstDate: first,
      lastDate: DateTime(first.year + 1, first.month, first.day),
    );
    final date = picked?.date;
    if (date != null) {
      onDecide(carryOver.id, EveningCarryOverDecision.move, movedTo: date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final onDone = this.onDone;
    return EveningPlanCard(
      title: messages.dailyOsEveningPlanLeftoversTitle,
      children: [
        for (final carryOver in carryOvers)
          Column(
            key: ValueKey('evening_plan_leftover_${carryOver.id}'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EveningPlanSourceTitle(
                title: carryOver.title,
                onOpen: switch (carryOver.taskId) {
                  final taskId? => () => onOpenTask(taskId),
                  null => null,
                },
              ),
              SizedBox(height: tokens.spacing.step2),
              Wrap(
                spacing: tokens.spacing.step2,
                runSpacing: tokens.spacing.step2,
                children: [
                  DesignSystemChip(
                    label: messages.dailyOsEveningPlanLeftoverTomorrow,
                    selected:
                        carryOver.decision == EveningCarryOverDecision.tomorrow,
                    size: DesignSystemChipSize.compactPillTouch,
                    onPressed: () => onDecide(
                      carryOver.id,
                      EveningCarryOverDecision.tomorrow,
                    ),
                  ),
                  // Another day is a task's new date; an item in the
                  // user's own words has none to move.
                  if (carryOver.taskId != null)
                    DesignSystemChip(
                      label: carryOver.isDecided && carryOver.movedTo != null
                          ? messages.dailyOsEveningPlanLeftoverMovedTo(
                              carryOver.movedTo!,
                            )
                          : messages.dailyOsEveningPlanLeftoverMove,
                      selected:
                          carryOver.decision == EveningCarryOverDecision.move &&
                          carryOver.isDecided,
                      size: DesignSystemChipSize.compactPillTouch,
                      onPressed: () => _move(context, carryOver),
                    ),
                  DesignSystemChip(
                    label: messages.dailyOsEveningPlanLeftoverDrop,
                    selected:
                        carryOver.decision == EveningCarryOverDecision.drop,
                    size: DesignSystemChipSize.compactPillTouch,
                    onPressed: () => onDecide(
                      carryOver.id,
                      EveningCarryOverDecision.drop,
                    ),
                  ),
                ],
              ),
            ],
          ),
        if (onDone != null)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: DesignSystemButton(
              label: messages.doneButton,
              variant: DesignSystemButtonVariant.secondary,
              onPressed: onDone,
            ),
          ),
      ],
    );
  }
}

/// The one item that has to happen: a single choice among the candidates,
/// or the user's own words.
class EveningPlanMustDoCard extends StatelessWidget {
  const new({
    required this.candidates,
    required this.suggestedIds,
    required this.selectedId,
    required this.onChoose,
    required this.onOwn,
    super.key,
  });

  final List<EveningPlanItem> candidates;

  /// The candidates that are due tasks and goals, which read as such.
  final Set<String> suggestedIds;
  final String? selectedId;
  final ValueChanged<EveningPlanItem> onChoose;
  final ValueChanged<String> onOwn;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return EveningPlanCard(
      title: context.messages.dailyOsEveningPlanMustDoLabel,
      children: [
        if (candidates.isNotEmpty)
          Wrap(
            spacing: tokens.spacing.step2,
            runSpacing: tokens.spacing.step2,
            children: [
              for (final item in candidates)
                DesignSystemChip(
                  key: ValueKey('evening_plan_must_do_${item.id}'),
                  label: eveningPlanChoiceLabel(
                    context,
                    item,
                    suggested: suggestedIds.contains(item.id),
                  ),
                  selected: item.id == selectedId,
                  size: DesignSystemChipSize.pillTouch,
                  onPressed: () => onChoose(item),
                ),
            ],
          ),
        EveningPlanOwnAnswer(onSubmit: onOwn),
      ],
    );
  }
}

/// Planned time against the day's free time, as the plan is put together.
/// Past the free time it says by how much, in the warning ink.
class EveningPlanBudgetMeter extends StatelessWidget {
  const new({
    required this.plannedMinutes,
    required this.freeMinutes,
    super.key,
  });

  final int plannedMinutes;

  /// Null while the day's free time is unknown: the total reads alone.
  final int? freeMinutes;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final free = freeMinutes;
    final planned = formatMinutesCompact(plannedMinutes);
    if (free == null) {
      return Text(
        messages.dailyOsEveningPlanBudgetNoFree(planned),
        style: tokens.typography.styles.others.caption.copyWith(
          color: tokens.colors.text.mediumEmphasis,
        ),
      );
    }
    final over = plannedMinutes > free;
    final label = over
        ? messages.dailyOsEveningPlanBudgetOver(
            planned,
            formatMinutesCompact(free),
            formatMinutesCompact(plannedMinutes - free),
          )
        : messages.dailyOsEveningPlanBudget(
            planned,
            formatMinutesCompact(free),
          );
    final warning = tokens.colors.alert.warning;
    return DesignSystemProgressBar(
      key: Key(over ? 'evening_plan_budget_over' : 'evening_plan_budget'),
      value: free == 0 ? 1 : (plannedMinutes / free).clamp(0, 1).toDouble(),
      label: label,
      labelColor: over ? warning.ink : null,
      fillColor: over ? warning.defaultColor : null,
      semanticsLabel: label,
    );
  }
}

/// Two or three more items: several choices, a running total against the
/// free time, and Done.
class EveningPlanFurtherCard extends StatefulWidget {
  const new({
    required this.plan,
    required this.candidates,
    required this.suggestedIds,
    required this.onDone,
    required this.onOwn,
    super.key,
  });

  final EveningPlanData plan;

  /// Everything on offer that the plan does not hold yet.
  final List<EveningPlanItem> candidates;
  final Set<String> suggestedIds;
  final ValueChanged<List<EveningPlanItem>> onDone;

  /// Adds the user's own words as a candidate and returns it.
  final Future<EveningPlanItem> Function(String title) onOwn;

  @override
  State<EveningPlanFurtherCard> createState() => _EveningPlanFurtherCardState();
}

class _EveningPlanFurtherCardState extends State<EveningPlanFurtherCard> {
  /// What is ticked, in the order it was ticked. Starts from the plan's own
  /// further items, so a card opened again shows its earlier answer.
  late final List<EveningPlanItem> _selected = widget.plan.items
      .skip(1)
      .toList();

  void _toggle(EveningPlanItem item) => setState(() {
    final at = _selected.indexWhere((selected) => selected.id == item.id);
    if (at >= 0) {
      _selected.removeAt(at);
    } else if (_selected.length < eveningPlanFurtherItemLimit) {
      _selected.add(item);
    }
  });

  /// Own words on their way into the candidates: Done waits for them.
  var _adding = 0;

  Future<void> _addOwn(String title) async {
    setState(() => _adding++);
    try {
      final item = await widget.onOwn(title);
      if (mounted && _selected.length < eveningPlanFurtherItemLimit) {
        _selected.add(item);
      }
    } finally {
      if (mounted) setState(() => _adding--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final selectedIds = {for (final item in _selected) item.id};
    // The plan's own further items stay on offer while the card is open
    // again, beside the candidates.
    final offered = [
      ...widget.plan.items.skip(1),
      for (final candidate in widget.candidates)
        if (!widget.plan.items.any((item) => item.id == candidate.id))
          candidate,
    ];
    final full = _selected.length >= eveningPlanFurtherItemLimit;
    final mustDoMinutes = widget.plan.mustDo?.estimateMinutes ?? 0;
    final planned =
        mustDoMinutes +
        _selected.fold<int>(
          0,
          (total, item) => total + (item.estimateMinutes ?? 0),
        );
    return EveningPlanCard(
      title: messages.dailyOsEveningPlanFurtherTitle,
      children: [
        if (offered.isNotEmpty)
          Wrap(
            spacing: tokens.spacing.step2,
            runSpacing: tokens.spacing.step2,
            children: [
              for (final item in offered)
                DesignSystemChip(
                  key: ValueKey('evening_plan_further_${item.id}'),
                  label: eveningPlanChoiceLabel(
                    context,
                    item,
                    suggested: widget.suggestedIds.contains(item.id),
                  ),
                  selected: selectedIds.contains(item.id),
                  size: DesignSystemChipSize.pillTouch,
                  // A full plan takes no more: ticking one off makes room.
                  onPressed: full && !selectedIds.contains(item.id)
                      ? null
                      : () => _toggle(item),
                ),
            ],
          ),
        if (full)
          Text(
            messages.dailyOsEveningPlanFurtherLimit(
              eveningPlanFurtherItemLimit,
            ),
            style: tokens.typography.styles.others.caption.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          )
        else
          EveningPlanOwnAnswer(onSubmit: _addOwn),
        EveningPlanBudgetMeter(
          plannedMinutes: planned,
          freeMinutes: widget.plan.freeMinutes,
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: DesignSystemButton(
            key: const Key('evening_plan_further_done'),
            label: _selected.isEmpty
                ? messages.dailyOsEveningPlanFurtherNone
                : messages.doneButton,
            variant: DesignSystemButtonVariant.secondary,
            onPressed: _adding > 0
                ? null
                : () => widget.onDone(List.of(_selected)),
          ),
        ),
      ],
    );
  }
}

/// The estimate chips: four rough sizes, which is as exact as an evening
/// guess gets.
class EveningPlanEstimateChips extends StatelessWidget {
  const new({
    required this.selectedMinutes,
    required this.onPick,
    super.key,
  });

  final int? selectedMinutes;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Wrap(
      spacing: tokens.spacing.step2,
      runSpacing: tokens.spacing.step2,
      children: [
        for (final minutes in eveningPlanEstimateChoices)
          DesignSystemChip(
            key: ValueKey('evening_plan_estimate_$minutes'),
            label: formatMinutesCompact(minutes),
            selected: minutes == selectedMinutes,
            size: DesignSystemChipSize.compactPillTouch,
            onPressed: () => onPick(minutes),
          ),
      ],
    );
  }
}

/// A rough estimate for one item.
class EveningPlanEstimateCard extends StatelessWidget {
  const new({
    required this.item,
    required this.onPick,
    super.key,
  });

  final EveningPlanItem item;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => EveningPlanCard(
    title: context.messages.dailyOsEveningPlanEstimateTitle,
    subtitle: item.title,
    children: [
      EveningPlanEstimateChips(
        selectedMinutes: item.estimateMinutes,
        onPick: onPick,
      ),
    ],
  );
}

/// What the must-do comes after and its first small step: a choice of cues
/// or the user's own, a field for the step, and Done once both are there.
class EveningPlanStartCard extends StatefulWidget {
  const new({
    required this.mustDo,
    required this.cues,
    required this.onDone,
    super.key,
  });

  final EveningPlanItem mustDo;

  /// The cues on offer: the day's fixed points, in day order.
  final List<String> cues;
  final void Function(String cue, String firstStep) onDone;

  @override
  State<EveningPlanStartCard> createState() => _EveningPlanStartCardState();
}

class _EveningPlanStartCardState extends State<EveningPlanStartCard> {
  late String? _cue = widget.mustDo.startCue;
  late final _step = TextEditingController(text: widget.mustDo.firstStep);

  @override
  void initState() {
    super.initState();
    _step.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _step.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final cue = _cue?.trim() ?? '';
    final cues = [
      ...widget.cues,
      // A cue in the user's own words stays on show as a choice.
      if (cue.isNotEmpty && !widget.cues.contains(cue)) cue,
    ];
    final ready = cue.isNotEmpty && _step.text.trim().isNotEmpty;
    return EveningPlanCard(
      title: messages.dailyOsEveningPlanStartTitle,
      subtitle: widget.mustDo.title,
      children: [
        Wrap(
          spacing: tokens.spacing.step2,
          runSpacing: tokens.spacing.step2,
          children: [
            for (final option in cues)
              DesignSystemChip(
                key: ValueKey('evening_plan_cue_$option'),
                label: option,
                selected: option == cue,
                size: DesignSystemChipSize.pillTouch,
                onPressed: () => setState(() => _cue = option),
              ),
          ],
        ),
        EveningPlanOwnAnswer(onSubmit: (text) => setState(() => _cue = text)),
        DesignSystemTextInput(
          key: const Key('evening_plan_first_step'),
          controller: _step,
          size: DesignSystemTextInputSize.small,
          label: messages.dailyOsEveningPlanFirstStepLabel,
          hintText: messages.dailyOsEveningPlanFirstStepHint,
          textCapitalization: TextCapitalization.sentences,
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: DesignSystemButton(
            key: const Key('evening_plan_start_done'),
            label: messages.doneButton,
            variant: DesignSystemButtonVariant.secondary,
            onPressed: ready
                ? () => widget.onDone(cue, _step.text.trim())
                : null,
          ),
        ),
      ],
    );
  }
}
