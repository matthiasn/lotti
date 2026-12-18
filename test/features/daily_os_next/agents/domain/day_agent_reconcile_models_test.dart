import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_reconcile_models.dart';

void main() {
  _expectProjections();
}

Task _task({
  String id = 'task-1',
  String title = 'Title',
  String? categoryId = 'cat',
  DateTime? due,
  Duration? estimate,
}) {
  final status = TaskStatus.open(
    id: 'status-$id',
    createdAt: DateTime(2026, 5, 25, 8),
    utcOffset: 120,
  );
  return JournalEntity.task(
    meta: Metadata(
      id: id,
      createdAt: DateTime(2026, 5, 25, 8),
      updatedAt: DateTime(2026, 5, 25, 8),
      dateFrom: DateTime(2026, 5, 25, 8),
      dateTo: DateTime(2026, 5, 25, 9),
      categoryId: categoryId,
    ),
    data: TaskData(
      status: status,
      statusHistory: [status],
      dateFrom: DateTime(2026, 5, 25, 8),
      dateTo: DateTime(2026, 5, 25, 9),
      title: title,
      due: due,
      estimate: estimate,
    ),
  ) as Task;
}

void _expectProjections() {
  group('corpusMatchFromTask', () {
    test('projects task fields onto a corpus match', () {
      final task = _task(
        id: 'task-2',
        title: 'Review inbox',
        due: DateTime(2026, 5, 25, 12),
      );
      final match = corpusMatchFromTask(task, 0.42);

      expect(match.taskId, 'task-2');
      expect(match.title, 'Review inbox');
      expect(match.score, 0.42);
      expect(match.status, 'OPEN');
      expect(match.categoryId, 'cat');
      expect(match.due, DateTime(2026, 5, 25, 12));
    });

    test('carries a positive estimate and leaves an unsized task without '
        'one', () {
      final sized = corpusMatchFromTask(
        _task(estimate: const Duration(minutes: 45)),
        1,
      );
      final unsized = corpusMatchFromTask(_task(estimate: Duration.zero), 1);

      expect(sized.estimateMinutes, 45);
      expect(sized.toJson()['estimateMinutes'], 45);
      expect(unsized.estimateMinutes, isNull);
      expect(unsized.toJson().containsKey('estimateMinutes'), isFalse);
    });

    test('toJson serializes every field', () {
      final match = corpusMatchFromTask(
        _task(
          id: 'task-3',
          title: 'Sweep',
          categoryId: null,
          due: DateTime(2026, 5, 26, 9),
        ),
        0.5,
      );

      expect(match.toJson(), <String, Object?>{
        'taskId': 'task-3',
        'title': 'Sweep',
        'score': 0.5,
        'status': 'OPEN',
        'categoryId': null,
        'due': DateTime(2026, 5, 26, 9).toIso8601String(),
      });
    });
  });
}
