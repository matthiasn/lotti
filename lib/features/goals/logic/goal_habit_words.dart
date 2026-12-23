import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/habits/model/habit_form_mapping.dart';
import 'package:lotti/l10n/app_localizations.dart';

/// How often a week, in words: *Every day* or *3 times a week*.
String goalHabitCadence(AppLocalizations messages, int perWeek) => perWeek == 7
    ? messages.goalHabitEveryDay
    : messages.goalSetupTimesPerWeek(perWeek);

/// Everything about [habit] but its name, on one line: how often, the days
/// already done, whether the user has it, and what checks it off.
String goalHabitDetails(AppLocalizations messages, GoalHabitProposal habit) => [
  if (habit.perWeek > 0) goalHabitCadence(messages, habit.perWeek),
  if (habit.days.isNotEmpty) messages.goalHabitDaysDone(habit.days.length),
  if (habit.habitId != null) messages.goalHabitExisting,
  if (habit.isMedicine) messages.habitMedicineSource,
  if (HabitFormMapping.fromRule(habit.checkedBy).signals case final signals
      when signals.isNotEmpty)
    [
      messages.goalHabitChecksOff,
      signals.map((signal) => signal.title ?? signal.id).join(', '),
    ].join(' '),
  if (habit.suggested) messages.goalSetupMySuggestion,
].join(' · ');
