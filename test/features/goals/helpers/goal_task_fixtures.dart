import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_data.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';

/// A task serving a goal in a test: only the fields the goal reads.
Task goalTestTask(
  String id, {
  String? title,
  DateTime? due,
  DateTime? createdAt,
  DateTime? doneAt,
  bool rejected = false,
}) {
  final created = createdAt ?? DateTime(2027);
  final statusAt = doneAt ?? created;
  return Task(
    meta: Metadata(
      id: id,
      createdAt: created,
      updatedAt: created,
      dateFrom: created,
      dateTo: created,
    ),
    data: TaskData(
      status: doneAt != null
          ? TaskStatus.done(id: '$id-status', createdAt: statusAt, utcOffset: 0)
          : rejected
          ? TaskStatus.rejected(
              id: '$id-status',
              createdAt: statusAt,
              utcOffset: 0,
            )
          : TaskStatus.open(
              id: '$id-status',
              createdAt: statusAt,
              utcOffset: 0,
            ),
      title: title ?? id,
      statusHistory: const [],
      dateFrom: created,
      dateTo: created,
      due: due,
    ),
  );
}

/// A goal's journal row in a test.
GoalEntry goalTestEntry(
  String id, {
  String? title,
  String? categoryId,
}) {
  final at = DateTime(2027);
  return GoalEntry(
    meta: Metadata(
      id: id,
      createdAt: at,
      updatedAt: at,
      dateFrom: at,
      dateTo: at,
      categoryId: categoryId,
    ),
    data: GoalData(
      title: title ?? id,
      statement: 'Run three times a week.',
      criteria: const GoalCriterion.habit(
        criterionId: 'run',
        habitId: 'habit-run',
        targetCount: 3,
        window: GoalWindow.rollingDays(count: 7),
      ),
      specVersion: 1,
      specVersionId: '$id:spec-v1',
    ),
  );
}
