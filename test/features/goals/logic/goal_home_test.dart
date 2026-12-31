import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';

import '../helpers/goal_habit_fixtures.dart';
import '../helpers/goal_home_fixtures.dart';
import '../helpers/goal_task_fixtures.dart';

void main() {
  // A Thursday: four days of the calendar week have begun, four remain
  // counting today.
  final today = DateTime.utc(2027, 1, 7);
  DateTime daysAgo(int count) => today.subtract(Duration(days: count));

  GoalHabitProgressView habit({
    String id = 'run',
    GoalWindow window = const GoalWindow.calendarWeek(),
    int target = 3,
    Map<int, num> doneDaysAgo = const {},
    HabitCompletionType? todayOutcome,
    int span = 7,
  }) => GoalHabitProgressView(
    habitId: id,
    name: 'Easy run',
    targetCount: target,
    window: window,
    successfulWeeks: null,
    days: [
      for (var offset = span - 1; offset >= 0; offset--)
        GoalProgressDay(
          day: daysAgo(offset),
          value: doneDaysAgo[offset] ?? 0,
          habitCompletionType: offset == 0 ? todayOutcome : null,
        ),
    ],
  );

  GoalHomeRow rowOf(
    GoalHabitProgressView view, {
    bool behind = false,
    bool met = false,
    Set<String> recordable = const {'run'},
  }) => goalHomeRow(
    progress: GoalProgressView(today: today, habits: [view]),
    today: today,
    recordable: recordable,
    behind: behind,
    met: met,
  );

  group('a weekly habit', () {
    test('with more days left than runs to do waits under any day', () {
      // One of three done, four days left for the other two.
      final row = rowOf(habit(doneDaysAgo: {2: 1}));

      expect(row.group, GoalHomeGroup.anyDay);
      expect(row.count, (
        done: 1,
        target: 3,
        window: const GoalWindow.calendarWeek(),
      ));
      expect(row.openHabits.single.habitId, 'run');
      expect(row.needsYou, isFalse);
      expect(row.catchUp, isFalse);
    });

    test('moves under Today once the days left equal what is left', () {
      // Nothing done, and a target of four with four days left.
      final row = rowOf(habit(target: 4));

      expect(row.group, GoalHomeGroup.today);
      expect(row.needsYou, isTrue);
      expect(row.catchUp, isFalse);
    });

    test('that is behind is offered today as a catch-up', () {
      final row = rowOf(habit(doneDaysAgo: {2: 1}), behind: true);

      expect(row.group, GoalHomeGroup.today);
      expect(row.catchUp, isTrue);
      expect(row.needsYou, isTrue);
    });

    test('with its week done has nothing open', () {
      final row = rowOf(habit(doneDaysAgo: {1: 1, 2: 1, 3: 1}));

      expect(row.group, GoalHomeGroup.notToday);
      expect(row.openHabits, isEmpty);
      expect(row.doneToday, isNull);
      expect(row.count?.done, 3);
    });

    test('marked done from Today keeps its place there without counting', () {
      // Three of four with today's: this morning four were owed in four days.
      final row = rowOf(
        habit(
          target: 4,
          doneDaysAgo: {0: 1},
          todayOutcome: HabitCompletionType.success,
        ),
      );

      expect(row.group, GoalHomeGroup.today);
      expect(row.doneToday?.habitId, 'run');
      expect(row.openHabits, isEmpty);
      expect(row.needsYou, isFalse);
    });

    test('marked done from any day stays under any day', () {
      // The third of three, done with days to spare.
      final row = rowOf(habit(doneDaysAgo: {0: 1, 1: 1, 2: 1}));

      expect(row.group, GoalHomeGroup.anyDay);
      expect(row.doneToday?.habitId, 'run');
      expect(row.count?.done, 3);
    });

    test('done today offers no Undo the recording path would refuse', () {
      final row = rowOf(habit(doneDaysAgo: {0: 1}), recordable: const {});

      expect(row.doneToday, isNull);
      expect(row.group, GoalHomeGroup.notToday);
    });

    test('skipped today is settled and no longer offered', () {
      final row = rowOf(habit(todayOutcome: HabitCompletionType.skip));

      expect(row.group, GoalHomeGroup.notToday);
      expect(row.openHabits, isEmpty);
    });

    test('whose day was cleared again is open again', () {
      final row = rowOf(
        habit(target: 4, todayOutcome: HabitCompletionType.open),
      );

      expect(row.group, GoalHomeGroup.today);
      expect(row.openHabits, hasLength(1));
    });
  });

  group('a daily habit', () {
    const daily = GoalWindow.day();

    test('is due today and counted over its calendar week', () {
      // Monday and Tuesday done; last Sunday is outside this week.
      final row = rowOf(
        habit(window: daily, target: 1, doneDaysAgo: {2: 1, 3: 1, 4: 1}),
      );

      expect(row.group, GoalHomeGroup.today);
      expect(row.catchUp, isFalse);
      expect(row.count, (
        done: 2,
        target: 7,
        window: const GoalWindow.calendarWeek(),
      ));
    });

    test('done today is marked done and fills a slot', () {
      final row = rowOf(
        habit(window: daily, target: 1, doneDaysAgo: {0: 1, 2: 1}),
      );

      expect(row.group, GoalHomeGroup.today);
      expect(row.doneToday, isNotNull);
      expect(row.count?.done, 2);
    });

    test('with several a day counts only the days that reached the target', () {
      final row = rowOf(
        habit(window: daily, target: 2, doneDaysAgo: {1: 2, 2: 1}),
      );

      expect(row.count?.done, 1);
    });
  });

  test('a rolling habit waits under any day until the goal is behind', () {
    const rolling = GoalWindow.rollingDays(count: 7);

    expect(rowOf(habit(window: rolling)).group, GoalHomeGroup.anyDay);
    final behind = rowOf(habit(window: rolling), behind: true);
    expect(behind.group, GoalHomeGroup.today);
    expect(behind.catchUp, isTrue);
  });

  group('a rolling habit that counts every day', () {
    const rolling = GoalWindow.rollingDays(count: 7);

    test('is due today, however good the week was', () {
      final row = rowOf(
        habit(
          window: rolling,
          target: 7,
          doneDaysAgo: {1: 1, 2: 1, 3: 1, 4: 1, 5: 1, 6: 1},
        ),
      );

      expect(row.group, GoalHomeGroup.today);
      expect(row.needsYou, isTrue);
      expect(row.catchUp, isFalse);
    });

    test('stays under Today once done, and no longer asks', () {
      final row = rowOf(
        habit(
          window: rolling,
          target: 7,
          doneDaysAgo: {0: 1, 1: 1, 2: 1, 3: 1, 4: 1, 5: 1, 6: 1},
        ),
      );

      expect(row.group, GoalHomeGroup.today);
      expect(row.needsYou, isFalse);
      expect(row.doneToday?.habitId, 'run');
    });
  });

  test('a monthly habit presses only when the month runs out', () {
    const month = GoalWindow.calendarMonth();
    // 7 January: twenty-five days left.
    expect(
      rowOf(habit(window: month, target: 20)).group,
      GoalHomeGroup.anyDay,
    );
    expect(
      rowOf(habit(window: month, target: 25)).group,
      GoalHomeGroup.today,
    );
  });

  group('nothing is offered', () {
    test('for a habit the recording path would refuse', () {
      final row = rowOf(habit(target: 4), recordable: const {});

      expect(row.group, GoalHomeGroup.notToday);
      expect(row.openHabits, isEmpty);
    });

    test('for a goal the evaluator already counts as met', () {
      final row = rowOf(habit(target: 4), met: true);

      expect(row.group, GoalHomeGroup.notToday);
    });

    test('from a view computed for another day', () {
      final row = goalHomeRow(
        progress: GoalProgressView(
          today: daysAgo(1),
          habits: [habit(target: 4)],
        ),
        today: today,
        recordable: const {'run'},
      );

      expect(row.group, GoalHomeGroup.notToday);
      expect(row.openHabits, isEmpty);
    });

    test('before the progress has been read', () {
      final row = goalHomeRow(
        progress: null,
        today: today,
        recordable: const {'run'},
      );

      expect(row.group, GoalHomeGroup.notToday);
      expect(row.count, isNull);
    });
  });

  group('a goal with several habits', () {
    GoalHomeRow two(GoalHabitProgressView a, GoalHabitProgressView b) =>
        goalHomeRow(
          progress: GoalProgressView(today: today, habits: [a, b]),
          today: today,
          recordable: const {'run', 'stretch'},
        );

    test('has no single count, and lists every habit still open', () {
      final row = two(
        habit(target: 4),
        habit(id: 'stretch', doneDaysAgo: {2: 1}),
      );

      expect(row.count, isNull);
      expect(row.group, GoalHomeGroup.today);
      expect(row.openHabits.map((h) => h.habitId), ['run', 'stretch']);
      expect(row.catchUp, isFalse);
    });

    test('is not marked done while another habit is still open', () {
      final row = two(
        habit(doneDaysAgo: {0: 1}),
        habit(id: 'stretch', doneDaysAgo: {2: 1}),
      );

      expect(row.doneToday, isNull);
      expect(row.group, GoalHomeGroup.anyDay);
      expect(row.openHabits.single.habitId, 'stretch');
    });
  });

  test('while private entries are hidden a row names only public habits and '
      'steps', () {
    GoalHomeRow row({required bool private}) {
      final step = goalTestTask('goggles');
      return goalTestOpenRow(
        'swim',
        today: DateTime.utc(2026, 6, 8),
        nextStep: step.copyWith(meta: step.meta.copyWith(private: private)),
        nextStepDue: true,
      );
    }

    final public = goalTestHabit('swim', 'Swim');
    final all = row(private: false).withoutPrivate([public]);
    expect(all.openHabits.single.habitId, 'swim');
    expect(all.nextStep?.meta.id, 'goggles');
    expect(all.nextStepDue, isTrue);

    for (final habits in [
      [goalTestHabit('swim', 'Swim', private: true)],
      // Read again already, so the private habit is gone.
      <HabitDefinition>[],
    ]) {
      final hidden = row(private: true).withoutPrivate(habits);
      expect(hidden.openHabits, isEmpty);
      expect(hidden.nextStep, isNull);
      expect(hidden.nextStepDue, isFalse);
      expect(hidden.count, all.count);
    }

    final done = GoalHomeRow(
      group: GoalHomeGroup.today,
      doneToday: all.openHabits.single,
    );
    expect(done.withoutPrivate([public]).doneToday?.habitId, 'swim');
    expect(done.withoutPrivate(const []).doneToday, isNull);
  });

  group('the next step', () {
    GoalHomeRow withStep(DateTime? due) => goalHomeRow(
      progress: GoalProgressView(today: today),
      today: today,
      recordable: const {},
      nextStep: goalTestTask('shoes', due: due),
    );

    test('due today or overdue puts the goal under Today', () {
      for (final due in [DateTime(2027, 1, 7, 18), DateTime(2027, 1, 5)]) {
        final row = withStep(due);
        expect(row.group, GoalHomeGroup.today, reason: '$due');
        expect(row.nextStepDue, isTrue);
        expect(row.needsYou, isTrue);
      }
    });

    test('due later, or without a day, is shown but does not press', () {
      for (final due in [DateTime(2027, 1, 8), null]) {
        final row = withStep(due);
        expect(row.group, GoalHomeGroup.notToday, reason: '$due');
        expect(row.nextStep?.meta.id, 'shoes');
        expect(row.nextStepDue, isFalse);
        expect(row.needsYou, isFalse);
      }
    });
  });

  group('a goal with several habits', () {
    final daily = habit(
      id: 'read',
      window: const GoalWindow.day(),
      target: 1,
      doneDaysAgo: {0: 1},
    );

    GoalHomeRow rowOfAll(
      List<GoalHabitProgressView> habits, {
      bool met = false,
    }) => goalHomeRow(
      progress: GoalProgressView(today: today, habits: habits),
      today: today,
      recordable: const {'run', 'read'},
      met: met,
    );

    test('reached by a habit that could have waited stays under Today, '
        'where its daily habit had put it, and offers that one no more', () {
      final row = rowOfAll([
        habit(id: 'read', window: const GoalWindow.day(), target: 1),
        // Today's run is the third of three.
        habit(doneDaysAgo: {0: 1, 1: 1, 2: 1}),
      ], met: true);

      expect(row.group, GoalHomeGroup.today);
      expect(row.openHabits, isEmpty);
      expect(row.doneToday?.habitId, 'run');
      expect(row.needsYou, isFalse);
    });

    test('already reached before today stays out of Today when an entry '
        'that completes nothing is added', () {
      final row = rowOfAll([
        habit(id: 'read', window: const GoalWindow.day(), target: 1),
        // One of three, today: two still owed with four days left.
        habit(doneDaysAgo: {0: 1}),
      ], met: true);

      expect(row.group, GoalHomeGroup.anyDay);
      expect(row.openHabits, isEmpty);
    });

    test('stays under Today once its daily habit is done, with what can '
        'wait still open and no longer counted as waiting', () {
      // The weekly run has one of three done and four days for the rest.
      final row = rowOfAll([
        daily,
        habit(doneDaysAgo: {2: 1}),
      ]);

      expect(row.group, GoalHomeGroup.today);
      expect(row.openHabits.single.habitId, 'run');
      expect(row.openCanWait, isTrue);
      expect(row.needsYou, isFalse);
      expect(row.doneToday, isNull);
    });

    test('with two habits done today stays under Today whichever is listed '
        'first, and offers no Undo that could take back the other one', () {
      final weekly = habit(doneDaysAgo: {0: 1});

      for (final habits in [
        [weekly, daily],
        [daily, weekly],
      ]) {
        final row = rowOfAll(habits);
        expect(row.group, GoalHomeGroup.today);
        expect(row.openHabits, isEmpty);
        expect(row.doneToday, isNull);
      }
    });
  });
}
