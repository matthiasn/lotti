import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';

void main() {
  // A Wednesday.
  final today = DateTime(2026, 12, 23, 14, 30);

  List<String> days(Map<String, dynamic> json, {String? said}) => [
    for (final day in parseGoalHabit(
      {'title': 'Publish a PR', ...json},
      today: today,
      said: said,
    )!.days)
      goalDayKey(day),
  ];

  group('parseGoalHabit', () {
    test('reads a daily commitment in the words of the user as theirs', () {
      final habit = parseGoalHabit(
        const {
          'title': 'Publish a PR',
          'timesPerWeek': 7,
          'countQuote': 'at least 1 PR a day',
          'searchWords': ['PR', ' pull request ', 3],
        },
        today: today,
        said: 'I want at least 1 PR a day, and track the releases',
      )!;

      expect(habit.perWeek, 7);
      expect(habit.suggested, isFalse);
      expect(habit.searchWords, ['PR', 'pull request']);
      expect(habit.days, isEmpty);
    });

    test('a count that is not in what they said is a suggestion', () {
      bool suggested(int count, String quote) => parseGoalHabit(
        {
          'title': 'Diving lesson',
          'timesPerWeek': count,
          'countQuote': quote,
        },
        today: today,
        said: 'A diving lesson 3 times a week',
      )!.suggested;

      expect(suggested(3, '3 times a week'), isFalse);
      expect(suggested(5, '3 times a week'), isTrue);
      expect(suggested(3, 'three lessons'), isTrue);
      expect(suggested(3, ''), isTrue);
    });

    test(
      'a habit without a name is none, and a count out of range is open',
      () {
        expect(parseGoalHabit(const {'title': ' '}, today: today), isNull);
        expect(
          parseGoalHabit(
            const {'title': 'Run', 'timesPerWeek': 30},
            today: today,
          )!.perWeek,
          0,
        );
      },
    );

    test('a stretch becomes each of its days, single days beside it', () {
      expect(
        days(const {
          'doneFrom': '2026-12-20',
          'doneTo': '2026-12-22',
          'doneDays': ['2026-12-12', '2026-12-21', 'last week'],
        }),
        ['2026-12-12', '2026-12-20', '2026-12-21', '2026-12-22'],
      );
    });

    test('no day is ahead of today or further back than the limit', () {
      final kept = days(const {
        'doneFrom': '2020-01-01',
        'doneTo': '2027-06-01',
        'doneDays': ['2026-12-24', '2019-05-05'],
      });

      expect(kept, hasLength(goalHabitBackfillDays));
      expect(kept.last, '2026-12-23');
      expect(kept.first, '2026-09-25');
    });

    test('a stretch over a clock change keeps every day once', () {
      expect(
        days(const {'doneFrom': '2026-10-24', 'doneTo': '2026-10-27'}),
        ['2026-10-24', '2026-10-25', '2026-10-26', '2026-10-27'],
      );
    });

    test('days the user did not speak of are dropped, not offered', () {
      const json = {
        'doneFrom': '2026-12-20',
        'doneTo': '2026-12-22',
        'doneQuote': 'since Sunday',
      };

      expect(days(json, said: 'A PR every day since Sunday.'), hasLength(3));
      expect(days(json, said: 'A PR every day from now on.'), isEmpty);
    });
  });

  test('the arguments of a change item give the same proposal back', () {
    final proposal = GoalHabitProposal(
      title: 'Evening tablet',
      perWeek: 7,
      habitId: 'habit-1',
      isMedicine: true,
      days: [DateTime(2026, 12, 21), DateTime(2026, 12, 22)],
      daysSaid: 'yesterday and the day before',
      searchWords: const ['tablet'],
      checkedBy: const AutoCompleteRule.health(dataType: 'X', minimum: 2),
    );

    final read = GoalHabitProposal.fromArgs(proposal.toArgs())!;

    expect(read.toArgs(), proposal.toArgs());
    expect(read.days, proposal.days);
    expect(read.checkedBy, proposal.checkedBy);
    expect(read.isMedicine, isTrue);
  });

  test('arguments without a name, or with a rule from a newer app', () {
    expect(GoalHabitProposal.fromArgs(const {'perWeek': 3}), isNull);
    expect(
      GoalHabitProposal.fromArgs(const {
        'title': 'Run',
        'checkedBy': {'runtimeType': 'telepathy'},
      })!.checkedBy,
      isNull,
    );
  });

  test('sameHabit goes by the linked habit, then by the name', () {
    const run = GoalHabitProposal(title: 'Morning run', habitId: 'run');

    expect(
      run.sameHabit(const GoalHabitProposal(title: 'run morning')),
      isTrue,
    );
    expect(
      run.sameHabit(const GoalHabitProposal(title: 'Jog', habitId: 'run')),
      isTrue,
    );
    expect(run.sameHabit(const GoalHabitProposal(title: 'Swim')), isFalse);
  });
}
