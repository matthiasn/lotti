import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

enum TaskFocusTarget {
  entry,
  suggestions,

  /// The task's Pull requests section.
  pullRequests,

  /// The task's Documents section.
  documents,

  /// The checklist just added, [TaskFocusIntent.entryId], which also opens
  /// ready to type in.
  newChecklist,

  /// The empty linked task just added.
  linkedTaskDraft,
}

/// Intent to focus a specific surface within a task.
class TaskFocusIntent {
  new({
    required this.taskId,
    required String this.entryId,
    this.alignment = 0.0,
  }) : target = TaskFocusTarget.entry;

  new suggestions({
    required this.taskId,
    this.alignment = 0.1,
  }) : target = TaskFocusTarget.suggestions,
       entryId = null;

  new pullRequests({
    required this.taskId,
    this.alignment = 0.1,
  }) : target = TaskFocusTarget.pullRequests,
       entryId = null;

  new documents({
    required this.taskId,
    this.alignment = 0.1,
  }) : target = TaskFocusTarget.documents,
       entryId = null;

  new newChecklist({
    required this.taskId,
    required String checklistId,
    this.alignment = 0.5,
  }) : target = TaskFocusTarget.newChecklist,
       entryId = checklistId;

  new linkedTaskDraft({
    required this.taskId,
    this.alignment = 0.5,
  }) : target = TaskFocusTarget.linkedTaskDraft,
       entryId = null;

  /// The task ID containing the entry
  final String taskId;

  /// The task detail surface to focus.
  final TaskFocusTarget target;

  /// The entry or checklist to scroll to
  final String? entryId;

  /// The alignment of the target (0.0 = top, 0.5 = center, 1.0 = bottom)
  final double alignment;

  @override
  String toString() {
    return switch (target) {
      TaskFocusTarget.entry =>
        'TaskFocusIntent(taskId: $taskId, entryId: $entryId, alignment: $alignment)',
      TaskFocusTarget.suggestions =>
        'TaskFocusIntent.suggestions(taskId: $taskId, alignment: $alignment)',
      TaskFocusTarget.pullRequests =>
        'TaskFocusIntent.pullRequests(taskId: $taskId, alignment: $alignment)',
      TaskFocusTarget.documents =>
        'TaskFocusIntent.documents(taskId: $taskId, alignment: $alignment)',
      TaskFocusTarget.newChecklist =>
        'TaskFocusIntent.newChecklist(taskId: $taskId, checklistId: $entryId, alignment: $alignment)',
      TaskFocusTarget.linkedTaskDraft =>
        'TaskFocusIntent.linkedTaskDraft(taskId: $taskId, alignment: $alignment)',
    };
  }
}

final NotifierProviderFamily<TaskFocusController, TaskFocusIntent?, String>
taskFocusControllerProvider = NotifierProvider.autoDispose
    .family<TaskFocusController, TaskFocusIntent?, String>(
      TaskFocusController.new,
      name: 'taskFocusControllerProvider',
    );

class TaskFocusController extends Notifier<TaskFocusIntent?> {
  new(this.id);

  final String id;

  @override
  TaskFocusIntent? build() {
    ref.keepAlive();
    return null;
  }

  /// Publish a focus intent for a specific entry
  void publishTaskFocus({
    required String entryId,
    double alignment = 0.0,
  }) {
    state = TaskFocusIntent(
      taskId: id,
      entryId: entryId,
      alignment: alignment,
    );
  }

  /// Publish a focus intent for the task-agent suggestions section.
  void publishSuggestionFocus({double alignment = 0.1}) {
    state = TaskFocusIntent.suggestions(
      taskId: id,
      alignment: alignment,
    );
  }

  /// Publish a focus intent for the task's Pull requests section.
  void publishPullRequestsFocus({double alignment = 0.1}) {
    state = TaskFocusIntent.pullRequests(
      taskId: id,
      alignment: alignment,
    );
  }

  /// Publish a focus intent for the task's Documents section.
  void publishDocumentsFocus({double alignment = 0.1}) {
    state = TaskFocusIntent.documents(
      taskId: id,
      alignment: alignment,
    );
  }

  /// Publish a focus intent for a checklist just added to the task.
  void publishNewChecklistFocus(String checklistId) {
    state = TaskFocusIntent.newChecklist(taskId: id, checklistId: checklistId);
  }

  /// Publish a focus intent for the task's empty linked task.
  void publishLinkedTaskDraftFocus() {
    state = TaskFocusIntent.linkedTaskDraft(taskId: id);
  }

  /// Clear the current intent (called after consumption to enable re-triggering)
  void clearIntent() {
    state = null;
  }
}

/// Helper function to publish a task focus intent
void publishTaskFocus({
  required String taskId,
  required String entryId,
  required WidgetRef ref,
  double alignment = 0.0,
}) {
  ref
      .read(taskFocusControllerProvider(taskId).notifier)
      .publishTaskFocus(
        entryId: entryId,
        alignment: alignment,
      );
}
