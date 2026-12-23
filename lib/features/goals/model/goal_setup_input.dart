import 'dart:convert';

import 'package:lotti/features/goals/model/goal_checkin_day.dart';

/// One question the coach asked while setting a goal up, and what the user
/// answered, as said or written.
typedef GoalSetupTurn = ({String question, String answer});

/// A measurable the user chose to show the coach. Its id stays on the device.
typedef GoalSetupMeasurable = ({String id, String name, String unit});

/// A habit the user has whose name stands in what they said, and on how many
/// of the last four weeks' days it was done.
typedef GoalSetupKnownHabit = ({String name, int doneLately});

/// Everything a model may see while a goal is set up: what the user said,
/// the measurables they picked, and those of their habits they spoke of.
class GoalSetupInput {
  const new({
    required this.turns,
    this.measurables = const [],
    this.habits = const [],
  });

  /// At least the first question and its answer.
  final List<GoalSetupTurn> turns;
  final List<GoalSetupMeasurable> measurables;
  final List<GoalSetupKnownHabit> habits;

  /// All of what the user said.
  String get said => [for (final turn in turns) turn.answer].join('\n');
}

/// The prompt of every call the setup makes, and so the whole of what leaves
/// the device: the conversation, today's date for a day the user named, the
/// name and unit of each measurable they chose, and the names of the habits
/// they spoke of. Nothing says that there are others.
String goalSetupPrompt(GoalSetupInput input, DateTime today) =>
    'Today is ${goalDayKey(today)} (${_weekdays[today.weekday - 1]}).\n'
    '${const JsonEncoder.withIndent('  ').convert({
      'conversation': [
        for (final turn in input.turns) {'coach': turn.question, 'person': turn.answer},
      ],
      if (input.measurables.isNotEmpty) 'their_measurements': [
          for (final measurable in input.measurables) {'name': measurable.name, 'unit': measurable.unit},
        ],
      if (input.habits.isNotEmpty) 'habits_they_have': [
          for (final habit in input.habits) {'name': habit.name, 'days_done_in_last_28': habit.doneLately},
        ],
    })}';

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
