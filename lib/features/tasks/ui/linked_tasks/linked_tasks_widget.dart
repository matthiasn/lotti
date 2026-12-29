import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/cards/ds_edge_action_card.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/linkable_tasks_controller.dart';
import 'package:lotti/features/tasks/state/task_link_groups_controller.dart';
import 'package:lotti/features/tasks/state/task_one_liner_provider.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/edit_link_type_modal.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/link_task_modal.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/task_relationship_sections.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/async_value_settled.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the section's controls by.
abstract final class LinkedTasksKeys {
  static const add = Key('linked-tasks-add');
  static const showAll = Key('linked-tasks-show-all');
}

/// How many linked tasks the card shows before the rest wait behind
/// "Show all".
const _collapsedRows = 5;

/// The task's linked tasks, grouped by what they are to it.
///
/// "Add linked task" on the card's top border names the card and is its one
/// control ([DsEdgeActionCard]): it opens [LinkTaskModal]. Without links there
/// is no card, only that button. Links are changed and removed from the page's
/// "•••" menu, or by a long press or right click on a row.
///
/// Nothing shows while the task has no links *and* no other task exists to
/// link to (see [linkableTasksExistProvider]).
class LinkedTasksWidget extends ConsumerStatefulWidget {
  const new({
    required this.taskId,
    super.key,
  });

  final String taskId;

  @override
  ConsumerState<LinkedTasksWidget> createState() => _LinkedTasksWidgetState();
}

class _LinkedTasksWidgetState extends ConsumerState<LinkedTasksWidget> {
  bool _showAll = false;
  Map<String, String> _lastOneLinersByTaskId = const {};

  @override
  void didUpdateWidget(LinkedTasksWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.taskId != widget.taskId) {
      _showAll = false;
      _lastOneLinersByTaskId = const {};
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskId = widget.taskId;
    final messages = context.messages;
    final groupsAsync = ref.watch(taskLinkGroupsControllerProvider(taskId));
    // Links not read yet are not "no links": the bare button would turn into
    // the card a moment later and push the page down.
    if (!groupsAsync.isSettled) return const SizedBox.shrink();
    final groups = groupsAsync.value ?? TaskLinkGroups.empty;
    final count = groups.totalCount;
    final linkedTaskIds = [
      ...groups.flat.map((entry) => entry.task.meta.id),
      ...groups.typed.map((entry) => entry.task.meta.id),
    ];
    // The last known lines stay while a changed set of ids loads.
    final oneLiners = ref.watch(
      taskOneLinersProvider(TaskOneLinerRequest(linkedTaskIds)),
    );
    if (oneLiners.value case final latest?) {
      _lastOneLinersByTaskId = latest;
    }

    // Nothing to link to, nothing to show: on a first-run install a button
    // for relations between tasks is noise beside the only task there is.
    final canLink =
        ref.watch(linkableTasksExistProvider(taskId)).value ?? false;
    if (count == 0 && !canLink) return const SizedBox.shrink();

    final collapsible = count > _collapsedRows;
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: context.designTokens.spacing.step3,
      ),
      child: DsEdgeActionCard(
        actionKey: LinkedTasksKeys.add,
        label: messages.linkedTasksAdd,
        onTap: () =>
            LinkTaskModal.show(context: context, currentTaskId: taskId),
        child: count == 0
            ? null
            : Semantics(
                container: true,
                explicitChildNodes: true,
                label: '${messages.linkedTasksTitle}, $count',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TaskRelationshipSections(
                      groups: groups,
                      oneLinersByTaskId: _lastOneLinersByTaskId,
                      maxRows: collapsible && !_showAll ? _collapsedRows : null,
                      onEdit: (entry) => editTaskLink(
                        context: context,
                        ref: ref,
                        taskId: taskId,
                        entry: entry,
                      ),
                    ),
                    if (collapsible) ...[
                      const DesignSystemDivider(),
                      DesignSystemButton(
                        key: LinkedTasksKeys.showAll,
                        label: _showAll
                            ? messages.taskLabelsShowFewer
                            : messages.linkedTasksShowAll(count),
                        variant: DesignSystemButtonVariant.tertiary,
                        fullWidth: true,
                        onPressed: () => setState(() => _showAll = !_showAll),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
