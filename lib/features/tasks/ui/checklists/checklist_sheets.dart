import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/components/inputs/design_system_text_input.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// What the sheet behind a checklist's name offers.
enum ChecklistOption {
  rename,
  reorderItems,
  copy,
  share,
  addChecklist,
  reorderChecklists,
  delete,
}

/// Asks what to do with the checklist called [title]: one tap answers and
/// closes. Null when it is closed without an answer.
Future<ChecklistOption?> showChecklistOptions({
  required BuildContext context,
  required String title,
  required Set<ChecklistOption> options,
}) => ModalUtils.showSinglePageModal<ChecklistOption>(
  context: context,
  title: title,
  padding: EdgeInsets.zero,
  builder: (context) {
    final messages = context.messages;
    final tokens = context.designTokens;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.step3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (option, icon, label) in [
            (
              ChecklistOption.rename,
              LottiIcons.edit,
              messages.checklistRename,
            ),
            (
              ChecklistOption.reorderItems,
              LottiIcons.sort,
              messages.checklistItemsReorder,
            ),
            (
              ChecklistOption.copy,
              LottiIcons.copy,
              messages.checklistCopyAsText,
            ),
            (
              ChecklistOption.share,
              LottiIcons.share,
              messages.checklistShare,
            ),
            (
              ChecklistOption.addChecklist,
              LottiIcons.add,
              messages.checklistAddAnother,
            ),
            (
              ChecklistOption.reorderChecklists,
              LottiIcons.sort,
              messages.checklistsReorder,
            ),
            (
              ChecklistOption.delete,
              LottiIcons.delete,
              messages.checklistDeleteAction,
            ),
          ])
            if (options.contains(option)) ...[
              // What concerns this checklist, the task's checklists, and the
              // one choice that takes something away.
              if (option == ChecklistOption.addChecklist ||
                  option == ChecklistOption.delete)
                const DesignSystemDivider(),
              DesignSystemSelectionRow(
                key: ValueKey('checklist-option-${option.name}'),
                title: label,
                size: DesignSystemListItemSize.small,
                type: DesignSystemSelectionRowType.action,
                leading: Icon(
                  icon,
                  color: option == ChecklistOption.delete
                      ? tokens.colors.alert.error.defaultColor
                      : null,
                ),
                onTap: () => Navigator.of(context).pop(option),
              ),
            ],
        ],
      ),
    );
  },
);

/// Asks for a checklist's name. Null when it is closed without one.
Future<String?> showChecklistRename({
  required BuildContext context,
  required String title,
}) => ModalUtils.showSinglePageModal<String>(
  context: context,
  title: context.messages.checklistRenameTitle,
  builder: (_) => _RenameForm(title: title),
);

class _RenameForm extends StatefulWidget {
  const new({required this.title});

  final String title;

  @override
  State<_RenameForm> createState() => _RenameFormState();
}

class _RenameFormState extends State<_RenameForm> {
  // Owned here so it outlives the sheet's closing animation.
  late final _controller = TextEditingController(text: widget.title);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _controller.text.trim();
    if (title.isNotEmpty) Navigator.of(context).pop(title);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesignSystemTextInput(
          controller: _controller,
          semanticsLabel: context.messages.checklistRenameTitle,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          onSubmitted: (_) => _submit(),
        ),
        SizedBox(height: context.designTokens.spacing.sectionGap),
        ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => DesignSystemButton(
            label: context.messages.saveButton,
            size: DesignSystemButtonSize.large,
            fullWidth: true,
            onPressed: _controller.text.trim().isEmpty ? null : _submit,
          ),
        ),
      ],
    );
  }
}

/// One row of [showReorderSheet].
typedef ReorderEntry = ({String id, String label});

/// Lets [entries] be put in another order by dragging; every drop reports the
/// whole order to [onReorder].
Future<void> showReorderSheet({
  required BuildContext context,
  required String title,
  required List<ReorderEntry> entries,
  required ValueChanged<List<String>> onReorder,
}) => ModalUtils.showSinglePageModal<void>(
  context: context,
  title: title,
  padding: EdgeInsets.zero,
  builder: (_) => _ReorderList(entries: entries, onReorder: onReorder),
);

class _ReorderList extends StatefulWidget {
  const new({required this.entries, required this.onReorder});

  final List<ReorderEntry> entries;
  final ValueChanged<List<String>> onReorder;

  @override
  State<_ReorderList> createState() => _ReorderListState();
}

class _ReorderListState extends State<_ReorderList> {
  late final List<ReorderEntry> _entries = [...widget.entries];

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.step3),
      child: ReorderableListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        onReorderItem: (from, to) {
          setState(() => _entries.insert(to, _entries.removeAt(from)));
          widget.onReorder([for (final entry in _entries) entry.id]);
        },
        children: [
          for (final (index, entry) in _entries.indexed)
            // The grip drags at once; the rest of the row after a long press,
            // so a finger still scrolls the sheet.
            ReorderableDelayedDragStartListener(
              key: ValueKey(entry.id),
              index: index,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.spacing.step5,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.typography.styles.body.bodySmall.copyWith(
                          color: tokens.colors.text.highEmphasis,
                        ),
                      ),
                    ),
                    ReorderableDragStartListener(
                      index: index,
                      child: SizedBox.square(
                        dimension: TapTargets.compact,
                        child: Icon(
                          LottiIcons.drag,
                          size: IconSizes.m,
                          color: tokens.colors.text.lowEmphasis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
