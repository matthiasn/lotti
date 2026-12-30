import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/daily_os_next/logic/day_goal_hours.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';

import '../../goals/helpers/goal_habit_fixtures.dart';
import '../../goals/helpers/goal_home_fixtures.dart';

HabitDefinition _habit(String id, {int? from}) =>
    goalTestHabit(id, id).copyWith(
      habitSchedule: HabitSchedule.daily(
        requiredCompletions: 1,
        showFrom: from == null ? null : DateTime(2026, 1, 1, from, 30),
      ),
    );

GoalHomeRow _open(List<String> habits) {
  final today = DateTime.utc(2026, 6, 8);
  return GoalHomeRow(
    group: GoalHomeGroup.today,
    openHabits: [
      for (final habit in habits)
        ...goalTestOpenRow(habit, today: today).openHabits,
    ],
  );
}

void main() {
  test("a goal is shown from the earliest hour of its open habits' own", () {
    expect(
      goalShownFrom(_open(['bed', 'tea']), [
        _habit('bed', from: 21),
        _habit('tea', from: 19),
        _habit('run', from: 6),
      ]),
      19 * 60 + 30,
    );
  });

  test('no hour of its own: with a habit shown at any hour, one that is '
      'unknown, or nothing open', () {
    final habits = [_habit('bed', from: 21), _habit('read')];
    expect(goalShownFrom(_open(['bed', 'read']), habits), isNull);
    expect(goalShownFrom(_open(['bed', 'gone']), habits), isNull);
    expect(goalShownFrom(GoalHomeRow.none, habits), isNull);
  });
}
