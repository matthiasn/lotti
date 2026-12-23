import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/evaluation/goal_evaluation.dart';
import 'package:lotti/features/goals/evaluation/goal_reading_verdict.dart';

void main() {
  GoalReadingVerdict verdict(
    int days, {
    bool satisfied = false,
    int elapsed = 7,
  }) => goalReadingVerdict(
    GoalCriterionResult(
      criterionId: 'systolic',
      actual: 133,
      target: 130,
      ratio: 0.97,
      satisfied: satisfied,
      sampleCount: days,
    ),
    elapsedDays: elapsed,
  );

  for (final (days, elapsed, satisfied, expected) in [
    // An old reading outside the window is no "on target", even though an
    // average of nothing sits under any ceiling.
    (0, 7, true, GoalReadingVerdict.none),
    (1, 7, true, GoalReadingVerdict.few),
    (3, 7, false, GoalReadingVerdict.few),
    (4, 7, true, GoalReadingVerdict.onTarget),
    (4, 7, false, GoalReadingVerdict.offTarget),
    // Two days into a calendar week, one of them is half.
    (1, 2, false, GoalReadingVerdict.offTarget),
  ]) {
    test('$days of $elapsed days read, satisfied: $satisfied → '
        '${expected.name}', () {
      expect(
        verdict(days, elapsed: elapsed, satisfied: satisfied),
        expected,
      );
    });
  }
}
