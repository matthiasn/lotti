import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  Future<BuildContext> pumpCard(
    WidgetTester tester, {
    VoidCallback? onTap,
    EdgeInsets? padding,
    EdgeInsets? margin,
    Color? accentColor,
    TextDirection textDirection = TextDirection.ltr,
    Widget child = const Text('body'),
  }) async {
    late BuildContext captured;
    await tester.pumpWidget(
      makeTestableWidget(
        Directionality(
          textDirection: textDirection,
          child: Builder(
            builder: (context) {
              captured = context;
              return DesignSystemSectionCard(
                onTap: onTap,
                padding: padding,
                margin: margin,
                accentColor: accentColor,
                child: child,
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    return captured;
  }

  BoxDecoration decorationOf(WidgetTester tester) {
    final decoratedBox = tester.widget<DecoratedBox>(
      find.byType(DecoratedBox).first,
    );
    return decoratedBox.decoration as BoxDecoration;
  }

  testWidgets(
    'renders a flat level02 surface with radii.l corners and a '
    'decorative hairline border',
    (tester) async {
      final context = await pumpCard(tester);
      expect(find.text('body'), findsOneWidget);

      final tokens = context.designTokens;
      final decoration = decorationOf(tester);
      expect(decoration.color, tokens.colors.background.level02);
      expect(
        decoration.borderRadius,
        BorderRadius.circular(tokens.radii.l),
      );
      expect(
        decoration.border,
        Border.all(color: tokens.colors.decorative.level01),
      );
      expect(decoration.gradient, isNull);
      // Flat by design: no shadow, matching the list-card treatment.
      expect(decoration.boxShadow, isNull);
    },
  );

  testWidgets('defaults to step5 padding and honors an override', (
    tester,
  ) async {
    final context = await pumpCard(tester);
    final defaultPadding = tester.widget<Padding>(
      find
          .ancestor(of: find.text('body'), matching: find.byType(Padding))
          .first,
    );
    expect(
      defaultPadding.padding,
      EdgeInsets.all(context.designTokens.spacing.step5),
    );

    const custom = EdgeInsets.fromLTRB(1, 2, 3, 4);
    await pumpCard(tester, padding: custom);
    final overridden = tester.widget<Padding>(
      find
          .ancestor(of: find.text('body'), matching: find.byType(Padding))
          .first,
    );
    expect(overridden.padding, custom);
  });

  testWidgets('margin wraps the card only when provided', (tester) async {
    await pumpCard(tester);
    expect(
      find.ancestor(
        of: find.byType(DecoratedBox).first,
        matching: find.byType(Padding),
      ),
      findsNothing,
    );

    const margin = EdgeInsets.all(9);
    await pumpCard(tester, margin: margin);
    final marginPadding = tester.widget<Padding>(
      find
          .ancestor(
            of: find.byType(DecoratedBox).first,
            matching: find.byType(Padding),
          )
          .first,
    );
    expect(marginPadding.padding, margin);
  });

  testWidgets('without onTap, no InkWell is rendered', (tester) async {
    await pumpCard(tester);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('onTap fires and renders an InkWell', (tester) async {
    var tapped = 0;
    await pumpCard(tester, onTap: () => tapped++);
    expect(find.byType(InkWell), findsOneWidget);

    await tester.tap(find.text('body'));
    // Only the InkWell ripple animates here; a bounded pump avoids
    // pumpAndSettle's timeout risk.
    await tester.pump(const Duration(milliseconds: 200));
    expect(tapped, 1);
  });

  group('accent edge', () {
    const accent = Color(0xFF123456);
    final edge = find.byKey(DesignSystemSectionCard.accentEdgeKey);

    testWidgets('an unmarked card draws no edge', (tester) async {
      await pumpCard(tester);
      expect(edge, findsNothing);
    });

    testWidgets('runs the full height of the leading side, step2 wide, in '
        'the given colour, and leaves the fill alone', (tester) async {
      final context = await pumpCard(tester, accentColor: accent);
      final tokens = context.designTokens;

      final card = tester.getRect(find.byType(DesignSystemSectionCard));
      final rail = tester.getRect(edge);
      expect(rail.left, card.left);
      expect(rail.top, card.top);
      expect(rail.bottom, card.bottom);
      expect(rail.width, tokens.spacing.step2);
      expect(
        tester
            .widget<ColoredBox>(
              find.descendant(of: edge, matching: find.byType(ColoredBox)),
            )
            .color,
        accent,
      );
      // The card stays the one neutral surface.
      expect(decorationOf(tester).color, tokens.colors.background.level02);
    });

    testWidgets('stands on the right in a right-to-left layout', (
      tester,
    ) async {
      await pumpCard(
        tester,
        accentColor: accent,
        textDirection: TextDirection.rtl,
      );

      final card = tester.getRect(find.byType(DesignSystemSectionCard));
      expect(tester.getRect(edge).right, card.right);
    });

    testWidgets('a marked card lays its content out exactly as an unmarked '
        'one', (tester) async {
      await pumpCard(tester);
      final plainCard = tester.getRect(find.byType(DesignSystemSectionCard));
      final plainBody = tester.getRect(find.text('body'));

      await pumpCard(tester, accentColor: accent);
      expect(tester.getRect(find.byType(DesignSystemSectionCard)), plainCard);
      expect(tester.getRect(find.text('body')), plainBody);
    });

    testWidgets('does not take the tap from a tappable card', (tester) async {
      var tapped = 0;
      await pumpCard(tester, accentColor: accent, onTap: () => tapped++);

      // On the edge itself, not beside it.
      await tester.tapAt(tester.getCenter(edge));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tapped, 1);
    });
  });

  testWidgets('decoration() is exactly what the card paints, so a sliver host '
      'is indistinguishable from the boxed card', (tester) async {
    final context = await pumpCard(tester);

    expect(
      decorationOf(tester),
      DesignSystemSectionCard.decoration(context.designTokens),
    );
  });
}
