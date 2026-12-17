import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/logic/goal_work_facts.dart';

import '../helpers/goal_task_fixtures.dart';

void main() {
  test('a goal without tasks still has a work section, with no next step', () {
    expect(goalWorkFacts(const []), {
      'nextStep': null,
      'otherOpenTasks': <Object?>[],
      'openTaskCount': 0,
      'recentlyDone': <Object?>[],
      'doneTaskCount': 0,
    });
  });

  test("the goal's promise rides in the work section, and only when the "
      'goal has one', () {
    const promise = {'when': 'When it rains', 'then': 'I walk indoors'};
    expect(goalWorkFacts(const [], promise: promise)['promise'], promise);
    expect(goalWorkFacts(const []).containsKey('promise'), isFalse);
  });

  test('names the next step, the other open tasks and the finished ones', () {
    final facts = goalWorkFacts([
      goalTestTask('later', title: 'Sign up', due: DateTime(2027, 2, 14)),
      goalTestTask('next', title: ' Buy shoes ', due: DateTime(2027, 1, 9)),
      goalTestTask('undated', title: 'Plan routes'),
      goalTestTask('done', title: 'Pick a race', doneAt: DateTime(2027, 1, 4)),
      goalTestTask('dropped', title: 'Join a club', rejected: true),
    ]);

    expect(facts, {
      'nextStep': {'title': 'Buy shoes', 'dueOnLocal': '2027-01-09'},
      'otherOpenTasks': [
        {'title': 'Sign up', 'dueOnLocal': '2027-02-14'},
        {'title': 'Plan routes'},
      ],
      'openTaskCount': 3,
      'recentlyDone': [
        {'title': 'Pick a race', 'doneOnLocal': '2027-01-04'},
      ],
      'doneTaskCount': 1,
    });
  });

  test('caps the lists but keeps the true counts', () {
    final facts = goalWorkFacts([
      for (var i = 0; i < goalWorkTaskLimit + 3; i++)
        goalTestTask('open-$i', due: DateTime(2027, 1, 1 + i)),
      for (var i = 0; i < goalWorkTaskLimit + 2; i++)
        goalTestTask('done-$i', doneAt: DateTime(2027, 1, 1 + i)),
    ]);

    // The next step is named apart, so the cap applies to the rest.
    expect(facts['otherOpenTasks'], hasLength(goalWorkTaskLimit));
    expect(facts['openTaskCount'], goalWorkTaskLimit + 3);
    expect(facts['recentlyDone'], hasLength(goalWorkTaskLimit));
    expect(facts['doneTaskCount'], goalWorkTaskLimit + 2);
    expect(
      (facts['recentlyDone']! as List).first,
      {'title': 'done-${goalWorkTaskLimit + 1}', 'doneOnLocal': '2027-01-07'},
    );
  });

  test('cuts a title that would crowd the prompt', () {
    final facts = goalWorkFacts([
      goalTestTask('long', title: 'x' * (goalWorkTitleLimit + 40)),
    ]);

    expect(
      (facts['nextStep']! as Map)['title'],
      '${'x' * goalWorkTitleLimit}…',
    );
  });
}
