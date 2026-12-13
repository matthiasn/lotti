import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';

/// The tasks due on one day, split by whether they are done.
typedef DayDueTasks = ({List<Task> notDone, List<Task> done});

/// [tasks] grouped into not done and done, each group highest priority first
/// (P0 before P3), ties by title.
///
/// Done means the task's status is Done now. Every other status still owes
/// the day its work, so on a day gone by the not-done group is what is
/// overdue.
DayDueTasks groupDueTasks(Iterable<Task> tasks) {
  final sorted = tasks.toList()
    ..sort((a, b) {
      final byPriority = a.data.priority.rank.compareTo(b.data.priority.rank);
      if (byPriority != 0) return byPriority;
      return a.data.title.toLowerCase().compareTo(b.data.title.toLowerCase());
    });
  return (
    notDone: [
      for (final task in sorted)
        if (task.data.status is! TaskDone) task,
    ],
    done: [
      for (final task in sorted)
        if (task.data.status is TaskDone) task,
    ],
  );
}
