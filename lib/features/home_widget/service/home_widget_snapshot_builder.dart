import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:lotti/features/home_widget/model/home_widget_snapshot.dart';
import 'package:lotti/utils/date_utils_extension.dart';

/// How many task rows the medium widget has room for.
const homeWidgetTaskLimit = 3;

/// Reads the open tasks and habits of today and tomorrow for the home screen
/// widgets.
///
/// Private tasks and habits are left out whatever the app's own private
/// switch says: the home screen is seen by whoever holds the phone. Skipped
/// and succeeded habits count as done; failed ones, and ones recorded with
/// no outcome this version knows, do not. [more] words the
/// line for the tasks the rows leave out.
Future<HomeWidgetSnapshot> buildHomeWidgetSnapshot({
  required JournalDb journalDb,
  required DateTime now,
  required bool showTitles,
  required Map<String, String> labels,
  required String Function(int count) more,
}) async {
  final habits = [
    for (final habit in await journalDb.getAllHabitDefinitions())
      if (habit.active && !habit.private) habit,
  ];
  final today = now.dayAtMidnight;
  // Two days early: the query compares instants, and a completion recorded
  // in another time zone can belong to today while its instant lies before
  // midnight here, by up to the 26 hours between the furthest zones. Each
  // day below keeps only its own recorded date.
  final completions = await journalDb.getHabitCompletionRecordsInRange(
    rangeStart: DateTime(today.year, today.month, today.day - 2),
  );

  Future<HomeWidgetDay> day(DateTime startOfDay) async {
    final ymd = startOfDay.ymd;
    final tasks = [
      for (final task in await journalDb.getTasksDueOnOrBefore(startOfDay))
        if (!(task.meta.private ?? false)) task,
    ]..sort((a, b) => a.data.due!.compareTo(b.data.due!));
    final dueHabits = {
      for (final habit in activeBy(habits, ymd)) habit.id,
    };
    final done = <String>{
      for (final record in completions)
        if (record.dateFrom.ymd == ymd &&
            dueHabits.contains(record.habitId) &&
            (record.completionType == HabitCompletionType.success ||
                record.completionType == HabitCompletionType.skip))
          record.habitId,
    };
    final left = tasks.length - homeWidgetTaskLimit;
    return HomeWidgetDay(
      day: ymd,
      dueCount: tasks.length,
      overdueCount: tasks
          .where((task) => task.data.due!.isBefore(startOfDay))
          .length,
      tasks: [
        if (showTitles)
          for (final task in tasks.take(homeWidgetTaskLimit))
            HomeWidgetTask(
              id: task.meta.id,
              overdue: task.data.due!.isBefore(startOfDay),
              title: task.data.title,
            ),
      ],
      habitsDone: done.length,
      habitsTotal: dueHabits.length,
      more: showTitles && left > 0 ? more(left) : null,
    );
  }

  return HomeWidgetSnapshot(
    days: [
      await day(today),
      await day(DateTime(today.year, today.month, today.day + 1)),
    ],
    labels: labels,
  );
}
