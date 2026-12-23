import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_status_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  Future<int Function()> pump(
    WidgetTester tester,
    AgentCardStatus status, {
    bool canUpdate = true,
    bool compact = false,
  }) async {
    var updates = 0;
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Center(
          child: AgentCardStatusPill(
            status: status,
            compact: compact,
            onUpdate: canUpdate ? () => updates++ : null,
          ),
        ),
      ),
    );
    return () => updates;
  }

  testWidgets('out of date is one control, warning and action together', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final updates = await pump(tester, AgentCardStatus.outOfDate);
    expect(find.text('Out of date · Update'), findsOneWidget);
    expect(find.byIcon(LottiIcons.warning), findsOneWidget);

    await tester.tap(find.byIcon(LottiIcons.warning));
    expect(updates(), 1);
    final node = tester.getSemantics(
      find.bySemanticsLabel('Out of date. Update now'),
    );
    expect(node.flagsCollection.isButton, isTrue);
    tester.semantics.tap(
      find.semantics.byLabel('Out of date. Update now'),
    );
    expect(updates(), 2);
    semantics.dispose();
  });

  testWidgets('without a way to update it only says so', (tester) async {
    await pump(
      tester,
      AgentCardStatus.outOfDate,
      canUpdate: false,
      compact: true,
    );
    // Compact would leave a bare glyph, so the words stay.
    expect(find.text('Out of date'), findsOneWidget);
  });

  testWidgets('a disabled Update is grey and does nothing', (tester) async {
    final updates = await pump(
      tester,
      AgentCardStatus.update,
      canUpdate: false,
    );
    final context = tester.element(find.byType(AgentCardStatusPill));
    final ink = context.designTokens.colors.aiCard.faintMeta;
    expect(tester.widget<Icon>(find.byIcon(LottiIcons.refresh)).color, ink);
    await tester.tap(find.text('Update'));
    expect(updates(), 0);
  });

  testWidgets('thinking is announced and is no control', (tester) async {
    final semantics = tester.ensureSemantics();
    final updates = await pump(tester, AgentCardStatus.thinking);
    final node = tester.getSemantics(find.bySemanticsLabel('Thinking…'));
    expect(node.flagsCollection.isLiveRegion, isTrue);
    expect(node.flagsCollection.isButton, isFalse);
    await tester.tap(find.text('Thinking…'), warnIfMissed: false);
    expect(updates(), 0);
    semantics.dispose();
  });

  testWidgets('measure gives the width the pill takes', (tester) async {
    for (final compact in [false, true]) {
      await pump(tester, AgentCardStatus.outOfDate, compact: compact);
      final pill = find.byType(AgentCardStatusPill);
      expect(
        tester.getSize(pill).width,
        closeTo(
          AgentCardStatusPill.measure(
            tester.element(pill),
            AgentCardStatus.outOfDate,
            canUpdate: true,
            compact: compact,
          ),
          1,
        ),
      );
    }
  });

  testWidgets('a tag says its verdict in words, or by its glyph with the '
      'word as a name', (tester) async {
    final semantics = tester.ensureSemantics();
    const tag = AgentCardTag(
      icon: LottiIcons.flag,
      color: Colors.green,
      label: 'Achieved',
    );
    for (final compact in [false, true]) {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Center(
            child: AgentCardTagPill(tag: tag, compact: compact),
          ),
        ),
      );
      expect(find.text('Achieved'), compact ? findsNothing : findsOneWidget);
      expect(find.bySemanticsLabel('Achieved'), findsOneWidget);
      final pill = find.byType(AgentCardTagPill);
      expect(
        tester.getSize(pill).width,
        closeTo(
          AgentCardTagPill.measure(tester.element(pill), tag, compact: compact),
          1,
        ),
      );
    }
    semantics.dispose();
  });
}
