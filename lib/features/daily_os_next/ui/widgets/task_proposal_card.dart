import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/category_chip.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// A task the planner proposed, waiting for the user's Create or Skip: its
/// category, its title and why, then the verdict's two buttons — or, once it
/// is decided, a pill saying how.
class TaskProposalCard extends StatelessWidget {
  const new({
    required this.proposal,
    required this.onCreate,
    required this.onSkip,
    this.resolving = false,
    this.onCategoryTap,
    super.key,
  });

  final DayTaskProposal proposal;
  final VoidCallback onCreate;
  final VoidCallback onSkip;
  final bool resolving;

  /// Opens a category choice from the category, while the proposal waits.
  final VoidCallback? onCategoryTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final decision = proposal.decision;
    final decided = decision != PlanDiffChangeDecision.pending;
    final reason = proposal.reason ?? '';

    return Opacity(
      opacity: decided ? 0.55 : 1,
      child: Container(
        decoration: BoxDecoration(
          color: tokens.colors.background.level02,
          borderRadius: BorderRadius.circular(tokens.radii.l),
          border: Border.all(color: tokens.colors.decorative.level01),
        ),
        padding: EdgeInsets.all(tokens.spacing.step5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const _NewTaskBadge(),
                SizedBox(width: tokens.spacing.step3),
                Flexible(
                  child: _Category(
                    category: proposal.category,
                    onTap: decided || resolving ? null : onCategoryTap,
                  ),
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.step3),
            Text(
              proposal.title,
              // A card title on the task page's tier.
              style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                color: tokens.colors.text.highEmphasis,
                decoration: decision == PlanDiffChangeDecision.rejected
                    ? TextDecoration.lineThrough
                    : null,
              ),
            ),
            if (reason.isNotEmpty) ...[
              SizedBox(height: tokens.spacing.step2),
              Text(
                reason,
                style: tokens.typography.styles.body.bodySmall.copyWith(
                  color: tokens.colors.text.mediumEmphasis,
                ),
              ),
            ],
            SizedBox(height: tokens.spacing.step4),
            if (decided)
              _DecisionPill(decision: decision)
            else
              _DecisionButtonRow(
                resolving: resolving,
                onCreate: onCreate,
                onSkip: onSkip,
              ),
          ],
        ),
      ),
    );
  }
}

/// The proposed task's category, and — with [onTap] — a choice of another, as the
/// task pages' category crumb offers it.
class _Category extends StatelessWidget {
  const new({required this.category, required this.onTap});

  final DayAgentCategory category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final chip = CategoryChip(category: category);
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

class _NewTaskBadge extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final accent = tokens.colors.interactive.enabled;
    return Container(
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(tokens.radii.s),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.step3,
        vertical: tokens.spacing.step1,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LottiIcons.addTask, size: 12, color: accent),
          SizedBox(width: tokens.spacing.step2),
          Text(
            context.messages.dailyOsNextRefineDiffNewTask,
            style: tokens.typography.styles.others.caption.copyWith(
              color: accent,
              fontWeight: tokens.typography.weight.semiBold,
            ),
          ),
        ],
      ),
    );
  }
}

class _DecisionButtonRow extends StatelessWidget {
  const new({
    required this.resolving,
    required this.onCreate,
    required this.onSkip,
  });

  final bool resolving;
  final VoidCallback onCreate;
  final VoidCallback onSkip;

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
          onPressed: onSkip,
          leadingIcon: LottiIcons.close,
          label: context.messages.dailyOsPlannerTaskProposalSkip,
          variant: DesignSystemButtonVariant.outlined,
        ),
        DesignSystemButton(
          onPressed: onCreate,
          leadingIcon: LottiIcons.confirm,
          label: context.messages.dailyOsPlannerTaskProposalCreate,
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
