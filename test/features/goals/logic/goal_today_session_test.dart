import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/logic/goal_today_session.dart';

import '../helpers/goal_home_fixtures.dart';
import '../helpers/goal_task_fixtures.dart';

void main() {
  final today = DateTime.utc(2027, 1, 7);
  final swim = goalTestIdentity('goal-swim', 'Swim to the far floe');
  final nest = goalTestIdentity('goal-nest', 'A nest that lasts');
  final rest = goalTestIdentity('goal-rest', 'Rest on Sundays');

  final open = goalTestHomeEntry(
    swim,
    goalTestOpenRow('Morning swim', today: today),
  );
  final stepDue = goalTestHomeEntry(
    nest,
    GoalHomeRow(
      group: GoalHomeGroup.today,
      nextStep: goalTestTask('task-1', due: today),
      nextStepDue: true,
    ),
  );
  final quiet = goalTestHomeEntry(rest, GoalHomeRow.none);

  test('the session asks about the goals that need the user today, in the '
      "page's order", () {
    expect(goalTodayAsks([quiet, stepDue, open]), [stepDue, open]);
    expect(goalTodayAsks([quiet]), isEmpty);
  });

  test('the stored day is the local calendar day, zero padded', () {
    expect(goalTodaySessionDayKey(DateTime(2027, 1, 7, 23, 59)), '2027-01-07');
  });

  group('goalTodaySessionOffered', () {
    final now = DateTime(2027, 1, 7, 9);

    test('offered while a goal needs the user and it was not gone through '
        'today', () {
      expect(
        goalTodaySessionOffered(
          door: GoalTodayDoor.day,
          entries: [quiet, open],
          today: now,
          goneThrough: null,
          known: true,
        ),
        isTrue,
      );
      // Yesterday's session does not settle today.
      expect(
        goalTodaySessionOffered(
          door: GoalTodayDoor.day,
          entries: [open],
          today: now,
          goneThrough: '2027-01-06',
          known: true,
        ),
        isTrue,
      );
    });

    test('gone through today, it is gone from the day page and can be opened '
        'again on Goals', () {
      bool offered(GoalTodayDoor door, List<GoalHomeEntry> entries) =>
          goalTodaySessionOffered(
            door: door,
            entries: entries,
            today: now,
            goneThrough: '2027-01-07',
            known: true,
          );
      expect(offered(GoalTodayDoor.day, [open]), isFalse);
      expect(offered(GoalTodayDoor.goals, [open]), isTrue);
      expect(offered(GoalTodayDoor.goals, const []), isFalse);
    });

    test('not offered when nothing needs the user', () {
      expect(
        goalTodaySessionOffered(
          door: GoalTodayDoor.day,
          entries: [quiet],
          today: now,
          goneThrough: null,
          known: true,
        ),
        isFalse,
      );
    });

    test('not offered before the stored day is known, so it never shows '
        'and then goes', () {
      expect(
        goalTodaySessionOffered(
          door: GoalTodayDoor.day,
          entries: [open],
          today: now,
          goneThrough: null,
          known: false,
        ),
        isFalse,
      );
    });
  });
}
