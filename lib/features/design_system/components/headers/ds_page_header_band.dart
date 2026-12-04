import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A list page's header as a band of its own: the title and its controls,
/// then a hairline across the whole pane.
///
/// It stands above the page's scroll view rather than inside it, so the
/// header stays put while the list moves and the hairline is the edge the
/// list scrolls under — the seat the Tasks tab's title row ends in. The
/// hairline spans the pane; the [child] keeps to the page's own column:
/// [maxContentWidth] wide at most and centred, inside the `spacing.step5`
/// gutter every list page shares, so the title starts on the rail the cards
/// below it start on.
///
/// The band has no fill of its own: it sits on the page, and nothing passes
/// behind it.
class DsPageHeaderBand extends StatelessWidget {
  const DsPageHeaderBand({
    required this.child,
    this.maxContentWidth,
    super.key,
  });

  /// The title row, or whatever the header holds.
  final Widget child;

  /// The width of the page's content column, its gutters excluded; null lets
  /// the header run the width of the pane.
  final double? maxContentWidth;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final gutter = tokens.spacing.step5;
    final maxContentWidth = this.maxContentWidth;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxContentWidth == null
                  ? double.infinity
                  : maxContentWidth + gutter * 2,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                tokens.spacing.step5,
                gutter,
                tokens.spacing.step4,
              ),
              // The column's full width, so a header narrower than it — a
              // title over a short row of tabs — still starts on the gutter
              // instead of being centred in the pane.
              child: SizedBox(width: double.infinity, child: child),
            ),
          ),
        ),
        const DesignSystemDivider(),
      ],
    );
  }
}
