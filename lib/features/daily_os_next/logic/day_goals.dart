import 'package:lotti/widgets/day_indicators/day_mark.dart';

/// One active goal as it stands on one day of the agenda: what the app
/// measured for that day (`measured`, null where the day lies outside the
/// measured window, such as a day still ahead) and the user's own ruling on
/// it (`verdict`), which outranks the measurement as everywhere else.
typedef DayGoal = ({
  String agentId,
  String title,
  DayMarkState? measured,
  DayVerdict? verdict,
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
