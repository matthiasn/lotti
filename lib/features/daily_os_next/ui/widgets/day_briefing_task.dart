import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/logic/day_briefing_entries.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_task_provider.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/ui/widgets/task_showcase_chips.dart';
import 'package:lotti/features/tasks/util/due_date_utils.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamed;
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

/// One task of the day briefing in one row: when it is planned, its name, the
/// time spent on it today, that it is due and the planner's [line]. A tap
/// opens the task.
///
/// Everything but [line] is read live, so a finished task shows at once.
/// Renders nothing before the task has been read and once it is gone.
class DayBriefingTaskItem extends ConsumerWidget {
  const new({
    required this.entry,
    required this.date,
    required this.minutesToday,
    this.line,
    super.key,
  });

  final DayBriefingEntry entry;

  /// The briefing's day.
  final DateTime date;

  /// The time recorded on the task on this day.
  final int minutesToday;

  /// What the planner wrote about the task, if it did.
  final String? line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final task = ref.watch(dayBriefingTaskProvider(entry.taskId)).value;
    if (task == null ||
        task.meta.private == true &&
            ref.watch(configFlagProvider(privateFlag)).value != true) {
      return const SizedBox.shrink();
    }
    final tokens = context.designTokens;
    final messages = context.messages;
    final live = watchLiveTaskMetadata(ref, entry.taskId);
    final done = entry.done || live.closed;
    final start = entry.blocks.firstOrNull?.start;
    final now = clock.now();
    final due = task.data.due;
    final dueIn = done || due == null
        ? null
        : getDueDateStatus(dueDate: due, referenceDate: now).daysUntilDue;
    final pressing = switch (task.data.priority) {
      TaskPriority.p0Urgent || TaskPriority.p1High => !done,
      _ => false,
    };
    final priority = Tooltip(
      message: task.data.priority.localizedLabel(context),
      child: TaskShowcasePriorityGlyph(priority: task.data.priority),
    );
    final spent = formatMinutesCompact(minutesToday);
    return DayBriefingRow(
      title: task.data.title,
      done: done,
      time: start == null ? '' : formatClock(context, start),
      // As under "Due and not planned".
      timeMark: start == null ? priority : null,
      leading: done
          ? Icon(
              LottiIcons.confirm,
              size: tokens.typography.size.caption,
              color: tokens.colors.text.mediumEmphasis,
            )
          : DayCategoryDot(
              colorHex: live.categoryColorHex ?? '',
              name: live.categoryName,
            ),
      now:
          !done &&
          entry.blocks.any(
            (block) => !block.start.isAfter(now) && block.end.isAfter(now),
          ),
      figure: minutesToday <= 0
          ? null
          : DateUtils.isSameDay(date, now)
          ? messages.dailyOsBriefingSpentToday(spent)
          : messages.dailyOsBriefingSpentThatDay(spent),
      mark: start != null && pressing ? priority : null,
      flag: switch (dueIn) {
        0 => (
          text: messages.taskDueToday,
          ink: tokens.colors.alert.warning.ink,
        ),
        -1 => (
          text: messages.taskDueYesterday,
          ink: tokens.colors.alert.error.ink,
        ),
        final days? when days < 0 => (
          text: messages.taskOverdueByDays(-days),
          ink: tokens.colors.alert.error.ink,
        ),
        _ => null,
      },
      line: line,
      onTap: () => beamToNamed('/tasks/${entry.taskId}'),
    );
  }
}
