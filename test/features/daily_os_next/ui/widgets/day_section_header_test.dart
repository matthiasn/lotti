import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_section_header.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

Future<void> _pump(
  WidgetTester tester, {
  String? summary,
  String label = 'Needs you',
  double textScale = 1,
}) => tester.pumpWidget(
  makeTestableWidgetNoScroll(
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 400,
        child: DaySectionHeader(label: label, summary: summary),
      ),
    ),
    mediaQueryData: MediaQueryData(
      size: const Size(400, 800),
      textScaler: TextScaler.linear(textScale),
    ),
  ),
);

void main() {
  group('DaySectionHeader', () {
    testWidgets('names the group a tier above the rows: high-emphasis '
        'subtitle1', (tester) async {
      await _pump(tester);
      final tokens = tester.element(find.byType(DaySectionHeader)).designTokens;

      final label = tester.widget<Text>(find.text('Needs you'));
      expect(
        label.style!.fontSize,
        tokens.typography.styles.subtitle.subtitle1.fontSize,
      );
      expect(label.style!.color, tokens.colors.text.highEmphasis);
      // Only the label: no summary without one.
      expect(find.byType(Text), findsOneWidget);
    });

    testWidgets('a summary sits at the end in quiet tabular figures', (
      tester,
    ) async {
      await _pump(tester, summary: '4h 35m · 3 done');
      final tokens = tester.element(find.byType(DaySectionHeader)).designTokens;

      final summary = tester.widget<Text>(find.text('4h 35m · 3 done'));
      expect(summary.style!.color, tokens.colors.text.lowEmphasis);
      expect(summary.style!.fontFeatures, dayFigures);
      // On the rows' figures' edge: a phone's step4 inset, short of the
      // chevron slot every row keeps.
      expect(
        tester.getTopRight(find.text('4h 35m · 3 done')).dx,
        closeTo(
          400 - tokens.spacing.step4 - DayRowTrailing.slotWidth(tokens),
          0.01,
        ),
      );
    });

    testWidgets("the label starts on the card's left edge", (tester) async {
      await _pump(tester);

      // Not between the edge and the rows' right-aligned times.
      expect(tester.getTopLeft(find.text('Needs you')).dx, 0);
    });

    testWidgets('the label and the summary share a baseline', (tester) async {
      await _pump(tester, summary: '2 waiting');
      final row = tester.widget<Row>(
        find.descendant(
          of: find.byType(DaySectionHeader),
          matching: find.byType(Row),
        ),
      );

      expect(row.crossAxisAlignment, CrossAxisAlignment.baseline);
      expect(row.textBaseline, TextBaseline.alphabetic);
    });

    testWidgets('read large, a long label keeps its line and the summary goes '
        'under it', (tester) async {
      const label = 'Time spent today';
      await _pump(tester, label: label, summary: '6h 10m so far', textScale: 2);

      final name = tester.getRect(find.text(label));
      final summary = tester.getRect(find.text('6h 10m so far'));
      expect(summary.top, greaterThanOrEqualTo(name.bottom));
      expect(summary.left, name.left);
    });

    testWidgets('keeps a step2 between itself and the card below', (
      tester,
    ) async {
      await _pump(tester);
      final tokens = tester.element(find.byType(DaySectionHeader)).designTokens;

      expect(
        tester.getBottomLeft(find.byType(DaySectionHeader)).dy -
            tester.getBottomLeft(find.text('Needs you')).dy,
        tokens.spacing.step2,
      );
    });
  });
}
