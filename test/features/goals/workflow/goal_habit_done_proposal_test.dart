import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/goals/workflow/goal_habit_done_proposal.dart';

const _walk = GoalCriterion.habit(
  criterionId: 'walk',
  habitId: 'habit-walk',
  window: GoalWindow.rollingDays(count: 7),
  targetCount: 5,
  title: 'Evening walk',
);

const _stretch = GoalCriterion.habit(
  criterionId: 'stretch',
  habitId: 'habit-stretch',
  window: GoalWindow.rollingDays(count: 7),
  targetCount: 3,
);

LedgerEntry _asked(
  ChangeItemStatus status, {
  String toolName = goalHabitDoneToolName,
  String habitId = 'habit-walk',
  String day = '2027-03-03',
}) => LedgerEntry(
  changeSetId: 'set-${status.name}-$day',
  itemIndex: 0,
  toolName: toolName,
  args: {'habitId': habitId, 'day': day, 'title': 'Evening walk'},
  humanSummary: 'Mark done',
  fingerprint: '$toolName-$habitId-$day',
  status: status,
  createdAt: DateTime(2027, 3, 4),
);

GoalHabitDays _days({
  GoalCriterion criteria = const GoalCriterion.allOf(
    criterionId: 'root',
    criteria: [_walk, _stretch],
  ),
  Map<String, Map<DateTime, HabitCompletionType>> outcomes = const {},
  Map<String, Set<DateTime>> closed = const {},
  Map<String, String> names = const {'habit-stretch': 'Stretching'},
  Iterable<LedgerEntry> proposals = const [],
}) => goalHabitDays(
  criteria: criteria,
  recorded: {
    for (final habitId in {...outcomes.keys, ...closed.keys})
      habitId: (
        outcomes: outcomes[habitId] ?? const {},
        closed: closed[habitId] ?? const {},
        isMedicine: false,
      ),
  },
  names: names,
  proposals: proposals,
  now: DateTime(2027, 3, 4, 21),
);

void main() {
  group('goalHabitCriteria', () {
    test('finds every habit leaf, however deep', () {
      const criteria = GoalCriterion.allOf(
        criterionId: 'root',
        criteria: [
          _walk,
          GoalCriterion.anyOf(criterionId: 'either', criteria: [_stretch]),
        ],
      );

      expect(goalHabitCriteria(criteria).keys, ['walk', 'stretch']);
      expect(goalHabitCriteria(criteria)['stretch'], _stretch);
    });

    test('finds none in a goal without a habit', () {
      expect(
        goalHabitCriteria(
          const GoalCriterion.allOf(criterionId: 'root', criteria: []),
        ),
        isEmpty,
      );
    });
  });

  group('goalHabitDays', () {
    test('lists today and the three days before, newest first, as open', () {
      final facts = _days().toFacts();

      expect(facts.keys, ['walk', 'stretch']);
      expect(facts['walk'], {
        'title': 'Evening walk',
        'days': {
          '2027-03-04': 'open',
          '2027-03-03': 'open',
          '2027-03-02': 'open',
          '2027-03-01': 'open',
        },
      });
    });

    test('a medicine carries how to speak of it; a habit does not', () {
      final facts = goalHabitDays(
        criteria: const GoalCriterion.allOf(
          criterionId: 'root',
          criteria: [_walk, _stretch],
        ),
        recorded: {
          'habit-walk': (
            outcomes: const {},
            closed: const {},
            isMedicine: true,
          ),
        },
        names: const {},
        proposals: const [],
        now: DateTime(2027, 3, 4, 21),
      ).toFacts();

      expect(
        (facts['walk']! as Map<String, Object?>)['medicine'],
        contains('their doctor'),
      );
      expect(
        facts['stretch']! as Map<String, Object?>,
        isNot(contains('medicine')),
      );
    });

    test('names a habit by its own title, then its habit, then its id', () {
      expect(_days().byCriterionId['walk']!.title, 'Evening walk');
      expect(_days().byCriterionId['stretch']!.title, 'Stretching');
      expect(_days(names: const {}).byCriterionId['stretch']!.title, 'stretch');
    });

    test('reads each recorded outcome on its own day', () {
      final days = _days(
        outcomes: {
          'habit-walk': {
            DateTime.utc(2027, 3, 4): HabitCompletionType.success,
            DateTime.utc(2027, 3, 3): HabitCompletionType.skip,
            DateTime.utc(2027, 3, 2): HabitCompletionType.fail,
            DateTime.utc(2027, 3): HabitCompletionType.open,
          },
        },
      );

      expect(days.byCriterionId['walk']!.days, {
        '2027-03-04': 'done',
        '2027-03-03': 'skipped',
        '2027-03-02': 'missed',
        '2027-03-01': 'open',
      });
      // Another habit's outcomes are not this one's.
      expect(
        days.byCriterionId['stretch']!.days.values,
        everyElement('open'),
      );
    });

    test('a day the habit takes no completion for is closed, whatever was '
        'asked about it; a day with an outcome still says so', () {
      final days = _days(
        outcomes: {
          'habit-walk': {DateTime.utc(2027, 3): HabitCompletionType.success},
        },
        closed: {
          'habit-walk': {
            DateTime.utc(2027, 3),
            DateTime.utc(2027, 3, 2),
            DateTime.utc(2027, 3, 3),
          },
        },
        proposals: [_asked(ChangeItemStatus.rejected)],
      );

      expect(days.byCriterionId['walk']!.days, {
        '2027-03-04': 'open',
        '2027-03-03': 'closed',
        '2027-03-02': 'closed',
        '2027-03-01': 'done',
      });
      // Not open, so nothing can be proposed for it.
      final (:proposal, :error) = days.parse({
        'criterionId': 'walk',
        'day': '2027-03-02',
      });
      expect(proposal, isNull);
      expect(error, contains('2027-03-02 is "closed" for walk, not open'));
    });

    test('marks a day that waits for the user, and one they declined', () {
      final days = _days(
        proposals: [
          _asked(ChangeItemStatus.pending),
          _asked(ChangeItemStatus.rejected, day: '2027-03-02'),
          // Accepted and then cleared by hand: open again, nothing stands
          // in the way of asking.
          _asked(ChangeItemStatus.confirmed, day: '2027-03-01'),
          // Another tool's proposal with the same arguments is not about a
          // habit day.
          _asked(
            ChangeItemStatus.pending,
            toolName: 'propose_goal_next_step',
            day: '2027-03-04',
          ),
        ],
      );

      expect(days.byCriterionId['walk']!.days, {
        '2027-03-04': 'open',
        '2027-03-03': 'proposed',
        '2027-03-02': 'declined',
        '2027-03-01': 'open',
      });
      expect(
        days.byCriterionId['stretch']!.days.values,
        everyElement('open'),
      );
    });

    test('shows what was recorded over a proposal that was asked', () {
      final days = _days(
        outcomes: {
          'habit-walk': {DateTime.utc(2027, 3, 3): HabitCompletionType.success},
        },
        proposals: [_asked(ChangeItemStatus.pending)],
      );

      expect(days.byCriterionId['walk']!.days['2027-03-03'], 'done');
    });
  });

  group('GoalHabitDays.parse', () {
    test('accepts an open day of a listed habit', () {
      final result = _days().parse({
        'criterionId': 'walk',
        'day': '2027-03-03',
      });

      expect(result.error, isNull);
      expect(result.proposal, (
        criterionId: 'walk',
        habitId: 'habit-walk',
        title: 'Evening walk',
        day: DateTime(2027, 3, 3),
      ));
    });

    test('refuses a habit the goal does not have, and says which it has', () {
      for (final args in <Map<String, dynamic>>[
        {'criterionId': 'run', 'day': '2027-03-03'},
        {'day': '2027-03-03'},
        {'criterionId': 7, 'day': '2027-03-03'},
      ]) {
        final result = _days().parse(args);

        expect(result.proposal, isNull, reason: '$args');
        expect(result.error, contains('walk, stretch'));
        expect(result.error, contains('tell the user so'));
      }
    });

    test('refuses a day it was not shown', () {
      for (final day in <Object?>[
        '2027-02-28',
        '2027-03-05',
        'yesterday',
        null,
      ]) {
        final result = _days().parse({'criterionId': 'walk', 'day': day});

        expect(result.proposal, isNull, reason: '$day');
        expect(
          result.error,
          contains('2027-03-04, 2027-03-03, 2027-03-02, 2027-03-01'),
        );
      }
    });

    test('refuses a day that is not open, naming what it holds', () {
      final days = _days(
        outcomes: {
          'habit-walk': {DateTime.utc(2027, 3, 4): HabitCompletionType.success},
        },
        proposals: [
          _asked(ChangeItemStatus.pending),
          _asked(ChangeItemStatus.rejected, day: '2027-03-02'),
        ],
      );

      for (final (day, status) in [
        ('2027-03-04', 'done'),
        ('2027-03-03', 'proposed'),
        ('2027-03-02', 'declined'),
      ]) {
        final result = days.parse({'criterionId': 'walk', 'day': day});

        expect(result.proposal, isNull, reason: day);
        expect(result.error, contains('$day is "$status"'));
      }
    });
  });

  test('goalHabitDoneArgs names the habit by its own id and the day', () {
    expect(
      goalHabitDoneArgs((
        criterionId: 'walk',
        habitId: 'habit-walk',
        title: 'Evening walk',
        day: DateTime(2027, 3, 3),
      )),
      {'habitId': 'habit-walk', 'day': '2027-03-03', 'title': 'Evening walk'},
    );
  });
}
