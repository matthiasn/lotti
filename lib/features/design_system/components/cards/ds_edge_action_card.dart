import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/chips/ds_edge_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/themes/theme.dart' show numericBadgeFontFeatures;
import 'package:material_ui/material_ui.dart';

/// A section card named by its one action: [label] is a pill on the card's
/// top border, in the place and the shape of an agent card's *Update*, and the
/// card has no title of its own.
///
/// Without a [child] there is no card: the pill stands alone, where it would
/// sit on the border, so it stays in place when the first entry brings the
/// card in around it.
///
/// A card that has a name of its own wears it as the [label], with [leading]
/// and [detail] around it; the pill then opens what can be done with the card.
///
/// The room above the border belongs to this widget, since Flutter drops taps
/// outside a widget's box. Above [TextScales.large] the pill moves inside the
/// card, where enlarged words have room.
class DsEdgeActionCard extends StatelessWidget {
  const new({
    required this.label,
    required this.onTap,
    this.actionKey,
    this.leading,
    this.detail,
    this.semanticsLabel,
    this.childClearsPill = false,
    this.child,
    super.key,
  });

  /// What the pill says and does, e.g. "New document".
  final String label;
  final VoidCallback onTap;

  /// Stands in for the plus before the [label].
  final Widget? leading;

  /// A short, quiet addition after the [label], such as a count. The label
  /// gives way to it when room runs out.
  final String? detail;

  /// What a screen reader says for the pill; the [label] when null.
  final String? semanticsLabel;

  /// Key of the pill.
  final Key? actionKey;

  /// Whether [child] keeps its own words clear of the pill's lower half, so
  /// that it can start at the card's top edge: a first row whose hover fill is
  /// then flush with the border. Otherwise a strip above [child] keeps it clear.
  final bool childClearsPill;

  /// The card's content, edge to edge.
  final Widget? child;

  /// Whether the pill stands inside the card, above the child, rather than on
  /// the card's border.
  static bool isPillInside(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1) > TextScales.large;

  @override
  Widget build(BuildContext context) {
    final spacing = context.designTokens.spacing;
    final child = this.child;
    final largeText = isPillInside(context);
    final pill = _ActionPill(
      key: actionKey,
      label: label,
      onTap: onTap,
      leading: leading,
      detail: detail,
      semanticsLabel: semanticsLabel,
    );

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
          else if (!childClearsPill)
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
            // A name the user wrote ends early; our own words shrink.
            child: leading == null
                ? FittedBox(fit: BoxFit.scaleDown, child: pill)
                : pill,
          ),
        ),
      ],
    );
  }
}

class _ActionPill extends StatelessWidget {
  const new({
    required this.label,
    required this.onTap,
    this.leading,
    this.detail,
    this.semanticsLabel,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final Widget? leading;
  final String? detail;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ink = tokens.colors.interactive.enabled;
    final style = tokens.typography.styles.others.caption;
    return DsEdgePill(
      onTap: onTap,
      semanticsLabel: semanticsLabel ?? label,
      // The section card's own surface, not an agent card's: what the user
      // adds here is theirs.
      fillColor: tokens.colors.background.level02,
      borderColor: tokens.colors.decorative.level02,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: tokens.spacing.step2,
        children: [
          leading ?? Icon(LottiIcons.add, size: IconSizes.s, color: ink),
          Flexible(
            child: Text(
              label,
              maxLines: leading == null ? null : 1,
              overflow: leading == null ? null : TextOverflow.ellipsis,
              style: style.copyWith(
                color: ink,
                fontWeight: tokens.typography.weight.semiBold,
              ),
            ),
          ),
          if (detail case final detail?)
            Text(
              detail,
              style: style.copyWith(
                color: tokens.colors.text.mediumEmphasis,
                fontFeatures: numericBadgeFontFeatures,
              ),
            ),
        ],
      ),
    );
  }
}
