import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';

/// The progress the Goals page reads for a goal: a week of days, so the row
/// of a daily habit can count its week.
GoalProgressViewRequest goalHomeProgressRequest(String agentId) =>
    (agentId: agentId, historyDays: DateTime.daysPerWeek);

/// Where a goal sits on the Goals page: it needs the user today, it can be
/// done on any remaining day of its period, or nothing is open today.
enum GoalHomeGroup { today, anyDay, notToday }

/// How much of a goal's period is done: what the row draws as slots and
/// reads as "2 of 3".
typedef GoalHomeCount = ({int done, int target, GoalWindow window});

/// What one goal's row on the Goals page shows, derived from the goal's
/// progress and the tasks that serve it. Nothing here is stored.
class GoalHomeRow {
  const new({
    required this.group,
    this.count,
    this.openHabits = const [],
    this.doneToday,
    this.catchUp = false,
    this.openCanWait = false,
    this.nextStep,
    this.nextStepDue = false,
  });

  /// Before a goal's progress has been read, and for a goal without any.
  static const none = GoalHomeRow(group: GoalHomeGroup.notToday);

  final GoalHomeGroup group;

  /// The period count of a goal measured by one habit; null for a goal with
  /// several dimensions, which has no single number to count.
  final GoalHomeCount? count;

  /// The habits a tap on Done can still record today.
  final List<GoalHabitProgressView> openHabits;

  /// The one habit marked done today, while the goal has nothing else open:
  /// the row offers Undo for it. Null when several were done today, because
  /// one Undo could not say which it takes back.
  final GoalHabitProgressView? doneToday;

  /// Whether today is offered only because the goal is behind.
  final bool catchUp;

  /// Whether what is still open can wait for another day although the row
  /// sits under Today, where another habit of the goal was done today.
  final bool openCanWait;

  /// The open task that leads the goal's steps (`goalOpenTasks`).
  final Task? nextStep;

  /// Whether [nextStep] is due today or overdue.
  final bool nextStepDue;

  /// Whether the goal still waits for the user today: what the coach's line
  /// counts. A row marked done stays under Today without counting.
  bool get needsYou =>
      group == GoalHomeGroup.today &&
      ((openHabits.isNotEmpty && !openCanWait) || nextStepDue);

  /// This row while private entries are hidden: without a private next step,
  /// and only with habits [habits] holds as public. A row read before they
  /// were hidden can still name both until it is read again.
  GoalHomeRow withoutPrivate(Iterable<HabitDefinition> habits) {
    final public = {
      for (final habit in habits)
        if (!habit.private) habit.id,
    };
    final hidesStep = nextStep?.meta.private ?? false;
    return GoalHomeRow(
      group: group,
      count: count,
      openHabits: [
        for (final habit in openHabits)
          if (public.contains(habit.habitId)) habit,
      ],
      doneToday: public.contains(doneToday?.habitId) ? doneToday : null,
      catchUp: catchUp,
      openCanWait: openCanWait,
      nextStep: hidesStep ? null : nextStep,
      nextStepDue: nextStepDue && !hidesStep,
    );
  }
}

/// One goal as the Goals page lists it: what the coach's line and each row
/// are worded from, so what is read aloud is what is on the page.
typedef GoalHomeEntry = ({
  String agentId,
  String title,
  GoalHomeRow row,
  bool behind,
});

/// Places one goal on the Goals page.
///
/// A goal is under Today when a habit of it is due today, when the days left
/// in its period no longer exceed what is still to do, when it is [behind],
/// or when its next step is due. One that can still wait is under "any day".
/// [recordable] is the recording path's own lifecycle gate, and [met] the
/// evaluator's verdict for the whole goal: neither offers a write the service
/// would refuse or that no longer moves the goal.
GoalHomeRow goalHomeRow({
  required GoalProgressView? progress,
  required DateTime today,
  required Set<String> recordable,
  bool behind = false,
  bool met = false,
  Task? nextStep,
}) {
  final due = nextStep?.data.due;
  final nextStepDue = due != null && !GoalWindow.dayUtc(due).isAfter(today);
  // A view computed for another day (the page stayed open past midnight)
  // offers nothing to record until it is read again.
  final habits = progress == null || progress.today != today
      ? const <GoalHabitProgressView>[]
      : progress.habits;
  final single = progress != null && progress.dimensionCount == 1
      ? habits.singleOrNull
      : null;

  final open = <GoalHabitProgressView>[];
  final done = <GoalHabitProgressView>[];
  var needsToday = false;
  var onlyBehind = true;
  var doneFromToday = false;
  var metFromToday = false;
  for (final habit in habits) {
    // Undo goes through the same recording path, so the same gate applies.
    if (!recordable.contains(habit.habitId)) continue;
    if (_doneOn(habit, today)) {
      done.add(habit);
      // A goal stays in the group it was in this morning: what counted as
      // pressing before today's entry still does.
      doneFromToday =
          doneFromToday || behind || _pressing(habit, today, owed: 1);
      continue;
    }
    if (_settledOn(habit, today) || _remaining(habit, today) <= 0) continue;
    final pressing = _pressing(habit, today);
    if (met) {
      // Reached, so nothing more is offered; but a goal today's entry
      // completed stays where the habit it no longer asks for had put it
      // (see `reachedToday` below).
      metFromToday = metFromToday || pressing || behind;
      continue;
    }
    open.add(habit);
    if (pressing) onlyBehind = false;
    needsToday = needsToday || pressing || behind;
  }

  // The view does not say whether the goal was already reached this
  // morning. An entry that completed its own habit can have reached it; one
  // that left its habit short cannot.
  final reachedToday =
      metFromToday && done.any((habit) => _remaining(habit, today) <= 0);

  return GoalHomeRow(
    group: needsToday || nextStepDue || doneFromToday || reachedToday
        ? GoalHomeGroup.today
        : open.isNotEmpty || done.isNotEmpty
        ? GoalHomeGroup.anyDay
        : GoalHomeGroup.notToday,
    count: single == null ? null : goalHomeCount(single, today),
    openHabits: open,
    doneToday: open.isEmpty ? done.singleOrNull : null,
    catchUp: needsToday && onlyBehind,
    openCanWait: open.isNotEmpty && !needsToday,
    nextStep: nextStep,
    nextStepDue: nextStepDue,
  );
}

/// The count a single-habit goal's row shows.
///
/// A daily habit is counted over its calendar week — "3 of 7" — because one
/// day is no picture of a week; every other window counts as the evaluator
/// does. The view must then carry the week's days (the seven-day span).
GoalHomeCount goalHomeCount(GoalHabitProgressView habit, DateTime today) {
  if (habit.window is! GoalWindowDay) {
    return (
      done: habit.successesInWindow,
      target: habit.targetCount,
      window: habit.window,
    );
  }
  const week = GoalWindow.calendarWeek();
  final range = week.periodRange(today);
  return (
    done: habit.days
        .where(
          (day) =>
              !day.day.isBefore(range.start) &&
              !day.day.isAfter(today) &&
              day.value >= habit.targetCount,
        )
        .length,
    target: week.lengthInDays(today),
    window: week,
  );
}

GoalProgressDay? _dayOf(GoalHabitProgressView habit, DateTime today) =>
    habit.days.where((day) => day.day == today).firstOrNull;

bool _doneOn(GoalHabitProgressView habit, DateTime today) =>
    _dayOf(habit, today)?.hasValue ?? false;

/// Whether today already has an outcome: done, skipped or missed. A skip
/// settles the day without earning progress.
bool _settledOn(GoalHabitProgressView habit, DateTime today) {
  final day = _dayOf(habit, today);
  if (day == null) return false;
  final outcome = day.habitCompletionType;
  return day.hasValue ||
      (outcome != null && outcome != HabitCompletionType.open);
}

/// How much of the habit's period is still to do. A daily habit owes today.
int _remaining(GoalHabitProgressView habit, DateTime today) =>
    habit.window is GoalWindowDay
    ? (_doneOn(habit, today) ? 0 : 1)
    : habit.deficit;

/// Whether the habit cannot wait for another day of its period. [owed] adds
/// back what today already settled, to ask the question as of this morning.
bool _pressing(GoalHabitProgressView habit, DateTime today, {int owed = 0}) {
  final window = habit.window;
  return switch (window) {
    GoalWindowDay() => true,
    // A rolling window has no last day to run out of, so only falling behind
    // makes today the day — unless every day of it counts, which is a daily
    // habit in all but name.
    GoalWindowRollingDays(:final count) => habit.targetCount >= count,
    GoalWindowCalendarWeek() || GoalWindowCalendarMonth() =>
      habit.deficit + owed >=
          window.lengthInDays(today) - window.elapsedDays(today) + 1,
  };
}
