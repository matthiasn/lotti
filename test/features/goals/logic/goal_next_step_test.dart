import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/logic/goal_next_step.dart';

import '../helpers/goal_task_fixtures.dart';

void main() {
  List<String> ids(Iterable<Task> tasks) => [
    for (final task in tasks) task.meta.id,
  ];

  group('the next step', () {
    String? nextId(Iterable<Task> tasks) =>
        goalOpenTasks(tasks).firstOrNull?.meta.id;

    test(
      'is the open task due soonest, ahead of newer ones without a date',
      () {
        final tasks = [
          goalTestTask('undated-new', createdAt: DateTime(2027, 1, 9)),
          goalTestTask('due-late', due: DateTime(2027, 2)),
          goalTestTask('due-soon', due: DateTime(2027, 1, 5)),
        ];

        expect(nextId(tasks), 'due-soon');
        expect(ids(goalOpenTasks(tasks)), [
          'due-soon',
          'due-late',
          'undated-new',
        ]);
      },
    );

    test('without any due date it is the task created last', () {
      final tasks = [
        goalTestTask('older', createdAt: DateTime(2027, 1, 2)),
        goalTestTask('newer', createdAt: DateTime(2027, 1, 3)),
      ];

      expect(nextId(tasks), 'newer');
    });

    test(
      'an exact tie is settled by id, whatever order the tasks arrive in',
      () {
        final a = goalTestTask('a', due: DateTime(2027, 1, 5));
        final b = goalTestTask('b', due: DateTime(2027, 1, 5));

        expect(nextId([a, b]), 'a');
        expect(nextId([b, a]), 'a');
      },
    );

    test(
      'skips finished and rejected tasks, and is null when none is open',
      () {
        final done = goalTestTask(
          'done',
          due: DateTime(2027, 1, 2),
          doneAt: DateTime(2027, 1, 3),
        );
        final rejected = goalTestTask(
          'rejected',
          due: DateTime(2027, 1, 2),
          rejected: true,
        );
        final open = goalTestTask('open', due: DateTime(2027, 3));

        expect(nextId([done, rejected, open]), 'open');
        expect(nextId([done, rejected]), isNull);
        expect(nextId(const []), isNull);
      },
    );
  });

  test('goalDoneTasks lists only finished tasks, the latest first', () {
    final tasks = [
      goalTestTask('first', doneAt: DateTime(2027, 1, 2)),
      goalTestTask('open'),
      goalTestTask('rejected', rejected: true),
      goalTestTask('last', doneAt: DateTime(2027, 1, 8)),
    ];

    expect(ids(goalDoneTasks(tasks)), ['last', 'first']);
  });
}
