import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';

/// Whether [habit] is a promise: a habit with a situation it answers
/// instead of a schedule (ADR 0195). A promise is never due and never
/// missed, so the habit lists leave it to its goal's page.
bool isGoalPromise(HabitDefinition habit) => habit.cue != null;

/// Every live promise serving [agentId]'s goal among [habits]. More than
/// one only when two devices each made one before they synced.
Iterable<HabitDefinition> goalPromisesOf(
  Iterable<HabitDefinition> habits,
  String agentId,
) => habits.where(
  (habit) =>
      habit.goalAgentId == agentId &&
      isGoalPromise(habit) &&
      habit.active &&
      habit.deletedAt == null,
);

/// The promise that serves [agentId]'s goal among [habits]: the one last
/// changed, when a sync left two. Two changed at the same instant are
/// told apart by id, so every device picks the same one.
HabitDefinition? goalPromiseOf(
  Iterable<HabitDefinition> habits,
  String agentId,
) {
  HabitDefinition? latest;
  for (final habit in goalPromisesOf(habits, agentId)) {
    if (latest == null) {
      latest = habit;
      continue;
    }
    final byTime = habit.updatedAt.compareTo(latest.updatedAt);
    if (byTime > 0 || (byTime == 0 && habit.id.compareTo(latest.id) > 0)) {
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
