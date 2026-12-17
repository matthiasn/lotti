import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_goals.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_done_fold_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamed;
import 'package:lotti/utils/goal_routes.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:lotti/widgets/day_indicators/day_mark_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The active goals as they stand on [date], as one "Goals" group on the
/// agenda: the open ones, then the achieved ones folded ([DayOpenDoneGroup]).
///
/// Today, a goal the briefing shows above ([watchDayBriefingGoals]) is left
/// out here: a goal is on the day once.
///
/// Renders nothing while the goals first load and when there are none, and
/// keeps the shown rows through a reload.
class DayGoalsSection extends ConsumerWidget {
  const new({required this.date, super.key});

  /// The local day the goals are shown for.
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(dayGoalsProvider(date)).value;
    final briefed = watchDayBriefingGoals(context, ref, date);
    // Today waits for the briefing's goals too, so no row shows here first
    // and then moves up.
    if (goals == null || (briefed != null && !briefed.resolved)) {
      return const SizedBox.shrink();
    }
    final above = briefed?.shownIds ?? const <String>{};
    return DayOpenDoneGroup(
      key: const ValueKey('daily_os_agenda_goals'),
      label: context.messages.navTabTitleGoals,
      open: [
        for (final goal in goals.open)
          if (!above.contains(goal.agentId))
            _DayGoalRow(key: ValueKey(goal.agentId), goal: goal),
      ],
      done: [
        for (final goal in goals.achieved)
          if (!above.contains(goal.agentId))
            _DayGoalRow(key: ValueKey(goal.agentId), goal: goal),
      ],
    );
  }
}

/// One goal on the shared row grid: the Goals glyph, its title, how its day
/// went under it (the user's verdict, or a partial day), and the chevron
/// that opens it.
class _DayGoalRow extends StatelessWidget {
  const new({required this.goal, super.key});

  final DayGoal goal;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final below = switch ((goal.verdict, goal.measured)) {
      (final verdict?, _) => dayVerdictLabel(context, verdict),
      (null, DayMarkState.partial) => dayMarkStateLabel(
        context,
        DayMarkState.partial,
      ),
      _ => null,
    };
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => beamToNamed(goalDetailPath(goal.agentId)),
        child: DayRowScaffold(
          time: '',
          leading: Icon(
            LottiIcons.focus,
            size: tokens.typography.size.caption,
            color: tokens.colors.text.mediumEmphasis,
          ),
          trailing: const DayRowTrailing(icon: LottiIcons.chevronRight),
          below: below == null
              ? null
              : Text(
                  below,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: tokens.colors.text.lowEmphasis,
                  ),
                ),
          child: Text(
            goal.title,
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
