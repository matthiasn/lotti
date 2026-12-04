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
  });

  for (final brightness in Brightness.values) {
    testWidgets('the ${brightness.name} AI card is the neutral card surface; '
        'only its hairline is the agent violet', (tester) async {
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

      // No fill of its own and no wash: the surface every other card wears.
      expect(chrome.gradient, isNull);
      expect(chrome.color, colors.background.level02);
      // The agent's identity is the border, in its own hue rather than the
      // neutral hairline of a section card.
      expect(chrome.border, Border.all(color: colors.aiCard.border));
      expect(
        colors.aiCard.border.withValues(alpha: 1),
        colors.aiCard.accent.withValues(alpha: 1),
      );
      expect(colors.aiCard.border, isNot(colors.decorative.level01));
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
