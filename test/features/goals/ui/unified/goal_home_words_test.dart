import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/unified/goal_home_words.dart';
import 'package:lotti/l10n/app_localizations_de.dart';
import 'package:lotti/l10n/app_localizations_en.dart';

import '../../helpers/goal_task_fixtures.dart';

void main() {
  final messages = AppLocalizationsEn();
  // A Thursday.
  final today = DateTime.utc(2027, 1, 7);

  setUpAll(initializeDateFormatting);

  GoalHabitProgressView habit(String name, {String id = 'run'}) =>
      GoalHabitProgressView(
        habitId: id,
        name: name,
        targetCount: 3,
        days: const [],
        successfulWeeks: null,
      );

  GoalHomeEntry entry(
    String title,
    GoalHomeRow row, {
    bool behind = false,
  }) => (agentId: title, title: title, row: row, behind: behind);

  final open = GoalHomeRow(
    group: GoalHomeGroup.today,
    count: (done: 1, target: 3, window: const GoalWindow.calendarWeek()),
    openHabits: [habit('Easy 5 km run')],
  );

  test('the count names the period it counts', () {
    String label(GoalWindow window) =>
        goalHomeCountLabel(messages, (done: 2, target: 3, window: window));

    expect(label(const GoalWindow.calendarWeek()), '2 of 3 this week');
    expect(label(const GoalWindow.calendarMonth()), '2 of 3 this month');
    expect(
      label(const GoalWindow.rollingDays(count: 10)),
      '2 of 3 in 10 days',
    );
    expect(label(const GoalWindow.day()), '2 of 3 this week');
  });

  group('the habit line', () {
    test('names what today asks for', () {
      expect(goalHomeHabitLine(messages, open), 'Today: Easy 5 km run');
    });

    test('says so when today is only offered to catch up', () {
      final row = GoalHomeRow(
        group: GoalHomeGroup.today,
        openHabits: open.openHabits,
        catchUp: true,
      );
      expect(goalHomeHabitLine(messages, row), 'Catch-up today: Easy 5 km run');
    });

    test('is the bare name under Today when what is open can wait', () {
      final row = GoalHomeRow(
        group: GoalHomeGroup.today,
        openHabits: open.openHabits,
        openCanWait: true,
      );
      expect(goalHomeHabitLine(messages, row), 'Easy 5 km run');
    });

    test('is the bare name when any day will do', () {
      final row = GoalHomeRow(
        group: GoalHomeGroup.anyDay,
        openHabits: open.openHabits,
      );
      expect(goalHomeHabitLine(messages, row), 'Easy 5 km run');
    });

    test('counts several habits instead of naming one', () {
      final row = GoalHomeRow(
        group: GoalHomeGroup.today,
        openHabits: [
          habit('Run'),
          habit('Stretch', id: 'stretch'),
        ],
      );
      expect(goalHomeHabitLine(messages, row), 'Today: 2 habits to log');
      // Under any day, or under Today beside one already done, they can
      // wait: no "Today".
      for (final waiting in [
        GoalHomeRow(group: GoalHomeGroup.anyDay, openHabits: row.openHabits),
        GoalHomeRow(
          group: GoalHomeGroup.today,
          openHabits: row.openHabits,
          openCanWait: true,
        ),
      ]) {
        expect(goalHomeHabitLine(messages, waiting), '2 habits to log');
      }
    });

    test('turns into "Marked done" once today is recorded', () {
      final row = GoalHomeRow(
        group: GoalHomeGroup.today,
        doneToday: habit('Easy 5 km run'),
      );
      expect(goalHomeHabitLine(messages, row), 'Marked done: Easy 5 km run');
    });

    test('is absent when no habit has anything to say', () {
      expect(goalHomeHabitLine(messages, GoalHomeRow.none), isNull);
    });
  });

  group('the next step line', () {
    String? line(DateTime? due, {String title = 'Buy running shoes'}) =>
        goalHomeStepLine(
          messages,
          GoalHomeRow(
            group: GoalHomeGroup.notToday,
            nextStep: goalTestTask('shoes', title: title, due: due),
          ),
          today: today,
          locale: 'en',
        );

    test('says today for a step due today', () {
      expect(
        line(DateTime(2027, 1, 7, 18)),
        'Today, next step: Buy running shoes',
      );
    });

    test('names the weekday a near step is due or was due', () {
      expect(line(DateTime(2027, 1, 9)), 'Sat: Buy running shoes');
      expect(
        line(DateTime(2027, 1, 5)),
        'Since Tuesday, next step: Buy running shoes',
      );
    });

    test('spells out a date a week or more away, where a weekday would be '
        'ambiguous', () {
      expect(line(DateTime(2027, 1, 14)), 'Jan 14: Buy running shoes');
      expect(
        line(DateTime(2026, 12, 20)),
        'Since Dec 20, next step: Buy running shoes',
      );
    });

    test('a step without a day is just the next step', () {
      expect(line(null), 'Next step: Buy running shoes');
    });

    test('a step without a title is named as one', () {
      expect(line(null, title: '  '), 'Next step: Task without a title');
    });

    test('is absent without a next step', () {
      expect(
        goalHomeStepLine(
          messages,
          GoalHomeRow.none,
          today: today,
          locale: 'en',
        ),
        isNull,
      );
    });

    test('names the weekday in the page language', () {
      expect(
        goalHomeStepLine(
          AppLocalizationsDe(),
          GoalHomeRow(
            group: GoalHomeGroup.notToday,
            nextStep: goalTestTask(
              'shoes',
              title: 'Schuhe',
              due: DateTime(2027, 1, 5),
            ),
          ),
          today: today,
          locale: 'de',
        ),
        'Seit Dienstag, nächster Schritt: Schuhe',
      );
    });
  });

  group("the coach's line", () {
    test('counts only the goals that still wait today', () {
      final entries = [
        entry('Running', open),
        entry(
          'Reading',
          GoalHomeRow(group: GoalHomeGroup.today, doneToday: habit('Read')),
        ),
        entry(
          'Pottery',
          GoalHomeRow(
            group: GoalHomeGroup.anyDay,
            openHabits: [habit('Glaze')],
          ),
        ),
      ];

      expect(goalCoachLine(messages, entries), 'One goal needs you today.');
    });

    test('adds one clause about the first waiting goal that is behind', () {
      final entries = [
        entry('Sleep', open),
        entry('Running', open, behind: true),
        entry('Reading', open, behind: true),
      ];

      expect(
        goalCoachLine(messages, entries),
        '3 goals need you today. Running is behind: 1 of 3.',
      );
    });

    test('leaves the clause out for a goal that is behind but has no single '
        'count to quote', () {
      final entries = [
        entry(
          'Health',
          GoalHomeRow(
            group: GoalHomeGroup.today,
            openHabits: [
              habit('Run'),
              habit('Stretch', id: 'stretch'),
            ],
          ),
          behind: true,
        ),
      ];

      expect(goalCoachLine(messages, entries), 'One goal needs you today.');
    });

    test('says today is done once nothing waits and something was marked', () {
      final entries = [
        entry(
          'Reading',
          GoalHomeRow(group: GoalHomeGroup.today, doneToday: habit('Read')),
        ),
      ];

      expect(goalCoachLine(messages, entries), 'That is today done.');
    });

    test('says nothing needs the user when nothing was due', () {
      expect(
        goalCoachLine(messages, [entry('Pottery', GoalHomeRow.none)]),
        'Nothing needs you today.',
      );
    });
  });

  test('read aloud, her line is followed by each waiting goal by name with '
      'what it asks for, and nothing about the rest', () {
    final entries = [
      entry('Running', open, behind: true),
      entry(
        'Reading',
        GoalHomeRow(group: GoalHomeGroup.today, doneToday: habit('Read')),
      ),
      entry(
        'Moving house',
        GoalHomeRow(
          group: GoalHomeGroup.today,
          nextStep: goalTestTask(
            'boxes',
            title: 'Order boxes',
            due: DateTime(2027, 1, 7),
          ),
          nextStepDue: true,
        ),
      ),
    ];

    expect(
      goalCoachSpokenText(messages, entries, today: today, locale: 'en'),
      '2 goals need you today. Running is behind: 1 of 3. '
      'Running. Today: Easy 5 km run. '
      'Moving house. Today, next step: Order boxes.',
    );
  });

  group('one goal, said aloud', () {
    String? spoken(GoalHomeRow row) => goalTodaySpoken(
      messages,
      entry('Running', row),
      today: today,
      locale: 'en',
    );

    test('is its name and the habit open today', () {
      expect(spoken(open), 'Running. Today: Easy 5 km run.');
    });

    test('adds a next step that is due, and leaves out one that is not', () {
      final step = goalTestTask(
        'shoes',
        title: 'Buy shoes',
        due: DateTime(2027, 1, 7),
      );
      GoalHomeRow withStep({required bool due}) => GoalHomeRow(
        group: GoalHomeGroup.today,
        count: open.count,
        openHabits: open.openHabits,
        nextStep: step,
        nextStepDue: due,
      );

      expect(
        spoken(withStep(due: true)),
        'Running. Today: Easy 5 km run. Today, next step: Buy shoes.',
      );
      expect(spoken(withStep(due: false)), 'Running. Today: Easy 5 km run.');
    });

    test('is nothing for a goal that does not wait today', () {
      expect(spoken(GoalHomeRow.none), isNull);
      expect(
        spoken(
          GoalHomeRow(group: GoalHomeGroup.today, doneToday: habit('Run')),
        ),
        isNull,
      );
    });
  });

  test('a title that already ends a sentence is not given a second stop', () {
    expect(
      goalCoachSpokenText(
        messages,
        [entry('Run more!', open)],
        today: today,
        locale: 'en',
      ),
      'One goal needs you today. Run more! Today: Easy 5 km run.',
    );
  });
}
