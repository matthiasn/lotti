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
import 'package:lotti/services/nav_service.dart' show beamToNamed;
import 'package:material_ui/material_ui.dart';

/// "Time per task" — the day's recorded time summed per task, most first,
/// each row opening its task. The Activity tab lists the same time session
/// by session; the agenda only needs where it went.
///
/// Renders nothing when no recorded time belongs to a task.
class DayTaskTotalsCard extends StatelessWidget {
  const new({required this.blocks, super.key});

  /// The day's recorded sessions, in any order.
  final List<TimeBlock> blocks;

  @override
  Widget build(BuildContext context) {
    final totals = recordedTaskTotalsFor(blocks);
    if (totals.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const Key('daily_os_task_totals_card'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: context.designTokens.spacing.sectionGap),
        DaySectionHeader(
          label: context.messages.dailyOsNextAgendaTaskTotals,
          summary: formatMinutesCompact(
            totals.fold<int>(0, (sum, total) => sum + total.minutes),
          ),
        ),
        DsRowsCard(
          rows: [
            for (final total in totals)
              _TaskTotalRow(key: ValueKey(total.taskId), total: total),
          ],
        ),
      ],
    );
  }
}

/// One task's total on the shared row grid, named and coloured as the task
/// is now.
class _TaskTotalRow extends ConsumerWidget {
  const new({required this.total, super.key});

  final DayTaskTotal total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final live = watchLiveTaskMetadata(ref, total.taskId);
    final category = live.categoryOr(total.category);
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
