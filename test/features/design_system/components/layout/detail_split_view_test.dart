import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/layout/detail_split_view.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  test('a pane splits from the desktop breakpoint up, by its own width', () {
    expect(DetailSplitView.fits(kDesktopBreakpoint), isTrue);
    expect(DetailSplitView.fits(kDesktopBreakpoint - 1), isFalse);
  });

  Future<void> pump(WidgetTester tester, TextDirection direction) async {
    setTestSurfaceSize(tester, const Size(1200, 600));
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Directionality(
          textDirection: direction,
          child: const DetailSplitView(
            details: SizedBox.expand(key: ValueKey('details')),
            timeline: SizedBox.expand(key: ValueKey('timeline')),
          ),
        ),
      ),
    );
  }

  testWidgets('details take the leading half, the timeline the trailing '
      'half, divided by a hairline on its leading edge', (tester) async {
    await pump(tester, TextDirection.ltr);

    final details = tester.getRect(find.byKey(const ValueKey('details')));
    final timeline = tester.getRect(find.byKey(const ValueKey('timeline')));
    expect(details.left, 0);
    expect(details.width, 600);
    expect(details.height, 600);
    // The hairline is painted on the timeline's half, not given a width of
    // its own, so the halves stay equal.
    final column = tester.getRect(
      find.byKey(const ValueKey('detail-split-timeline')),
    );
    expect(column.left, 600);
    expect(column.width, 600);
    expect(timeline, column);

    final decoration =
        tester
                .widget<DecoratedBox>(
                  find.byKey(const ValueKey('detail-split-timeline')),
                )
                .decoration
            as BoxDecoration;
    final border = decoration.border! as BorderDirectional;
    final context = tester.element(find.byType(DetailSplitView));
    expect(border.start.color, context.designTokens.colors.decorative.level01);
  });

  testWidgets('right to left, the details lead from the right', (
    tester,
  ) async {
    await pump(tester, TextDirection.rtl);

    expect(tester.getRect(find.byKey(const ValueKey('details'))).left, 600);
    expect(
      tester.getRect(find.byKey(const ValueKey('detail-split-timeline'))).left,
      0,
    );
  });
}
