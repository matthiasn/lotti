import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_chat_context_service.dart'
    show dueTaskDefaultMinutes;
import 'package:lotti/features/daily_os_next/logic/day_agent_interface.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_prompt_providers.dart';
import 'package:lotti/features/daily_os_next/state/plan_card_providers.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/theme_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The shortest free stretch worth offering to fill.
const _minimumFillMinutes = 15;

/// A free stretch of the day, and the due tasks that fit in it.
typedef _Slot = ({DateTime start, DateTime end, List<Task> tasks});

int _minutesOf(Task task) => switch (task.data.estimate?.inMinutes) {
  final minutes? when minutes > 0 => minutes,
  _ => dueTaskDefaultMinutes,
};

/// What the planner wants to do to the day, as one card the user settles
/// with one tap (ADR 0231): a drafted day, or changes to a live plan.
///
/// Each row can be taken off and put back; Save applies the rest at once. On
/// a drafted day it also says how many due tasks have no slot: saving leaves
/// them open, or the user fills a free stretch with one. Decided, the card
/// folds to a line with Undo.
class DayPlanCard extends ConsumerStatefulWidget {
  const new({required this.day, required this.diff, super.key});

  final DateTime day;
  final PlanDiff diff;

  @override
  ConsumerState<DayPlanCard> createState() => _DayPlanCardState();
}

class _DayPlanCardState extends ConsumerState<DayPlanCard> {
  bool _busy = false;
  bool _picking = false;

  Future<void> _write(
    Future<void> Function(DayAgentInterface agent) write, {
    bool plansDay = false,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    // A card in a lazy transcript can scroll away and unmount while this is
    // saved; the refresh below must still happen.
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await write(ref.read(dayAgentProvider));
      // The day may have a plan now: the offer to plan it comes down and the
      // planning goal counts it. Not a failed save if that fails.
      if (plansDay) {
        container
            .read(eveningPlanPromptsProvider)
            .onDayPlanned(widget.day)
            .ignore();
      }
    } on Object {
      // Nothing changed on the card; say so.
      if (mounted) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.changeSetConfirmError,
          replaceCurrent: true,
        );
      }
    } finally {
      container
        ..invalidate(pendingPlanDiffsProvider(widget.day))
        ..invalidate(planDiffProvider)
        ..invalidate(currentDraftPlanProvider(widget.day));
      if (mounted) {
        setState(() {
          _busy = false;
          _picking = false;
        });
      }
    }
  }

  /// The day's open due tasks that would have no slot once this is saved and
  /// that the user has not left open before.
  List<Task> _withoutSlot(List<TimeBlock> blocks) {
    if (!widget.diff.isDraft) return const [];
    final settled = {
      for (final block in blocks) ?block.taskId,
      ...widget.diff.currentPlan.leftOpenTaskIds,
    };
    return [
      for (final task
          in ref.watch(dayOpenDueTasksProvider(widget.day)).value ??
              const <Task>[])
        if (!settled.contains(task.meta.id)) task,
    ];
  }

  /// The first free stretch between two blocks, still ahead, that one of
  /// [tasks] fits in.
  _Slot? _freeSlot(List<TimeBlock> blocks, List<Task> tasks) {
    var from = clock.now();
    for (final (index, block) in blocks.indexed) {
      final free = block.start.difference(from).inMinutes;
      if (index > 0 && free >= _minimumFillMinutes) {
        final fitting = [
          for (final task in tasks)
            if (task.meta.categoryId != null && _minutesOf(task) <= free) task,
        ];
        if (fitting.isNotEmpty) {
          return (start: from, end: block.start, tasks: fitting);
        }
      }
      if (block.end.isAfter(from)) from = block.end;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final diff = widget.diff;
    final messages = context.messages;
    if (diff.replaced) {
      return _Replaced(label: messages.dailyOsPlanCardReplaced);
    }
    if (!diff.waits) return _receipt();
    final kept = ref.read(keptPlanCardsProvider.notifier);
    if (ref.watch(keptPlanCardsProvider).contains(diff.id)) {
      return _Folded(
        icon: LottiIcons.edit,
        title: messages.dailyOsPlanCardKept,
        action: messages.dailyOsPlanCardReview,
        onAction: () => kept.review(diff.id),
      );
    }
    return _card(onKeep: () => kept.keep(diff.id));
  }

  Widget _receipt() {
    final diff = widget.diff;
    final messages = context.messages;
    final saved = [
      for (final change in diff.changes)
        if (change.decision == PlanDiffChangeDecision.accepted) change,
    ];
    return _Folded(
      icon: saved.isEmpty ? LottiIcons.close : LottiIcons.confirm,
      settled: saved.isNotEmpty,
      title: saved.isEmpty
          ? messages.dailyOsPlanCardDiscarded
          : _onlyAdds(saved)
          ? messages.dailyOsPlanCardSavedBlocks(saved.length)
          : messages.dailyOsPlanCardSavedChanges(saved.length),
      detail: diff.leftOpenCount > 0
          ? messages.dailyOsPlanCardLeftOpen(diff.leftOpenCount)
          : null,
      action: messages.designSystemUndoLabel,
      onAction: diff.canUndo && !_busy
          ? () => _write((agent) => agent.undoDiff(diff)).ignore()
          : null,
    );
  }

  bool _onlyAdds(List<PlanDiffChange> changes) =>
      widget.diff.isDraft &&
      changes.every((change) => change.kind == PlanDiffChangeKind.added);

  Widget _card({required VoidCallback onKeep}) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final diff = widget.diff;
    final rows = [
      for (final change in diff.changes)
        if (change.decision == PlanDiffChangeDecision.pending) change,
    ]..sort((a, b) => _startOf(a).compareTo(_startOf(b)));
    final kept = [
      for (final change in rows)
        if (change.kept) change,
    ];
    final blocks = diff.resultingBlocks;
    final open = kept.isEmpty ? const <Task>[] : _withoutSlot(blocks);
    final slot = _freeSlot(blocks, open);
    final firstPlan =
        diff.isDraft && diff.currentPlan.blocks.isEmpty && _onlyAdds(rows);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: tokens.colors.background.level02,
        borderRadius: BorderRadius.circular(tokens.radii.l),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.radii.l),
        border: Border.all(color: tokens.colors.decorative.level01),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              tokens.spacing.step5,
              tokens.spacing.step5,
              tokens.spacing.step5,
              tokens.spacing.step2,
            ),
            child: Row(
              spacing: tokens.spacing.step3,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      firstPlan
                          ? _planTitle()
                          : messages.dailyOsPlanCardChanges(rows.length),
                      style: tokens.typography.styles.subtitle.subtitle1
                          .copyWith(color: tokens.colors.text.highEmphasis),
                    ),
                  ),
                ),
                Text(
                  messages.dailyOsPlanCardNotSaved,
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: open.isEmpty
                        ? tokens.colors.text.mediumEmphasis
                        : tokens.colors.alert.warning.ink,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: tokens.spacing.step5,
              // The row's own control carries the rest of the gutter.
              end: tokens.spacing.step2,
              bottom: tokens.spacing.step3,
            ),
            child: _ChangeTable(
              rows: rows,
              onToggle: _busy
                  ? null
                  : (change) => _write(
                      (agent) => agent.setChangeRemoved(
                        diff,
                        change,
                        removed: !change.removed,
                      ),
                    ).ignore(),
            ),
          ),
          if (open.isNotEmpty) _OpenDueStrip(tasks: open),
          if (_picking && slot != null)
            _SlotPicker(
              slot: slot,
              onPick: _busy
                  ? null
                  : (task) => _write(
                      (agent) => agent.addTaskToDiff(
                        diff,
                        taskId: task.meta.id,
                        start: slot.start,
                        end: slot.start.add(
                          Duration(minutes: _minutesOf(task)),
                        ),
                      ),
                    ).ignore(),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              tokens.spacing.step5,
              tokens.spacing.step4,
              tokens.spacing.step5,
              tokens.spacing.step4,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: tokens.spacing.step3,
              children: [
                DesignSystemButton(
                  fullWidth: true,
                  size: DesignSystemButtonSize.medium,
                  isLoading: _busy,
                  label: kept.isEmpty
                      ? messages.dailyOsPlanCardNothing
                      : open.isNotEmpty
                      ? messages.dailyOsPlanCardSaveLeaveOpen(
                          kept.length,
                          open.length,
                        )
                      : _onlyAdds(kept)
                      ? messages.dailyOsPlanCardSaveBlocks(kept.length)
                      : messages.dailyOsPlanCardSaveChanges(kept.length),
                  onPressed: kept.isEmpty
                      ? null
                      : () => _write(
                          (agent) => agent.saveDiff(
                            diff,
                            leaveOpenTaskIds: [
                              for (final task in open) task.meta.id,
                            ],
                          ),
                          plansDay: true,
                        ).ignore(),
                ),
                Wrap(
                  alignment: slot == null
                      ? WrapAlignment.center
                      : WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: tokens.spacing.step3,
                  children: [
                    if (slot != null)
                      Semantics(
                        expanded: _picking,
                        child: DesignSystemButton(
                          size: DesignSystemButtonSize.medium,
                          variant: DesignSystemButtonVariant.outlined,
                          label: messages.dailyOsPlanCardFill(
                            formatClockRange(context, slot.start, slot.end),
                          ),
                          onPressed: _busy
                              ? null
                              : () => setState(() => _picking = !_picking),
                        ),
                      ),
                    // With every row taken off there is nothing to keep; the
                    // way out is to let the draft go.
                    if (kept.isEmpty)
                      DesignSystemButton(
                        size: DesignSystemButtonSize.medium,
                        variant: DesignSystemButtonVariant.quiet,
                        label: messages.dailyOsPlanCardDiscard,
                        onPressed: _busy
                            ? null
                            : () => _write(
                                (agent) => agent.discardDiff(diff),
                              ).ignore(),
                      )
                    else
                      DesignSystemButton(
                        size: DesignSystemButtonSize.medium,
                        variant: DesignSystemButtonVariant.quiet,
                        label: messages.dailyOsPlanCardKeep,
                        onPressed: onKeep,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _planTitle() {
    final now = clock.now();
    final day = widget.day;
    if (DateUtils.isSameDay(day, now)) {
      return context.messages.dailyOsPlanCardToday;
    }
    final locale = Localizations.localeOf(context).toString();
    return context.messages.dailyOsPlanCardDay(
      DateFormat.MMMEd(locale).format(day),
    );
  }
}

DateTime _startOf(PlanDiffChange change) =>
    change.toStart ?? change.fromStart ?? DateTime(0);

/// The changes as rows sharing one time column, whatever the clock format
/// or the text size.
class _ChangeTable extends ConsumerWidget {
  const new({required this.rows, required this.onToggle});

  final List<PlanDiffChange> rows;

  /// Takes a row off the card or puts it back; null while a tap is saved.
  final ValueChanged<PlanDiffChange>? onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    // An event is named as it may be shown now, not as the plan stored it. A
    // change whose block is gone cannot be saved, and what the block held is
    // no longer known, so it is not named either.
    LiveTaskMetadata eventOf(PlanDiffChange change) =>
        change.blockId != null && change.fromStart == null
        ? LiveTaskMetadata(
            title: context.messages.conflictDetailEntryNotFoundTitle,
            hidden: true,
          )
        : watchLiveTaskMetadata(ref, change.eventId, isEvent: true);
    return Table(
      columnWidths: const {
        0: MinColumnWidth(IntrinsicColumnWidth(), FractionColumnWidth(0.4)),
        1: FlexColumnWidth(),
        2: IntrinsicColumnWidth(),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: TableBorder(
        horizontalInside: BorderSide(color: tokens.colors.decorative.level01),
      ),
      children: [
        for (final (change, event) in [
          for (final change in rows) (change, eventOf(change)),
        ])
          TableRow(
            key: ValueKey(change.id),
            children: [
              Padding(
                padding: EdgeInsetsDirectional.only(
                  end: tokens.spacing.step4,
                ),
                child: _ChangeTimes(change: change),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: tokens.spacing.step3),
                child: _ChangeTitle(
                  change: change,
                  title: event.title ?? change.title,
                  reason: event.hidden ? '' : change.reason,
                ),
              ),
              _toggle(context, change, event.title ?? change.title),
            ],
          ),
      ],
    );
  }

  Widget _toggle(BuildContext context, PlanDiffChange change, String title) {
    final messages = context.messages;
    final toggle = onToggle;
    final onPressed = toggle == null ? null : () => toggle(change);
    if (change.removed) {
      return DesignSystemButton(
        key: ValueKey('plan_card_put_back_${change.id}'),
        variant: DesignSystemButtonVariant.tertiary,
        label: messages.dailyOsPlanCardPutBack,
        semanticsLabel: messages.dailyOsPlanCardPutBackNamed(title),
        onPressed: onPressed,
      );
    }
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: DesignSystemIconAction(
        key: ValueKey('plan_card_remove_${change.id}'),
        icon: LottiIcons.close,
        tooltip: change.kind == PlanDiffChangeKind.added
            ? messages.dailyOsPlanCardRemove(title)
            : messages.dailyOsPlanCardDiscardChange(title),
        onPressed: onPressed,
      ),
    );
  }
}

/// When a change puts its block: the old time, struck, above the new one.
class _ChangeTimes extends StatelessWidget {
  const new({required this.change});

  final PlanDiffChange change;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final style = tokens.typography.styles.body.bodySmall.copyWith(
      color: change.removed
          ? tokens.colors.text.lowEmphasis
          : tokens.colors.text.mediumEmphasis,
      fontFeatures: numericBadgeFontFeatures,
    );
    final gone = change.removed || change.kind == PlanDiffChangeKind.dropped;
    final from = change.fromStart;
    final fromEnd = change.fromEnd;
    final to = change.toStart ?? from;
    final toEnd = change.toEnd ?? fromEnd;
    final moved =
        change.kind == PlanDiffChangeKind.moved &&
        !change.removed &&
        from != null &&
        fromEnd != null &&
        (from != to || fromEnd != toEnd);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (moved)
          Text(
            runsToDayEnd(from, fromEnd)
                ? context.messages.dailyOsPlanChangeFrom(
                    formatClock(context, from),
                  )
                : formatClockRange(context, from, fromEnd),
            style: tokens.typography.styles.others.caption.copyWith(
              color: tokens.colors.text.lowEmphasis,
              decoration: TextDecoration.lineThrough,
              fontFeatures: numericBadgeFontFeatures,
            ),
          ),
        if (to != null && toEnd != null)
          Text(
            // Until the day ends, as leaving is: only its start says anything.
            runsToDayEnd(to, toEnd)
                ? context.messages.dailyOsPlanChangeFrom(
                    formatClock(context, to),
                  )
                : formatClockRange(context, to, toEnd),
            style: gone
                ? style.copyWith(decoration: TextDecoration.lineThrough)
                : style,
          ),
      ],
    );
  }
}

/// What a change is about, and the one thing worth knowing about it: that
/// the planner chose its time, that it drops out, or why.
class _ChangeTitle extends StatelessWidget {
  const new({required this.change, required this.title, required this.reason});

  final PlanDiffChange change;
  final String title;
  final String reason;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final caption = tokens.typography.styles.others.caption;
    final dropped = change.kind == PlanDiffChangeKind.dropped;
    final note = [
      if (dropped) messages.dailyOsNextRefineDiffDropped,
      if (reason.isNotEmpty) reason,
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: tokens.typography.styles.subtitle.subtitle2.copyWith(
            color: change.removed
                ? tokens.colors.text.lowEmphasis
                : tokens.colors.text.highEmphasis,
            decoration: change.removed ? TextDecoration.lineThrough : null,
          ),
        ),
        if (!change.removed && change.timeSuggested && !dropped)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: tokens.spacing.step1,
            children: [
              Icon(
                LottiIcons.aiSpark,
                size: tokens.typography.size.caption,
                color: tokens.colors.aiCard.accent,
              ),
              Flexible(
                child: Text(
                  messages.dailyOsPlanCardTimeSuggested,
                  style: caption.copyWith(color: tokens.colors.aiCard.accent),
                ),
              ),
            ],
          )
        else if (!change.removed && note.isNotEmpty)
          Text(
            note,
            style: caption.copyWith(color: tokens.colors.text.mediumEmphasis),
          ),
      ],
    );
  }
}

/// How many due tasks have no slot, naming the first of them: the one thing
/// on the card that is the user's to decide.
class _OpenDueStrip extends StatelessWidget {
  const new({required this.tasks});

  static const _named = 2;

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final warning = tokens.colors.alert.warning;
    final rest = tasks.length - _named;
    return ColoredBox(
      color: warning.defaultColor.withValues(alpha: 0.12),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.step5,
          vertical: tokens.spacing.step4,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: tokens.spacing.step3,
          children: [
            Icon(
              LottiIcons.warning,
              size: tokens.typography.lineHeight.bodySmall,
              color: warning.ink,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.messages.dailyOsPlanCardOpenDue(tasks.length),
                    style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                      color: tokens.colors.text.highEmphasis,
                    ),
                  ),
                  Text(
                    [
                      for (final task in tasks.take(_named)) task.data.title,
                      if (rest > 0) '+$rest',
                    ].join(', '),
                    style: tokens.typography.styles.others.caption.copyWith(
                      color: tokens.colors.text.mediumEmphasis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The due tasks that fit the free stretch, each with its length.
class _SlotPicker extends StatelessWidget {
  const new({required this.slot, required this.onPick});

  final _Slot slot;
  final ValueChanged<Task>? onPick;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final body = tokens.typography.styles.body.bodySmall;
    final pick = onPick;
    return Padding(
      padding: EdgeInsets.only(top: tokens.spacing.step3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final task in slot.tasks)
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: ValueKey('plan_card_fill_${task.meta.id}'),
                onTap: pick == null ? null : () => pick(task),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: TapTargets.minimum,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: tokens.spacing.step5,
                      vertical: tokens.spacing.step2,
                    ),
                    child: Row(
                      spacing: tokens.spacing.step3,
                      children: [
                        Expanded(
                          child: Text(
                            task.data.title,
                            style: body.copyWith(
                              color: tokens.colors.text.highEmphasis,
                            ),
                          ),
                        ),
                        Text(
                          formatMinutesCompact(_minutesOf(task)),
                          style: body.copyWith(
                            color: tokens.colors.text.mediumEmphasis,
                            fontFeatures: numericBadgeFontFeatures,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A card with nothing left to settle here, as one line.
class _Folded extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.action,
    required this.onAction,
    this.detail,
    this.settled = false,
  });

  final IconData icon;
  final String title;
  final String? detail;
  final bool settled;
  final String action;

  /// Null leaves the action out: it can no longer be taken.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Container(
      constraints: const BoxConstraints(minHeight: TapTargets.minimum),
      decoration: BoxDecoration(
        color: tokens.colors.background.level02,
        borderRadius: BorderRadius.circular(tokens.radii.l),
        border: Border.all(color: tokens.colors.decorative.level01),
      ),
      padding: EdgeInsetsDirectional.only(
        start: tokens.spacing.step5,
        end: tokens.spacing.step2,
        top: tokens.spacing.step2,
        bottom: tokens.spacing.step2,
      ),
      child: Row(
        spacing: tokens.spacing.step3,
        children: [
          Icon(
            icon,
            size: tokens.typography.lineHeight.bodySmall,
            color: settled
                ? tokens.colors.interactive.enabled
                : tokens.colors.text.mediumEmphasis,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                    color: tokens.colors.text.highEmphasis,
                  ),
                ),
                if (detail case final detail?)
                  Text(
                    detail,
                    style: tokens.typography.styles.others.caption.copyWith(
                      color: tokens.colors.text.mediumEmphasis,
                    ),
                  ),
              ],
            ),
          ),
          if (onAction case final onAction?)
            DesignSystemButton(
              variant: DesignSystemButtonVariant.tertiary,
              label: action,
              onPressed: onAction,
            ),
        ],
      ),
    );
  }
}

/// Where a draft stood that a newer one took the place of.
class _Replaced extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Text(
      label,
      style: tokens.typography.styles.others.caption.copyWith(
        color: tokens.colors.text.lowEmphasis,
      ),
    );
  }
}
