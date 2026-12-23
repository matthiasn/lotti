import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/goals/evaluation/goal_evaluation.dart';

/// How long a new goal goes without a verdict on what it has missed.
const goalFirstWeekDays = 7;

/// Whether a goal made at [createdAt] is in its first [goalFirstWeekDays]
/// days, or in those after a later [startDate]: what it is judged on still
/// reaches back before it existed.
bool goalInFirstWeek({
  required DateTime createdAt,
  required DateTime? startDate,
  required DateTime now,
}) {
  final created = GoalWindow.dayUtc(createdAt);
  final start = startDate == null ? created : GoalWindow.dayUtc(startDate);
  final first = start.isAfter(created) ? start : created;
  return GoalWindow.dayUtc(now).difference(first).inDays < goalFirstWeekDays;
}

/// Whether a goal's [targetDate] lies before the day of [now].
bool goalTargetDatePassed(DateTime? targetDate, DateTime now) =>
    targetDate != null &&
    GoalWindow.dayUtc(now).isAfter(GoalWindow.dayUtc(targetDate));

/// Deterministic derivation of [GoalTrackStatus] from evaluator output.
///
/// The classification is policy, not model judgment (ADR 0054): every device
/// derives the same status from the same registers, and the goal agent's
/// report merely restates it. Ordering of the rules is load-bearing and
/// documented on [derive].
class GoalTrackPolicy {
  const new({
    this.offTrackThreshold = goalOffTrackThreshold,
    this.minDataCoverage = 0.5,
    this.priorBadPeriodsForOffTrack = 1,
    this.shortTermDays = 3,
  });

  /// Attainment below this is a "bad" period.
  final double offTrackThreshold;

  /// Below this coverage the verdict is [GoalTrackStatus.insufficientData] —
  /// never guilt-trip over a data gap.
  final double minDataCoverage;

  /// Number of *consecutive* prior bad periods required before a bad current
  /// period escalates from [GoalTrackStatus.atRisk] (grace) to
  /// [GoalTrackStatus.offTrack].
  final int priorBadPeriodsForOffTrack;

  /// Trailing-days window callers should use when computing
  /// `GoalProgressEvaluator.shortTermAttainment` for [derive].
  final int shortTermDays;

  /// Derives the track status for one period.
  ///
  /// Rule order (first match wins):
  /// 1. Coverage below [minDataCoverage] → [GoalTrackStatus.insufficientData].
  ///    Few readings count here only once the target date has passed.
  /// 2. Target date passed → [GoalTrackStatus.achieved] if satisfied,
  ///    measurements included, else [GoalTrackStatus.offTrack] — the period is
  ///    over, grace is meaningless.
  /// 3. Satisfied (or attainment at 100%) → [GoalTrackStatus.onTrack].
  /// 4. A supported health trajectory projected to reach its target within
  ///    the bounded horizon → [GoalTrackStatus.onTrack].
  /// 5. Nothing missed that the period cannot still make up
  ///    ([GoalEvaluation.pacedAttainment] at 100%), with a day to spare →
  ///    [GoalTrackStatus.onTrack].
  /// 6. [justStarted] → [GoalTrackStatus.insufficientData]: the days being
  ///    judged lie before the goal.
  /// 7. The same without a day to spare → [GoalTrackStatus.atRisk].
  /// 8. A calendar quota that can no longer come close
  ///    ([GoalEvaluation.quotaLost]) → [GoalTrackStatus.offTrack] regardless
  ///    of attainment so far. One missed day of seven is not that.
  /// 9. Behind overall but the trailing [shortTermDays] days are at or above
  ///    pace → [GoalTrackStatus.recovering] (retires "you're behind" nudges).
  /// 10. Paced attainment at or above [offTrackThreshold] →
  ///    [GoalTrackStatus.atRisk].
  /// 11. Below threshold: [GoalTrackStatus.offTrack] once
  ///    [priorBadPeriodsForOffTrack] consecutive prior periods were also bad
  ///    ([priorAttainments] ordered most recent first), else one period of
  ///    grace as [GoalTrackStatus.atRisk].
  GoalTrackStatus derive({
    required GoalEvaluation evaluation,
    double? shortTermAttainment,
    List<double> priorAttainments = const [],
    bool targetDatePassed = false,
    bool justStarted = false,
  }) {
    final coverage = targetDatePassed
        ? evaluation.overallCoverage
        : evaluation.dataCoverage;
    if (coverage < minDataCoverage) {
      return GoalTrackStatus.insufficientData;
    }
    if (targetDatePassed) {
      return evaluation.satisfied
          ? GoalTrackStatus.achieved
          : GoalTrackStatus.offTrack;
    }
    if (evaluation.satisfied || evaluation.attainment >= 1) {
      return GoalTrackStatus.onTrack;
    }
    if (evaluation.onTrackByTrend) return GoalTrackStatus.onTrack;
    final onPace = evaluation.pacedAttainment >= 1;
    if (onPace && !evaluation.lastChance) return GoalTrackStatus.onTrack;
    if (justStarted) return GoalTrackStatus.insufficientData;
    if (onPace) return GoalTrackStatus.atRisk;
    if (evaluation.quotaLost) return GoalTrackStatus.offTrack;
    if (shortTermAttainment != null && shortTermAttainment >= 1) {
      return GoalTrackStatus.recovering;
    }
    if (evaluation.pacedAttainment >= offTrackThreshold) {
      return GoalTrackStatus.atRisk;
    }
    var priorBad = 0;
    for (final attainment in priorAttainments) {
      if (attainment >= offTrackThreshold) break;
      priorBad++;
    }
    return priorBad >= priorBadPeriodsForOffTrack
        ? GoalTrackStatus.offTrack
        : GoalTrackStatus.atRisk;
  }
}
