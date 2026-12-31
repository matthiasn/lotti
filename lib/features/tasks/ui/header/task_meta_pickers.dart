import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/categories/ui/widgets/category_picker_sheet.dart'
    as category_picker;
import 'package:lotti/features/design_system/components/task_filters/design_system_filter_shared.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/labels/ui/widgets/label_selection_modal_utils.dart';
import 'package:lotti/features/tasks/state/task_blockers_controller.dart';
import 'package:lotti/features/tasks/ui/header/estimated_time_widget.dart'
    as estimate_picker;
import 'package:lotti/features/tasks/ui/header/project_selection_modal_content.dart';
import 'package:lotti/features/tasks/ui/header/task_due_date_widget.dart'
    as due_date_picker;
import 'package:lotti/features/tasks/ui/header/task_priority_modal_content.dart';
import 'package:lotti/features/tasks/ui/header/task_status_modal_content.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/blocking_task_picker_modal.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/widgets/modal/sheet_pages.dart';
import 'package:material_ui/material_ui.dart';

/// The task metadata pickers, shared between the header (breadcrumb taps) and
/// the metadata fly-out.
///
/// Each method opens the picker for one attribute and persists the selection
/// through `EntryController`. Concentrated here so the fly-out and the header
/// connector cannot drift apart in how an attribute is edited. Every picker
/// is a [SheetPages] page: the next page of the fly-out, or a sheet of its own
/// where there is none. The fly-out's rows are unmounted while a picker shows,
/// so read what the write needs from [WidgetRef] before opening it.
abstract final class TaskMetaPickers {
  /// Opens the status picker; when the task just became `BLOCKED` and carries
  /// no blocker link yet, follows up with the blocking-task picker so the
  /// user can name what it waits on.
  ///
  /// [onStatusPicked] dismisses the surface the picker was opened *from* —
  /// the metadata fly-out passes its own pop, the persistent details column
  /// has nothing to dismiss and passes nothing. See the call below for why it
  /// fires before the write rather than after it.
  static Future<void> showStatusPicker(
    BuildContext context,
    WidgetRef ref,
    Task task, {
    VoidCallback? onStatusPicked,
  }) async {
    final taskId = task.meta.id;
    final controller = ref.read(entryControllerProvider(taskId).notifier);
    final previousStatus = task.data.status.toDbString;
    // Close the host the moment a status is chosen — *before* the write lands.
    // A task turning Done fires the completion celebration on the header's
    // status pill, and that should play on an unobstructed screen rather than
    // dimmed behind the fly-out the reader has finished with. Closing it before
    // the picker answers also lets the sheet leave with the picker's page
    // rather than slide back to the details on its way out.
    //
    // [onStatusPicked] tears down the host, and with it [context] and [ref].
    // The Blocked follow-up runs after that, so take a container and a
    // presentation context that outlive the host now: a navigator's overlay
    // sits *inside* the navigator (so `Navigator.of` resolves back to it) and
    // outlives every route pushed onto it.
    final container = ProviderScope.containerOf(context, listen: false);
    final hostContext = Navigator.of(context).overlay?.context ?? context;

    final selected = await SheetPages.push<String>(
      context: context,
      // Strip the trailing colon so the picker title matches the other
      // pickers (e.g. "Select priority", "Labels"), which carry no colon.
      title: stripTrailingColon(context.messages.taskStatusLabel),
      padding: EdgeInsets.zero,
      builder: (_, done) => TaskStatusModalContent(
        task: task,
        onSelected: (status) {
          onStatusPicked?.call();
          done(status);
        },
      ),
    );
    if (selected == null) return;

    await controller.updateTaskStatus(selected);

    final becameBlocked = selected == 'BLOCKED' && selected != previousStatus;
    if (!becameBlocked) return;

    final blockers = await container.read(
      taskBlockersControllerProvider(taskId).future,
    );
    // isBlocked (not just openBlockers) so an unresolved-only blocker link
    // also counts as "already named" — don't re-prompt over it.
    if (blockers.isBlocked) return;
    if (!hostContext.mounted) return;

    await BlockingTaskPickerModal.show(
      context: hostContext,
      blockedTaskId: taskId,
    );
  }

  static Future<void> showPriorityPicker(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) async {
    final controller = ref.read(
      entryControllerProvider(task.meta.id).notifier,
    );
    final current = task.data.priority;
    final selected = await SheetPages.push<String>(
      context: context,
      title: context.messages.tasksPriorityPickerTitle,
      padding: EdgeInsets.zero,
      builder: (_, done) => TaskPriorityModalContent(
        currentPriority: current,
        onSelected: (priority) => done(priority.short),
      ),
    );
    if (selected != null) {
      await controller.updateTaskPriority(selected);
    }
  }

  static Future<void> showCategoryPicker(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) async {
    final controller = ref.read(
      entryControllerProvider(task.meta.id).notifier,
    );
    final result = await category_picker.showCategoryPicker(
      context: context,
      title: context.messages.habitCategoryLabel,
      currentCategoryId: task.meta.categoryId,
    );
    if (result == null) return;
    await controller.updateCategoryId(result.categoryOrNull?.id);
  }

  static Future<void> showProjectPicker(
    BuildContext context,
    WidgetRef ref, {
    required String taskId,
    required String categoryId,
    required bool taskIsPrivate,
    ProjectEntry? current,
  }) async {
    final repository = ref.read(projectRepositoryProvider);
    await SheetPages.push<void>(
      context: context,
      title: context.messages.projectPickerLabel,
      padding: EdgeInsets.zero,
      builder: (_, done) => ProjectSelectionModalContent(
        onPicked: () => done(null),
        categoryId: categoryId,
        taskIsPrivate: taskIsPrivate,
        currentProjectId: current?.meta.id,
        onLinkAfterDismiss: (created) => linkCreatedProjectAfterDismiss(
          repository,
          taskId: taskId,
          openedWithProjectId: current?.meta.id,
          created: created,
        ),
        onProjectSelected: (selected) async {
          if (selected == null) {
            return repository.unlinkTaskFromProject(taskId);
          } else {
            return repository.linkTaskToProject(
              projectId: selected.meta.id,
              taskId: taskId,
            );
          }
        },
      ),
    );
  }

  /// Links [created] to the task when its picker was dismissed while the
  /// project was still being made, unless the task's project is no longer the
  /// one the picker opened with: a project the user chose in the meantime
  /// (another visit to the picker, or a sync) is not overwritten by a late
  /// completion.
  @visibleForTesting
  static Future<void> linkCreatedProjectAfterDismiss(
    ProjectRepository repository, {
    required String taskId,
    required String? openedWithProjectId,
    required ProjectEntry created,
  }) async {
    final now = await repository.getProjectForTask(taskId);
    if (now?.meta.id != openedWithProjectId) return;
    await repository.linkTaskToProject(
      projectId: created.meta.id,
      taskId: taskId,
    );
  }

  static Future<void> showDueDatePicker(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) async {
    final controller = ref.read(
      entryControllerProvider(task.meta.id).notifier,
    );
    await due_date_picker.showDueDatePicker(
      context: context,
      initialDate: task.data.due,
      onDueDateChanged: (newDate) async {
        if (newDate == null) {
          await controller.save(clearDueDate: true);
        } else {
          await controller.save(dueDate: newDate);
        }
      },
    );
  }

  static Future<void> showEstimatePickerForTask(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) async {
    final controller = ref.read(
      entryControllerProvider(task.meta.id).notifier,
    );
    await estimate_picker.showEstimatePicker(
      context: context,
      initialDuration: task.data.estimate ?? Duration.zero,
      onEstimateChanged: (newDuration) async {
        await controller.save(estimate: newDuration);
      },
    );
  }

  static Future<void> openLabelSelector(
    BuildContext context,
    Task task,
  ) async {
    await LabelSelectionModalUtils.openLabelSelector(
      context: context,
      entryId: task.meta.id,
      initialLabelIds: task.meta.labelIds ?? const <String>[],
      categoryId: task.meta.categoryId,
    );
  }
}
