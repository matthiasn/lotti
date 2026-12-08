import 'package:collection/collection.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/utils/day_agent_capture_helpers.dart';

/// What [day] left open: the tasks its plan placed (in plan order) or that
/// were due on it (by title), which are still open, were not finished that
/// day, and were not moved past it. The next day's planning chat offers them.
Future<List<({String taskId, String title})>> dayLeftovers({
  required AgentRepository agentRepository,
  required JournalDb journalDb,
  required DateTime day,
}) async {
  final start = localDay(day);
  final end = DateTime(start.year, start.month, start.day + 1);
  final plan = await agentRepository.getEntity(
    dayAgentPlanEntityId(dayAgentIdForDate(start)),
  );
  final due = await journalDb.getTasksDueOn(start);
  final ids = <String>{
    if (plan is DayPlanEntity && plan.deletedAt == null)
      for (final block in plan.data.plannedBlocks.sortedBy(
        (block) => block.startTime,
      ))
        if (block.state != PlannedBlockState.dropped) ?block.taskId,
    for (final task in due.sortedBy((task) => task.data.title)) task.meta.id,
  };
  final tasks = {
    for (final entity in await journalDb.getJournalEntitiesForIdsUnordered(
      ids,
    ))
      if (entity is Task && entity.meta.deletedAt == null)
        entity.meta.id: entity,
  };
  return [
    for (final id in ids)
      if (tasks[id] case final task? when _leftOpen(task, start, end))
        (taskId: id, title: task.data.title),
  ];
}

bool _leftOpen(Task task, DateTime day, DateTime dayEnd) {
  if (isClosedTask(task)) return false;
  // The status the day ended on: a task finished that day and reopened after
  // it owes that day nothing.
  final last = task.data.statusHistory.lastWhereOrNull(
    (status) => status.createdAt.isBefore(dayEnd),
  );
  if (last is TaskDone && !last.createdAt.isBefore(day)) return false;
  final due = task.data.due;
  return due == null || !localDay(due).isAfter(day);
}
