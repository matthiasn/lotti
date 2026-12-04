import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A band of [color] down the leading side of a card: `spacing.step2` wide,
/// the full height of [child], on the right in a right-to-left layout.
///
/// It lies over the child's own padding gutter rather than beside it, so a
/// banded card lays its content out exactly as an unbanded one and a stack of
/// both keeps one text rail; and over the hairline on that side, which it
/// replaces. It does not clip: the card around it does, so the band follows
/// the card's rounded corners only when it sits **inside the card's clip**.
/// It ignores pointers, so a tappable card is tappable on its band.
///
/// A null [color] draws no band and keeps [child] where it is in the tree,
/// so a card whose state resolves later, or changes, gains and loses its band
/// without its content being rebuilt from scratch.
///
/// Two uses, one geometry: a section card's status edge
/// (`DesignSystemSectionCard.accentColor`) and the goal's status on its page's
/// AI summary. The band is decoration — whatever it colours is also said in
/// the card's content.
class DsLeadingBand extends StatelessWidget {
  const DsLeadingBand({
    required this.color,
    required this.child,
    this.bandKey = defaultBandKey,
    super.key,
  });

  /// The band itself, for tests, unless a caller names its own.
  static const Key defaultBandKey = ValueKey('ds-leading-band');

  /// The band's colour; null draws none.
  final Color? color;
  final Widget child;
  final Key bandKey;

  @override
  Widget build(BuildContext context) {
    final color = this.color;
    return Stack(
      // The child's own constraints: the band must not loosen them.
      fit: StackFit.passthrough,
      children: [
        child,
        if (color != null)
          PositionedDirectional(
            key: bandKey,
            start: 0,
            top: 0,
            bottom: 0,
            width: context.designTokens.spacing.step2,
            child: IgnorePointer(child: ColoredBox(color: color)),
          ),
      ],
    );
  }
}
