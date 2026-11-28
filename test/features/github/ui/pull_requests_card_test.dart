import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/github/ui/pull_requests_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../../widget_test_utils.dart';

void main() {
  testWidgets('the card holds its parts top to bottom, a hairline between '
      'rows and none above the first', (tester) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        const PullRequestsCard(
          children: [
            Text('Header'),
            PullRequestRowList(
              rows: [Text('Row 1'), Text('Row 2'), Text('Row 3')],
            ),
          ],
        ),
      ),
    );

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(
      [top('Header'), top('Row 1'), top('Row 2'), top('Row 3')],
      [
        ...[top('Header'), top('Row 1'), top('Row 2'), top('Row 3')]..sort(),
      ],
    );
    expect(find.byType(DesignSystemDivider), findsNWidgets(2));
    expect(
      tester.getTopLeft(find.byType(DesignSystemDivider).first).dy,
      greaterThan(top('Row 1')),
    );
  });

  testWidgets('rows run the full width with the hairline flush between '
      'them, so a hover fill reaches both card edges and covers the '
      'hairline', (tester) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        // Hosted as the card hosts it: in a stretched column.
        const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PullRequestRowList(
              rows: [
                SizedBox(key: ValueKey('r1'), height: 40),
                SizedBox(key: ValueKey('r2'), height: 40),
              ],
            ),
          ],
        ),
      ),
    );

    final list = tester.getRect(find.byType(PullRequestRowList));
    final first = tester.getRect(find.byKey(const ValueKey('r1')));
    final divider = tester.getRect(find.byType(DesignSystemDivider));
    final second = tester.getRect(find.byKey(const ValueKey('r2')));

    for (final row in [first, second]) {
      expect([row.left, row.right], [list.left, list.right]);
    }
    expect(first.top, list.top);
    expect(divider.top, first.bottom);
    expect(second.top, divider.bottom);
    expect(second.bottom, list.bottom);
  });

  testWidgets('one row needs no hairline', (tester) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        const PullRequestRowList(rows: [Text('Only')]),
      ),
    );
    expect(find.text('Only'), findsOneWidget);
    expect(find.byType(DesignSystemDivider), findsNothing);
  });
}
