import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A subject's detail page on a wide pane: what it is — header, description,
/// the cards about it — on the leading half, and its timeline on the trailing
/// half, each scrolling on its own.
///
/// The goal page and the person page both lay out through this, so whoever
/// knows one finds everything in the same place on the other. Below
/// [fits] a page shows one column instead.
class DetailSplitView extends StatelessWidget {
  const new({
    required this.details,
    required this.timeline,
    super.key,
  });

  /// The subject's own column: header, description and its cards.
  final Widget details;

  /// The subject's history: check-ins, notes, meetings.
  final Widget timeline;

  /// Whether a pane [paneWidth] wide — the width the page actually has, not
  /// the window's — is split in two.
  static bool fits(double paneWidth) => paneWidth >= kDesktopBreakpoint;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: details),
        Expanded(
          child: DecoratedBox(
            key: const ValueKey('detail-split-timeline'),
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(
                  color: context.designTokens.colors.decorative.level01,
                ),
              ),
            ),
            child: timeline,
          ),
        ),
      ],
    );
  }
}
