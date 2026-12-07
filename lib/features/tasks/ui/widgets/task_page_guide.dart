import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A guide another feature stands on one task's page: a few words about the
/// task surface itself, drawn by [builder] in the page's own column, between
/// the header and whatever the task holds.
///
/// The task page knows nothing about who is guiding or why. Onboarding is
/// the one guide today: it walks a new user through their first task on the
/// real page instead of on a surface of its own.
@immutable
class TaskPageGuide {
  const new({required this.taskId, required this.builder});

  /// The task whose page shows the guide; every other task's page is as it
  /// always is.
  final String taskId;

  /// Draws the guide. It is laid out in the page's content column, at the
  /// column's width.
  final WidgetBuilder builder;
}

/// The one guide standing on a task page, if any. It is not persisted: a
/// guide lasts until it is dismissed or the app is closed.
class TaskPageGuideController extends Notifier<TaskPageGuide?> {
  @override
  TaskPageGuide? build() => null;

  /// Stands a guide drawn by [builder] on [taskId]'s page, in place of any
  /// other.
  void show({required String taskId, required WidgetBuilder builder}) =>
      state = TaskPageGuide(taskId: taskId, builder: builder);

  /// Takes the guide off [taskId]'s page. A guide on another task is left
  /// alone, so a late dismissal never removes its successor.
  void dismiss(String taskId) {
    if (state?.taskId == taskId) state = null;
  }
}

final taskPageGuideProvider =
    NotifierProvider<TaskPageGuideController, TaskPageGuide?>(
      TaskPageGuideController.new,
      name: 'taskPageGuideProvider',
    );

/// The guide standing on [taskId]'s page, or null when there is none or it
/// is on another task.
TaskPageGuide? watchTaskPageGuide(WidgetRef ref, String taskId) => ref.watch(
  taskPageGuideProvider.select(
    (guide) => guide?.taskId == taskId ? guide : null,
  ),
);
