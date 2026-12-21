import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/categories/ui/widgets/category_crumb.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/create/create_entry.dart';
import 'package:lotti/features/tasks/state/task_preview_provider.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/linked_task_row.dart';
import 'package:lotti/providers/service_providers.dart';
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
    // The container, not this widget's ref: the crumb's Undo can run after
    // the row is gone.
    final container = ProviderScope.containerOf(context);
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
              // outlive the row: then there is nothing to re-read for. A
              // task moved into a category gets its agent, as one moved in
              // the task's own header does.
              onMoved: (categoryId) async {
                if (context.mounted) {
                  ref.invalidate(taskPreviewProvider(taskId));
                }
                if (categoryId == null) return;
                // Reports its own failure: the move has landed.
                await assignStoredTaskCategoryAgent(
                  container.read(taskAgentServiceProvider),
                  container.read(journalDbProvider),
                  taskId,
                  categoryId: categoryId,
                  // The crumb reports only a change of category.
                  moved: true,
                  domainLogger: container.read(domainLoggerProvider),
                );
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
