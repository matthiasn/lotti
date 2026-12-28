import 'package:collection/collection.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_category_totals.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';

/// How long a habit, or a task without an estimate, is offered for.
const goalOfferMinutes = 30;

/// A goal that is behind and that today can still move, as the Goals page
/// reads it: its title, its count where it has one, and what to do for it —
/// `item`, the title of its open next step `task`, or else the name of a
/// habit still open today.
///
/// All the day's planner is told about a goal: no check-in and no note.
typedef DayGoalBehind = ({
  String goalId,
  String title,
  GoalHomeCount? count,
  String item,
  Task? task,
});

/// The one goal the planner chat offers a place on the day, and where: from
/// `start`, right after the block `after` when there is one. No `spot`
/// means the day has no room for it.
typedef DayGoalOffer = ({
  DayGoalBehind goal,
  ({DateTime start, TimeBlock? after})? spot,
});

/// The [goals] that are behind and that [today] can still move, the one with
/// the least time left first, then in the Goals page's order.
List<DayGoalBehind> goalsBehind(
  Iterable<GoalHomeEntry> goals,
  DateTime today,
) {
  final day = GoalWindow.dayUtc(today);
  final behind = <({DayGoalBehind goal, int daysLeft})>[];
  for (final entry in goals) {
    if (!entry.behind) continue;
    final habit = minBy(
      entry.row.openHabits,
      (habit) => _daysLeft(habit, day),
    );
    final task = entry.row.nextStep;
    final item = task?.data.title ?? habit?.name;
    if (item == null) continue;
    final due = task?.data.due;
    behind.add((
      goal: (
        goalId: entry.agentId,
        title: entry.title,
        count: entry.row.count,
        item: item,
        task: task,
      ),
      daysLeft: [
        if (habit != null) _daysLeft(habit, day),
        if (due != null) GoalWindow.dayUtc(due).difference(day).inDays,
        // Nothing says when: after every goal that has a last day.
        if (habit == null && due == null) 1 << 20,
      ].min,
    ));
  }
  return [
    for (final (:goal, daysLeft: _) in behind.sortedBy(
      (entry) => entry.daysLeft,
    ))
      goal,
  ];
}

/// The days left after [today] in the habit's period. A rolling one has no
/// last day, unless every day of it counts: then today does.
int _daysLeft(GoalHabitProgressView habit, DateTime today) =>
    switch (habit.window) {
      GoalWindowRollingDays(:final count) =>
        habit.targetCount >= count ? 0 : count,
      final window => window.periodRange(today).end.difference(today).inDays,
    };

/// What to offer of [goals] on [plan], from the time [from] on (null once the
/// day has no start left): the first that the plan does not hold yet. Null
/// when there is none, or when the day's offer was answered already.
DayGoalOffer? goalOfferFor(
  Iterable<DayGoalBehind> goals,
  DraftPlan plan, {
  required DateTime? from,
}) {
  if (plan.askedGoalId != null) return null;
  final blocks = [
    for (final block in plan.blocks)
      if (block.state != TimeBlockState.dropped) block,
  ];
  // A day without a plan is planned first.
  if (blocks.isEmpty) return null;
  final goal = goals.firstWhereOrNull((goal) => !_isPlanned(goal, blocks));
  if (goal == null) return null;
  return (goal: goal, spot: _spotFor(goal, plan, blocks, from));
}

bool _isPlanned(DayGoalBehind goal, List<TimeBlock> blocks) {
  final names = {_words(goal.item), _words(goal.title)};
  return blocks.any(
    (block) =>
        (goal.task != null && block.taskId == goal.task!.meta.id) ||
        names.any(_words(block.title).contains),
  );
}

/// [text] as lowercase words with a space around each, so that a name is
/// found as whole words only: "Fit" is not in "Profit review".
String _words(String text) =>
    ' ${text.toLowerCase().split(RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true)).where((word) => word.isNotEmpty).join(' ')} ';

/// The first free stretch long enough for [goal] right after a block that
/// ends from [from] on, or else the next free start.
({DateTime start, TimeBlock? after})? _spotFor(
  DayGoalBehind goal,
  DraftPlan plan,
  List<TimeBlock> blocks,
  DateTime? from,
) {
  if (from == null) return null;
  final estimate = goal.task?.data.estimate ?? Duration.zero;
  final length = estimate > Duration.zero
      ? estimate
      : const Duration(minutes: goalOfferMinutes);
  // The figures of the day's own summary, so the two never disagree.
  final planned = categoryTotalsFor(
    plan,
  ).fold<int>(0, (sum, total) => sum + total.minutes);
  if (plan.capacityMinutes - planned < length.inMinutes) return null;
  final dayEnd = DateTime(from.year, from.month, from.day + 1);
  bool isFree(DateTime start) {
    final end = start.add(length);
    return !end.isAfter(dayEnd) &&
        !blocks.any(
          (block) => block.start.isBefore(end) && block.end.isAfter(start),
        );
  }

  final followed = blocks
      .where((block) => !block.end.isBefore(from) && isFree(block.end))
      .sortedBy((block) => block.end);
  final work = followed.firstWhereOrNull(
    (block) => block.type != TimeBlockType.buffer,
  );
  if (work != null) return (start: work.end, after: work);
  // A break is no landmark: the time after it is named instead.
  final start = isFree(from) ? from : followed.firstOrNull?.end;
  return start == null ? null : (start: start, after: null);
}
