import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';

import '../helpers/goal_habit_fixtures.dart';

void main() {
  final habits = [
    goalTestHabit('pr', 'Daily PR'),
    goalTestHabit('ios', 'App Store release'),
    goalTestHabit('linux', 'Linux release'),
    goalTestHabit('bed', 'Go to bed early'),
    goalTestHabit('off', 'Pull request', active: false),
    goalTestHabit('promise', 'Open a pull request', goalAgentId: 'goal-9'),
  ];

  List<String> ids(String title, [List<String> searchWords = const []]) => [
    for (final match in matchGoalHabits(
      title: title,
      habits: habits,
      searchWords: searchWords,
    ))
      match.habit.id,
  ];

  test('the same words in another order are the same habit', () {
    final match = matchGoalHabits(title: 'PR daily', habits: habits).single;

    expect(match.habit.id, 'pr');
    expect(match.sameName, isTrue);
  });

  test('a search word finds a habit under another name, as an offer', () {
    expect(ids('Open pull requests'), isEmpty);

    final match = matchGoalHabits(
      title: 'Open pull requests',
      habits: habits,
      searchWords: const ['pull request', 'PR'],
    ).single;

    expect(match.habit.id, 'pr');
    expect(match.sameName, isFalse);
  });

  test('a habit that is off and a promise are never offered', () {
    expect(ids('Pull request', ['open a pull request']), isEmpty);
  });

  test('small words do not make two habits alike', () {
    expect(ids('Go to the gym'), isEmpty);
  });

  test('two releases stay apart, and a shared word offers both', () {
    expect(ids('Linux release'), ['linux']);
    expect(ids('Ship it', ['release']), ['ios', 'linux']);
  });

  test('a name in a script without letter case still matches itself', () {
    final match = matchGoalHabits(
      title: '跑步',
      habits: [goalTestHabit('run', '跑步')],
    ).single;

    expect(match.sameName, isTrue);
  });
}
