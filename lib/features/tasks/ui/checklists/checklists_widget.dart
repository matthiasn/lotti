import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/motion/size_fade_entrance.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/tasks/state/checklist_controller.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_card_wrapper.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_sheets.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:material_ui/material_ui.dart';

/// A task's checklists, one card each. A task without one shows nothing here:
/// the first is added from the "Add" sheet.
///
/// A checklist just added on this device ([TaskFocusTarget.newChecklist])
/// opens ready to type in.
class ChecklistsWidget extends ConsumerStatefulWidget {
  const new({
    required this.entryId,
    required this.task,
    this.newChecklistFocusKey,
    super.key,
  });

  final String entryId;
  final Task task;

  /// Marks where the checklist just added starts, for the page to scroll to.
  final GlobalKey? newChecklistFocusKey;

  @override
  ConsumerState<ChecklistsWidget> createState() => _ChecklistsWidgetState();
}

class _ChecklistsWidgetState extends ConsumerState<ChecklistsWidget> {
  Set<String> _known = {};
  final Set<String> _arrived = {};

  /// The checklist just added, which opens ready to type in.
  String? _justAdded;
  bool _isAdding = false;

  @override
  void initState() {
    super.initState();
    _known = _idsOf(widget.task);
  }

  @override
  void didUpdateWidget(covariant ChecklistsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final current = _idsOf(widget.task);
    if (oldWidget.entryId != widget.entryId ||
        oldWidget.task.id != widget.task.id) {
      _arrived.clear();
      _justAdded = null;
    } else {
      _arrived.addAll(current.difference(_known));
    }
    _known = current;
  }

  Set<String> _idsOf(Task task) => {...?task.data.checklistIds};

  Future<void> _add(Task task) async {
    // A second tap while the first is being stored adds no second checklist.
    if (_isAdding) return;
    _isAdding = true;
    try {
      await ref.read(entryCreationServiceProvider).createChecklist(task: task);
    } finally {
      _isAdding = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(taskFocusControllerProvider(widget.task.id), (_, intent) {
      if (intent?.target == TaskFocusTarget.newChecklist) {
        setState(() => _justAdded = intent?.entryId);
      }
    });
    final provider = entryControllerProvider(widget.entryId);
    final task = ref.watch(provider).value?.entry;
    if (task is! Task) return const SizedBox.shrink();

    final checklists = <ReorderEntry>[];
    for (final id in task.data.checklistIds ?? const <String>[]) {
      final title = ref.watch(
        checklistControllerProvider((
          id: id,
          taskId: widget.task.id,
        )).select((checklist) => checklist.value?.data.title),
      );
      // The task may still list a checklist that is gone.
      if (title != null) checklists.add((id: id, label: title));
    }

    if (checklists.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (:id, label: _) in checklists) ...[
          if (id == _justAdded)
            SizedBox.shrink(key: widget.newChecklistFocusKey),
          // Keyed by the checklist alone, so adding or reordering one keeps
          // every other card's state.
          SizeFadeEntrance(
            key: ValueKey('checklist-$id-${widget.entryId}'),
            animate: _arrived.contains(id),
            child: ChecklistCardWrapper(
              entryId: id,
              categoryId: task.categoryId,
              taskId: widget.task.id,
              startAdding: id == _justAdded,
              onAddChecklist: () => _add(task),
              onReorderChecklists: checklists.length < 2
                  ? null
                  : () => showReorderSheet(
                      context: context,
                      title: context.messages.checklistsReorder,
                      entries: checklists,
                      onReorder: ref
                          .read(provider.notifier)
                          .updateChecklistOrder,
                    ),
            ),
          ),
        ],
      ],
    );
  }
}
