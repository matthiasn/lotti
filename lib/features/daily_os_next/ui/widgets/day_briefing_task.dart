import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_interface.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_briefing_entries.dart';
import 'package:lotti/features/daily_os_next/logic/day_briefing_facts.dart';
import 'package:lotti/features/daily_os_next/logic/day_free_slot.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_task_provider.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_task_totals_card.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/checkboxes/design_system_checkbox.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/checklist_item_controller.dart';
import 'package:lotti/features/tasks/ui/widgets/task_showcase_chips.dart';
import 'package:lotti/features/tasks/util/due_date_utils.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/task_progress_controller.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamed;
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:material_ui/material_ui.dart';

/// One task of the day briefing: when it is planned and due, the planner's
/// [line] on it, its status and time against its budget, its open checklist
/// items to tick off, and what to do with it today.
///
/// Everything but [line] is read live, so a tick or a finished task shows at
/// once. Renders nothing before the task has been read and once it is gone.
class DayBriefingTaskItem extends ConsumerStatefulWidget {
  const new({
    required this.entry,
    required this.draft,
    required this.hasPlan,
    required this.minutesToday,
    required this.showDivider,
    this.line,
    super.key,
  });

  final DayBriefingEntry entry;
  final DraftPlan draft;

  /// Whether the day has a plan a task can be put on.
  final bool hasPlan;

  /// The time recorded on the task on this day.
  final int minutesToday;

  /// What the planner wrote about the task, if it did.
  final String? line;
  final bool showDivider;

  @override
  ConsumerState<DayBriefingTaskItem> createState() =>
      _DayBriefingTaskItemState();
}

class _DayBriefingTaskItemState extends ConsumerState<DayBriefingTaskItem> {
  bool _busy = false;

  DateTime get _day => widget.draft.dayDate;

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final read = ref.watch(dayBriefingTaskProvider(entry.taskId)).value;
    if (read == null) return const SizedBox.shrink();
    final (:task, :items) = read;
    if (task.meta.private == true &&
        ref.watch(configFlagProvider(privateFlag)).value != true) {
      return const SizedBox.shrink();
    }
    final tokens = context.designTokens;
    final messages = context.messages;
    final live = watchLiveTaskMetadata(ref, entry.taskId);
    final progress = ref
        .watch(taskProgressControllerProvider(entry.taskId))
        .value;
    final spent = progress?.progress.inMinutes ?? 0;
    final budget = progress?.estimate.inMinutes ?? 0;
    final done = entry.done || live.closed;
    final today = widget.minutesToday;
    final caption = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
      fontFeatures: dayFigures,
    );
    final body = tokens.typography.styles.body.bodySmall;
    final open = [
      for (final item in items)
        if (!item.data.isArchived &&
            (!item.data.isChecked ||
                DateUtils.isSameDay(item.data.checkedAt?.toLocal(), _day)))
          item,
    ];
    final shown = open.take(dayBriefingMaxChecklistItems);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showDivider) const DesignSystemDivider(),
        SizedBox(height: tokens.spacing.step4),
        Row(
          spacing: tokens.spacing.step3,
          children: [
            DayCategoryDot(
              colorHex: live.categoryColorHex ?? '',
              name: live.categoryName,
            ),
            Expanded(
              child: Text(
                task.data.title,
                style: body.copyWith(
                  fontWeight: tokens.typography.weight.semiBold,
                  color: done
                      ? tokens.colors.text.lowEmphasis
                      : tokens.colors.text.highEmphasis,
                  decoration: done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            Tooltip(
              message: task.data.priority.localizedLabel(context),
              child: TaskShowcasePriorityGlyph(priority: task.data.priority),
            ),
          ],
        ),
        SizedBox(height: tokens.spacing.step1),
        Text(_when(context, task, done: done), style: caption),
        if (widget.line case final line?) ...[
          SizedBox(height: tokens.spacing.step3),
          DayBriefingLine(line),
        ],
        SizedBox(height: tokens.spacing.step3),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: tokens.spacing.step4,
          runSpacing: tokens.spacing.step1,
          children: [
            Text(
              [
                task.data.status.localizedLabel(context),
                [
                  if (!DateUtils.isSameDay(_day, clock.now())) ...[
                    if (today > 0)
                      messages.dailyOsBriefingSpentThatDay(
                        formatMinutesCompact(today),
                      ),
                  ] else if (today > 0)
                    messages.dailyOsBriefingSpentToday(
                      formatMinutesCompact(today),
                    )
                  else
                    messages.dailyOsBriefingNoTimeToday,
                  if (spent > today)
                    messages.dailyOsNextAgendaTimeInAll(
                      formatMinutesCompact(spent),
                    ),
                ].join(', '),
              ].where((part) => part.isNotEmpty).join(' · '),
              style: caption,
            ),
            if (budget > 0)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: tokens.spacing.step3,
                children: [
                  Flexible(
                    child: Text.rich(
                      dayBudgetSpan(
                        context,
                        left: budget - spent,
                        style: caption.copyWith(
                          color: tokens.colors.text.lowEmphasis,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: tokens.spacing.step10,
                    child: DayProgressBar(
                      value: spent / budget,
                      color: dayBudgetColor(context, left: budget - spent),
                    ),
                  ),
                ],
              ),
          ],
        ),
        if (!done && open.isNotEmpty) ...[
          SizedBox(height: tokens.spacing.step2),
          for (final item in shown)
            _ChecklistRow(
              key: ValueKey(item.meta.id),
              item: item,
              taskId: entry.taskId,
            ),
          if (open.length > shown.length)
            Text(
              messages.dailyOsPlannerOpenerMore(open.length - shown.length),
              style: caption,
            ),
        ],
        SizedBox(height: tokens.spacing.step2),
        _actions(task, done: done),
      ],
    );
  }

  /// Whether all its time on the plan has passed. The block that starts last
  /// need not end last.
  bool _allPassed(DateTime now) =>
      widget.entry.blocks.every((block) => !block.end.isAfter(now));

  /// When the task was or is planned, and when it is due.
  String _when(BuildContext context, Task task, {required bool done}) {
    final messages = context.messages;
    final due = task.data.due;
    final block = widget.entry.blocks.firstOrNull;
    final now = clock.now();
    final planned = block == null
        ? null
        : !done && _allPassed(now)
        ? messages.dailyOsBriefingWasPlannedAt(
            formatClock(context, block.start),
          )
        : messages.dailyOsBriefingPlannedAt(formatClock(context, block.start));
    return [
      ?planned,
      if (!done && due != null)
        switch (getDueDateStatus(
          dueDate: due,
          referenceDate: now,
        ).daysUntilDue!) {
          0 => messages.taskDueToday,
          1 => messages.taskDueTomorrow,
          -1 => messages.taskDueYesterday,
          final days when days < 0 => messages.taskOverdueByDays(-days),
          _ => messages.taskDueDateWithDate(deviceDateLabel(context, due)),
        },
      if (planned == null) messages.dailyOsBriefingNotPlanned,
    ].join(' · ');
  }

  Widget _actions(Task task, {required bool done}) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final now = clock.now();
    final blocks = widget.entry.blocks;
    final today = DateUtils.isSameDay(_day, now) && !done;
    // Only a task without time ahead on the plan is offered some.
    final last = blocks.lastOrNull;
    final missed = _allPassed(now) ? last : null;
    final minutes = missed?.duration.inMinutes ?? plannedMinutesOf(task);
    final slot =
        today &&
            widget.hasPlan &&
            (last == null || missed != null) &&
            missed?.type != TimeBlockType.cal &&
            (missed != null || task.meta.categoryId != null)
        ? nextFreeSlot(
            [
              for (final block in widget.draft.blocks)
                if (block.id != missed?.id) block,
            ],
            now: now,
            minutes: minutes,
          )
        : null;
    final due = task.data.due;
    // A task due later than tomorrow keeps its date, so it cannot be moved
    // to tomorrow by one.
    final movable =
        today &&
        (due == null ||
            getDueDateStatus(dueDate: due, referenceDate: now).daysUntilDue! <=
                1);
    Widget button(String label, VoidCallback onPressed, {IconData? icon}) =>
        DesignSystemButton(
          label: label,
          leadingIcon: icon,
          variant: DesignSystemButtonVariant.quiet,
          tabularFigures: true,
          tapTargetSize: MaterialTapTargetSize.padded,
          onPressed: _busy ? null : onPressed,
        );
    return Transform.translate(
      // The first label starts where the text above it does.
      offset: Offset(-tokens.spacing.step3, 0),
      child: Wrap(
        children: [
          if (slot != null)
            button(
              messages.dailyOsBriefingPlanAt(formatClock(context, slot)),
              () => _plan(slot, minutes: minutes, missed: missed),
              icon: LottiIcons.calendar,
            ),
          if (movable)
            button(
              messages.dailyOsNextDayRelationTomorrow,
              () => _tomorrow(task, now: now),
            ),
          button(
            messages.dailyOsNextBlockEditOpenTask,
            () => beamToNamed('/tasks/${task.meta.id}'),
          ),
        ],
      ),
    );
  }

  /// Gives the task [minutes] from [start]: its [missed] block moves there,
  /// a task without one gets its own.
  Future<void> _plan(
    DateTime start, {
    required int minutes,
    required TimeBlock? missed,
  }) async {
    final host = ScaffoldMessenger.of(context);
    final messages = context.messages;
    final time = formatClock(context, start);
    final end = start.add(Duration(minutes: minutes));
    final planned = await _run(
      (agent) => missed == null
          ? agent.addTaskToPlan(
              plan: widget.draft,
              taskId: widget.entry.taskId,
              start: start,
              end: end,
            )
          : agent.editBlock(
              plan: widget.draft,
              blockId: missed.id,
              start: start,
              end: end,
              onlyIfFree: true,
            ),
    );
    if (!planned || !host.mounted) return;
    host.showDesignSystemToast(
      tone: DesignSystemToastTone.success,
      title: messages.dailyOsBriefingPlannedAt(time),
      replaceCurrent: true,
    );
  }

  /// Makes the task due tomorrow and frees its time today, except what it was
  /// worked on in.
  Future<void> _tomorrow(Task task, {required DateTime now}) async {
    // The row goes with its task; the message and its Undo stay.
    final host = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final plan = widget.draft;
    final day = plan.dayDate;
    final messages = context.messages;
    final due = task.data.due;
    final tomorrow = DateTime(day.year, day.month, day.day + 1);
    final freed = [
      for (final block in widget.entry.blocks)
        if (block.type != TimeBlockType.cal &&
            (widget.minutesToday == 0 || block.start.isAfter(now)))
          block.id,
    ];
    final persistence = ref.read(persistenceLogicProvider);
    final removed = <String>[];
    Future<void> setDue(DateTime? date) async {
      final stored = await persistence.updateTask(
        journalEntityId: task.meta.id,
        change: (stored) => stored.copyWith(due: date),
      );
      if (stored == null) throw StateError('due date not saved');
    }

    Future<void> takeBack(DayAgentInterface agent) async {
      // Each on its own: one that fails does not keep the others away.
      Object? failure;
      for (final step in [
        () => setDue(due),
        for (final id in removed)
          () => agent.restoreBlock(plan: plan, blockId: id),
      ]) {
        try {
          await step();
        } on Object catch (error) {
          failure ??= error;
        }
      }
      if (failure != null) throw StateError('not all taken back: $failure');
    }

    final moved = await _run((agent) async {
      try {
        await setDue(tomorrow);
        for (final id in freed) {
          await agent.removeBlock(plan: plan, blockId: id);
          removed.add(id);
        }
      } on Object {
        await takeBack(agent);
        rethrow;
      }
    });
    if (!moved || !host.mounted) return;
    host.showDesignSystemToast(
      tone: DesignSystemToastTone.success,
      title: messages.dailyOsBriefingMovedToTomorrow,
      action: ToastAction(
        label: messages.designSystemUndoLabel,
        onPressed: () {
          host.hideCurrentSnackBar();
          _write(host, container, day, takeBack).ignore();
        },
      ),
      countdown: true,
      replaceCurrent: true,
    );
  }

  /// [_write] from this row, which takes no second tap meanwhile.
  Future<bool> _run(
    Future<void> Function(DayAgentInterface agent) write,
  ) async {
    setState(() => _busy = true);
    final done = await _write(
      ScaffoldMessenger.of(context),
      ProviderScope.containerOf(context, listen: false),
      _day,
      write,
    );
    if (mounted) setState(() => _busy = false);
    return done;
  }
}

/// Runs [write] and reads the plan of [day] again. False, after saying so on
/// [host], when the write fails.
Future<bool> _write(
  ScaffoldMessengerState host,
  ProviderContainer container,
  DateTime day,
  Future<void> Function(DayAgentInterface agent) write,
) async {
  try {
    await write(container.read(dayAgentProvider));
    return true;
  } on Object {
    if (host.mounted) {
      host.showDesignSystemToast(
        tone: DesignSystemToastTone.error,
        title: host.context.messages.dailyOsNextBlockEditFailed,
        replaceCurrent: true,
      );
    }
    return false;
  } finally {
    // A write that failed can have done a part of it.
    container.invalidate(currentDraftPlanProvider(day));
  }
}

/// The planner's words on one thing of the briefing, under its mark.
class DayBriefingLine extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final style = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.spacing.step3,
      children: [
        // As tall as the first line, so the mark sits on it at any text size.
        Text.rich(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Icon(
              LottiIcons.aiSpark,
              size: IconSizes.xs,
              color: tokens.colors.aiCard.accent,
            ),
          ),
          style: style,
        ),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

/// A checklist item to tick off in place, through the task's own controller.
class _ChecklistRow extends ConsumerWidget {
  const new({required this.item, required this.taskId, super.key});

  final ChecklistItem item;
  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = checklistItemControllerProvider((
      id: item.meta.id,
      taskId: taskId,
    ));
    final data = (ref.watch(provider).value ?? item).data;
    Future<void> check({required bool checked}) async {
      // A tap before the item is read waits for it.
      try {
        await ref.read(provider.future);
      } on Object {
        if (!context.mounted) return;
        // The next tap reads it again.
        ref.invalidate(provider);
        ScaffoldMessenger.of(context).showDesignSystemToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.saveFailedRetry,
          replaceCurrent: true,
        );
        return;
      }
      if (!context.mounted) return;
      ref.read(provider.notifier).updateChecked(checked: checked);
    }

    // The whole row ticks, not only the box and its words.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: () => check(checked: !data.isChecked),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: context.designTokens.spacing.step3,
        ),
        child: DesignSystemCheckbox(
          value: data.isChecked,
          label: data.title,
          labelMaxLines: null,
          onChanged: (checked) => check(checked: checked ?? false),
        ),
      ),
    );
  }
}
