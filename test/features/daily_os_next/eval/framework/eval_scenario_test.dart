import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';

import 'eval_scenario.dart';

/// A fixture that lies about what it contains is worse than no fixture: it
/// produces a confident report about a scenario that was never actually
/// exercised. These assert the seeded rows carry what the reads expect.
void main() {
  final planDate = DateTime(2026, 7, 18);

  const scenario = EvalScenario(
    id: 'fixture',
    intent: 'Exercises the fixture mechanics.',
    tasks: [
      EvalTaskSpec(
        id: 'task-overdue',
        title: 'Send the overdue invoice',
        estimateMinutes: 30,
        dueOffsetDays: -2,
      ),
      EvalTaskSpec(id: 'task-today', title: 'Review the PR', dueOffsetDays: 0),
      EvalTaskSpec(id: 'task-later', title: 'Onboarding', dueOffsetDays: 14),
      EvalTaskSpec(
        id: 'task-running',
        title: 'Finish the migration',
        status: EvalTaskStatus.inProgress,
      ),
      EvalTaskSpec(
        id: 'task-root',
        title: 'Wire up the vendor integration',
        status: EvalTaskStatus.blocked,
      ),
      EvalTaskSpec(
        id: 'task-leaf',
        title: 'Ship the vendor report',
        blockedBy: ['task-root'],
      ),
    ],
  );

  test('seeded tasks carry the fields the corpus builder reads', () {
    final tasks = scenario.tasksFor(planDate);

    expect(tasks, hasLength(scenario.tasks.length));
    final invoice = tasks.firstWhere((t) => t.id == 'task-overdue');
    expect(invoice.data.title, 'Send the overdue invoice');
    expect(invoice.data.estimate, const Duration(minutes: 30));
    expect(invoice.meta.categoryId, evalDefaultCategoryId);
    expect(
      invoice.data.due!.isBefore(planDate),
      isTrue,
      reason: 'a negative dueOffsetDays must land before the plan date',
    );
  });

  test('overdue and due-today tasks are the ones offered to the due reads', () {
    final due = scenario.overdueOrDueTodayFor(planDate).map((t) => t.id);

    expect(due, unorderedEquals(['task-overdue', 'task-today']));
  });

  test('in-progress work is offered to the in-progress read', () {
    expect(
      scenario.inProgressFor(planDate).map((t) => t.id),
      ['task-running'],
    );
  });

  test('the fixture resolver answers only for the ids it was asked about', () {
    final resolver = EvalFixtureDependencyResolver(scenario.blockedStatus);

    return resolver.resolveBlockedStatus({'task-leaf'}).then((resolved) {
      expect(resolved.keys, ['task-leaf']);
      final blocker = resolved['task-leaf']!.single;
      expect(blocker.taskId, 'task-root');
      expect(blocker.title, 'Wire up the vendor integration');
      expect(blocker.status, 'BLOCKED');
      expect(blocker.categoryId, evalDefaultCategoryId);
    });
  });

  test('a task blocked by status alone still reads as blocked', () {
    // ADR 0043's predicate is a union: absence of blockedBy means link-ready,
    // not free to schedule.
    final root = scenario
        .tasksFor(planDate)
        .firstWhere((t) => t.id == 'task-root');

    expect(root.data.status, isA<TaskBlocked>());
  });
}
