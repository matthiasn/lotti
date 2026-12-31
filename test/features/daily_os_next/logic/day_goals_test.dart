import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';

DayGoal _goal(
  String title, {
  DayMarkState? measured,
  DayVerdict? verdict,
}) => (
  agentId: 'goal-$title',
  title: title,
  measured: measured,
  verdict: verdict,
  progress: null,
);

void main() {
  group('dayGoalAchieved', () {
    test("without a verdict, a full or partial day did the day's part", () {
      expect(dayGoalAchieved(_goal('a', measured: DayMarkState.full)), isTrue);
      expect(
        dayGoalAchieved(_goal('a', measured: DayMarkState.partial)),
        isTrue,
      );
      for (final state in [
        DayMarkState.none,
        DayMarkState.skipped,
        DayMarkState.missed,
        null,
      ]) {
        expect(dayGoalAchieved(_goal('a', measured: state)), isFalse);
      }
    });

    test("the user's verdict outranks the measurement", () {
      expect(
        dayGoalAchieved(_goal('a', verdict: DayVerdict.met)),
        isTrue,
      );
      for (final verdict in [
        DayVerdict.improving,
        DayVerdict.mixed,
        DayVerdict.missed,
      ]) {
        expect(
          dayGoalAchieved(
            _goal('a', measured: DayMarkState.full, verdict: verdict),
          ),
          isFalse,
        );
      }
    });
  });

  group('dayMarkStateOn', () {
    const window = [DayMarkState.none, DayMarkState.partial, DayMarkState.full];

    test('counts back from today, the last cell', () {
      expect(dayMarkStateOn(window, 0), DayMarkState.full);
      expect(dayMarkStateOn(window, 1), DayMarkState.partial);
      expect(dayMarkStateOn(window, 2), DayMarkState.none);
    });

    test('is null for a day ahead or beyond the window', () {
      expect(dayMarkStateOn(window, -1), isNull);
      expect(dayMarkStateOn(window, 3), isNull);
      expect(dayMarkStateOn(const [], 0), isNull);
    });
  });

  test('groupDayGoals splits open from achieved, each by title', () {
    final grouped = groupDayGoals([
      _goal('walk', measured: DayMarkState.full),
      _goal('Read', measured: DayMarkState.none),
      _goal('Floss', verdict: DayVerdict.met),
      _goal('apnea'),
    ]);

    expect(grouped.open.map((g) => g.title), ['apnea', 'Read']);
    expect(grouped.achieved.map((g) => g.title), ['Floss', 'walk']);
  });

  group('dayGoalProgress', () {
    final today = DateTime.utc(2026, 6, 10);
    GoalHabitProgressView habit(
      GoalWindow window, {
      required int target,
      Set<int> daysAgo = const {},
    }) => GoalHabitProgressView(
      habitId: 'swim',
      successfulWeeks: null,
      name: 'Swim',
      window: window,
      targetCount: target,
      days: [
        for (var ago = 6; ago >= 0; ago--)
          GoalProgressDay(
            day: today.subtract(Duration(days: ago)),
            value: daysAgo.contains(ago) ? 1 : 0,
          ),
      ],
    );
    DayGoalProgress? of({
      List<GoalHabitProgressView> habits = const [],
      List<GoalMetricProgressView> metrics = const [],
    }) => dayGoalProgress(
      GoalProgressView(today: today, habits: habits, metrics: metrics),
    );

    test("a weekly habit counts its week and owes the week's rest", () {
      final progress = of(
        habits: [
          habit(
            const GoalWindow.calendarWeek(),
            target: 3,
            daysAgo: {1},
          ),
        ],
      )!;
      expect((progress.done, progress.target, progress.owed), (1, 3, 2));
      expect(progress.window, const GoalWindow.calendarWeek());
      expect(progress.metric, isNull);
    });

    test('a daily habit counts its days but owes only today', () {
      DayGoalProgress daily(Set<int> daysAgo) => of(
        habits: [
          habit(
            const GoalWindow.day(),
            target: 1,
            daysAgo: daysAgo,
          ),
        ],
      )!;
      expect(daily({1}).owed, 1);
      expect(daily({1}).owedWindow, const GoalWindow.day());
      expect(daily({0, 1}).owed, 0);
    });

    test('a summed target counts its window; an average one, today', () {
      final days = [
        GoalProgressDay(day: today.subtract(const Duration(days: 1)), value: 9),
        GoalProgressDay(day: today, value: 3),
      ];
      final sum = of(
        metrics: [
          GoalMetricProgressView(
            name: 'Reading',
            target: 20,
            days: days,
            aggregation: GoalAggregation.sum,
            evaluatedActual: 12,
          ),
        ],
      )!;
      expect((sum.done, sum.owed), (12, 8));

      final average = of(
        metrics: [
          GoalMetricProgressView(
            name: 'Steps',
            target: 8,
            days: days,
            evaluatedActual: 6,
          ),
        ],
      )!;
      expect((average.done, average.owed), (3, 5));
      expect(average.window, const GoalWindow.day());
    });

    test('past its target nothing is owed', () {
      final progress = of(
        metrics: [
          const GoalMetricProgressView(
            name: 'Reading',
            target: 20,
            days: [],
            aggregation: GoalAggregation.sum,
            evaluatedActual: 25,
          ),
        ],
      )!;
      expect(progress.owed, 0);
    });

    test('a limit, several parts or no part has no one progress', () {
      final swim = habit(const GoalWindow.calendarWeek(), target: 3);
      expect(of(), isNull);
      expect(of(habits: [swim, swim]), isNull);
      expect(
        of(
          metrics: [
            const GoalMetricProgressView(
              name: 'Coffee',
              target: 2,
              days: [],
              direction: GoalDirection.atMost,
            ),
          ],
        ),
        isNull,
      );
      expect(
        of(
          habits: [
            habit(const GoalWindow.calendarWeek(), target: 0),
          ],
        ),
        isNull,
      );
    });
  });
}
