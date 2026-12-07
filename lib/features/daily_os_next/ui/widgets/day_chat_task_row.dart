import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/categories/ui/widgets/category_crumb.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/task_preview_provider.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/linked_task_row.dart';
import 'package:material_ui/material_ui.dart';

/// A task the planner made in the day's chat, as one row under its reply:
/// the task's category as the shared selector, so a task filed in the wrong
/// one moves right there, then the task's row, which opens it. Read live, so
/// a rename or a move shows; nothing while the task is first read, or once
/// it is gone.
class DayChatTaskRow extends ConsumerWidget {
  const new({required this.taskId, super.key});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preview = ref.watch(taskPreviewProvider(taskId)).value;
    if (preview == null) return const SizedBox.shrink();
    final tokens = context.designTokens;
    final task = preview.task;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: DesignSystemListItem.contentInset(
              tokens,
              DesignSystemListItemSize.small,
            ),
            end: tokens.spacing.step5,
            top: tokens.spacing.step3,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: CategoryCrumb(
              entryId: task.meta.id,
              categoryId: task.meta.categoryId,
              // The preview follows the task's own notifications; this
              // re-reads it at once, whatever a move notified. An Undo can
              // outlive the row: then there is nothing to re-read for.
              onMoved: () {
                if (context.mounted) {
                  ref.invalidate(taskPreviewProvider(taskId));
                }
              },
            ),
          ),
        ),
        LinkedTaskRow(
          data: LinkedTaskRowData(task: task, oneLiner: preview.oneLiner),
          manageMode: false,
        ),
      ],
    );
  }
}
