import 'package:collection/collection.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/insights/logic/time_bucketing.dart';
import 'package:lotti/utils/time_range_utils.dart';

/// A time entry of a day: the part of it on that day, and the task it was
/// tracked on, if any.
typedef DayTrackedEntry = ({
  String entryId,
  String? categoryId,
  TimeRange range,
  Task? task,
});

/// The time entries of [day], over midnight cut to it.
Future<List<DayTrackedEntry>> loadDayTracked(JournalDb db, DateTime day) async {
  final end = nextLocalMidnight(day);
  final rows = await db.insightsTimeRows(start: day, end: end);
  if (rows.isEmpty) return const [];
  final taskByEntry = await taskOfEach(db, {
    for (final row in rows) row.entryId,
  });
  return [
    for (final row in rows)
      (
        entryId: row.entryId,
        categoryId: row.categoryId,
        range: TimeRange(
          start: row.dateFrom.isBefore(day) ? day : row.dateFrom,
          end: row.dateTo.isAfter(end) ? end : row.dateTo,
        ),
        task: taskByEntry[row.entryId],
      ),
  ];
}

/// The task each of the entries is on. One on several goes to the one that gives it
/// its category: the newest that has any, as in the query of the time rows.
Future<Map<String, Task>> taskOfEach(JournalDb db, Set<String> entryIds) async {
  final (:links, :tasks) = await linkedTasksOf(db, entryIds);
  final taskByEntry = <String, Task>{};
  for (final link in links) {
    final task = tasks[link.fromId];
    if (task == null) continue;
    final current = taskByEntry[link.toId];
    if (current == null || _comesFirst(task, current)) {
      taskByEntry[link.toId] = task;
    }
  }
  return taskByEntry;
}

bool _comesFirst(Task a, Task b) {
  final categorized = (b.meta.categoryId == null ? 1 : 0).compareTo(
    a.meta.categoryId == null ? 1 : 0,
  );
  if (categorized != 0) return categorized > 0;
  final byDate = a.meta.dateFrom.compareTo(b.meta.dateFrom);
  return byDate != 0 ? byDate > 0 : a.meta.id.compareTo(b.meta.id) < 0;
}

/// The links into [entryIds], and the tasks among their sources.
Future<({List<EntryLink> links, Map<String, Task> tasks})> linkedTasksOf(
  JournalDb db,
  Set<String> entryIds,
) async {
  final links = await db.basicLinksForEntryIds(entryIds);
  // A link can come from anything; the lookup returns only what is live and
  // visible under the private switch.
  final tasks = <String, Task>{};
  for (final ids in {for (final link in links) link.fromId}.slices(500)) {
    final sources = await db.getJournalEntitiesForIdsUnordered(ids.toSet());
    for (final task in sources.whereType<Task>()) {
      tasks[task.meta.id] = task;
    }
  }
  return (links: links, tasks: tasks);
}
