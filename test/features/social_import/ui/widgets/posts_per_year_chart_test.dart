import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/social_import/ui/widgets/posts_per_year_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  final dates = [
    DateTime(2009, 3, 14),
    for (var day = 1; day <= 4; day++) DateTime(2011, 6, day),
    DateTime(2012),
    DateTime(2012, 2),
  ];

  Future<void> show(WidgetTester tester, Widget chart) =>
      tester.pumpWidget(makeTestableWidget(chart));

  Finder bar(int year) => find.byKey(ValueKey('social-import-year-$year'));

  Color? colorOf(WidgetTester tester, int year) =>
      (tester.widget<DecoratedBox>(bar(year)).decoration as BoxDecoration)
          .color;

  testWidgets('a bar per year, as high as the year has posts', (tester) async {
    await show(tester, PostsPerYearChart(dates: dates));

    final fullest = tester.getSize(bar(2011)).height;
    expect(tester.getSize(bar(2009)).height, moreOrLessEquals(fullest / 4));
    expect(tester.getSize(bar(2010)).height, 0);
    expect(tester.getSize(bar(2012)).height, moreOrLessEquals(fullest / 2));
    expect(find.text('2009'), findsOneWidget);
    expect(find.text('2012'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Posts per year, 2009 to 2012. Most in 2011: 4.'),
      findsOneWidget,
    );
  });

  testWidgets('years the import has not come to are faint', (tester) async {
    await show(tester, PostsPerYearChart(dates: dates, done: 3));

    final colors = tester.element(bar(2009)).designTokens.colors;
    expect(colorOf(tester, 2009), colors.interactive.enabled);
    expect(colorOf(tester, 2011), colors.interactive.enabled);
    expect(colorOf(tester, 2012), colors.decorative.level02);
  });

  testWidgets('a single year is named once, no posts draw nothing', (
    tester,
  ) async {
    await show(tester, PostsPerYearChart(dates: [DateTime(2012)]));
    expect(find.text('2012'), findsOneWidget);

    await show(tester, const PostsPerYearChart(dates: []));
    expect(tester.getSize(find.byType(PostsPerYearChart)).height, 0);
  });
}
