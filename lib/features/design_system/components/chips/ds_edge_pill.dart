import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:material_ui/material_ui.dart';

/// A pill that sits on the top border of a card, centred on the line: the
/// card's own fill and border, so it reads as part of the outline. An agent
/// card's unless [fillColor] and [borderColor] name another card's.
///
/// It draws [height] high inside a [TapTargets.compact] box, so a tappable
/// pill keeps its full target while the edge stays slim. The box is part of
/// the layout: the host has to leave room for it above the border, or taps on
/// its upper half are lost.
class DsEdgePill extends StatelessWidget {
  const new({
    required this.child,
    this.onTap,
    this.semanticsLabel,
    this.liveRegion = false,
    this.height = DsPill.height,
    this.padding,
    this.fillColor,
    this.borderColor,
    super.key,
  });

  final Widget child;

  /// Makes the whole pill one control. Null for a pill that only informs, or
  /// that holds controls of its own.
  final VoidCallback? onTap;

  /// What the pill is for a screen reader, in place of its visible text.
  final String? semanticsLabel;

  /// Announces the pill when it appears or changes.
  final bool liveRegion;

  /// The visible height; larger text grows it.
  final double height;

  /// The inset of [child]; the pill's own when null.
  final EdgeInsetsGeometry? padding;

  /// The fill of the card it sits on; an agent card's when null.
  final Color? fillColor;

  /// The pill's outline; an agent card's edge when null.
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final radius = BorderRadius.circular(tokens.radii.badgesPills);
    final slack = (TapTargets.compact - height) / 2;
    Widget pill({required bool highlighted}) => ConstrainedBox(
      constraints: const BoxConstraints(minHeight: TapTargets.compact),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            top: slack,
            bottom: slack,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fillColor ?? dsCardSurface(context),
                borderRadius: radius,
                border: Border.all(
                  color: borderColor ?? tokens.colors.aiCard.edge,
                  // Hover, focus and press answer on the pill's own outline.
                  width: highlighted
                      ? BorderWidths.emphasis
                      : BorderWidths.hairline,
                ),
              ),
            ),
          ),
          Padding(
            padding:
                padding ??
                EdgeInsets.symmetric(
                  horizontal: tokens.spacing.step3,
                  vertical: slack,
                ),
            child: child,
          ),
        ],
      ),
    );
    final onTap = this.onTap;
    final label = semanticsLabel;
    if (onTap == null) {
      return label == null && !liveRegion
          ? pill(highlighted: false)
          : Semantics(
              container: true,
              label: label,
              liveRegion: liveRegion,
              excludeSemantics: label != null,
              child: pill(highlighted: false),
            );
    }
    return Semantics(
      container: true,
      button: true,
      label: label,
      liveRegion: liveRegion,
      // Its own tap: the excluded ink would otherwise take it along.
      onTap: onTap,
      excludeSemantics: label != null,
      child: DsQuietInk(
        onTap: onTap,
        borderRadius: radius,
        builder: (context, highlighted) => pill(highlighted: highlighted),
      ),
    );
  }
}
