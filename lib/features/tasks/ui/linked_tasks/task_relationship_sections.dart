import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/task_link_groups_controller.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/linked_task_row.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/relationship_type_selector.dart';
import 'package:lotti/features/tasks/ui/widgets/task_showcase_palette.dart';
import 'package:lotti/utils/day_agent_capture_helpers.dart';
import 'package:material_ui/material_ui.dart';

/// The [EntryLinkType] a resolved [TaskLinkKind] represents.
EntryLinkType entryLinkTypeForTaskLinkKind(TaskLinkKind kind) {
  switch (kind) {
    case TaskLinkKind.blocks:
      return EntryLinkType.blocks;
    case TaskLinkKind.followsUp:
      return EntryLinkType.followsUp;
    case TaskLinkKind.duplicates:
      return EntryLinkType.duplicates;
    case TaskLinkKind.fixes:
      return EntryLinkType.fixes;
    case TaskLinkKind.supersedes:
      return EntryLinkType.supersedes;
    case TaskLinkKind.basic:
      return EntryLinkType.basic;
  }
}

/// How [entry]'s task belongs to the task its links were read for.
DirectedRelation relationOfTaskLink(TaskLinkEntry entry) => DirectedRelation(
  entryLinkTypeForTaskLinkKind(entry.kind),
  inverse: entry.direction == TaskLinkDirection.incoming,
);

/// The order the groups stand in. "Blocked by" leads: it is the one relation
/// the task header also shows, and the one that decides whether work can
/// start. Plain links close the list.
final List<DirectedRelation> _groupOrder = [
  const DirectedRelation(EntryLinkType.blocks, inverse: true),
  for (final option in relationshipDirectedOptions)
    if (!option.isSymmetric &&
        option != const DirectedRelation(EntryLinkType.blocks, inverse: true))
      option,
  const DirectedRelation(EntryLinkType.basic),
];

/// The linked tasks, each under the heading of what it is to this task
/// ("Blocked by", "Follow-up", …). The heading states the relation in full, so
/// every row renders from one template and carries no caption of its own.
///
/// [maxRows] ends the list early, over all groups together.
class TaskRelationshipSections extends StatelessWidget {
  const new({
    required this.groups,
    required this.onEdit,
    this.oneLinersByTaskId = const {},
    this.maxRows,
    this.tapEdits = false,
    super.key,
  });

  final TaskLinkGroups groups;
  final Map<String, String> oneLinersByTaskId;
  final int? maxRows;

  /// Changes or removes one link: what a long press or a right click on its
  /// row does.
  final ValueChanged<TaskLinkEntry> onEdit;

  /// Whether a tap edits the link too, rather than opening the task.
  final bool tapEdits;

  @override
  Widget build(BuildContext context) {
    final byRelation = <DirectedRelation, List<TaskLinkEntry>>{};
    for (final entry in [...groups.typed, ...groups.flat]) {
      byRelation.putIfAbsent(relationOfTaskLink(entry), () => []).add(entry);
    }

    var left = maxRows ?? groups.totalCount;
    final children = <Widget>[];
    for (final relation in _groupOrder) {
      final entries = byRelation[relation];
      if (entries == null || left <= 0) continue;
      // Accented only while something is actually blocking: a closed blocker
      // releases the dependent (ADR 0042 §4).
      final blocked =
          relation == _groupOrder.first &&
          entries.any((entry) => !isClosedTask(entry.task));
      if (children.isNotEmpty) children.add(const DesignSystemDivider());
      children.add(
        LinkedTaskSectionHeader(
          title: directedRelationLabel(context, relation),
          accent: blocked ? TaskShowcasePalette.warning(context) : null,
          tightTop: children.isEmpty,
        ),
      );
      for (final entry in entries.take(left)) {
        children.add(
          LinkedTaskRow(
            key: ValueKey(entry.linkId),
            data: LinkedTaskRowData(
              task: entry.task,
              oneLiner: oneLinersByTaskId[entry.task.meta.id],
            ),
            onOpen: tapEdits ? () => onEdit(entry) : null,
            onEdit: () => onEdit(entry),
          ),
        );
      }
      left -= entries.length;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}

/// The heading of one group of linked tasks, on the card and in the blocker
/// picker.
class LinkedTaskSectionHeader extends StatelessWidget {
  const new({
    required this.title,
    this.accent,
    this.tightTop = false,
    this.leadingRailWidth,
    super.key,
  });

  final String title;

  /// Set on the first section, which the card already keeps clear of its top
  /// edge.
  final bool tightTop;

  /// Tints the label and adds a leading glyph. Deliberately the only colour
  /// on the card: rows stay neutral so a single accented header reads as
  /// signal rather than as one more competing hue.
  final Color? accent;

  /// Width of the reserved glyph column. Defaults to the card's own leading
  /// rail; the picker sheets reserve a wider one, and without matching it the
  /// header sits left of the rows it labels instead of on their edge.
  final double? leadingRailWidth;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final accent = this.accent;
    final label = Text(
      title,
      // Long localized phrases ("Replaced by" and its translations) must
      // ellipsize rather than overflow once the glyph column and both step5
      // insets are taken off a phone-width card.
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      // Overline, not caption+w600: its tracking is what distinguishes a
      // section eyebrow from row metadata at the same size, and it removes an
      // off-ramp weight override. Medium, not high: the titles beneath own the
      // card's brightest ink, and three roles tied at #FFFFFF read as one flat
      // plane no matter how the sizes rank.
      // Never the accent: the ⊘ glyph beside it already carries the blocked
      // semantic in a shape no status glyph uses, and amber text here sits a
      // hue apart from an On Hold row's own orange — close enough to read as
      // the same thing while meaning something else.
      style: tokens.typography.styles.others.overline.copyWith(
        color: tokens.colors.text.mediumEmphasis,
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.step5,
        // Bound to the rows below it, not floated between two sections, and
        // only just: the gap below the label is the step1 here plus the row's
        // own step3 top padding, so a step4 above clears it by the smallest
        // margin that still groups the label downward. Anything larger (this
        // was step7 between sections) stopped reading as a tighter-than-below
        // gap and started reading as empty card.
        tightTop ? tokens.spacing.step2 : tokens.spacing.step4,
        tokens.spacing.step5,
        tokens.spacing.step1,
      ),
      // The accent glyph occupies a reserved column that plain headers leave
      // empty, so every section label starts on the same left rail rather
      // than the accented one sitting alone off-grid.
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: leadingRailWidth ?? tokens.spacing.step5,
            child: accent == null
                ? null
                : Icon(
                    LottiIcons.block,
                    size: tokens.spacing.step5,
                    color: accent,
                  ),
          ),
          // Same gap DesignSystemListItem puts after its leading slot, so the
          // header label lands on the row title's left edge instead of near it.
          SizedBox(width: tokens.spacing.step3),
          Flexible(child: label),
        ],
      ),
    );
  }
}
