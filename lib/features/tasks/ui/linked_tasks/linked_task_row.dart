import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/components/task_list_items/design_system_task_status_glyph.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/ui/utils.dart';
import 'package:lotti/features/tasks/util/task_navigation.dart';
import 'package:material_ui/material_ui.dart';

/// One row's content: the other task in the link.
///
/// Deliberately just the task — direction and relationship kind are stated by
/// the section header the row sits under, never repeated per row.
class LinkedTaskRowData {
  const new({required this.task, this.oneLiner});

  final Task task;
  final String? oneLiner;
}

/// A linked task: its status, its title and, where an agent wrote one, its
/// short summary in the agent's violet, on up to three lines. Tapping it opens
/// the task.
class LinkedTaskRow extends StatelessWidget {
  const new({
    required this.data,
    this.onOpen,
    this.onEdit,
    this.isUnderHeading = false,
    super.key,
  });

  final LinkedTaskRowData data;

  /// Overrides what tapping the row does. Null keeps the default — open the
  /// linked task's detail view. Supplied by surfaces that must dismiss
  /// themselves first: navigating from inside a modal otherwise lands behind
  /// the barrier, and the tap reads as doing nothing at all.
  final VoidCallback? onOpen;

  /// What a long press or a right click does: the quick way to change or
  /// remove the link.
  final VoidCallback? onEdit;

  /// Set on the first row of a group, which sits close under its heading.
  final bool isUnderHeading;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final task = data.task;
    final oneLiner = data.oneLiner;
    final hasOneLiner = oneLiner != null && oneLiner.isNotEmpty;
    final statusLabel = taskLabelFromStatusString(
      task.data.status.toDbString,
      context,
    );

    return GestureDetector(
      onLongPress: onEdit,
      onSecondaryTap: onEdit,
      child: DesignSystemListItem(
        onTap:
            onOpen ??
            () => openLinkedTaskDetail(context: context, taskId: task.id),
        titleContent: Text(
          task.data.title,
          style: tokens.typography.styles.subtitle.subtitle2.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
        titleMaxLines: null,
        size: DesignSystemListItemSize.small,
        topPadding: isUnderHeading ? tokens.spacing.step1 : null,
        semanticsLabel: [
          task.data.title,
          if (hasOneLiner) oneLiner,
          statusLabel,
        ].join(', '),
        leading: StatusGlyph(
          status: task.data.status,
          tooltip: statusLabel,
        ),
        subtitle: hasOneLiner ? oneLiner : null,
        subtitleMaxLines: 3,
        subtitleEmphasis: tokens.colors.aiCard.accent,
      ),
    );
  }
}

/// A task's status mark, shared by every linked-task row and the task picker;
/// [tooltip] names the status.
class StatusGlyph extends StatelessWidget {
  const new({required this.status, this.tooltip, super.key});

  final TaskStatus status;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final glyph = DesignSystemTaskStatusGlyph(status: status);
    final message = tooltip;
    if (message == null) return glyph;
    return Tooltip(
      message: message,
      excludeFromSemantics: true,
      child: glyph,
    );
  }
}
