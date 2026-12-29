import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/cards/ds_edge_action_card.dart';
import 'package:lotti/features/design_system/components/celebration/completion_celebration.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/checklist_item_controller.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_card_body.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_sheets.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/celebration/celebration_preferences_controller.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';

/// A checklist: its name and progress on the card's top border, its items
/// inside ([Body]).
///
/// The name is the card's one control ([DsEdgeActionCard]): it opens what can
/// be done with the list — rename, reorder, copy, share, delete, and, on a
/// task page, add or reorder checklists.
class ChecklistCard extends ConsumerWidget {
  const new({
    required this.id,
    required this.taskId,
    required this.title,
    required this.itemIds,
    required this.completedCount,
    required this.totalCount,
    required this.onTitleSave,
    required this.onCreateItem,
    required this.onReorderItems,
    required this.onCopy,
    required this.onShare,
    required this.onDelete,
    this.onAddChecklist,
    this.onReorderChecklists,
    this.startAdding = false,
    super.key,
  });

  final String id;
  final String taskId;
  final String title;
  final List<String> itemIds;

  /// Checked items, out of [totalCount]; neither counts archived ones.
  final int completedCount;
  final int totalCount;
  final ValueChanged<String> onTitleSave;
  final ValueChanged<String> onCreateItem;

  /// Reports the open items in their new order.
  final ValueChanged<List<String>> onReorderItems;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  /// Null where the checklist is not shown among its task's.
  final VoidCallback? onAddChecklist;

  /// Null unless there is another checklist to change places with.
  final VoidCallback? onReorderChecklists;

  /// Opens the field for a new item, for a checklist just added.
  final bool startAdding;

  /// The open items, as the reorder sheet lists them.
  List<ReorderEntry> _openItems(WidgetRef ref) => [
    for (final itemId in itemIds)
      if (ref
              .read(
                checklistItemControllerProvider((id: itemId, taskId: taskId)),
              )
              .value
          case final item?
          when !item.isDeleted && !item.data.isChecked && !item.data.isArchived)
        (id: itemId, label: item.data.title),
  ];

  Future<void> _showOptions(
    BuildContext context,
    WidgetRef ref,
    String name,
  ) async {
    final openItems = _openItems(ref);
    final option = await showChecklistOptions(
      context: context,
      title: name,
      options: {
        ChecklistOption.rename,
        if (openItems.length > 1) ChecklistOption.reorderItems,
        if (itemIds.isNotEmpty) ...{
          ChecklistOption.copy,
          ChecklistOption.share,
        },
        if (onAddChecklist != null) ChecklistOption.addChecklist,
        if (onReorderChecklists != null) ChecklistOption.reorderChecklists,
        ChecklistOption.delete,
      },
    );
    if (!context.mounted) return;
    switch (option) {
      case null:
        return;
      case ChecklistOption.rename:
        final renamed = await showChecklistRename(
          context: context,
          title: title,
        );
        // Sync may have taken the checklist away behind the sheet.
        if (renamed != null && renamed != title && context.mounted) {
          onTitleSave(renamed);
        }
      case ChecklistOption.reorderItems:
        await showReorderSheet(
          context: context,
          title: name,
          entries: openItems,
          onReorder: (order) {
            if (context.mounted) onReorderItems(order);
          },
        );
      case ChecklistOption.copy:
        onCopy();
      case ChecklistOption.share:
        onShare();
      case ChecklistOption.addChecklist:
        onAddChecklist?.call();
      case ChecklistOption.reorderChecklists:
        onReorderChecklists?.call();
      case ChecklistOption.delete:
        final confirmed = await showConfirmationModal(
          context: context,
          title: context.messages.checklistDelete,
          message: context.messages.checklistItemDeleteWarning,
          cancelLabel: context.messages.checklistItemDeleteCancel,
          confirmLabel: context.messages.checklistItemDeleteConfirm,
        );
        if (confirmed && context.mounted) onDelete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final tokens = context.designTokens;
    final prefs = ref.watch(celebrationPreferencesProvider);
    final name = title.trim().isEmpty
        ? messages.entryTypeLabelChecklist
        : title.trim();
    final isComplete = totalCount > 0 && completedCount == totalCount;

    // Reaching 100% blooms a soft glow with a medium haptic, and no burst of
    // its own: the last item's checkbox already fires the sparks.
    return CompletionCelebration(
      completed: isComplete,
      showBurst: false,
      glowIntensity: 0.1,
      selection: prefs.checklistItemsSelection,
      paramsFor: prefs.paramsFor,
      animate: prefs.animateChecklistItems,
      onCelebrate: prefs.haptics
          ? () => unawaited(HapticFeedback.mediumImpact())
          : null,
      child: DsEdgeActionCard(
        actionKey: ChecklistCardKeys.name,
        label: name,
        detail: totalCount == 0 ? null : '$completedCount/$totalCount',
        semanticsLabel: totalCount == 0
            ? null
            : '$name, '
                  '${messages.checklistCompletedShort(completedCount, totalCount)}',
        leading: Padding(
          // The room an icon's glyph leaves inside its own box.
          padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step1),
          child: SizedBox.square(
            dimension: IconSizes.xs,
            child: CircularProgressIndicator(
              value: totalCount == 0 ? 0 : completedCount / totalCount,
              strokeWidth: BorderWidths.emphasis,
              color: tokens.colors.interactive.enabled,
              backgroundColor: tokens.colors.decorative.level02,
            ),
          ),
        ),
        onTap: () => _showOptions(context, ref, name),
        // The card paints its own fill, so the lines' ink needs a Material
        // above it.
        child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: EdgeInsets.only(bottom: tokens.spacing.step2),
            child: Body(
              itemIds: itemIds,
              checklistId: id,
              taskId: taskId,
              onCreateItem: onCreateItem,
              startAdding: startAdding,
            ),
          ),
        ),
      ),
    );
  }
}
