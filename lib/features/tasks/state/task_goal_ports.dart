import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:material_ui/material_ui.dart';

/// Changes which goals a task serves: offers the user's goals, seeded with
/// [currentIds], and writes only the difference. The goal link is the goals
/// feature's, so tasks only asks for it.
typedef TaskGoalEditor = Future<void> Function(
  BuildContext context, {
  required String taskId,
  required Set<String> currentIds,
});

/// The goals a task serves, sorted by title. Empty until the composition
/// root wires the goals feature, and while that feature is off; tasks does
/// not depend on it.
final FutureProviderFamily<List<GoalEntry>, String> taskGoalsProvider =
    FutureProvider.autoDispose.family<List<GoalEntry>, String>(
      (ref, taskId) async => const [],
      name: 'taskGoalsProvider',
    );

/// The editor behind the task details' Goals row. Null until the
/// composition root wires the goals feature, and while that feature is off
/// — which leaves the row out.
final Provider<TaskGoalEditor?> taskGoalEditorProvider =
    Provider<TaskGoalEditor?>(
      (ref) => null,
      name: 'taskGoalEditorProvider',
    );
