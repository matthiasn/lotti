import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/relationships/ui/shared/cadence_pill.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  const key = ValueKey('overdue');

  Future<void> pump(WidgetTester tester, {VoidCallback? onTap}) =>
      tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Builder(
            builder: (context) => relationshipOverdueLine(
              context,
              label: '5 days overdue',
              lineKey: key,
              onTap: onTap,
            ),
          ),
        ),
      );

  testWidgets('says the lapse in the warning ink, by its glyph as well as '
      'its colour, and reads out only', (tester) async {
    await pump(tester);
    final ink = tester
        .element(find.byKey(key))
        .designTokens
        .colors
        .alert
        .warning
        .ink;

    expect(tester.widget<Text>(find.text('5 days overdue')).style?.color, ink);
    expect(tester.widget<Icon>(find.byIcon(LottiIcons.warning)).color, ink);
    expect(find.byIcon(LottiIcons.chevronRight), findsNothing);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('with a way out it is tappable, and a chevron says so', (
    tester,
  ) async {
    var tapped = 0;
    await pump(tester, onTap: () => tapped++);

    expect(
      find.descendant(
        of: find.byKey(key),
        matching: find.byIcon(LottiIcons.chevronRight),
      ),
      findsOneWidget,
    );
    expect(
      tester.getSize(find.byKey(key)).height,
      greaterThanOrEqualTo(TapTargets.compact),
    );
    await tester.tap(find.byKey(key));
    expect(tapped, 1);
  });
}
