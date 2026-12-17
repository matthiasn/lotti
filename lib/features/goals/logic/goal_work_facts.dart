import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/logic/goal_next_step.dart';

/// How many open and how many finished tasks a wake's `work` section names.
const goalWorkTaskLimit = 5;

/// The longest task title a wake's `work` section carries, in characters.
const goalWorkTitleLimit = 120;

/// The `work` section of a wake's FACTS: the tasks serving the goal — the
/// next step, the other open ones, the latest finished — so the agent
/// judges effort from what was done rather than guessing, and knows when no
/// next step is set. Always present, since "no tasks yet" is itself a fact.
/// [promise] is the goal's promise (`goalPromiseFacts`), named only when
/// the goal has one.
Map<String, Object?> goalWorkFacts(
  List<Task> tasks, {
  Map<String, Object?>? promise,
}) {
  final open = goalOpenTasks(tasks);
  final done = goalDoneTasks(tasks);
  final nextStep = open.firstOrNull;
  return {
    'nextStep': nextStep == null ? null : _taskFact(nextStep),
    'otherOpenTasks': [
      for (final task in open.skip(1).take(goalWorkTaskLimit)) _taskFact(task),
    ],
    'openTaskCount': open.length,
    'recentlyDone': [
      for (final task in done.take(goalWorkTaskLimit))
        {
          'title': _title(task),
          'doneOnLocal': _day(task.data.status.createdAt),
        },
    ],
    'doneTaskCount': done.length,
    'promise': ?promise,
  };
}

Map<String, Object?> _taskFact(Task task) => {
  'title': _title(task),
  if (task.data.due case final due?) 'dueOnLocal': _day(due),
};

String _title(Task task) {
  final title = task.data.title.trim();
  return title.length <= goalWorkTitleLimit
      ? title
      : '${title.substring(0, goalWorkTitleLimit)}…';
}

String _day(DateTime at) => at.toLocal().toIso8601String().substring(0, 10);
