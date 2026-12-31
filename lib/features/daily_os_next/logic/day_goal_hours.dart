import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/widgets/charts/utils.dart' show minutesSinceMidnight;

/// The minute of the day from which the habits [row] still asks for today are
/// shown, by their own "show from": the earliest of them. Null when one is
/// shown at any hour, or when no habit is open.
int? goalShownFrom(GoalHomeRow row, Iterable<HabitDefinition> habits) {
  int? earliest;
  for (final open in row.openHabits) {
    final habit = habits.where((h) => h.id == open.habitId).firstOrNull;
    final from = habit?.habitSchedule.mapOrNull(daily: (d) => d.showFrom);
    if (from == null) return null;
    final minute = minutesSinceMidnight(from);
    if (earliest == null || minute < earliest) earliest = minute;
  }
  return earliest;
}
