import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/cards/ds_edge_action_card.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/components/ds_dashed_border.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/linked_task_draft_controller.dart';
import 'package:lotti/features/tasks/state/task_link_groups_controller.dart';
import 'package:lotti/features/tasks/state/task_one_liner_provider.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/edit_link_type_modal.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/link_task_modal.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/task_relationship_sections.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the section's controls by.
abstract final class LinkedTasksKeys {
  static const add = Key('linked-tasks-add');
  static const showAll = Key('linked-tasks-show-all');
  static const draft = Key('linked-tasks-draft');
  static const removeDraft = Key('linked-tasks-remove-draft');
}

/// How many linked tasks the card shows before the rest wait behind
/// "Show all".
const _collapsedRows = 5;

/// The task's linked tasks, grouped by what they are to it.
///
/// "Add linked task" on the card's top border names the card and is its one
/// control ([DsEdgeActionCard]): it opens [LinkTaskModal]. Links are changed
/// and removed from the page's "•••" menu, or by a long press or right click
/// on a row.
///
/// Without links nothing shows: the first is added from the "Add" sheet. An
/// empty linked task added there ([linkedTaskDraftProvider]) is the last row
/// until a link takes its place or the user removes it.
class LinkedTasksWidget extends ConsumerStatefulWidget {
  const new({
    required this.taskId,
    this.draftFocusKey,
    super.key,
  });

  final String taskId;

  /// Marks the empty linked task, for the page to scroll to.
  final GlobalKey? draftFocusKey;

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
    final groups =
        ref.watch(taskLinkGroupsControllerProvider(taskId)).value ??
        TaskLinkGroups.empty;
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

    final hasDraft = ref.watch(linkedTaskDraftProvider(taskId));
    if (count == 0 && !hasDraft) return const SizedBox.shrink();

    Future<void> addLink() =>
        LinkTaskModal.show(context: context, currentTaskId: taskId);

    final collapsible = count > _collapsedRows;
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: context.designTokens.spacing.step3,
      ),
      child: DsEdgeActionCard(
        actionKey: LinkedTasksKeys.add,
        label: messages.linkedTasksAdd,
        onTap: addLink,
        child: Semantics(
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
              if (hasDraft) ...[
                if (count > 0) const DesignSystemDivider(),
                _DraftRow(
                  key: widget.draftFocusKey,
                  onTap: addLink,
                  onRemove: ref
                      .read(linkedTaskDraftProvider(taskId).notifier)
                      .remove,
                ),
              ],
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

/// A linked task still to be named or picked: a row like the others, with a
/// dashed mark where a task has its status. Tapping it opens the sheet again.
class _DraftRow extends StatelessWidget {
  const new({required this.onTap, required this.onRemove, super.key});

  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    const size = DesignSystemListItemSize.small;
    // The list item adds its padding and its border to its words.
    final rowInset =
        DesignSystemListItem.verticalInset(tokens, size) + tokens.spacing.step1;
    // Laid over the row, not beside its words: there the button's tap target
    // and the row's own padding would add up to a row half as tall again.
    return Stack(
      alignment: AlignmentDirectional.centerEnd,
      children: [
        DesignSystemListItem(
          key: LinkedTasksKeys.draft,
          size: size,
          onTap: onTap,
          titleContent: Container(
            constraints: BoxConstraints(
              minHeight: TapTargets.minimum - 2 * rowInset,
            ),
            alignment: AlignmentDirectional.centerStart,
            padding: const EdgeInsetsDirectional.only(end: TapTargets.minimum),
            child: Text(
              context.messages.linkedTasksAddHint,
              style: tokens.typography.styles.body.bodySmall.copyWith(
                color: tokens.colors.text.lowEmphasis,
              ),
            ),
          ),
          leading: DsDashedBorder(
            color: tokens.colors.text.lowEmphasis,
            radius: tokens.radii.badgesPills,
            strokeWidth: BorderWidths.emphasis,
            child: const SizedBox.square(dimension: IconSizes.s),
          ),
        ),
        DesignSystemIconAction(
          key: LinkedTasksKeys.removeDraft,
          icon: LottiIcons.close,
          tooltip: context.messages.linkedTasksRemove,
          onPressed: onRemove,
        ),
      ],
    );
  }
}
