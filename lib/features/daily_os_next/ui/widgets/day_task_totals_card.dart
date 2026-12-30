import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_category_totals.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_section_header.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/features/design_system/components/cards/ds_rows_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/task_progress_controller.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamed;
import 'package:material_ui/material_ui.dart';

/// "Time spent today": the day's recorded time per task, most first, each row
/// opening its task, and last what was recorded on no task, so the rows add up
/// to the sum beside the label. The Activity tab lists the same time session
/// by session; the agenda only needs where it went.
///
/// Renders nothing when nothing was recorded, and shows a task only once its
/// whole time is read, so no row grows after it is on screen.
class DayTaskTotalsCard extends ConsumerStatefulWidget {
  const new({required this.date, required this.blocks, super.key});

  /// The local day the sessions were recorded on.
  final DateTime date;

  /// The day's recorded sessions, in any order.
  final List<TimeBlock> blocks;

  @override
  ConsumerState<DayTaskTotalsCard> createState() => _DayTaskTotalsCardState();
}

class _DayTaskTotalsCardState extends ConsumerState<DayTaskTotalsCard> {
  /// The card as last shown, which stays while a task new to the day is read.
  Widget? _last;

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    final DayTaskTotalsCard(:date, :blocks) = widget;
    final minutes = blocks.totalMinutes;
    if (minutes == 0) return const SizedBox.shrink();
    final totals = recordedTaskTotalsFor(blocks);
    // Every one is watched, so they are read at once, not in turn.
    final reading = !canResolveLiveTaskMetadata()
        ? 0
        : totals
              .map((t) => ref.watch(taskProgressControllerProvider(t.taskId)))
              .where((progress) => progress.isLoading && !progress.hasValue)
              .length;
    if (reading > 0) return _last ?? const SizedBox.shrink();
    final onNoTask =
        minutes - totals.fold<int>(0, (sum, total) => sum + total.minutes);
    final today = DateUtils.isSameDay(date, clock.now());
    final spent = formatMinutesCompact(minutes);
    return _last = Column(
      key: const Key('daily_os_task_totals_card'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: context.designTokens.spacing.sectionGap),
        DaySectionHeader(
          label: today
              ? messages.dailyOsNextAgendaTimeSpentToday
              : messages.dailyOsNextAgendaTimeSpent,
          summary: today ? messages.dailyOsNextAgendaSoFar(spent) : spent,
        ),
        DsRowsCard(
          rows: [
            for (final total in totals)
              _TaskTotalRow(key: ValueKey(total.taskId), total: total),
            if (onNoTask > 0) _NoTaskRow(minutes: onNoTask),
          ],
        ),
      ],
    );
  }
}

/// How much of a task's budget is left, in minutes, in words set in [style];
/// past it in the warning colour.
TextSpan dayBudgetSpan(
  BuildContext context, {
  required int left,
  required TextStyle style,
}) {
  final messages = context.messages;
  if (left < 0) {
    return TextSpan(
      text: messages.dailyOsNextAgendaBudgetOver(formatMinutesCompact(-left)),
      style: style.copyWith(
        color: context.designTokens.colors.alert.warning.ink,
      ),
    );
  }
  return TextSpan(
    text: left == 0
        ? messages.dailyOsNextAgendaBudgetUsed
        : messages.dailyOsNextAgendaBudgetLeft(formatMinutesCompact(left)),
    style: style,
  );
}

/// The fill of a budget's bar: quiet, and the warning colour once past it.
Color dayBudgetColor(BuildContext context, {required int left}) {
  final colors = context.designTokens.colors;
  return left < 0 ? colors.alert.warning.defaultColor : colors.text.lowEmphasis;
}

/// One task's time on the shared row grid, named and coloured as the task is
/// now. The day's time is the figure; under the name, quieter, all the time
/// ever spent on the task and what that leaves of its estimate, which the bar
/// draws. A task without an estimate has no budget to speak of.
class _TaskTotalRow extends ConsumerWidget {
  const new({required this.total, super.key});

  final DayTaskTotal total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final live = watchLiveTaskMetadata(ref, total.taskId);
    final category = live.categoryOr(total.category);
    final all = canResolveLiveTaskMetadata()
        ? ref.watch(taskProgressControllerProvider(total.taskId)).value
        : null;
    final spent = all?.progress.inMinutes ?? 0;
    final budget = all?.estimate.inMinutes ?? 0;
    final left = budget - spent;
    final caption = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.lowEmphasis,
      fontFeatures: dayFigures,
    );
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => beamToNamed('/tasks/${total.taskId}'),
        child: DayRowScaffold(
          time: '',
          leading: DayCategoryDot(
            colorHex: category.colorHex,
            name: category.name,
          ),
          trailing: DayRowTrailing(
            figure: formatMinutesCompact(total.minutes),
            icon: LottiIcons.chevronRight,
            progress: budget > 0 ? spent / budget : null,
            progressColor: dayBudgetColor(context, left: left),
          ),
          below: spent == 0
              ? null
              : Text.rich(
                  TextSpan(
                    text: messages.dailyOsNextAgendaTimeInAll(
                      formatMinutesCompact(spent),
                    ),
                    children: [
                      if (budget > 0) ...[
                        const TextSpan(text: ' · '),
                        dayBudgetSpan(context, left: left, style: caption),
                      ],
                    ],
                  ),
                  style: caption,
                ),
          child: Text(
            live.title ?? total.title,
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

/// What was recorded on no task: events, workouts, entries of their own.
class _NoTaskRow extends StatelessWidget {
  const new({required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return DayRowScaffold(
      time: '',
      leading: Icon(
        LottiIcons.schedule,
        size: tokens.typography.size.caption,
        color: tokens.colors.text.mediumEmphasis,
      ),
      trailing: DayRowTrailing(figure: formatMinutesCompact(minutes)),
      child: Text(
        context.messages.dailyOsNextAgendaTimeNoTask,
        style: tokens.typography.styles.body.bodySmall.copyWith(
          color: tokens.colors.text.mediumEmphasis,
        ),
      ),
    );
  }
}
