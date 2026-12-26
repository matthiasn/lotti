part of 'nav_service.dart';

/// The desktop detail pane: the stack of tasks it shows, and the task document
/// it shows over the top one (ADR 0167):
/// which one, the version a review route asks it to open, and closing it.
mixin _DesktopTaskPane {
  BeamerDelegate get tasksDelegate;
  String routeForTab(String rootPath);

  /// Desktop split-pane task detail stack.
  ///
  /// Index 0 is the task selected from the list pane (the "base"). Tapping
  /// a linked task from within a task's details pushes onto the stack so
  /// the detail pane shows it without covering the list pane. Popping
  /// returns to the previous task. URL-driven changes (Beamer location)
  /// reset the stack to a single entry.
  final ValueNotifier<List<String>> desktopTaskDetailStack =
      ValueNotifier<List<String>>(const <String>[]);

  /// Convenience notifier mirroring `desktopTaskDetailStack.last` (or
  /// `null` when the stack is empty). Kept as a separate notifier so
  /// existing listeners (selected-row highlighting, etc.) keep working.
  final ValueNotifier<String?> desktopSelectedTaskId = ValueNotifier<String?>(
    null,
  );

  /// Reset the desktop task detail stack to either `[taskId]` or empty.
  /// Called from `TasksLocation` when the URL changes so the stack stays
  /// in sync with the route.
  ///
  /// Idempotent across Beamer rebuilds: if the stack is already anchored
  /// at the given `taskId` (i.e. `stack.first == taskId`), the stack is
  /// left untouched so a `pushDesktopTaskDetail`-built linked-task stack
  /// is preserved when `buildPages` re-runs for the same URL (theme
  /// changes, provider rebuilds, etc.).
  void resetDesktopTaskDetail(String? taskId) {
    final current = desktopTaskDetailStack.value;
    if (taskId == null) {
      if (current.isNotEmpty) {
        desktopTaskDetailStack.value = const <String>[];
      }
      if (desktopSelectedTaskId.value != null) {
        desktopSelectedTaskId.value = null;
      }
      return;
    }

    if (current.isNotEmpty && current.first == taskId) {
      // Stack is already anchored at this base task — preserve any
      // linked-task pushes layered on top of it.
      if (desktopSelectedTaskId.value != current.last) {
        desktopSelectedTaskId.value = current.last;
      }
      return;
    }

    desktopTaskDetailStack.value = <String>[taskId];
    if (desktopSelectedTaskId.value != taskId) {
      desktopSelectedTaskId.value = taskId;
    }
  }

  /// Push a linked task onto the desktop detail stack so the right pane
  /// shows it without covering the task list pane.
  void pushDesktopTaskDetail(String taskId) {
    final current = desktopTaskDetailStack.value;
    if (current.isNotEmpty && current.last == taskId) return;
    desktopTaskDetailStack.value = <String>[
      ...current,
      taskId,
    ];
    desktopSelectedTaskId.value = taskId;
  }

  /// Pop the top of the desktop detail stack. No-op when the stack has
  /// at most one entry — the base task always stays visible because the
  /// list pane is still on screen.
  void popDesktopTaskDetail() {
    final stack = desktopTaskDetailStack.value;
    if (stack.length <= 1) return;
    final next = stack.sublist(0, stack.length - 1);
    desktopTaskDetailStack.value = next;
    desktopSelectedTaskId.value = next.last;
  }

  /// The task document the desktop detail pane shows over its task, which
  /// stays mounted beneath; null while the task itself shows. Set by
  /// `openTaskDocument` and the `/tasks/:taskId/documents/:documentId` route.
  final ValueNotifier<({String taskId, String documentId})?>
  desktopTaskDocument = ValueNotifier(null);

  /// A version the `/tasks/:taskId/documents/:documentId/review/:versionId`
  /// route asks the desktop detail pane to open for review, alongside
  /// [desktopTaskDocument]: one-shot, cleared by the document page once the
  /// review is open, so reopening the document later reads it instead.
  final ValueNotifier<({String taskId, String documentId, String versionId})?>
  taskDocumentReviewRequest = ValueNotifier(null);

  /// A document is shown over its own task only: selecting another task
  /// closes it, so coming back to the first never reopens it unasked.
  void _closeTaskDocumentWhenAnotherTaskIsSelected() {
    desktopSelectedTaskId.addListener(() {
      final document = desktopTaskDocument.value;
      if (document != null && document.taskId != desktopSelectedTaskId.value) {
        desktopTaskDocument.value = null;
      }
    });
  }

  /// Closes the document the desktop detail pane shows over task [taskId].
  ///
  /// The pane goes back to the task. When the tasks tab stands on a route
  /// that names a document of that task — a link opened it, the review route
  /// included — the route goes back to the task too, replacing it: the
  /// location reopens whatever document its route names on every rebuild,
  /// and the route is what the next launch restores.
  void closeDesktopTaskDocument(String taskId) {
    desktopTaskDocument.value = null;
    if (routeForTab('/tasks').startsWith('/tasks/$taskId/documents/')) {
      tasksDelegate.beamToReplacementNamed('/tasks/$taskId');
    }
  }

  void _disposeTaskDocumentPane() {
    desktopTaskDocument.dispose();
    taskDocumentReviewRequest.dispose();
  }
}
