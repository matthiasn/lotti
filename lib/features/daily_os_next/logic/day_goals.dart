import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';

/// How far a goal is towards its one target: `done` of `target` within
/// `window`. `owed` is what is still to do and `owedWindow` when: a daily
/// habit counts its week, but owes only today. `metric` is set for a
/// measured quantity, null for a habit's count.
typedef DayGoalProgress = ({
  num done,
  num target,
  GoalWindow window,
  num owed,
  GoalWindow owedWindow,
  GoalMetricProgressView? metric,
});

/// The progress [view] holds for today, or null where no single number says
/// it: a goal with several parts, a target to stay below, or a reading that
/// is judged rather than collected.
DayGoalProgress? dayGoalProgress(GoalProgressView view) {
  if (view.dimensionCount != 1) return null;
  final today = view.today;
  if (view.habits.singleOrNull case final habit?) {
    final count = goalHomeCount(habit, today);
    if (count.target <= 0) return null;
    final daily = habit.window is GoalWindowDay;
    final doneToday = habit.days.any((d) => d.day == today && d.hasValue);
    return (
      done: count.done,
      target: count.target,
      window: count.window,
      owed: daily ? (doneToday ? 0 : 1) : habit.deficit,
      owedWindow: habit.window,
      metric: null,
    );
  }
  final metric = view.metrics.single;
  if (metric.direction == GoalDirection.atMost ||
      metric.readingVerdict != null ||
      metric.target <= 0) {
    return null;
  }
  // An average is a target for every day of it: today's share is today's.
  final daily = metric.aggregation == GoalAggregation.dailySumThenAverage;
  if (!daily && metric.targetIsPerDay) return null;
  final done = daily
      ? metric.days.where((d) => d.day == today).firstOrNull?.value ?? 0
      : metric.evaluatedActual ?? 0;
  final window = daily ? const GoalWindow.day() : metric.window;
  final owed = metric.target - done;
  return (
    done: done,
    target: metric.target,
    window: window,
    owed: owed > 0 ? owed : 0,
    owedWindow: window,
    metric: metric,
  );
}

/// One active goal as it stands on one day of the agenda: what the app
/// measured for that day (`measured`, null where the day lies outside the
/// measured window, such as a day still ahead) and the user's own ruling on
/// it (`verdict`), which outranks the measurement as everywhere else.
/// `progress` is known for today only.
typedef DayGoal = ({
  String agentId,
  String title,
  DayMarkState? measured,
  DayVerdict? verdict,
  DayGoalProgress? progress,
});

/// The day's goals split into what is still open and what is achieved, each
/// in title order.
typedef DayGoals = ({List<DayGoal> open, List<DayGoal> achieved});

/// Whether [goal] counts as achieved on its day: a "met" verdict, or without
/// a verdict, a day on which the goal's requirement held (full) or its
/// routine was kept while a window target is still building (partial): the
/// day's part is done either way.
bool dayGoalAchieved(DayGoal goal) => switch (goal.verdict) {
  final verdict? => verdict == DayVerdict.met,
  null =>
    goal.measured == DayMarkState.full || goal.measured == DayMarkState.partial,
};

/// The state [window] (oldest to newest, ending today) holds for the day
/// [daysBack] days before today, or null when the window does not reach it.
DayMarkState? dayMarkStateOn(List<DayMarkState> window, int daysBack) =>
    daysBack < 0 || daysBack >= window.length
    ? null
    : window[window.length - 1 - daysBack];

DayGoals groupDayGoals(Iterable<DayGoal> goals) {
  final sorted = goals.toList()
    ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
  return (
    open: [
      for (final goal in sorted)
        if (!dayGoalAchieved(goal)) goal,
    ],
    achieved: [
      for (final goal in sorted)
        if (dayGoalAchieved(goal)) goal,
    ],
  );
}
