import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/daily_os_next/state/day_agenda_filter_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_agenda_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_done_fold_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/ui/widgets/task_showcase_chips.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamed;
import 'package:material_ui/material_ui.dart';

/// The tasks due on [date], from every category, as one "Due" group on the
/// agenda: what is not done, highest priority first, then what is done,
/// folded ([DayOpenDoneGroup]). On a day gone by, a task still not done says
/// it is overdue.
///
/// A task the plan has is on the plan only, done or not: with a plan the
/// group is what is due and not planned.
///
/// Renders nothing while the day's tasks first load and when none are due,
/// and keeps the shown rows through a reload.
class DayDueTasksSection extends ConsumerWidget {
  const new({
    required this.date,
    this.plannedTaskIds = const {},
    this.hasPlannedItems = false,
    super.key,
  });

  /// The local day whose due tasks are shown.
  final DateTime date;

  /// The tasks the plan lists: its rows show those.
  final Set<String> plannedTaskIds;

  /// Whether there is a plan these tasks are not on, which the label says.
  final bool hasPlannedItems;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final due = ref.watch(dayDueTasksProvider(date)).value;
    if (due == null) return const SizedBox.shrink();
    final now = clock.now();
    final past = date.isBefore(DateTime(now.year, now.month, now.day));
    return DayOpenDoneGroup(
      key: const ValueKey('daily_os_agenda_due'),
      label: hasPlannedItems
          ? context.messages.dailyOsNextAgendaDueNotPlanned
          : context.messages.dailyOsNextAgendaDue,
      leftOnly: ref.watch(dayAgendaLeftOnlyProvider),
      open: [
        for (final task in due.notDone)
          if (!plannedTaskIds.contains(task.meta.id))
            _DueTaskRow(
              key: ValueKey(task.meta.id),
              task: task,
              date: date,
              overdue: past,
            ),
      ],
      done: [
        for (final task in due.done)
          if (!plannedTaskIds.contains(task.meta.id))
            _DueTaskRow(
              key: ValueKey(task.meta.id),
              task: task,
              date: date,
              overdue: false,
            ),
      ],
    );
  }
}

/// One due task on the shared row grid: its category dot, its live title,
/// "Focus" or "Overdue" under it where that is so, and the chevron that opens
/// it. Due dates carry no time of day, so the time column has its priority.
class _DueTaskRow extends ConsumerWidget {
  const new({
    required this.task,
    required this.date,
    required this.overdue,
    super.key,
  });

  final Task task;

  /// The agenda's day, whose focus this task may be.
  final DateTime date;
  final bool overdue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final live = watchLiveTaskMetadata(ref, task.meta.id);
    final caption = tokens.typography.styles.others.caption;
    final taskId = task.meta.id;
    final focus = watchDayFocusTaskId(ref.watch, date) == taskId;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => beamToNamed('/tasks/$taskId'),
        child: DayRowScaffold(
          time: '',
          timeMark: Tooltip(
            message: task.data.priority.localizedLabel(context),
            child: TaskShowcasePriorityGlyph(priority: task.data.priority),
          ),
          leading: DayCategoryDot(
            colorHex: live.categoryColorHex ?? '',
            name: live.categoryName,
          ),
          trailing: const DayRowTrailing(icon: LottiIcons.chevronRight),
          below: !focus && !overdue
              ? null
              : Text.rich(
                  TextSpan(
                    children: [
                      if (focus) dayFocusLabel(context),
                      if (focus && overdue) const TextSpan(text: ' · '),
                      if (overdue)
                        TextSpan(
                          text: messages.dailyOsNextAgendaStateOverdue,
                          style: caption.copyWith(
                            color: tokens.colors.alert.error.ink,
                          ),
                        ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: caption.copyWith(
                    color: tokens.colors.text.lowEmphasis,
                  ),
                ),
          child: Text(
            live.title ?? task.data.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              fontWeight: tokens.typography.weight.semiBold,
              color: tokens.colors.text.highEmphasis,
            ),
          ),
        ),
      ),
    );
  }
}
