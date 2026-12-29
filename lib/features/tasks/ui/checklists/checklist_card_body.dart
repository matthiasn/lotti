import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/ds_dashed_border.dart';
import 'package:lotti/features/design_system/components/motion/size_fade_entrance.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/checklist_item_controller.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_inline_field.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_item_row.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the card's lines by.
abstract final class ChecklistCardKeys {
  static const name = Key('checklist-name');
  static const add = Key('checklist-add-item');
  static const addField = Key('checklist-add-field');
  static const showAll = Key('checklist-show-all');
  static const done = Key('checklist-done');
}

/// A list with more open items than [_longList] starts with [_collapsedRows].
const _longList = 7;
const _collapsedRows = 5;

/// What is inside a checklist card: the open items, a line to add one, and the
/// done items behind a line that says how many there are.
class Body extends ConsumerStatefulWidget {
  const new({
    required this.itemIds,
    required this.checklistId,
    required this.taskId,
    required this.onCreateItem,
    this.startAdding = false,
    super.key,
  });

  final List<String> itemIds;
  final String checklistId;
  final String taskId;
  final ValueChanged<String> onCreateItem;

  /// Opens the field for a new item, for a checklist just added.
  final bool startAdding;

  @override
  ConsumerState<Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<Body> {
  late bool _adding = widget.startAdding;
  bool _showAll = false;
  bool _showDone = false;

  /// Items being typed in, and where. Such a row stays, whatever is folded or
  /// checked off, or the words would be lost; the other section waits for it.
  final Map<String, ChecklistSection> _editing = {};

  @override
  void didUpdateWidget(Body oldWidget) {
    super.didUpdateWidget(oldWidget);
    // An item that left took its field with it.
    _editing.removeWhere((id, _) => !widget.itemIds.contains(id));
    if (oldWidget.checklistId != widget.checklistId) {
      _adding = widget.startAdding;
      _showAll = false;
      _showDone = false;
      _editing.clear();
    } else if (widget.startAdding && !oldWidget.startAdding) {
      _adding = true;
    }
  }

  void _onEditingChanged(
    String itemId,
    ChecklistSection section, {
    required bool isEditing,
  }) => setState(
    () => isEditing ? _editing[itemId] = section : _editing.remove(itemId),
  );

  /// The [folded] items of [section], less those being typed in there, plus
  /// those being typed in in the other one.
  Set<String> _waiting(ChecklistSection section, Iterable<String> folded) => {
    for (final id in folded)
      if (_editing[id] != section) id,
    for (final MapEntry(key: id, :value) in _editing.entries)
      if (value != section) id,
  };

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    final tokens = context.designTokens;

    final open = <String>[];
    var done = 0;
    var archived = 0;
    for (final id in widget.itemIds) {
      final state = ref.watch(
        checklistItemControllerProvider((id: id, taskId: widget.taskId)).select(
          (item) => switch (item.value) {
            null => null,
            final item when item.isDeleted => null,
            final item => (
              isChecked: item.data.isChecked,
              isArchived: item.data.isArchived,
            ),
          },
        ),
      );
      if (state == null) continue;
      if (state.isArchived) {
        archived++;
      } else if (state.isChecked) {
        done++;
      } else {
        open.add(id);
      }
    }

    final isLong = open.length > _longList;
    // The field stands under the last open item, so all of them show.
    final waiting = isLong && !_showAll && !_adding
        ? open.skip(_collapsedRows)
        : const <String>[];
    final behindTheLine = [
      if (done > 0)
        if (open.isEmpty && archived == 0 && done > 1)
          messages.checklistAllDoneCount(done)
        else
          messages.checklistDoneCount(done),
      if (archived > 0) messages.checklistArchivedCount(archived),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Items(
          key: const ValueKey('open'),
          itemIds: widget.itemIds,
          waiting: _waiting(ChecklistSection.open, waiting),
          checklistId: widget.checklistId,
          taskId: widget.taskId,
          section: ChecklistSection.open,
          onEditingChanged: _onEditingChanged,
        ),
        if (isLong && !_adding)
          _Line(
            key: ChecklistCardKeys.showAll,
            icon: LottiIcons.expand,
            isOpen: _showAll,
            label: _showAll
                ? messages.taskLabelsShowFewer
                : messages.checklistShowAllOpen(open.length),
            onTap: () => setState(() => _showAll = !_showAll),
          ),
        if (_adding)
          ChecklistRowFrame(
            isEditing: true,
            // The items' checkbox to come: its size and place, but dashed.
            leading: DsDashedBorder(
              color: tokens.colors.text.lowEmphasis,
              radius: tokens.radii.xs,
              strokeWidth: BorderWidths.emphasis,
              child: const SizedBox.square(dimension: ControlSizes.checkbox),
            ),
            child: ChecklistInlineField(
              key: ChecklistCardKeys.addField,
              staysOpen: true,
              onSubmit: widget.onCreateItem,
              onClose: () => setState(() => _adding = false),
            ),
          )
        else
          _Line(
            key: ChecklistCardKeys.add,
            icon: LottiIcons.add,
            label: messages.checklistAddItem,
            onTap: () => setState(() => _adding = true),
          ),
        if (behindTheLine.isNotEmpty)
          _Line(
            key: ChecklistCardKeys.done,
            icon: LottiIcons.expand,
            isOpen: _showDone,
            label: behindTheLine.join(' · '),
            onTap: () => setState(() => _showDone = !_showDone),
          ),
        if (_showDone || _editing.containsValue(ChecklistSection.done))
          _Items(
            key: const ValueKey('done'),
            itemIds: widget.itemIds,
            waiting: _waiting(
              ChecklistSection.done,
              _showDone ? const [] : widget.itemIds,
            ),
            checklistId: widget.checklistId,
            taskId: widget.taskId,
            section: ChecklistSection.done,
            onEditingChanged: _onEditingChanged,
          ),
      ],
    );
  }
}

/// The rows of one section, less the ones [waiting] behind "Show all".
class _Items extends StatefulWidget {
  const new({
    required this.itemIds,
    required this.checklistId,
    required this.taskId,
    required this.section,
    required this.onEditingChanged,
    this.waiting = const {},
    super.key,
  });

  final List<String> itemIds;
  final Set<String> waiting;
  final String checklistId;
  final String taskId;
  final ChecklistSection section;
  final void Function(
    String itemId,
    ChecklistSection section, {
    required bool isEditing,
  })
  onEditingChanged;

  @override
  State<_Items> createState() => _ItemsState();
}

class _ItemsState extends State<_Items> {
  late Set<String> _known = _shown;
  Set<String> _arrived = const {};

  Set<String> get _shown => widget.itemIds.toSet().difference(widget.waiting);

  @override
  void didUpdateWidget(covariant _Items oldWidget) {
    super.didUpdateWidget(oldWidget);
    final sameList =
        oldWidget.checklistId == widget.checklistId &&
        oldWidget.taskId == widget.taskId;
    _arrived = sameList ? _shown.difference(_known) : const {};
    _known = _shown;
  }

  @override
  Widget build(BuildContext context) {
    // All drag and drop is handled on each row (see drag_utils.dart): a
    // ReorderableListView would re-animate the list on every data change.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, itemId) in widget.itemIds.indexed)
          if (!widget.waiting.contains(itemId))
            SizeFadeEntrance(
              key: ValueKey('row-${widget.checklistId}-$itemId'),
              animate: _arrived.contains(itemId),
              child: ChecklistItemRow(
                itemId: itemId,
                checklistId: widget.checklistId,
                taskId: widget.taskId,
                index: index,
                section: widget.section,
                onEditingChanged: (isEditing) => widget.onEditingChanged(
                  itemId,
                  widget.section,
                  isEditing: isEditing,
                ),
              ),
            ),
      ],
    );
  }
}

/// A line of the card that does one thing, set on the items' own columns.
/// Under a pointer a line that folds is shaded, like an item; one that acts
/// takes the interactive colour instead.
class _Line extends StatefulWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isOpen,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Whether what the line folds away is showing; null when it folds nothing.
  final bool? isOpen;

  @override
  State<_Line> createState() => _LineState();
}

class _LineState extends State<_Line> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final folds = widget.isOpen != null;
    final ink = _hovered && !folds
        ? tokens.colors.interactive.enabled
        : tokens.colors.text.lowEmphasis;
    return Semantics(
      button: true,
      expanded: widget.isOpen,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (value) => setState(() => _hovered = value),
        hoverColor: folds ? tokens.colors.surface.hover : Colors.transparent,
        child: ChecklistRowFrame(
          leading: AnimatedRotation(
            turns: widget.isOpen ?? false ? 0.5 : 0,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : MotionDurations.short4,
            child: Icon(widget.icon, size: IconSizes.m, color: ink),
          ),
          child: Padding(
            padding: ChecklistRowFrame.textPadding(tokens),
            child: Text(
              widget.label,
              style: tokens.typography.styles.body.bodySmall.copyWith(
                color: ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
