import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/tools/project_tool_definitions.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_inline_action.dart';
import 'package:lotti/features/design_system/components/lists/design_system_swipe_actions.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/ui/widgets/task_showcase_chips.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// What the row is doing right now, layered over the step's durable outcome:
/// [busy] and [failed] are transient states of the current attempt, the rest
/// mirror `projectNextStepOutcome`.
///
/// There is no dismissed state: a dismissed step leaves the list the moment it
/// is dismissed and is shown — and undone — from the band's history instead.
enum ProjectNextStepRowState { pending, busy, added, done, failed }

/// One recommended next step inside the project AI card's "Up next" list.
///
/// The priority leads as a glyph, so the list ranks at a glance without a
/// line of its own, and the rationale is kept to a line (two on a phone).
/// The row draws no frame of its own: the band groups its rows in one list
/// with hairlines between them. The title, rationale and priority stay put
/// whatever happens to the step; only the action strip changes. A pending step offers one labelled primary
/// (**Add task**) and one labelled secondary (**Dismiss**), never a bare
/// glyph. A step that produced something keeps its place with a quiet tag —
/// *Added* with a link to the task, or *Done* — and, while the decision is
/// still reversible, an Undo. A dismissed step is not rendered at all; the
/// band removes it and keeps it in its history. A failed attempt shows what
/// went wrong under the controls and offers Retry instead of leaving the row
/// blank.
///
/// Above [wideBreakpoint] the strip sits beside the text; below it the strip
/// stacks under the text so a phone title keeps the full row width instead
/// of wrapping around a control rail.
class ProjectNextStepRow extends StatelessWidget {
  const ProjectNextStepRow({
    required this.step,
    required this.state,
    this.enabled = true,
    this.canUndo = false,
    this.failureMessage,
    this.onAddTask,
    this.onDismiss,
    this.onUndo,
    this.onOpenTask,
    super.key,
  });

  /// Content width from which the action strip sits beside the text.
  static const double wideBreakpoint = 560;

  final ProjectRecommendationEntity step;
  final ProjectNextStepRowState state;

  /// Disables every control without hiding it — the host passes `false`
  /// while the page runs a mutation of its own.
  final bool enabled;

  /// Whether the decided step still offers Undo.
  final bool canUndo;

  /// Shown under the controls in the [ProjectNextStepRowState.failed] state;
  /// falls back to the generic creation failure copy.
  final String? failureMessage;

  /// Add task, and Retry after a failure. Null in the failed state means the
  /// failure is final — the step was consumed — so no Retry is offered.
  final VoidCallback? onAddTask;
  final VoidCallback? onDismiss;
  final VoidCallback? onUndo;
  final VoidCallback? onOpenTask;

  bool get _decided => switch (state) {
    ProjectNextStepRowState.added || ProjectNextStepRowState.done => true,
    ProjectNextStepRowState.pending ||
    ProjectNextStepRowState.busy ||
    ProjectNextStepRowState.failed => false,
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final rationale = step.rationale?.trim() ?? '';
    final priority = parseTaskPriority(step.priority);

    // Everything under the title — rationale, and on a narrow row the actions
    // and a failure — hangs off the title's edge, so the row has one left
    // edge after its glyph.
    Widget text({required List<Widget> below}) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (priority != null) ...[
          Padding(
            // Centred on the title's first line.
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
                step.title,
                style: tokens.typography.styles.body.bodyMedium.copyWith(
                  color: ai.titleText,
                ),
              ),
              if (rationale.isNotEmpty) ...[
                SizedBox(height: tokens.spacing.step1),
                Text(
                  rationale,
                  // The why is what earns the action: two lines of it at
                  // every width, never cut mid-clause on one.
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.styles.body.bodySmall.copyWith(
                    // Body ink: the reason is content, not chrome like Dismiss.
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
    final actions = _ActionStrip(row: this);
    final failure = state == ProjectNextStepRowState.failed
        ? _FailureLine(
            message:
                failureMessage ?? context.messages.projectNextStepCreateFailed,
          )
        : null;

    final card = ColoredBox(
      color: _decided ? ai.subtleWash : ai.row,
      // Measured at the row's full width — the band's content width — so the
      // row and the band agree on compact or wide.
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= wideBreakpoint;
          // Stacked actions bring their own padded tap targets; a shorter
          // bottom inset keeps the air under the row equal to above it.
          final padding = EdgeInsets.fromLTRB(
            tokens.spacing.step4,
            tokens.spacing.step3,
            tokens.spacing.step4,
            wide ? tokens.spacing.step3 : tokens.spacing.step1,
          );
          final failureBelow = [
            if (failure != null) ...[
              SizedBox(height: tokens.spacing.step2),
              failure,
            ],
          ];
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
                            child: text(below: failureBelow),
                          ),
                        ),
                      ),
                      SizedBox(width: tokens.spacing.step4),
                      actions,
                    ],
                  )
                : text(
                    // No spacer: the strip's padded tap targets already set it
                    // apart from the reason.
                    below: [
                      actions,
                      ...failureBelow,
                    ],
                  ),
          );
        },
      ),
    );

    // On touch a pending row also decides by swipe — right to add the task,
    // left to dismiss — with the action named on the band it reveals, through
    // the same shared mechanic the proposal rows use.
    final swipeable = enabled && state == ProjectNextStepRowState.pending;
    final messages = context.messages;
    return DesignSystemSwipeActions(
      swipeKey: ValueKey('project-next-step-swipe-${step.id}'),
      // The band's list clips the corners; a row is a flat slice of it.
      borderRadius: BorderRadius.zero,
      startToEnd: !swipeable || onAddTask == null
          ? null
          : DesignSystemSwipeAction(
              color: ai.accentSoft,
              foregroundColor: ai.accent,
              icon: LottiIcons.add,
              label: messages.projectActionAddTask,
              onTrigger: onAddTask!,
            ),
      endToStart: !swipeable || onDismiss == null
          ? null
          : DesignSystemSwipeAction(
              color: ai.subtleWashStrong,
              foregroundColor: ai.metaText,
              icon: LottiIcons.close,
              label: messages.projectNextStepDismiss,
              onTrigger: onDismiss!,
            ),
      child: card,
    );
  }
}

class _ActionStrip extends StatelessWidget {
  const _ActionStrip({required this.row});

  final ProjectNextStepRow row;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final messages = context.messages;
    final enabled = row.enabled;

    Widget addButton(String label, IconData icon) => DesignSystemButton(
      label: label,
      leadingIcon: icon,
      variant: DesignSystemButtonVariant.secondary,
      size: DesignSystemButtonSize.dense,
      tapTargetSize: MaterialTapTargetSize.padded,
      onPressed: enabled ? row.onAddTask : null,
    );
    // An inline action aligns itself and fills whatever width a Wrap offers,
    // which would push every neighbour onto the next run; the intrinsic box
    // hands it its own width instead.
    final dismiss = IntrinsicWidth(
      child: DesignSystemInlineAction(
        onTap: enabled ? row.onDismiss : null,
        semanticsLabel: messages.projectNextStepDismiss,
        label: messages.projectNextStepDismiss,
        ink: ai.metaText,
        leadingIcon: LottiIcons.close,
      ),
    );
    final undo = IntrinsicWidth(
      child: DesignSystemInlineAction(
        onTap: enabled ? row.onUndo : null,
        semanticsLabel: messages.designSystemUndoLabel,
        label: messages.designSystemUndoLabel,
        ink: ai.metaText,
        leadingIcon: LottiIcons.undo,
      ),
    );

    final children = switch (row.state) {
      ProjectNextStepRowState.pending => [
        addButton(messages.projectActionAddTask, LottiIcons.add),
        dismiss,
      ],
      ProjectNextStepRowState.failed => [
        if (row.onAddTask != null)
          addButton(messages.projectNextStepRetry, LottiIcons.refresh),
        dismiss,
      ],
      ProjectNextStepRowState.busy => [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DesignSystemSpinner(size: IconSizes.xs, color: ai.accent),
            SizedBox(width: tokens.spacing.step3),
            Text(
              messages.projectNextStepCreating,
              style: tokens.typography.styles.others.caption.copyWith(
                color: ai.metaText,
              ),
            ),
          ],
        ),
      ],
      ProjectNextStepRowState.added => [
        _OutcomeTag(
          icon: LottiIcons.confirm,
          iconColor: ai.accent,
          label: messages.projectNextStepAdded,
        ),
        IntrinsicWidth(
          child: DesignSystemInlineAction(
            onTap: enabled ? row.onOpenTask : null,
            semanticsLabel: messages.projectNextStepOpenTask,
            label: messages.projectNextStepOpenTask,
            trailingIcon: LottiIcons.chevronRight,
            ink: tokens.colors.interactive.enabled,
          ),
        ),
        if (row.canUndo) undo,
      ],
      ProjectNextStepRowState.done => [
        _OutcomeTag(
          icon: LottiIcons.confirm,
          iconColor: ai.accent,
          label: messages.projectNextStepDone,
        ),
        if (row.canUndo) undo,
      ],
    };

    return Wrap(
      spacing: tokens.spacing.step3,
      runSpacing: tokens.spacing.step2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
  }
}

/// The quiet history tag a decided row keeps: glyph plus a plain word, never
/// colour alone, in the same register as the task agent's resolved tag.
class _OutcomeTag extends StatelessWidget {
  const _OutcomeTag({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: IconSizes.xs, color: iconColor),
          SizedBox(width: tokens.spacing.step2),
          Text(
            label,
            style: tokens.typography.styles.others.caption.copyWith(
              color: ai.metaText,
              fontWeight: tokens.typography.weight.semiBold,
            ),
          ),
        ],
      ),
    );
  }
}

class _FailureLine extends StatelessWidget {
  const _FailureLine({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ink = tokens.colors.alert.error.ink;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: tokens.spacing.step1),
            child: Icon(LottiIcons.warning, size: IconSizes.xs, color: ink),
          ),
          SizedBox(width: tokens.spacing.step2),
          Expanded(
            child: Text(
              message,
              style: tokens.typography.styles.others.caption.copyWith(
                color: ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
