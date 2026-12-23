import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_health_data_types.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/goals/evaluation/goal_progress_evaluator.dart';
import 'package:lotti/features/goals/evaluation/goal_signal_window.dart';
import 'package:lotti/features/goals/workflow/goal_measurement_facts.dart';

void main() {
  // Sunday, the last day of the calendar week.
  final reference = DateTime(2026, 8, 16, 18);
  const systolic = GoalHealthDataTypes.bloodPressureSystolic;
  const week = GoalWindow.calendarWeek();
  const tablet = GoalCriterion.habit(
    criterionId: 'tablet',
    habitId: 'tablet',
    window: week,
    targetCount: 7,
  );
  const pressure = GoalCriterion.metric(
    criterionId: 'systolic',
    dataType: systolic,
    window: week,
    aggregation: GoalAggregation.dailySumThenAverage,
    target: 130,
    direction: GoalDirection.atMost,
  );
  const weight = GoalCriterion.metric(
    criterionId: 'weight',
    dataType: GoalHealthDataTypes.weight,
    window: week,
    aggregation: GoalAggregation.dailySumThenAverage,
    target: 90,
    direction: GoalDirection.atMost,
  );

  Map<String, Object?>? facts(
    GoalCriterion criteria, {
    bool targetDatePassed = false,
  }) => goalMeasurementFacts(
    criteria: criteria,
    evaluation: const GoalProgressEvaluator().evaluate(
      criteria,
      GoalSignalWindow(
        quantitativeDailySums: {
          systolic: {
            for (var day = 10; day <= 16; day++)
              DateTime.utc(2026, 8, day): 133,
          },
        },
      ),
      reference,
    ),
    reference: reference,
    targetDatePassed: targetDatePassed,
  );

  test('each measurement the status leaves out says its average, its target '
      'and the days it rests on; one without a reading has no average', () {
    final section = facts(
      const GoalCriterion.allOf(
        criterionId: 'root',
        criteria: [
          tablet,
          GoalCriterion.allOf(
            criterionId: 'readings',
            criteria: [pressure, weight],
          ),
        ],
      ),
    )!;

    expect(section['policy'], contains('leaves these out'));
    expect(section['readings'], [
      {
        'criterionId': 'systolic',
        'verdict': 'offTarget',
        'average': 133,
        'target': 130,
        'direction': 'atMost',
        'daysWithReadings': 7,
        'windowDaysSoFar': 7,
      },
      {
        'criterionId': 'weight',
        'verdict': 'none',
        'target': 90,
        'direction': 'atMost',
        'daysWithReadings': 0,
        'windowDaysSoFar': 7,
      },
    ]);
  });

  test('once the target date has passed the status counts them, and the '
      'policy says so', () {
    final section = facts(
      const GoalCriterion.allOf(
        criterionId: 'root',
        criteria: [tablet, pressure],
      ),
      targetDatePassed: true,
    )!;

    expect(section['policy'], contains('counts these too'));
    expect(section['policy'], isNot(contains('leaves these out')));
  });

  test('a goal without one, or judged on it, has no such section', () {
    expect(facts(tablet), isNull);
    expect(facts(pressure), isNull);
    expect(
      facts(
        const GoalCriterion.anyOf(
          criterionId: 'either',
          criteria: [tablet, pressure],
        ),
      ),
      isNull,
    );
  });
}
