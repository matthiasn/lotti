import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/goals/repository/goal_task_repository.dart';
import 'package:lotti/features/goals/state/goal_task_providers.dart';
import 'package:lotti/features/goals/ui/goal_picker_sheet.dart';
import 'package:lotti/features/tasks/state/task_goal_ports.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';

/// The goals feature's goals-of-a-task read behind `taskGoalsProvider`,
/// empty while Goals is off.
Future<List<GoalEntry>> taskGoalsFromGoals(Ref ref, String taskId) async {
  final enabled = ref.watch(configFlagProvider(enableUnifiedGoalsFlag).future);
  final goals = ref.watch(goalsOfTaskProvider(taskId).future);
  return await enabled ? goals : const [];
}

/// The goals feature's goal picker behind `taskGoalEditorProvider`, null
/// while Goals is off.
TaskGoalEditor? taskGoalEditorFromGoals(Ref ref) {
  final enabled =
      ref.watch(configFlagProvider(enableUnifiedGoalsFlag)).value ?? false;
  if (!enabled) return null;
  final repository = ref.watch(goalTaskRepositoryProvider);
  return (context, {required taskId, required currentIds}) => editGoalsOfTask(
    context: context,
    repository: repository,
    taskId: taskId,
    currentIds: currentIds,
    title: context.messages.taskGoalsPickerTitle,
    saveFailedMessage: context.messages.taskGoalsSaveFailed,
  );
}
