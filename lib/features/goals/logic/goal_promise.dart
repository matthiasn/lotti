import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';

/// Whether [habit] is a promise: a habit with a situation it answers
/// instead of a schedule (ADR 0195). A promise is never due and never
/// missed, so the habit lists leave it to its goal's page.
bool isGoalPromise(HabitDefinition habit) => habit.cue != null;

/// The promise that serves [agentId]'s goal among [habits]: the one last
/// changed, when a sync left two.
HabitDefinition? goalPromiseOf(
  Iterable<HabitDefinition> habits,
  String agentId,
) {
  HabitDefinition? latest;
  for (final habit in habits) {
    if (habit.goalAgentId != agentId || !isGoalPromise(habit)) continue;
    if (!habit.active || habit.deletedAt != null) continue;
    if (latest == null || habit.updatedAt.isAfter(latest.updatedAt)) {
      latest = habit;
    }
  }
  return latest;
}

/// How often a promise was kept in the calendar week of that day, and
/// whether today is one of those days.
typedef GoalPromiseKept = ({int thisWeek, bool today});

/// Counts the days a promise was kept from its [completions], which hold at
/// most one outcome a day. [today] is a [GoalWindow.dayUtc] day.
GoalPromiseKept goalPromiseKept(
  Iterable<JournalEntity> completions,
  DateTime today,
) {
  final week = const GoalWindow.calendarWeek().periodRange(today);
  final kept = <DateTime>{};
  for (final entity in completions) {
    if (entity is! HabitCompletionEntry) continue;
    if (entity.data.completionType != HabitCompletionType.success) continue;
    final day = GoalWindow.dayUtc(entity.data.dateFrom);
    if (day.isBefore(week.start) || day.isAfter(today)) continue;
    kept.add(day);
  }
  return (thisWeek: kept.length, today: kept.contains(today));
}

/// What a wake's FACTS say about the goal's promise: the situation, what
/// the user does then, and how often it was kept this week.
Map<String, Object?> goalPromiseFacts(
  HabitDefinition promise,
  GoalPromiseKept kept,
) => {
  'when': promise.cue,
  'then': promise.name,
  'keptDaysThisWeek': kept.thisWeek,
};
