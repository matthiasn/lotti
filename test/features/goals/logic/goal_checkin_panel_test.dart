import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/logic/goal_checkin_panel.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';

import '../helpers/goal_check_in_fixtures.dart';

void main() {
  group('goalJournalOf', () {
    test('a single habit whose check-ins are the goal has the panel, and '
        'names the habit it marks', () {
      expect(goalJournalOf(journalSpec()), (habitId: kJournalHabitId));
    });

    test('time spent checking in has it too, with no habit to mark', () {
      expect(
        goalJournalOf(
          journalSpec(criteria: journalTime, checkInsAreSubstance: null),
        ),
        (habitId: null),
      );
    });

    test('a habit whose check-ins only comment on it does not', () {
      expect(goalJournalOf(journalSpec(checkInsAreSubstance: null)), isNull);
    });

    test('nor does a goal that measures several things', () {
      expect(
        goalJournalOf(
          journalSpec(
            criteria: const GoalCriterion.allOf(
              criterionId: 'all',
              criteria: [dailyJournalHabit, journalTime],
            ),
          ),
        ),
        isNull,
      );
    });
  });

  group('goalCheckInDays', () {
    final today = DateTime(2026, 8, 16);
    GoalCheckInDays days(
      List<JournalEntity> entries, {
      GoalJournal journal = (habitId: kJournalHabitId),
      GoalProgressView? progress,
    }) => goalCheckInDays(
      today: today,
      journal: journal,
      entries: entries,
      progress: progress,
    );

    test('is the seven days that end today, oldest first, by calendar day '
        'across a month', () {
      final week = goalCheckInDays(
        today: DateTime(2026, 3, 2),
        journal: (habitId: null),
        entries: const [],
        progress: null,
      ).week;
      expect(
        [for (final day in week) (day.day.month, day.day.day)],
        [(2, 24), (2, 25), (2, 26), (2, 27), (2, 28), (3, 1), (3, 2)],
      );
    });

    test('a recording waits on the day it is for and does not count there '
        'until it is confirmed', () {
      final waiting = days(
        [
          goalRecording(
            'a',
            DateTime(2026, 8, 16, 18),
            day: DateTime(2026, 8, 15),
            unconfirmed: true,
          ),
        ],
        journal: (habitId: null),
      ).week;
      expect(waiting[5].waiting.single.id, 'a');
      expect(waiting[5].checkIns, isEmpty);
      expect(waiting[5].counted, isFalse);
      expect(waiting[6].waiting, isEmpty);

      final confirmed = days(
        [
          goalRecording(
            'a',
            DateTime(2026, 8, 16, 18),
            day: DateTime(2026, 8, 15),
          ),
        ],
        journal: (habitId: null),
      ).week;
      expect(confirmed[5].waiting, isEmpty);
      expect(confirmed[5].checkIns.single.id, 'a');
      expect(confirmed[5].counted, isTrue);
    });

    test('a habit goal counts what its habit counts, whatever was said', () {
      final week = days([
        goalRecording('a', DateTime(2026, 8, 14, 19)),
      ], progress: journalProgress({10, 13})).week;
      expect(
        [for (final day in week) day.counted],
        [true, false, false, true, false, false, false],
      );
      expect(week[4].checkIns.single.id, 'a');
    });

    test('several on one day: what counts reads newest first, what waits is '
        'reviewed oldest first; a deleted recording is neither', () {
      final week = days([
        goalRecording('c1', DateTime(2026, 8, 16, 8)),
        goalNote('c2', DateTime(2026, 8, 16, 9), 'Counted krill.'),
        goalRecording('w2', DateTime(2026, 8, 16, 11), unconfirmed: true),
        goalRecording('w1', DateTime(2026, 8, 16, 10), unconfirmed: true),
        goalRecording(
          'gone',
          DateTime(2026, 8, 16, 7),
          unconfirmed: true,
          deletedAt: DateTime(2026, 8, 16, 12),
        ),
      ]).week;
      expect([for (final it in week.last.checkIns) it.id], ['c2', 'c1']);
      expect([for (final it in week.last.waiting) it.id], ['w1', 'w2']);
    });

    test('a recording never confirmed stays in sight after its week, with '
        'nothing else of that time', () {
      final (:week, :older) = days([
        goalRecording('old', DateTime(2026, 8, 3, 19), unconfirmed: true),
        goalRecording('said', DateTime(2026, 8, 4, 19)),
      ]);
      expect(week.expand((day) => day.waiting), isEmpty);
      expect(older.single.day, DateTime(2026, 8, 3));

      final panel = GoalCheckInPanel(
        journal: (habitId: null),
        week: week,
        older: older,
        selected: week.last,
        stage: GoalCheckInStage.record,
      );
      expect(panel.waitingElsewhere?.waiting.single.id, 'old');
    });
  });
}
