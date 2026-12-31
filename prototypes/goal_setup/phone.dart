/// The invented phone the prototype runs on: its habits, its measurables and
/// what was recorded. Held in memory; nothing is read or written elsewhere.
library;

import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';

import 'plan.dart';

/// Totals worth stopping for. They count every time it was done and never
/// start again.
const milestones = [1, 3, 10, 25, 50, 100, 150, 250, 365, 500];

/// A habit of a started goal, as the goal page follows it.
class StartedHabit {
  const new({required this.id, required this.plan, this.numberId});

  final String id;
  final PlanHabit plan;
  final String? numberId;
}

/// What starting a plan made, and what it kept.
class StartedGoal {
  new({
    required this.title,
    required this.habits,
    required this.asked,
    required this.startedOn,
    this.promise,
    this.words,
  });

  final String title;
  final List<StartedHabit> habits;
  final String? promise;
  final DateTime startedOn;

  /// What the user said the goal is, when they said it.
  final String? words;

  /// The latest answer to the weekly question about what gets better.
  ({DateTime day, String answer})? outcome;

  /// The proposals handed over, in production's own shape.
  final List<GoalHabitProposal> asked;
}

class Phone {
  new({required bool returning}) {
    if (!returning) return;
    habits = [
      _habit('walk', 'Walk'),
      _habit('sweets', 'No sweets'),
      _habit('tablet', 'Vitamin D tablet'),
    ];
    measurables = [
      _measurable('press-ups', 'Press-ups', 'reps'),
      _measurable('water', 'Water', 'ml'),
      _measurable('wine', 'Glasses of wine', 'glasses'),
      _measurable('mood', 'Low mood', 'points'),
    ];
    done['walk'] = {
      for (final ago in [2, 4, 5, 8, 10, 12, 15, 17, 19, 22, 25]) dayAgo(ago),
      // Before the 28 days a match looks at.
      for (var ago = 30; ago < 350; ago += 7) dayAgo(ago),
    };
    numbers['press-ups'] = {dayAgo(9): 8, dayAgo(6): 10, dayAgo(3): 12};
  }

  new _copy();

  /// New Year's Day, a Friday, whatever the real clock says: the examples
  /// name weekdays.
  DateTime today = DateTime(2027);

  List<HabitDefinition> habits = [];
  List<MeasurableDataType> measurables = [];
  Map<String, Set<DateTime>> done = {};
  Map<String, Map<DateTime, num>> numbers = {};
  StartedGoal? goal;
  bool paused = false;

  Phone copy() => Phone._copy()
    ..today = today
    ..habits = [...habits]
    ..measurables = [...measurables]
    ..done = {
      for (final e in done.entries) e.key: {...e.value},
    }
    ..numbers = {
      for (final e in numbers.entries) e.key: {...e.value},
    }
    ..goal = goal
    ..paused = paused;

  DateTime dayAgo(int days) =>
      DateTime(today.year, today.month, today.day - days);

  int total(String id) => done[id]?.length ?? 0;

  bool doneOn(String id, DateTime day) => done[id]?.contains(day) ?? false;

  /// On how many of the last [days] days, today included.
  int doneWithin(String id, int days) => [
    for (var ago = 0; ago < days; ago++)
      if (doneOn(id, dayAgo(ago))) ago,
  ].length;

  int doneLately(String id) => doneWithin(id, goalHabitRecentDays);

  /// Days since it was last done; null when it never was.
  int? daysSince(String id) {
    final days = done[id];
    if (days == null || days.isEmpty) return null;
    final last = days.reduce((a, b) => a.isAfter(b) ? a : b);
    // In UTC, so that a clock change does not shorten a day.
    return DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(last.year, last.month, last.day)).inDays;
  }

  /// Weeks, Monday to Sunday, with at least [perWeek] days done.
  int fullWeeks(String id, int perWeek) {
    final weeks = <DateTime, int>{};
    for (final day in done[id] ?? const <DateTime>{}) {
      final monday = DateTime(day.year, day.month, day.day - day.weekday + 1);
      weeks[monday] = (weeks[monday] ?? 0) + 1;
    }
    return weeks.values.where((count) => count >= perWeek).length;
  }

  void mark(StartedHabit habit, DateTime day, {required bool isDone}) {
    final days = done.putIfAbsent(habit.id, () => {});
    isDone ? days.add(day) : days.remove(day);
  }

  /// Records [value] for today. Any amount above zero ticks the habit,
  /// unless the user asked for the whole amount.
  void log(StartedHabit habit, num value) {
    final day = today;
    final values = numbers.putIfAbsent(habit.numberId!, () => {});
    final sum = (values[day] ?? 0) + value;
    values[day] = sum;
    final enough = habit.plan.wholeAmount ? sum >= habit.plan.amount! : sum > 0;
    if (enough) mark(habit, day, isDone: true);
  }

  num sum(String numberId) =>
      (numbers[numberId]?.values ?? const <num>[]).fold(0, (a, b) => a + b);

  /// Makes what [plan] says and nothing else: habits it links are kept with
  /// their history, and only days the user named are marked.
  void start(Plan plan, {String? words}) {
    final started = <StartedHabit>[];
    final asked = <GoalHabitProposal>[];
    for (final (index, habit) in plan.habits.indexed) {
      asked.add(habit.toProposal());
      final id = habit.habitId ?? 'new-$index-${habit.title}';
      if (habit.habitId == null) habits.add(_habit(id, habit.title));
      done.putIfAbsent(id, () => {}).addAll(habit.days);
      var numberId = habit.numberId;
      if (habit.amount != null && numberId == null) {
        numberId = 'number-$index-${habit.title}';
        measurables.add(_measurable(numberId, habit.title, habit.unit));
      }
      // Days with a number on them are days it was done.
      for (final MapEntry(key: day, :value)
          in (numbers[numberId] ?? const <DateTime, num>{}).entries) {
        if (!habit.wholeAmount || value >= habit.amount!) done[id]!.add(day);
      }
      started.add(StartedHabit(id: id, plan: habit, numberId: numberId));
    }
    goal = StartedGoal(
      title: plan.title,
      habits: started,
      asked: asked,
      startedOn: today,
      words: words,
      promise: plan.promiseThen == null
          ? null
          : '${plan.promiseWhen}: ${plan.promiseThen}',
    );
  }

  /// Lets [days] pass, for looking at the page later. With [keeping], every
  /// habit is done as often as was chosen.
  void pass(int days, {bool keeping = false}) {
    for (var i = 0; i < days; i++) {
      if (keeping) {
        for (final habit in goal!.habits) {
          final plan = habit.plan;
          final due = plan.weekdays.isEmpty
              ? today.weekday <= plan.perWeek
              : plan.weekdays.contains(today.weekday);
          if (!due) continue;
          mark(habit, today, isDone: true);
          if (habit.numberId case final id?) {
            numbers.putIfAbsent(id, () => {})[today] ??= plan.amount ?? 1;
          }
        }
      }
      today = dayAgo(-1);
    }
  }
}

HabitDefinition _habit(String id, String name) => HabitDefinition(
  id: id,
  name: name,
  description: '',
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  habitSchedule: const HabitSchedule.daily(requiredCompletions: 1),
  vectorClock: null,
  active: true,
  private: false,
);

MeasurableDataType _measurable(String id, String name, String unit) =>
    MeasurableDataType(
      id: id,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      displayName: name,
      description: '',
      unitName: unit,
      version: 1,
      vectorClock: null,
    );
