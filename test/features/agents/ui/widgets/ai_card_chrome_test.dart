import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/widgets/ai_card_chrome.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  testWidgets('keeps agent regions ordered inside the shared AI surface', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const Scaffold(
          body: AgentSummaryCardSurface(
            children: [
              Text('Identity'),
              Text('Report'),
              Text('Controls'),
            ],
          ),
        ),
      ),
    );

    final surface = find.byType(AgentSummaryCardSurface);
    final context = tester.element(surface);
    final decorated = tester.widget<DecoratedBox>(
      find.descendant(of: surface, matching: find.byType(DecoratedBox)).first,
    );
    final actual = decorated.decoration as BoxDecoration;
    final expected = aiCardDecoration(context);

    expect(actual.color, expected.color);
    expect(actual.gradient, expected.gradient);
    expect(actual.borderRadius, expected.borderRadius);
    expect(actual.border, expected.border);
    final identityTop = tester.getTopLeft(find.text('Identity')).dy;
    final reportTop = tester.getTopLeft(find.text('Report')).dy;
    final controlsTop = tester.getTopLeft(find.text('Controls')).dy;
    expect(identityTop, lessThan(reportTop));
    expect(reportTop, lessThan(controlsTop));
    // The band is a card's own choice: the shared surface wears the outline
    // alone.
    expect(find.byKey(AiCardBand.bandKey), findsNothing);
  });

  testWidgets("the optional band is the agent's accent down the leading "
      'side', (tester) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const Scaffold(
          body: Center(
            child: AiCardBand(
              child: SizedBox(width: 200, height: 80, child: Text('Report')),
            ),
          ),
        ),
      ),
    );

    final band = find.byKey(AiCardBand.bandKey);
    final tokens = tester.element(band).designTokens;
    expect(
      tester
          .widget<ColoredBox>(
            find.descendant(of: band, matching: find.byType(ColoredBox)),
          )
          .color,
      tokens.colors.aiCard.accent,
    );
    final card = tester.getRect(find.byType(AiCardBand));
    final rail = tester.getRect(band);
    expect(rail.left, card.left);
    expect(rail.height, card.height);
    expect(rail.width, tokens.spacing.step2);
  });

  /// The largest difference between two colours on any 8-bit channel.
  int channelGap(Color a, Color b) {
    final x = a.toARGB32();
    final y = b.toARGB32();
    return [
      for (final shift in [24, 16, 8, 0])
        (((x >> shift) & 0xFF) - ((y >> shift) & 0xFF)).abs(),
    ].reduce((m, d) => m > d ? m : d);
  }

  for (final brightness in Brightness.values) {
    testWidgets('the ${brightness.name} AI card is the neutral card surface '
        'with a trace of violet, inside a plainly violet outline', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Builder(
            builder: (c) {
              context = c;
              return const SizedBox.shrink();
            },
          ),
          theme: brightness == Brightness.dark
              ? ThemeData.dark()
              : ThemeData.light(),
        ),
      );
      final colors = context.designTokens.colors;
      final chrome = aiCardDecoration(context);

      // No wash, and a fill one faint step from the surface every other
      // card wears: 5 % of the accent over it, to the nearest 8-bit value.
      expect(chrome.gradient, isNull);
      expect(chrome.color, colors.aiCard.background);
      expect(
        channelGap(
          colors.aiCard.background,
          Color.alphaBlend(
            colors.aiCard.accent.withValues(alpha: 0.05),
            colors.background.level02,
          ),
        ),
        lessThanOrEqualTo(1),
      );
      expect(colors.aiCard.background, isNot(colors.background.level02));
      // The agent's identity is the outline: its own hue, at half strength or
      // more, where a section card's neutral hairline is a faint 12 %.
      expect(chrome.border, Border.all(color: colors.aiCard.border));
      expect(
        colors.aiCard.border.withValues(alpha: 1),
        colors.aiCard.accent.withValues(alpha: 1),
      );
      expect(colors.aiCard.border.a, greaterThanOrEqualTo(0.5));
      expect(colors.aiCard.border.a, greaterThan(colors.decorative.level01.a));
      // What sits inside the card is neutral too: a raised well and a row
      // are steps of the page's own greys, not of a violet ramp.
      expect(colors.aiCard.backgroundRaised, colors.background.level01);
      expect(
        colors.aiCard.row.withValues(alpha: 1),
        colors.background.level01,
      );
    });
  }
}
