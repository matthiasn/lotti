import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/components/headers/ds_page_header_band.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  const paneSize = Size(1000, 600);
  const title = Text('Title', key: ValueKey('header-title'));
  final child = find.byKey(const ValueKey('header-title'));
  final band = find.byType(DsPageHeaderBand);
  final hairline = find.descendant(
    of: band,
    matching: find.byType(DesignSystemDivider),
  );

  /// Pumps the band at the top of a [paneSize] pane and returns its tokens.
  Future<DsTokens> pumpBand(
    WidgetTester tester, {
    double? maxContentWidth,
    Size size = paneSize,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late DsTokens tokens;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Builder(
          builder: (context) {
            tokens = context.designTokens;
            return Column(
              children: [
                DsPageHeaderBand(
                  maxContentWidth: maxContentWidth,
                  child: title,
                ),
              ],
            );
          },
        ),
        mediaQueryData: MediaQueryData(size: size),
      ),
    );
    return tokens;
  }

  testWidgets('holds its content inside the page gutter and ends in a '
      'hairline across the whole pane', (tester) async {
    final tokens = await pumpBand(tester);

    final bandRect = tester.getRect(band);
    final childRect = tester.getRect(child);
    final rule = tester.getRect(hairline);

    expect(bandRect.width, paneSize.width);
    // The gutter every list page shares, on both sides.
    expect(childRect.left, bandRect.left + tokens.spacing.step5);
    expect(childRect.top, bandRect.top + tokens.spacing.step5);
    // The hairline spans the pane, not the content column, and closes the
    // band a step4 under the content.
    expect(rule.left, bandRect.left);
    expect(rule.right, bandRect.right);
    expect(rule.top, childRect.bottom + tokens.spacing.step4);
    expect(rule.bottom, bandRect.bottom);
  });

  testWidgets('centres the content column in a pane wider than it, while '
      'the hairline still spans the pane', (tester) async {
    const maxContentWidth = 600.0;
    final tokens = await pumpBand(tester, maxContentWidth: maxContentWidth);

    final gutter = tokens.spacing.step5;
    final columnLeft = (paneSize.width - (maxContentWidth + gutter * 2)) / 2;
    expect(tester.getRect(child).left, columnLeft + gutter);

    final rule = tester.getRect(hairline);
    expect(rule.left, 0);
    expect(rule.right, paneSize.width);
  });

  testWidgets('a pane narrower than the content column keeps the content on '
      'the gutter rather than centring it', (tester) async {
    const narrow = Size(390, 600);
    final tokens = await pumpBand(tester, maxContentWidth: 600, size: narrow);

    // The title is far narrower than the pane; it must not float to the
    // middle.
    expect(tester.getRect(child).left, tokens.spacing.step5);
    expect(tester.getRect(hairline).right, narrow.width);
  });
}
