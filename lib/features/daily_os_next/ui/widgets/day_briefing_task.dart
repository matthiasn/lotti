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
import 'package:lotti/features/tasks/state/task_one_liner_provider.dart';
import 'package:lotti/features/tasks/ui/widgets/task_showcase_chips.dart';
import 'package:lotti/features/tasks/util/due_date_utils.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamed;
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

/// One task of the day briefing in one row: when it is planned, its name, its
/// own one-liner and that it is due. A tap opens the task.
///
/// All of it is read live, so a finished task shows at once.
/// Renders nothing before the task has been read and once it is gone.
class DayBriefingTaskItem extends ConsumerWidget {
  const new({
    required this.entry,
    super.key,
  });

  final DayBriefingEntry entry;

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
    return DayBriefingRow(
      title: task.data.title,
      done: done,
      time: start == null ? '' : formatClock(context, start),
      // As under "Due and not planned".
      timeMark: start == null
          ? Tooltip(
              message: task.data.priority.localizedLabel(context),
              child: TaskShowcasePriorityGlyph(priority: task.data.priority),
            )
          : null,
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
      // The task's own, as at the head of its page.
      line: done ? null : ref.watch(taskOneLinerProvider(entry.taskId)).value,
      onTap: () => beamToNamed('/tasks/${entry.taskId}'),
    );
  }
}
