import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/features/goals/evaluation/goal_evaluation.dart';
import 'package:lotti/features/goals/evaluation/goal_reading_verdict.dart';
import 'package:lotti/features/goals/logic/goal_aggregate_rounding.dart';

/// How the coach says a measurement that the status leaves out.
const goalMeasurementPolicy =
    'trackStatus is about what the user does and leaves these out. Say '
    'them on their own: the average, the target and the days it rests '
    'on. offTarget while onTrack is not a failure of the user, and few '
    'or none only asks for more readings. Never explain a reading by one '
    'habit or by medicine.';

/// The `measurements` FACTS section: what the readings of a goal say that its
/// status leaves out (ADR 0208), or null for a goal without any.
///
/// The rule for saying them travels with them, so that a goal without
/// measurements pays nothing for it.
Map<String, Object?>? goalMeasurementFacts({
  required GoalCriterion criteria,
  required GoalEvaluation evaluation,
  required DateTime reference,
}) {
  final judged = _metrics(goalActionPart(criteria)).toSet();
  final apart = [
    for (final metric in _metrics(criteria))
      if (!judged.contains(metric)) metric,
  ];
  if (apart.isEmpty) return null;
  return {
    'policy': goalMeasurementPolicy,
    'readings': [
      for (final metric in apart)
        if (evaluation.results[metric.criterionId] case final result?)
          _reading(metric, result, metric.window.elapsedDays(reference)),
    ],
  };
}

Map<String, Object?> _reading(
  GoalCriterionMetric metric,
  GoalCriterionResult result,
  int elapsedDays,
) {
  final verdict = goalReadingVerdict(result, elapsedDays: elapsedDays);
  return {
    'criterionId': metric.criterionId,
    'verdict': verdict.name,
    if (verdict != GoalReadingVerdict.none)
      'average': roundGoalAggregate(result.actual, against: result.target),
    'target': result.target,
    'direction': metric.direction.name,
    'daysWithReadings': result.sampleCount,
    'windowDaysSoFar': elapsedDays,
  };
}

Iterable<GoalCriterionMetric> _metrics(GoalCriterion criterion) =>
    switch (criterion) {
      final GoalCriterionMetric metric => [metric],
      GoalCriterionAllOf(:final criteria) ||
      GoalCriterionAnyOf(:final criteria) ||
      GoalCriterionAtLeastCount(:final criteria) => criteria.expand(_metrics),
      _ => const [],
    };
