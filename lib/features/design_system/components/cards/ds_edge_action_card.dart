import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/chips/ds_edge_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A section card named by its one action: [label] is a pill on the card's
/// top border, in the place and the shape of an agent card's *Update*, and the
/// card has no title of its own.
///
/// Without a [child] there is no card: the pill stands alone, where it would
/// sit on the border, so it stays in place when the first entry brings the
/// card in around it.
///
/// The room above the border belongs to this widget, since Flutter drops taps
/// outside a widget's box. Above [TextScales.large] the pill moves inside the
/// card, where enlarged words have room.
class DsEdgeActionCard extends StatelessWidget {
  const new({
    required this.label,
    required this.onTap,
    this.actionKey,
    this.child,
    super.key,
  });

  /// What the pill says and does, e.g. "New document".
  final String label;
  final VoidCallback onTap;

  /// Key of the pill.
  final Key? actionKey;

  /// The card's content, edge to edge.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final spacing = context.designTokens.spacing;
    final child = this.child;
    final largeText =
        MediaQuery.textScalerOf(context).scale(1) > TextScales.large;
    final pill = _ActionPill(key: actionKey, label: label, onTap: onTap);

    if (child == null) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: spacing.step4),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          heightFactor: 1,
          child: pill,
        ),
      );
    }

    final card = DesignSystemSectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (largeText)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: spacing.step4,
              ).copyWith(top: spacing.step3),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: pill,
              ),
            )
          else
            // Clear of the pill's lower half, so a long title never runs
            // under it.
            SizedBox(height: spacing.step3),
          child,
        ],
      ),
    );

    if (largeText) {
      return Padding(
        padding: EdgeInsets.only(top: spacing.step3),
        child: card,
      );
    }
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: TapTargets.compact / 2),
          child: card,
        ),
        PositionedDirectional(
          top: 0,
          start: spacing.step4,
          end: spacing.step4,
          height: TapTargets.compact,
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FittedBox(fit: BoxFit.scaleDown, child: pill),
          ),
        ),
      ],
    );
  }
}

class _ActionPill extends StatelessWidget {
  const new({required this.label, required this.onTap, super.key});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ink = tokens.colors.interactive.enabled;
    return DsEdgePill(
      onTap: onTap,
      semanticsLabel: label,
      // The section card's own surface, not an agent card's: what the user
      // adds here is theirs.
      fillColor: tokens.colors.background.level02,
      borderColor: tokens.colors.decorative.level02,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: tokens.spacing.step2,
        children: [
          Icon(LottiIcons.add, size: IconSizes.s, color: ink),
          Flexible(
            child: Text(
              label,
              style: tokens.typography.styles.others.caption.copyWith(
                color: ink,
                fontWeight: tokens.typography.weight.semiBold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
