import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/daily_os_next/logic/day_due_tasks.dart';

import '../../../helpers/entity_factories.dart';

final _at = DateTime(2026, 6, 8, 9);

Task _task(String title, TaskPriority priority, {bool done = false}) {
  final task = TestTaskFactory.create(
    id: title,
    title: title,
    status: done
        ? TaskStatus.done(id: 's-$title', createdAt: _at, utcOffset: 0)
        : TaskStatus.open(id: 's-$title', createdAt: _at, utcOffset: 0),
  );
  return task.copyWith(data: task.data.copyWith(priority: priority));
}

List<String> _titles(List<Task> tasks) => [
  for (final task in tasks) task.data.title,
];

void main() {
  group('groupDueTasks', () {
    test('splits done from not done, each highest priority first', () {
      final due = groupDueTasks([
        _task('Low open', TaskPriority.p3Low),
        _task('High done', TaskPriority.p1High, done: true),
        _task('Urgent open', TaskPriority.p0Urgent),
        _task('Medium done', TaskPriority.p2Medium, done: true),
        _task('High open', TaskPriority.p1High),
      ]);

      expect(_titles(due.notDone), ['Urgent open', 'High open', 'Low open']);
      expect(_titles(due.done), ['High done', 'Medium done']);
    });

    test('equal priorities read in title order, case aside', () {
      final due = groupDueTasks([
        _task('walk', TaskPriority.p2Medium),
        _task('Call', TaskPriority.p2Medium),
        _task('book', TaskPriority.p2Medium),
      ]);

      expect(_titles(due.notDone), ['book', 'Call', 'walk']);
    });

    test('every status but Done is still due', () {
      final blocked = TestTaskFactory.create(
        id: 'blocked',
        title: 'Blocked',
        status: TaskStatus.blocked(
          id: 's-blocked',
          createdAt: _at,
          utcOffset: 0,
          reason: 'waiting',
        ),
      );
      final inProgress = TestTaskFactory.create(
        id: 'progress',
        title: 'In progress',
        status: TaskStatus.inProgress(
          id: 's-progress',
          createdAt: _at,
          utcOffset: 0,
        ),
      );

      final due = groupDueTasks([blocked, inProgress]);

      expect(due.notDone, hasLength(2));
      expect(due.done, isEmpty);
    });

    test('nothing due is two empty groups', () {
      final due = groupDueTasks(const []);
      expect(due.notDone, isEmpty);
      expect(due.done, isEmpty);
    });
  });
}
