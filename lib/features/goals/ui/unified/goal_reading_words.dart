import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_health_data_types.dart';
import 'package:lotti/features/goals/evaluation/goal_reading_verdict.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/l10n/app_localizations.dart';

/// What a dimension is called. A body reading set up without a title of its
/// own would otherwise be shown by its raw health type.
String goalMetricName(
  AppLocalizations messages,
  GoalMetricProgressView metric,
) => metric.name != metric.sourceId
    ? metric.name
    : switch (metric.sourceId) {
        GoalHealthDataTypes.weight => messages.goalFormHealthWeight,
        GoalHealthDataTypes.bloodPressureSystolic =>
          messages.dashboardHealthSystolic,
        GoalHealthDataTypes.bloodPressureDiastolic =>
          messages.dashboardHealthDiastolic,
        _ => metric.name,
      };

/// The verdict on a measurement's average, as its card says it.
String goalReadingLabel(
  AppLocalizations messages, {
  required GoalReadingVerdict verdict,
  required GoalDirection direction,
}) => switch (verdict) {
  GoalReadingVerdict.none ||
  GoalReadingVerdict.few => messages.goalCoarseHealthNotEnoughData,
  GoalReadingVerdict.onTarget => messages.goalReadingOnTarget,
  GoalReadingVerdict.offTarget => switch (direction) {
    GoalDirection.atMost => messages.goalReadingAboveTarget,
    GoalDirection.atLeast => messages.goalReadingBelowTarget,
  },
};

/// What the goal's status leaves out: each measurement judged apart that is
/// not on target, or has too few readings to say. Null when there is none.
///
/// Said wherever the status is, so that "On track" never stands alone over a
/// blood pressure above its target (ADR 0208).
String? goalReadingHint(AppLocalizations messages, GoalProgressView? progress) {
  // The two halves of a blood pressure are one thing: the worse one speaks.
  final worst = <String, GoalMetricProgressView>{};
  for (final metric in progress?.metrics ?? const <GoalMetricProgressView>[]) {
    final verdict = metric.readingVerdict;
    if (!metric.judgedApart || verdict == null) continue;
    final name = switch (metric.sourceId) {
      GoalHealthDataTypes.bloodPressureSystolic ||
      GoalHealthDataTypes.bloodPressureDiastolic =>
        messages.dashboardHealthBloodPressure,
      _ => goalMetricName(messages, metric),
    };
    final said = worst[name]?.readingVerdict;
    if (said == null || goalReadingRank(verdict) > goalReadingRank(said)) {
      worst[name] = metric;
    }
  }
  final parts = [
    for (final MapEntry(key: name, value: metric) in worst.entries)
      ?switch (metric.readingVerdict!) {
        GoalReadingVerdict.onTarget => null,
        GoalReadingVerdict.none ||
        GoalReadingVerdict.few => messages.goalReadingFewNamed(name),
        GoalReadingVerdict.offTarget => switch (metric.direction) {
          GoalDirection.atMost => messages.goalReadingAboveTargetNamed(name),
          GoalDirection.atLeast => messages.goalReadingBelowTargetNamed(name),
        },
      },
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// How much a verdict matters beside another of the same measurement.
int goalReadingRank(GoalReadingVerdict verdict) => switch (verdict) {
  GoalReadingVerdict.onTarget => 0,
  GoalReadingVerdict.none => 1,
  GoalReadingVerdict.few => 2,
  GoalReadingVerdict.offTarget => 3,
};

/// The days it takes to be back at a goal's rate, or null when there are none
/// to name — or when a medicine is, or may be, part of the goal: nobody makes
/// up doses (ADR 0208). Until [progress] is read it may be.
String? goalRecoveryHint(
  AppLocalizations messages, {
  required int? deficit,
  required GoalProgressView? progress,
}) =>
    deficit == null ||
        deficit <= 0 ||
        (progress?.habits.any((habit) => habit.isMedicine) ?? true)
    ? null
    : messages.goalDaysToRecover(deficit);

/// The button that records [habit] for a day.
String goalCheckOffLabel(
  AppLocalizations messages,
  GoalHabitProgressView habit,
) => habit.isMedicine
    ? messages.habitMedicineTaken
    : messages.goalHabitCheckOffAction;
