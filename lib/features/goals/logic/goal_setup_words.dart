import 'package:intl/intl.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/l10n/app_localizations.dart';

/// [measurement] in words, its numbers in the messages' language: as written,
/// or as they are said aloud when [spoken].
String goalSetupMeasurementText(
  AppLocalizations messages,
  GoalSetupMeasurement measurement, {
  bool spoken = false,
}) {
  final numbers = NumberFormat.decimalPattern(messages.localeName);
  final measure = switch (measurement.measure) {
    GoalSetupMeasure.bloodPressure => messages.goalSetupWatchBloodPressure,
    GoalSetupMeasure.weight => messages.goalFormHealthWeight,
    GoalSetupMeasure.steps => messages.goalChartStepsPerDay,
  };
  final value = measurement.target;
  if (value == null) return messages.goalSetupNoTarget(measure);
  final upper = numbers.format(value);
  final lower = measurement.lowerTarget;
  final target = switch (measurement.measure) {
    GoalSetupMeasure.weight => '$upper kg',
    GoalSetupMeasure.bloodPressure when lower != null =>
      spoken
          ? messages.goalSetupUpperOverLower(upper, numbers.format(lower))
          : '$upper/${numbers.format(lower)}',
    _ => upper,
  };
  return switch (measurement.direction) {
    GoalDirection.atMost => messages.goalSetupAtMost(measure, target),
    GoalDirection.atLeast => messages.goalSetupAtLeast(measure, target),
  };
}
