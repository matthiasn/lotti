import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/model/goal_setup_input.dart';

void main() {
  const turns = [
    (question: 'What do you want?', answer: 'Teach the chicks to dive'),
    (question: 'How often?', answer: 'Every day'),
  ];

  /// The prompt's JSON, and the line before it.
  (String, Object?) read(GoalSetupInput input) {
    final prompt = goalSetupPrompt(input, DateTime(2027, 1, 6, 15));
    final start = prompt.indexOf('{');
    return (prompt.substring(0, start), jsonDecode(prompt.substring(start)));
  }

  test('the prompt is the conversation and today with its weekday, and says '
      'nothing about measurables or habits when none were chosen', () {
    final (today, json) = read(const GoalSetupInput(turns: turns));

    expect(today, 'Today is 2027-01-06 (Wednesday).\n');
    expect(json, {
      'conversation': [
        {'coach': 'What do you want?', 'person': 'Teach the chicks to dive'},
        {'coach': 'How often?', 'person': 'Every day'},
      ],
    });
  });

  test('of a chosen measurable only the name and unit are in it, of a habit '
      'the name and how often it was done', () {
    final (_, json) = read(
      const GoalSetupInput(
        turns: turns,
        measurables: [(id: 'secret-id', name: 'Krill caught', unit: 'g')],
        habits: [(name: 'Diving', doneLately: 12)],
      ),
    );

    expect((json! as Map)['their_measurements'], [
      {'name': 'Krill caught', 'unit': 'g'},
    ]);
    expect((json as Map)['habits_they_have'], [
      {'name': 'Diving', 'days_done_in_last_28': 12},
    ]);
    expect(jsonEncode(json), isNot(contains('secret-id')));
  });

  test('what was said is every answer and no question', () {
    expect(
      const GoalSetupInput(turns: turns).said,
      'Teach the chicks to dive\nEvery day',
    );
  });
}
