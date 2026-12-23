import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/l10n/app_localizations.dart';

/// The outcomes a day can be given, in the order they are offered. A medicine
/// is taken or skipped; nobody fails at one (ADR 0208).
List<HabitCompletionType> habitOutcomes({required bool isMedicine}) => [
  HabitCompletionType.success,
  HabitCompletionType.skip,
  if (!isMedicine) HabitCompletionType.fail,
];

/// What [outcome] is called where it is recorded.
String habitOutcomeLabel(
  AppLocalizations messages,
  HabitCompletionType? outcome, {
  required bool isMedicine,
}) => switch (outcome) {
  HabitCompletionType.success =>
    isMedicine
        ? messages.habitMedicineTaken
        : messages.completeHabitSuccessButton,
  HabitCompletionType.skip =>
    isMedicine
        ? messages.habitMedicineSkipped
        : messages.completeHabitSkipButton,
  HabitCompletionType.fail => messages.completeHabitFailButton,
  HabitCompletionType.open || null => messages.goalProgressHabitDayNoEntry,
};
