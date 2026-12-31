import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/daily_os_next/state/day_agenda_filter_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goal_steps_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_goals.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_done_fold_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_today_session.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/goal_progress_card.dart';
import 'package:lotti/features/goals/ui/pages/goal_today_session_page.dart';
import 'package:lotti/features/goals/ui/unified/goal_home_words.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamed;
import 'package:lotti/utils/goal_routes.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:lotti/widgets/day_indicators/day_mark_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The active goals as they stand on [date], as one "Goals" group on the
/// agenda: the open ones, then the achieved ones folded ([DayOpenDoneGroup]).
/// Today the ones that still need the user lead ([watchDayBriefingGoals]), and
/// "Go through today" under them asks about each ([GoalTodaySessionButton]).
///
/// Renders nothing while the goals first load and when there are none, and
/// keeps the shown rows through a reload.
class DayGoalsSection extends ConsumerWidget {
  const new({required this.date, super.key});

  /// The local day the goals are shown for.
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final read = ref.watch(dayGoalsProvider(date));
    final goals = read.value;
    final briefed = watchDayBriefingGoals(context, ref, date);
    // Today waits until it is known who needs the user, so no row shows and
    // then moves.
    if ((goals == null && !read.hasError) ||
        (briefed != null && !briefed.resolved)) {
      return const SizedBox.shrink();
    }
    final session = briefed == null
        ? null
        : Padding(
            padding: EdgeInsets.only(top: context.designTokens.spacing.step2),
            child: GoalTodaySessionButton(
              door: GoalTodayDoor.day,
              entries: briefed.entries,
              dueTasks: dayOpenDueCountProvider(date),
            ),
          );
    // Without the list the user can still go through what needs them.
    if (goals == null) return session ?? const SizedBox.shrink();
    bool needed(DayGoal goal) =>
        briefed != null && briefed.neededIds.contains(goal.agentId);
    final leftOnly = ref.watch(dayAgendaLeftOnlyProvider);
    Widget row(DayGoal goal) => _DayGoalRow(
      key: ValueKey(goal.agentId),
      goal: goal,
      saysLeft: leftOnly,
    );
    final group = DayOpenDoneGroup(
      key: const ValueKey('daily_os_agenda_goals'),
      label: context.messages.navTabTitleGoals,
      leftOnly: leftOnly,
      open: [
        ...goals.open.where(needed).map(row),
        ...goals.open.whereNot(needed).map(row),
      ],
      done: goals.achieved.map(row).toList(),
    );
    if (session == null) return group;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        group,
        session,
      ],
    );
  }
}

/// One goal on the shared row grid: how much of its target is reached in the
/// time column and as a bar, the Goals glyph, its title, and under it where
/// it stands — the user's verdict on the day, else its progress in words, or
/// with [saysLeft] what is still to do. It opens the goal.
class _DayGoalRow extends StatelessWidget {
  const new({required this.goal, required this.saysLeft, super.key});

  final DayGoal goal;
  final bool saysLeft;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final share = dayGoalShare(goal);
    final below = dayGoalWords(context, goal, saysLeft: saysLeft);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => beamToNamed(goalDetailPath(goal.agentId)),
        child: DayRowScaffold(
          time: dayGoalPercent(context, goal),
          leading: Icon(
            LottiIcons.focus,
            size: tokens.typography.size.caption,
            color: tokens.colors.text.mediumEmphasis,
          ),
          trailing: DayRowTrailing(
            progress: share,
            icon: LottiIcons.chevronRight,
          ),
          below: below == null
              ? null
              : Text(
                  below,
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: tokens.colors.text.lowEmphasis,
                  ),
                ),
          child: Text(
            goal.title,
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

/// How much of [goal]'s target is reached, 0 to 1; null without one.
double? dayGoalShare(DayGoal goal) => switch (goal.progress) {
  null => null,
  final progress => (progress.done / progress.target).clamp(0.0, 1.0),
};

/// [dayGoalShare] as a row's time column says it. Rounded down: only a target
/// that is reached reads 100%. The sliver keeps 0.58 * 100, which is 57.99…,
/// at 58.
String dayGoalPercent(BuildContext context, DayGoal goal) =>
    switch (dayGoalShare(goal)) {
      null => '',
      final share => NumberFormat.percentPattern(
        Localizations.localeOf(context).toLanguageTag(),
      ).format((share * 100 + 1e-9).floor() / 100),
    };

/// Where [goal] stands: the user's verdict on the day, else its progress in
/// words, or with [saysLeft] what is still to do. Null when nothing is known.
String? dayGoalWords(
  BuildContext context,
  DayGoal goal, {
  required bool saysLeft,
}) => switch ((goal.verdict, goal.progress, goal.measured)) {
  (final verdict?, _, _) => dayVerdictLabel(context, verdict),
  (null, final progress?, _) =>
    saysLeft && progress.owed > 0
        ? _leftWords(context, progress)
        : _doneWords(context, progress),
  (null, null, DayMarkState.partial) => dayMarkStateLabel(
    context,
    DayMarkState.partial,
  ),
  _ => null,
};

/// "1 of 3 this week", "3,100 of 8,000 steps today".
String _doneWords(BuildContext context, DayGoalProgress progress) {
  final messages = context.messages;
  final metric = progress.metric;
  if (metric == null) {
    return goalHomeCountLabel(messages, (
      done: progress.done.toInt(),
      target: progress.target.toInt(),
      window: progress.window,
    ));
  }
  // Against each other, so 0.96 of 1 never reads "1 of 1".
  final done = _figure(context, progress.done, against: progress.target);
  final target = _figure(context, progress.target, against: progress.done);
  final unit = _unit(context, metric);
  final (period, days) = _period(progress.window);
  return messages.dailyOsNextAgendaGoalReached(
    days,
    period,
    unit.isEmpty
        ? messages.goalDimensionMetricReading(done, target)
        : messages.goalDimensionMetricReadingWithUnit(done, target, unit),
  );
}

/// "2 left this week", "4,900 steps left today".
String _leftWords(BuildContext context, DayGoalProgress progress) {
  final metric = progress.metric;
  final (period, days) = _period(progress.owedWindow);
  return context.messages.dailyOsNextAgendaGoalLeft(
    [
      _figure(context, progress.owed, against: 0),
      if (metric != null) _unit(context, metric),
    ].where((part) => part.isNotEmpty).join(' '),
    days,
    period,
  );
}

String _figure(BuildContext context, num value, {required num against}) =>
    formatGoalAggregate(
      // As many places as the rounding keeps to tell two values apart.
      NumberFormat.decimalPattern(
        Localizations.localeOf(context).toLanguageTag(),
      )..maximumFractionDigits = 6,
      value,
      against: against,
    );

String _unit(BuildContext context, GoalMetricProgressView metric) =>
    goalMetricUnit(context, metric) ?? '';

/// [window] as the period the words select on, and the days a rolling one has.
(String, int) _period(GoalWindow window) => switch (window) {
  GoalWindowDay() || GoalWindowRollingDays(count: 1) => ('day', 0),
  GoalWindowCalendarWeek() => ('week', 0),
  GoalWindowCalendarMonth() => ('month', 0),
  GoalWindowRollingDays(:final count) => ('other', count),
};
