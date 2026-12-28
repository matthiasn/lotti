import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/repository/app_clipboard_service.dart';
import 'package:lotti/features/tasks/services/checklist_markdown_exporter.dart';
import 'package:lotti/features/tasks/state/checklist_completion_controller.dart';
import 'package:lotti/features/tasks/state/checklist_controller.dart';
import 'package:lotti/features/tasks/state/checklist_item_controller.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_card.dart';
import 'package:lotti/features/tasks/ui/checklists/drag_utils.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/share_service.dart';
import 'package:material_ui/material_ui.dart';

/// Wires a checklist entity to its [ChecklistCard] and handles all
/// side-effects: provider subscriptions, copy/share, and the drop-zone for
/// moving items in from another checklist.
class ChecklistCardWrapper extends ConsumerWidget {
  const new({
    required this.entryId,
    required this.taskId,
    this.categoryId,
    this.onAddChecklist,
    this.onReorderChecklists,
    this.startAdding = false,
    super.key,
  });

  final String entryId;
  final String taskId;
  final String? categoryId;

  /// See [ChecklistCard]; null where the checklist stands alone.
  final VoidCallback? onAddChecklist;
  final VoidCallback? onReorderChecklists;
  final bool startAdding;

  Future<List<ChecklistItem?>> _resolveItems(
    WidgetRef ref,
    Checklist checklist,
  ) {
    // Captured now: the futures below may settle after this widget is gone.
    final logger = ref.read(domainLoggerProvider);
    return Future.wait(
      checklist.data.linkedChecklistItems.map<Future<ChecklistItem?>>(
        (id) => ref
            .read(
              checklistItemControllerProvider((id: id, taskId: taskId)).future,
            )
            .catchError((Object error, StackTrace stackTrace) {
              logger.error(
                LogDomain.tasks,
                'Failed to resolve checklist item $id: $error',
                stackTrace: stackTrace,
                subDomain: '_resolveItems',
              );
              return null;
            }),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = checklistControllerProvider((id: entryId, taskId: taskId));
    final notifier = ref.read(provider.notifier);
    final logger = ref.watch(domainLoggerProvider);
    final checklist = ref.watch(provider).value;

    final completionCounts = ref
        .watch(
          checklistCompletionControllerProvider((
            id: entryId,
            taskId: taskId,
          )),
        )
        .value;

    if (checklist == null || completionCounts == null) {
      return const SizedBox.shrink();
    }

    return DragTarget<ChecklistItemDragData>(
      onAcceptWithDetails: (details) async =>
          notifier.dropChecklistItem(details.data, categoryId: categoryId),
      builder: (context, candidates, rejected) => Padding(
        padding: EdgeInsets.symmetric(
          vertical: context.designTokens.spacing.step3,
        ),
        child: ChecklistCard(
          id: checklist.id,
          taskId: taskId,
          title: checklist.data.title,
          itemIds: checklist.data.linkedChecklistItems,
          completedCount: completionCounts.completedCount,
          totalCount: completionCounts.totalCount,
          onAddChecklist: onAddChecklist,
          onReorderChecklists: onReorderChecklists,
          startAdding: startAdding,
          onTitleSave: notifier.updateTitle,
          onReorderItems: notifier.updateItemOrder,
          onCreateItem: (title) => notifier.createChecklistItem(
            title,
            isChecked: false,
            categoryId: checklist.meta.categoryId,
          ),
          onDelete: notifier.delete,
          onCopy: () async {
            final nothingMsg = context.messages.checklistNothingToExport;
            final copiedMsg = context.messages.checklistCopied;
            final failedMsg = context.messages.checklistExportFailed;

            try {
              final resolved = await _resolveItems(ref, checklist);
              final markdown = checklistItemsToMarkdown(resolved);

              if (markdown.isEmpty) {
                if (!context.mounted) return;
                context.showToast(
                  tone: DesignSystemToastTone.warning,
                  title: nothingMsg,
                );
                return;
              }

              await ref.read(appClipboardProvider).writePlainText(markdown);
              if (!context.mounted) return;
              context.showToast(
                tone: DesignSystemToastTone.success,
                title: copiedMsg,
              );
            } catch (_) {
              if (!context.mounted) return;
              context.showToast(
                tone: DesignSystemToastTone.error,
                title: failedMsg,
              );
            }
          },
          onShare: () async {
            try {
              final resolved = await _resolveItems(ref, checklist);
              final shareText = checklistItemsToEmojiList(resolved);
              if (shareText.isEmpty) return;
              await ShareService.instance.shareText(
                text: shareText,
                subject: checklist.data.title,
              );
            } catch (error, stackTrace) {
              logger.error(
                LogDomain.tasks,
                'Failed to share checklist: $error',
                stackTrace: stackTrace,
                subDomain: 'onShare',
              );
            }
          },
        ),
      ),
    );
  }
}
