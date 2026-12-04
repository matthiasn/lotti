import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Flat card surface for content sections rendered on a page canvas.
///
/// Solid `background.level02`, `radii.l` corners, a `decorative.level01`
/// hairline border, no shadow and no gradient — the same treatment the task
/// and logbook list rows use, so a detail page built from these reads as the
/// same material as the list beside it.
///
/// Unlike `dsCardSurface` this does not swap levels by brightness: it is always
/// `level02`. That is deliberate — it preserves the established detail-page
/// appearance in both themes.
///
/// Lives in the design-system layer rather than in a feature so detail pages
/// can share one section surface without depending on another feature's
/// palette.
///
/// [accentColor] stands a status edge along the card's leading side: a
/// `spacing.step2` rail the full height of the card, clipped by its rounded
/// corners. It says which state a card among its siblings is in before any
/// of its words are read, and leaves the fill alone — the card stays the one
/// neutral surface. The edge is decoration: the state it colours must also be
/// said in the card's content.
class DesignSystemSectionCard extends StatelessWidget {
  const DesignSystemSectionCard({
    required this.child,
    this.onTap,
    this.padding,
    this.margin,
    this.accentColor,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets? padding;
  final EdgeInsets? margin;

  /// The colour of the leading status edge; null draws none.
  final Color? accentColor;

  /// The leading status edge, for tests.
  static const Key accentEdgeKey = ValueKey('ds-section-card-accent-edge');

  /// The card's surface, radius and hairline as one decoration, for a
  /// section that has to be a sliver (a lazily built list inside a card)
  /// and so cannot be a child of this widget — `DecoratedSliver` takes the
  /// same decoration and the two stay indistinguishable.
  static BoxDecoration decoration(DsTokens tokens) => BoxDecoration(
    color: tokens.colors.background.level02,
    borderRadius: BorderRadius.circular(tokens.radii.l),
    border: Border.all(color: tokens.colors.decorative.level01),
  );

  /// The height of a section card's title row when it carries controls: the
  /// title's line with `step4` above and below it, flush with the card's top.
  ///
  /// A row without controls is just the title under `step4` of padding; this
  /// keeps the title at that same `step4` when a button or menu sits beside
  /// it. Centred in a row of their own height, a 36pt button pushed the
  /// title 8pt lower and a 48pt menu 14pt, so every card's heading sat at a
  /// different depth. Controls are centred on the title's line and capped at
  /// this height. The line is measured at the reader's text scale, so a
  /// larger text size grows the row rather than cropping the title.
  static double titleRowHeight(BuildContext context) =>
      context.designTokens.spacing.step4 * 2 +
      MediaQuery.textScalerOf(
        context,
      ).scale(context.designTokens.typography.lineHeight.subtitle2);

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final radius = BorderRadius.circular(tokens.radii.l);
    final effectivePadding = padding ?? EdgeInsets.all(tokens.spacing.step5);
    final accentColor = this.accentColor;

    final content = onTap == null
        ? Padding(padding: effectivePadding, child: child)
        : InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(padding: effectivePadding, child: child),
          );

    final decorated = DecoratedBox(
      decoration: decoration(tokens),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        // The edge lies over the content's padding gutter, so a marked card
        // keeps the content rail of its unmarked siblings, and over the
        // hairline on that side, which it replaces.
        child: accentColor == null
            ? content
            : Stack(
                // The content is laid out exactly as it is without an edge.
                fit: StackFit.passthrough,
                children: [
                  content,
                  PositionedDirectional(
                    key: accentEdgeKey,
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: tokens.spacing.step2,
                    child: IgnorePointer(
                      child: ColoredBox(color: accentColor),
                    ),
                  ),
                ],
              ),
      ),
    );

    if (margin == null) return decorated;
    return Padding(padding: margin!, child: decorated);
  }
}
