import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_agenda_order.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_due_tasks.dart';

/// One task the day briefing goes through: whether the day is done with it,
/// and its blocks on the plan, the earliest first.
typedef DayBriefingEntry = ({String taskId, bool done, List<TimeBlock> blocks});

/// The tasks the day briefing goes through, each once: what is open on the
/// plan of [draft] in its order, what is [due] and not planned by priority,
/// then what is done.
List<DayBriefingEntry> dayBriefingEntries(DraftPlan draft, DayDueTasks due) {
  final planned = <String, DayBriefingEntry>{};
  for (final (:item, start: _) in agendaItemsByStart(draft)) {
    final id = item.taskId;
    if (id == null) continue;
    final before = planned[id];
    planned[id] = (
      taskId: id,
      done:
          item.state == AgendaItemState.done && (before == null || before.done),
      blocks: [
        ...?before?.blocks,
        for (final block in draft.blocks)
          if (item.linkedBlockIds.contains(block.id) &&
              block.state != TimeBlockState.dropped)
            block,
      ]..sort((a, b) => a.start.compareTo(b.start)),
    );
  }
  DayBriefingEntry dueEntry(Task task, {required bool done}) =>
      (taskId: task.meta.id, done: done, blocks: const []);
  final all = [
    ...planned.values,
    for (final task in due.notDone)
      if (!planned.containsKey(task.meta.id)) dueEntry(task, done: false),
    for (final task in due.done)
      if (!planned.containsKey(task.meta.id)) dueEntry(task, done: true),
  ];
  return [
    ...all.where((entry) => !entry.done),
    ...all.where((entry) => entry.done),
  ];
}
