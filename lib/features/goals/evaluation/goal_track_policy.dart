import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/features/goals/evaluation/goal_evaluation.dart';

/// Deterministic derivation of [GoalTrackStatus] from evaluator output.
///
/// The classification is policy, not model judgment (ADR 0054): every device
/// derives the same status from the same registers, and the goal agent's
/// report merely restates it. Ordering of the rules is load-bearing and
/// documented on [derive].
class GoalTrackPolicy {
  const new({
    this.offTrackThreshold = 0.8,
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
  /// 2. Target date passed → [GoalTrackStatus.achieved] if satisfied, else
  ///    [GoalTrackStatus.offTrack] — the period is over, grace is meaningless.
  /// 3. Satisfied (or attainment at 100%) → [GoalTrackStatus.onTrack].
  /// 4. A supported health trajectory projected to reach its target within
  ///    the bounded horizon → [GoalTrackStatus.onTrack].
  /// 5. Nothing missed that the period cannot still make up
  ///    ([GoalEvaluation.pacedAttainment] at 100%) →
  ///    [GoalTrackStatus.onTrack], or [GoalTrackStatus.atRisk] once a quota
  ///    needs every day it has left.
  /// 6. [justStarted] → [GoalTrackStatus.insufficientData]: the days being
  ///    judged lie before the goal.
  /// 7. A calendar quota that can no longer be completed →
  ///    [GoalTrackStatus.offTrack] regardless of attainment so far.
  /// 8. Behind overall but the trailing [shortTermDays] days are at or above
  ///    pace → [GoalTrackStatus.recovering] (retires "you're behind" nudges).
  /// 9. Paced attainment at or above [offTrackThreshold] →
  ///    [GoalTrackStatus.atRisk].
  /// 10. Below threshold: [GoalTrackStatus.offTrack] once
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
    if (evaluation.dataCoverage < minDataCoverage) {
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
    if (evaluation.pacedAttainment >= 1) {
      return evaluation.lastChance
          ? GoalTrackStatus.atRisk
          : GoalTrackStatus.onTrack;
    }
    if (justStarted) return GoalTrackStatus.insufficientData;
    if (evaluation.paceFeasible == false) {
      return GoalTrackStatus.offTrack;
    }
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
