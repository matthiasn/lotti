import 'package:lotti/features/goals/evaluation/goal_evaluation.dart';

/// What the readings of one measurement say over its window (ADR 0208).
enum GoalReadingVerdict {
  /// No reading in the window; an older one says nothing about it.
  none,

  /// Too few days with a reading for a fair average.
  few,
  onTarget,
  offTarget,
}

/// The share of the window's days that must carry a reading before its
/// average is held against the target: the coverage a status needs.
const _minReadingShare = 0.5;

/// Reads [result] — the measurement's own — over the [elapsedDays] its window
/// has had so far. Few readings affect this verdict and nothing else.
GoalReadingVerdict goalReadingVerdict(
  GoalCriterionResult result, {
  required int elapsedDays,
}) => result.sampleCount == 0
    ? GoalReadingVerdict.none
    : result.sampleCount < elapsedDays * _minReadingShare
    ? GoalReadingVerdict.few
    : result.satisfied
    ? GoalReadingVerdict.onTarget
    : GoalReadingVerdict.offTarget;
