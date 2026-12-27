import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/category_chip.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/theme_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// One row in the Refine right column.
///
/// Mirrors task-agent suggestions: every proposed change is a separate card
/// with accept/reject controls, then collapses into a resolved pill.
class DiffRow extends StatelessWidget {
  const new({
    required this.change,
    required this.decision,
    required this.onAccept,
    required this.onReject,
    this.resolving = false,
    this.acceptLabel,
    this.rejectLabel,
    this.onCategoryTap,
    this.onUndo,
    super.key,
  });

  final PlanDiffChange change;
  final PlanDiffChangeDecision decision;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final bool resolving;

  /// The verdict buttons' words, where Accept and Reject do not say it.
  final String? acceptLabel;
  final String? rejectLabel;

  /// Opens a category choice from the category, while the change waits.
  final VoidCallback? onCategoryTap;

  /// Takes an accepted change back, while that is still possible.
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final decided = decision != PlanDiffChangeDecision.pending;
    final lineThrough =
        change.kind == PlanDiffChangeKind.dropped ||
        decision == PlanDiffChangeDecision.rejected;

    // Once decided, what it was steps back; how it was decided, and the way
    // back, stay in full ink.
    return Container(
      decoration: BoxDecoration(
        color: tokens.colors.background.level02,
        borderRadius: BorderRadius.circular(tokens.radii.l),
        border: Border.all(color: tokens.colors.decorative.level01),
      ),
      padding: EdgeInsets.all(tokens.spacing.step5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Opacity(
            opacity: decided ? 0.55 : 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _ChangeBadge(change: change),
                    SizedBox(width: tokens.spacing.step3),
                    Flexible(
                      child: _Category(
                        change: change,
                        onTap: decided || resolving ? null : onCategoryTap,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: tokens.spacing.step3),
                Text(
                  change.title,
                  // A card title on the task page's tier, the size and weight
                  // of the timeline block it moves.
                  style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                    color: tokens.colors.text.highEmphasis,
                    decoration: lineThrough ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (change.fromStart != null || change.toStart != null) ...[
                  SizedBox(height: tokens.spacing.step2),
                  _TimeChipsRow(change: change),
                ],
                if (change.reason.isNotEmpty) ...[
                  SizedBox(height: tokens.spacing.step2),
                  Text(
                    change.reason,
                    style: tokens.typography.styles.body.bodySmall.copyWith(
                      color: tokens.colors.text.mediumEmphasis,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: tokens.spacing.step4),
          if (decided)
            Wrap(
              spacing: tokens.spacing.step3,
              runSpacing: tokens.spacing.step2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _DecisionPill(decision: decision),
                if (onUndo case final undo?)
                  DesignSystemButton(
                    onPressed: resolving ? null : undo,
                    label: context.messages.designSystemUndoLabel,
                    variant: DesignSystemButtonVariant.tertiary,
                  ),
              ],
            )
          else
            _DecisionButtonRow(
              resolving: resolving,
              onAccept: onAccept,
              onReject: onReject,
              acceptLabel:
                  acceptLabel ?? context.messages.dailyOsNextRefineAccept,
              rejectLabel: rejectLabel ?? context.messages.changeSetSwipeReject,
            ),
        ],
      ),
    );
  }
}

/// The change's category, and — with [onTap] — a choice of another, as the
/// task pages' category crumb offers it.
class _Category extends StatelessWidget {
  const new({required this.change, required this.onTap});

  final PlanDiffChange change;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final chip = CategoryChip(category: change.category);
    final tap = onTap;
    if (tap == null) return chip;
    final tokens = context.designTokens;
    return Semantics(
      button: true,
      label: context.messages.habitCategoryLabel,
      child: InkWell(
        onTap: tap,
        borderRadius: BorderRadius.circular(tokens.radii.s),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: chip),
            Icon(
              LottiIcons.chevronDown,
              size: tokens.typography.lineHeight.caption,
              color: tokens.colors.text.mediumEmphasis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChangeBadge extends StatelessWidget {
  const new({required this.change});

  final PlanDiffChange change;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final accent = _accentColor(context, change.kind);
    return Container(
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(tokens.radii.s),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.step3,
        vertical: 2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_iconFor(change.kind), size: 12, color: accent),
          SizedBox(width: tokens.spacing.step2),
          Text(
            _overlineFor(context, change.kind),
            style: tokens.typography.styles.others.caption.copyWith(
              color: accent,
              fontWeight: tokens.typography.weight.semiBold,
            ),
          ),
        ],
      ),
    );
  }

  Color _accentColor(BuildContext context, PlanDiffChangeKind kind) {
    final tokens = context.designTokens;
    switch (kind) {
      case PlanDiffChangeKind.moved:
        return tokens.colors.alert.info.ink;
      case PlanDiffChangeKind.added:
        return tokens.colors.interactive.enabled;
      case PlanDiffChangeKind.dropped:
        return tokens.colors.text.lowEmphasis;
      case PlanDiffChangeKind.newTask:
        return tokens.colors.interactive.enabled;
    }
  }

  IconData _iconFor(PlanDiffChangeKind kind) {
    switch (kind) {
      case PlanDiffChangeKind.moved:
        return LottiIcons.sort;
      case PlanDiffChangeKind.added:
        return LottiIcons.add;
      case PlanDiffChangeKind.dropped:
        return LottiIcons.close;
      case PlanDiffChangeKind.newTask:
        return LottiIcons.addTask;
    }
  }

  String _overlineFor(BuildContext context, PlanDiffChangeKind kind) {
    switch (kind) {
      case PlanDiffChangeKind.moved:
        return context.messages.dailyOsNextRefineDiffMoved;
      case PlanDiffChangeKind.added:
        return context.messages.dailyOsNextRefineDiffAdded;
      case PlanDiffChangeKind.dropped:
        return context.messages.dailyOsNextRefineDiffDropped;
      case PlanDiffChangeKind.newTask:
        return context.messages.dailyOsNextRefineDiffNewTask;
    }
  }
}

class _DecisionButtonRow extends StatelessWidget {
  const new({
    required this.resolving,
    required this.onAccept,
    required this.onReject,
    required this.acceptLabel,
    required this.rejectLabel,
  });

  final bool resolving;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final String acceptLabel;
  final String rejectLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    if (resolving) {
      return SizedBox(
        height: tokens.spacing.step8,
        child: Align(
          alignment: Alignment.centerLeft,
          child: SizedBox.square(
            dimension: tokens.spacing.step4,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: tokens.colors.interactive.enabled,
            ),
          ),
        ),
      );
    }
    return Wrap(
      spacing: tokens.spacing.step3,
      runSpacing: tokens.spacing.step2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DesignSystemButton(
          onPressed: onReject,
          leadingIcon: LottiIcons.close,
          label: rejectLabel,
          variant: DesignSystemButtonVariant.outlined,
        ),
        DesignSystemButton(
          onPressed: onAccept,
          leadingIcon: LottiIcons.confirm,
          label: acceptLabel,
        ),
      ],
    );
  }
}

class _DecisionPill extends StatelessWidget {
  const new({required this.decision});

  final PlanDiffChangeDecision decision;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final accepted = decision == PlanDiffChangeDecision.accepted;
    final color = accepted
        ? tokens.colors.interactive.enabled
        : tokens.colors.text.lowEmphasis;
    final label = accepted
        ? context.messages.changeSetItemConfirmed
        : context.messages.changeSetItemRejected;
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(tokens.radii.badgesPills),
        border: Border.all(color: color.withValues(alpha: 0.32)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.step4,
        vertical: tokens.spacing.step2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            accepted ? LottiIcons.confirm : LottiIcons.close,
            size: 14,
            color: color,
          ),
          SizedBox(width: tokens.spacing.step2),
          Text(
            label,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeChipsRow extends StatelessWidget {
  const new({required this.change});

  final PlanDiffChange change;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final accent = change.kind == PlanDiffChangeKind.moved
        ? tokens.colors.alert.info.ink
        : tokens.colors.interactive.enabled;
    return Wrap(
      spacing: tokens.spacing.step2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (change.fromStart != null && change.fromEnd != null)
          _TimeChip(
            label: formatClockRange(
              context,
              change.fromStart!,
              change.fromEnd!,
            ),
            color: tokens.colors.text.lowEmphasis,
            strikethrough: true,
          ),
        if (change.fromStart != null && change.toStart != null)
          Icon(
            LottiIcons.forward,
            size: 12,
            color: tokens.colors.text.lowEmphasis,
          ),
        if (change.toStart != null && change.toEnd != null)
          _TimeChip(
            // Until the day ends, as leaving is: only its start says anything.
            label: runsToDayEnd(change.toStart!, change.toEnd!)
                ? context.messages.dailyOsPlanChangeFrom(
                    formatClock(context, change.toStart!),
                  )
                : formatClockRange(context, change.toStart!, change.toEnd!),
            color: accent,
          ),
      ],
    );
  }
}

class _TimeChip extends StatelessWidget {
  const new({
    required this.label,
    required this.color,
    this.strikethrough = false,
  });

  final String label;
  final Color color;
  final bool strikethrough;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.step2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(tokens.radii.s),
      ),
      child: Text(
        label,
        // Times read as everywhere else on the page and the task cards.
        style: tokens.typography.styles.others.caption.copyWith(
          color: color,
          decoration: strikethrough ? TextDecoration.lineThrough : null,
          fontFeatures: numericBadgeFontFeatures,
        ),
      ),
    );
  }
}
