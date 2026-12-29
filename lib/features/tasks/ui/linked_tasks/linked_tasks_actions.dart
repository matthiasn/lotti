import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/linked_task_draft_controller.dart';
import 'package:lotti/features/tasks/state/task_link_groups_controller.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/edit_link_type_modal.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/link_task_modal.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:material_ui/material_ui.dart';

/// The "Add" sheet's row for a linked task (wired into
/// `JournalDetailSlots.linkedTaskAction`): it closes the sheet, puts an empty
/// linked task on the page and opens the sheet that fills it.
Widget addLinkedTaskAction(WidgetRef ref, String taskId) =>
    _LinkedTasksActionRow(
      icon: LottiIcons.addTask,
      tone: DsActionRowTone.accent,
      title: (context) => context.messages.linkedTasksAdd,
      beforeClose: () {
        ref.read(linkedTaskDraftProvider(taskId).notifier).add();
        ref
            .read(taskFocusControllerProvider(taskId).notifier)
            .publishLinkedTaskDraftFocus();
      },
      open: (context) =>
          LinkTaskModal.show(context: context, currentTaskId: taskId),
    );

/// The task menu's row that changes or removes links (wired into
/// `JournalDetailSlots.taskMenuActions`), while there are any.
Widget? editLinkedTasksAction(WidgetRef ref, String taskId) {
  final groups = ref.watch(taskLinkGroupsControllerProvider(taskId)).value;
  if (groups == null || groups.totalCount == 0) return null;
  return _LinkedTasksActionRow(
    icon: LottiIcons.edit,
    title: (context) => context.messages.linkedTasksEdit,
    open: (context) =>
        showEditLinkedTasksSheet(context: context, taskId: taskId),
  );
}

class _LinkedTasksActionRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.open,
    this.beforeClose,
    this.tone = DsActionRowTone.neutral,
  });

  final IconData icon;
  final DsActionRowTone tone;
  final String Function(BuildContext context) title;
  final Future<void> Function(BuildContext context) open;

  /// Runs while the row's providers can still be read.
  final VoidCallback? beforeClose;

  @override
  Widget build(BuildContext context) => DsActionRow(
    icon: icon,
    tone: tone,
    title: title(context),
    trailing: DsActionRowTrailing.chevron,
    onTap: () async {
      beforeClose?.call();
      Navigator.of(context).pop();
      await open(context);
    },
  );
}
