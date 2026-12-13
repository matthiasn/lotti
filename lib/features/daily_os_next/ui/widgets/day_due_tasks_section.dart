import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_section_header.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/features/design_system/components/cards/ds_rows_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamed;
import 'package:material_ui/material_ui.dart';

/// The tasks due on [date], from every category, as two groups on the
/// agenda: "Due, not done" and then "Due, done", each highest priority first.
/// On a day gone by, a task still not done says it is overdue.
///
/// Renders nothing while the day's tasks first load and when none are due,
/// and keeps the shown rows through a reload.
class DayDueTasksSection extends ConsumerWidget {
  const new({required this.date, super.key});

  /// The local day whose due tasks are shown.
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final due = ref.watch(dayDueTasksProvider(date)).value;
    if (due == null) return const SizedBox.shrink();
    final now = clock.now();
    final past = date.isBefore(DateTime(now.year, now.month, now.day));
    final messages = context.messages;
    final gap = context.designTokens.spacing.sectionGap;
    final groups = [
      (
        key: 'not_done',
        label: messages.dailyOsNextAgendaDueNotDone,
        tasks: due.notDone,
        overdue: past,
      ),
      (
        key: 'done',
        label: messages.dailyOsNextAgendaDueDone,
        tasks: due.done,
        overdue: false,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in groups)
          if (group.tasks.isNotEmpty) ...[
            SizedBox(height: gap),
            DaySectionHeader(
              key: ValueKey('daily_os_agenda_due_${group.key}'),
              label: group.label,
            ),
            DsRowsCard(
              rows: [
                for (final task in group.tasks)
                  _DueTaskRow(
                    key: ValueKey(task.meta.id),
                    task: task,
                    overdue: group.overdue,
                  ),
              ],
            ),
          ],
      ],
    );
  }
}

/// One due task on the shared row grid: its category dot, its live title,
/// its priority (and "Overdue" when [overdue]) under it, and the chevron
/// that opens it. Due dates carry no time of day, so the time column stays
/// empty.
class _DueTaskRow extends ConsumerWidget {
  const new({required this.task, required this.overdue, super.key});

  final Task task;
  final bool overdue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final live = watchLiveTaskMetadata(ref, task.meta.id);
    final caption = tokens.typography.styles.others.caption;
    final taskId = task.meta.id;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => beamToNamed('/tasks/$taskId'),
        child: DayRowScaffold(
          time: '',
          leading: DayCategoryDot(
            colorHex: live.categoryColorHex ?? '',
            name: live.categoryName,
          ),
          trailing: const DayRowTrailing(icon: LottiIcons.chevronRight),
          below: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: task.data.priority.localizedLabel(context)),
                if (overdue) ...[
                  const TextSpan(text: ' · '),
                  TextSpan(
                    text: messages.dailyOsNextAgendaStateOverdue,
                    style: caption.copyWith(
                      color: tokens.colors.alert.error.ink,
                    ),
                  ),
                ],
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: caption.copyWith(color: tokens.colors.text.lowEmphasis),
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
