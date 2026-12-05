import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/ui/widgets/review_side_head.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget head, {double width = 300}) =>
      tester.pumpWidget(
        makeTestableWidgetWithScaffold(SizedBox(width: width, child: head)),
      );

  DsPill tag(WidgetTester tester) => tester.widget<DsPill>(find.byType(DsPill));

  DsTokens tokensOf(WidgetTester tester) =>
      tester.element(find.byType(ReviewSideHead)).designTokens;

  testWidgets('the earlier side says Before and names its version in an '
      'outlined tag', (tester) async {
    await pump(tester, const ReviewSideHead.before(number: 3));

    expect(find.text('Before'), findsOneWidget);
    expect(tag(tester).label, 'v3');
    expect(tag(tester).variant, DsPillVariant.outline);
  });

  testWidgets('the later side says After and names its version', (
    tester,
  ) async {
    await pump(tester, const ReviewSideHead.after(number: 4));

    expect(find.text('After'), findsOneWidget);
    expect(find.text('Before'), findsNothing);
    expect(tag(tester).label, 'v4');
  });

  testWidgets('the earlier side of a document that had no text carries no '
      'tag', (tester) async {
    await pump(tester, const ReviewSideHead.before(number: null));

    expect(find.text('Before'), findsOneWidget);
    expect(find.byType(DsPill), findsNothing);
  });

  testWidgets("the agent's version leads its head with the spark, in the "
      "agent's violet", (tester) async {
    await pump(tester, const ReviewSideHead.after(number: 4, byAgent: true));

    final spark = tester.widget<Icon>(find.byIcon(LottiIcons.aiSpark));
    expect(spark.color, tokensOf(tester).colors.aiCard.accent);
    expect(
      tester.getRect(find.byIcon(LottiIcons.aiSpark)).right,
      lessThan(tester.getRect(find.text('After')).left),
    );
  });

  testWidgets('violet stays on the spark: the word and the tag are neutral '
      "on the agent's side too", (tester) async {
    await pump(tester, const ReviewSideHead.after(number: 4, byAgent: true));

    final neutral = tokensOf(tester).colors.text.mediumEmphasis;
    expect(tester.widget<Text>(find.text('After')).style?.color, neutral);
    expect(tag(tester).color, neutral);
  });

  for (final head in const [
    ReviewSideHead.before(number: 3),
    ReviewSideHead.after(number: 4),
  ]) {
    testWidgets('a version the user wrote carries no spark '
        '(${head.after ? 'After' : 'Before'})', (tester) async {
      await pump(tester, head);

      expect(find.byIcon(LottiIcons.aiSpark), findsNothing);
    });
  }

  testWidgets('both sides are set in one style', (tester) async {
    await pump(tester, const ReviewSideHead.before(number: 3));
    final before = tester.widget<Text>(find.text('Before')).style;
    await pump(tester, const ReviewSideHead.after(number: 4, byAgent: true));
    final after = tester.widget<Text>(find.text('After')).style;

    expect(after, before);
    expect(
      before?.fontSize,
      tokensOf(tester).typography.styles.subtitle.subtitle2.fontSize,
    );
  });

  testWidgets('the tag follows the word on one line', (tester) async {
    await pump(tester, const ReviewSideHead.before(number: 3));

    final word = tester.getRect(find.text('Before'));
    final pill = tester.getRect(find.byType(DsPill));
    expect(pill.left, greaterThan(word.right));
    expect(pill.center.dy, moreOrLessEquals(word.center.dy, epsilon: 2));
  });

  testWidgets('in a box too narrow for the word it is cut short, and the '
      'tag stays whole', (tester) async {
    await pump(
      tester,
      const ReviewSideHead.after(number: 4, byAgent: true),
      width: 70,
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.widget<Text>(find.text('After')).overflow,
      TextOverflow.ellipsis,
    );
    expect(find.text('v4'), findsOneWidget);
  });
}
