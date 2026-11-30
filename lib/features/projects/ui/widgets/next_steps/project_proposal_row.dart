import 'dart:async';

import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/tools/project_tool_definitions.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposal_row_widgets_part.dart';
import 'package:lotti/features/agents/ui/localized_change_summary.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_inline_action.dart';
import 'package:lotti/features/design_system/components/lists/design_system_swipe_actions.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/projects/ui/widgets/next_steps/project_next_step_row.dart';
import 'package:lotti/features/projects/ui/widgets/showcase/showcase_status_helpers.dart';
import 'package:lotti/features/tasks/ui/widgets/task_showcase_chips.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// One proposed mutation from the project agent inside the AI card.
///
/// Every decision on the card speaks one grammar — labelled actions, never
/// bare glyphs — so a proposal reads the way a recommended step does:
///
/// - a **task the agent wants to create** joins the "Up next" list beside
///   the steps, with the agent's sparkle where a step has its priority and
///   the same *Add task* / *Dismiss*;
/// - a **change to the project itself** — its status — waits under "Needs
///   your OK" as a before → after, with *Apply* / *Keep as is*.
///
/// Both decide by swipe too — right to accept, left to decline. A decided
/// row keeps its place with the shared resolved tag, and an Undo while the
/// decision can still be put back.
class ProjectProposalRow extends StatelessWidget {
  const ProjectProposalRow({
    required this.changeSet,
    required this.itemIndex,
    required this.busy,
    required this.onConfirm,
    required this.onReject,
    this.enabled = true,
    this.canUndo = false,
    this.onUndo,
    this.currentStatusLabel,
    super.key,
  });

  /// Whether [item] proposes a task, the kind that joins "Up next".
  static bool proposesTask(ChangeItem item) =>
      item.toolName == ProjectAgentToolNames.createTask;

  final ChangeSetEntity changeSet;
  final int itemIndex;

  /// The actions give way to a spinner while the decision is being applied.
  final bool busy;
  final Future<void> Function() onConfirm;
  final Future<void> Function() onReject;

  /// `false` keeps the actions visible but inert.
  final bool enabled;

  /// Whether a decided row still offers Undo; [onUndo] puts it back.
  final bool canUndo;
  final VoidCallback? onUndo;

  /// The project's status as it stands, so a status change reads as
  /// before → after. Without it the row falls back to the sentence.
  final String? currentStatusLabel;

  ChangeItem get item => changeSet.items[itemIndex];

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final messages = context.messages;
    final decided = item.status != ChangeItemStatus.pending;
    final task = proposesTask(item);

    final card = ColoredBox(
      color: decided ? ai.subtleWash : ai.row,
      // Measured at the row's full width — the band's content width — so the
      // row and the band agree on compact or wide.
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide =
              constraints.maxWidth >= ProjectNextStepRow.wideBreakpoint;
          // Stacked actions bring their own padded tap targets; a shorter
          // bottom inset keeps the air under the row equal to above it.
          final padding = EdgeInsets.fromLTRB(
            tokens.spacing.step4,
            tokens.spacing.step3,
            tokens.spacing.step4,
            wide ? tokens.spacing.step3 : tokens.spacing.step1,
          );
          final actions = _Actions(row: this, decided: decided, task: task);
          // A narrow task row hangs its actions off the title's edge, as a
          // step does.
          final text = task
              ? _TaskText(
                  item: item,
                  decided: decided,
                  below: wide
                      ? const []
                      // The strip's padded tap targets set it apart.
                      : [actions],
                )
              : _ChangeText(
                  item: item,
                  decided: decided,
                  currentStatusLabel: currentStatusLabel,
                  below: wide ? const [] : [actions],
                );
          return Padding(
            padding: padding,
            child: wide
                ? Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          // The words keep the prose measure; the actions
                          // take the rest of the row beside them.
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: kProseMeasureWidth,
                            ),
                            child: text,
                          ),
                        ),
                      ),
                      SizedBox(width: tokens.spacing.step4),
                      actions,
                    ],
                  )
                : text,
          );
        },
      ),
    );

    final swipeable = enabled && !decided && !busy;
    return DesignSystemSwipeActions(
      swipeKey: ValueKey('project-proposal-swipe-${changeSet.id}:$itemIndex'),
      // The band's list clips the corners; a row is a flat slice of it.
      borderRadius: BorderRadius.zero,
      // A proposed task swipes like a step. A change to the project itself
      // does not swipe at all: it is decided by a deliberate tap, either way.
      startToEnd: swipeable && task
          ? DesignSystemSwipeAction(
              color: ai.accentSoft,
              foregroundColor: ai.accent,
              icon: LottiIcons.add,
              label: messages.projectActionAddTask,
              onTrigger: () => unawaited(onConfirm()),
            )
          : null,
      endToStart: swipeable && task
          ? DesignSystemSwipeAction(
              color: ai.subtleWashStrong,
              foregroundColor: ai.metaText,
              icon: LottiIcons.close,
              label: messages.projectNextStepDismiss,
              onTrigger: () => unawaited(onReject()),
            )
          : null,
      child: card,
    );
  }
}

/// A proposed task, set like a step: the priority it would carry leads, then
/// the title, and under it the agent's sparkle with its description of the
/// work — or, without one, where the task comes from.
class _TaskText extends StatelessWidget {
  const _TaskText({
    required this.item,
    required this.decided,
    required this.below,
  });

  final ChangeItem item;
  final bool decided;

  /// What hangs under the text on the title's edge — a narrow row's actions.
  final List<Widget> below;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final messages = context.messages;
    final rawTitle = item.args['title'];
    // An untitled proposal reads as the summary sentence does for one.
    final title = rawTitle is String && rawTitle.trim().isNotEmpty
        ? rawTitle.trim()
        : messages.agentSummaryCreateTask('?');
    final rawDescription = item.args['description'];
    final description = rawDescription is String ? rawDescription.trim() : '';
    final priority = parseTaskPriority(item.args['priority']);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (priority != null) ...[
          Padding(
            padding: EdgeInsets.only(top: tokens.spacing.step1),
            child: Semantics(
              label: priority.localizedLabel(context),
              child: TaskShowcasePriorityGlyph(priority: priority),
            ),
          ),
          SizedBox(width: tokens.spacing.step3),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: tokens.typography.styles.body.bodyMedium.copyWith(
                  color: decided ? ai.metaText : ai.titleText,
                ),
              ),
              SizedBox(height: tokens.spacing.step1),
              // Said in words, not a glyph: an AI mark inside the AI card
              // would not tell this row from the steps around it.
              Text.rich(
                TextSpan(
                  children: [
                    if (description.isNotEmpty) ...[
                      TextSpan(
                        text: messages.projectProposedTaskTag,
                        style: tokens.typography.styles.body.bodySmall.copyWith(
                          color: ai.accent,
                          fontWeight: tokens.typography.weight.semiBold,
                        ),
                      ),
                      const TextSpan(text: ' · '),
                      TextSpan(text: description),
                    ] else
                      TextSpan(text: messages.projectProposedTaskSubtitle),
                  ],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tokens.typography.styles.body.bodySmall.copyWith(
                  color: ai.bodyText,
                ),
              ),
              ...below,
            ],
          ),
        ),
      ],
    );
  }
}

/// A change to the project: a status change reads "Status  Active →
/// Monitoring"; anything else, or a status change with no current status to
/// compare, reads its sentence.
class _ChangeText extends StatelessWidget {
  const _ChangeText({
    required this.item,
    required this.decided,
    required this.currentStatusLabel,
    required this.below,
  });

  final ChangeItem item;
  final bool decided;
  final String? currentStatusLabel;

  /// What hangs under the text on its edge — a narrow row's actions.
  final List<Widget> below;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final messages = context.messages;
    final ink = decided ? ai.metaText : ai.titleText;
    final body = tokens.typography.styles.body.bodyMedium;
    final before = currentStatusLabel;
    final rawReason = item.args['reason'];
    final reason = rawReason is String ? rawReason.trim() : '';

    final Widget headline;
    if (item.toolName == ProjectAgentToolNames.updateProjectStatus &&
        before != null) {
      final after = localizedProjectStatus(messages, item.args['status']);
      final meta = body.copyWith(color: ai.metaText);
      headline = Semantics(
        label: localizedChangeSummary(messages, item.toolName, item.args),
        excludeSemantics: true,
        // One run of text, so every word sits on the same baseline.
        child: Text.rich(
          TextSpan(
            children: [
              // The field, set as a label in the line's own size, then
              // old → new.
              TextSpan(
                text: messages.aiCardProposalKindStatus,
                style: tokens.typography.styles.body.bodySmall.copyWith(
                  color: ai.metaText,
                ),
              ),
              WidgetSpan(child: SizedBox(width: tokens.spacing.step2)),
              TextSpan(text: before),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: tokens.spacing.step2,
                  ),
                  child: Icon(
                    LottiIcons.forward,
                    size: IconSizes.xs,
                    color: ai.metaText,
                  ),
                ),
              ),
              // The decision reads by weight as well as ink.
              TextSpan(
                text: after,
                style: body.copyWith(
                  color: ink,
                  fontWeight: tokens.typography.weight.semiBold,
                ),
              ),
            ],
          ),
          style: meta,
        ),
      );
    } else {
      headline = Text(
        localizedChangeSummary(messages, item.toolName, item.args) ??
            item.humanSummary,
        style: body.copyWith(color: ink),
      );
    }

    // The target status's own glyph leads, in the slot a step's priority
    // takes, so both lists share one text edge and the new status shows
    // what it is before it is read.
    final target = item.toolName == ProjectAgentToolNames.updateProjectStatus
        ? canonicalProjectStatus(item.args['status']?.toString() ?? '')
        : null;
    final glyph = target == null ? null : projectStatusIconFor(target);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: tokens.spacing.step1),
          child: ExcludeSemantics(
            child: Icon(
              glyph ?? LottiIcons.factCheck,
              size: IconSizes.s,
              color: ai.metaText,
            ),
          ),
        ),
        SizedBox(width: tokens.spacing.step3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              headline,
              if (reason.isNotEmpty) ...[
                SizedBox(height: tokens.spacing.step1),
                Text(
                  reason,
                  style: tokens.typography.styles.body.bodySmall.copyWith(
                    color: ai.bodyText,
                  ),
                ),
              ],
              ...below,
            ],
          ),
        ),
      ],
    );
  }
}

/// The row's labelled decision: Add task / Dismiss for a proposed task,
/// Apply / Keep as is for a change; a spinner while it applies; the resolved
/// tag and Undo once decided.
class _Actions extends StatelessWidget {
  const _Actions({
    required this.row,
    required this.decided,
    required this.task,
  });

  final ProjectProposalRow row;
  final bool decided;
  final bool task;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final messages = context.messages;
    final enabled = row.enabled;

    final List<Widget> children;
    if (decided) {
      children = [
        ResolvedTag(status: row.item.status),
        if (row.canUndo)
          IntrinsicWidth(
            child: DesignSystemInlineAction(
              onTap: enabled ? row.onUndo : null,
              semanticsLabel: messages.designSystemUndoLabel,
              label: messages.designSystemUndoLabel,
              ink: ai.metaText,
              leadingIcon: LottiIcons.undo,
            ),
          ),
      ];
    } else if (row.busy) {
      children = [
        DesignSystemSpinner(size: IconSizes.xs, color: ai.accent),
      ];
    } else {
      final accept = task
          ? messages.projectActionAddTask
          : messages.projectProposalApply;
      final decline = task
          ? messages.projectNextStepDismiss
          : messages.projectProposalKeep;
      children = [
        DesignSystemButton(
          label: accept,
          leadingIcon: task ? LottiIcons.add : LottiIcons.confirm,
          // Changing the project is the one consequential decision on the
          // card, so it is the one primary.
          variant: task
              ? DesignSystemButtonVariant.secondary
              : DesignSystemButtonVariant.primary,
          size: DesignSystemButtonSize.dense,
          tapTargetSize: MaterialTapTargetSize.padded,
          onPressed: enabled ? row.onConfirm : null,
        ),
        // An inline action fills whatever width a Wrap offers; the intrinsic
        // box hands it its own.
        IntrinsicWidth(
          child: DesignSystemInlineAction(
            onTap: enabled ? row.onReject : null,
            semanticsLabel: decline,
            label: decline,
            ink: ai.metaText,
            // The ✕ means Dismiss alone; keeping a project as it is
            // throws nothing away.
            leadingIcon: task ? LottiIcons.close : null,
          ),
        ),
      ];
    }

    return Wrap(
      spacing: tokens.spacing.step3,
      runSpacing: tokens.spacing.step2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
  }
}
