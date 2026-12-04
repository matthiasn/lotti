import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/cards/ds_leading_band.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  const color = Color(0xFF123456);
  const childKey = ValueKey('child');
  final band = find.byKey(DsLeadingBand.defaultBandKey);

  Future<BuildContext> pumpBand(
    WidgetTester tester, {
    bool banded = true,
    Color? bandColor = color,
    TextDirection textDirection = TextDirection.ltr,
    VoidCallback? onTap,
  }) async {
    final child = GestureDetector(
      key: childKey,
      // The band lies over padding, which a deferring detector would miss.
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: const Padding(
        padding: EdgeInsets.all(24),
        child: Text('body'),
      ),
    );
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Directionality(
          textDirection: textDirection,
          child: Center(
            child: SizedBox(
              width: 300,
              child: banded
                  ? DsLeadingBand(color: bandColor, child: child)
                  : child,
            ),
          ),
        ),
      ),
    );
    return tester.element(find.byKey(childKey));
  }

  testWidgets('runs the full height of the leading side, step2 wide, in the '
      'given colour', (tester) async {
    final context = await pumpBand(tester);

    final child = tester.getRect(find.byKey(childKey));
    final rail = tester.getRect(band);
    expect(rail.left, child.left);
    expect(rail.top, child.top);
    expect(rail.bottom, child.bottom);
    expect(rail.width, context.designTokens.spacing.step2);
    expect(
      tester
          .widget<ColoredBox>(
            find.descendant(of: band, matching: find.byType(ColoredBox)),
          )
          .color,
      color,
    );
  });

  testWidgets('stands on the right in a right-to-left layout', (tester) async {
    await pumpBand(tester, textDirection: TextDirection.rtl);

    expect(
      tester.getRect(band).right,
      tester.getRect(find.byKey(childKey)).right,
    );
  });

  testWidgets('lies over the child, which keeps the size and content rail it '
      'has without a band', (tester) async {
    await pumpBand(tester, banded: false);
    final plainChild = tester.getRect(find.byKey(childKey));
    final plainBody = tester.getRect(find.text('body'));

    await pumpBand(tester);
    expect(tester.getRect(find.byKey(childKey)), plainChild);
    expect(tester.getRect(find.text('body')), plainBody);
  });

  testWidgets('without a colour it draws no band and keeps its child in '
      'place, state and all', (tester) async {
    await pumpBand(tester, bandColor: null);
    expect(band, findsNothing);
    final element = tester.element(find.text('body'));

    // The colour arriving later adds the band around the same child.
    await pumpBand(tester);
    expect(band, findsOneWidget);
    expect(tester.element(find.text('body')), same(element));
  });

  testWidgets('does not take a tap from the child under it', (tester) async {
    var tapped = 0;
    await pumpBand(tester, onTap: () => tapped++);

    await tester.tapAt(tester.getCenter(band));
    expect(tapped, 1);
  });
}
