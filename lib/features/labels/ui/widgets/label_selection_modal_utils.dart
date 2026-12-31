import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/category_icon/category_icon.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/labels/repository/labels_repository.dart';
import 'package:lotti/features/labels/state/label_editor_controller.dart';
import 'package:lotti/features/labels/state/labels_list_controller.dart';
import 'package:lotti/features/labels/ui/label_ui_utils.dart';
import 'package:lotti/features/labels/ui/widgets/label_editor_sheet.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/widgets/modal/sheet_pages.dart';
import 'package:lotti/widgets/picker/entity_picker_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the label selector for a journal entry.
///
/// A multi-select [EntityPickerSheet] (the same picker categories use), scoped
/// to the entry's category but unioned with already-assigned labels so
/// out-of-category labels can still be removed. Applying commits the difference
/// between the staged set and the labels it opened with via
/// [LabelsRepository.updateLabels]; dismissing discards it.
abstract final class LabelSelectionModalUtils {
  /// Opens the modal label picker for [entryId], seeded with [initialLabelIds]
  /// and scoped to [categoryId].
  ///
  /// The picker offers category-scoped (plus already-assigned) labels and an
  /// inline "create label" affordance. Selections are staged in a local
  /// [ValueNotifier] and only committed via [LabelsRepository.updateLabels] when
  /// the apply footer is tapped. Opened from a page of a [SheetPages] sheet
  /// the picker is that sheet's next page, as creating a label is the picker's.
  static Future<void> openLabelSelector({
    required BuildContext context,
    required String entryId,
    required List<String> initialLabelIds,
    String? categoryId,
  }) {
    // Not disposed: the page is still on screen, sliding out, when the picker
    // closes, and rebuilds its listeners as it goes.
    final staged = ValueNotifier<Set<String>>({...initialLabelIds});
    return SheetPages.push<void>(
      context: context,
      title: context.messages.settingsLabelsTitle,
      padding: EdgeInsets.zero,
      stickyActionBarBuilder: (_, done) => _LabelApplyFooter(
        staged: staged,
        shown: initialLabelIds.toSet(),
        entryId: entryId,
        onApplied: () => done(null),
      ),
      builder: (_, _) => _LabelPickerBody(
        initialLabelIds: initialLabelIds,
        categoryId: categoryId,
        staged: staged,
      ),
    );
  }
}

class _LabelPickerBody extends ConsumerWidget {
  const new({
    required this.initialLabelIds,
    required this.categoryId,
    required this.staged,
  });

  final List<String> initialLabelIds;
  final String? categoryId;
  final ValueNotifier<Set<String>> staged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final available = ref.watch(availableLabelsForCategoryProvider(categoryId));
    final allLabels =
        ref.watch(labelsStreamProvider).value ?? const <LabelDefinition>[];
    final cache = getIt<EntitiesCacheService>();
    final assignedDefs = initialLabelIds
        .map(cache.getLabelById)
        .whereType<LabelDefinition>()
        .toList();

    List<PickerItem> entriesBuilder(String query) {
      final result = buildSelectorLabelList(
        available: available,
        assignedDefs: assignedDefs,
        selectedIds: staged.value,
        searchLower: query.toLowerCase(),
      );
      final availableIds = result.availableIds;
      return [
        for (final label in result.items)
          _labelPickerItem(
            label,
            outOfCategory: !availableIds.contains(label.id),
          ),
      ];
    }

    bool shouldShowCreate(String query) {
      if (query.isEmpty) {
        return false;
      }
      final q = query.toLowerCase();
      // Show create unless an existing label already has this exact name
      // (checked across all labels to avoid cross-category duplicates).
      return !allLabels.any((l) => l.name.toLowerCase() == q);
    }

    Future<String?> createFromQuery(String query) async {
      final trimmed = query.trim();
      final args = LabelEditorArgs(
        initialName: trimmed.isEmpty ? null : trimmed,
      );
      // Holds what the user typed while the form's category picker covers it.
      final draft = ProviderScope.containerOf(
        context,
        listen: false,
      ).listen(labelEditorControllerProvider(args), (_, _) {});
      try {
        final result = await SheetPages.push<LabelDefinition?>(
          context: context,
          title: context.messages.settingsLabelsCreateTitle,
          builder: (_, _) => LabelEditorSheet(args: args),
          stickyActionBarBuilder: (_, done) => LabelEditorActionBar(
            args: args,
            onSaved: done,
            onCancel: () => done(null),
          ),
        );
        return result?.id;
      } finally {
        draft.close();
      }
    }

    return EntityPickerSheet(
      mode: PickerMode.multi,
      entriesBuilder: entriesBuilder,
      searchHintText: context.messages.tasksLabelsSheetSearchHint,
      emptyMessage: context.messages.filterSelectionNoMatches,
      stagedNotifier: staged,
      createFromQuery: createFromQuery,
      shouldShowCreate: shouldShowCreate,
      createRowKey: const ValueKey('label-picker-create'),
    );
  }
}

PickerItem _labelPickerItem(
  LabelDefinition label, {
  required bool outOfCategory,
}) {
  final subtitle = buildLabelSubtitleText(label, outOfCategory: outOfCategory);
  return PickerItem(
    id: label.id,
    rowKey: ValueKey('label-picker-row-${label.id}'),
    leading: _LabelColorDot(label.color),
    title: label.name,
    subtitle: subtitle,
    // The subtitle is visual-only (excluded from the row's child semantics),
    // so fold it into the accessible name.
    semanticLabel: subtitle == null ? label.name : '${label.name}, $subtitle',
  );
}

class _LabelApplyFooter extends ConsumerWidget {
  const new({
    required this.staged,
    required this.shown,
    required this.entryId,
    required this.onApplied,
  });

  final ValueNotifier<Set<String>> staged;

  /// The labels the picker opened with: what the user added and removed is
  /// the difference to [staged], applied to the entry as stored.
  final Set<String> shown;
  final String entryId;

  /// Closes the picker once the edit is stored.
  final VoidCallback onApplied;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return buildPickerApplyFooter(
      context: context,
      label: context.messages.tasksLabelsSheetApply,
      buttonKey: const ValueKey('label-picker-apply'),
      onTap: () async {
        final messages = context.messages;
        final repository = ref.read(labelsRepositoryProvider);
        // Only the user's edit: a label another writer put on while the
        // picker was open stays (`specs/tla/TaskLabels.tla`, PickerDelta).
        final ok = await repository.updateLabels(
          journalEntityId: entryId,
          added: staged.value.difference(shown),
          removed: shown.difference(staged.value),
        );
        if (!context.mounted) {
          return;
        }
        if (ok ?? false) {
          onApplied();
        } else {
          context.showToast(
            tone: DesignSystemToastTone.error,
            title: messages.tasksLabelsUpdateFailed,
          );
        }
      },
    );
  }
}

/// The label leading: a colour dot centred in a slot the same width as the
/// category icon chip, so label and category rows align identically.
class _LabelColorDot extends StatelessWidget {
  const new(this.colorHex);

  final String? colorHex;

  @override
  Widget build(BuildContext context) {
    final color = colorFromCssHex(colorHex, substitute: Colors.grey);
    return SizedBox(
      width: CategoryIconConstants.iconSizeMedium,
      child: Center(
        child: Container(
          width: CategoryIconConstants.iconSizeSmall,
          height: CategoryIconConstants.iconSizeSmall,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
      ),
    );
  }
}
