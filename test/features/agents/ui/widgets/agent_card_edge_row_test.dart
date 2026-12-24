import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_edge_row.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_status_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_utils/screenshot_harness.dart';
import '../../../../widget_test_utils.dart';

void main() {
  // What fits is measured with the letters of the app, not with those of a test.
  setUpAll(loadAppFonts);

  const tag = AgentCardTag(
    key: ValueKey('tag'),
    icon: LottiIcons.schedule,
    color: Colors.orange,
    label: 'At risk',
  );

  Future<void> pump(
    WidgetTester tester, {
    required double width,
    bool playing = false,
    AgentCardTag? shown = tag,
    AgentCardStatus? status = AgentCardStatus.outOfDate,
  }) async {
    setTestSurfaceSize(tester, const Size(1000, 200));
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            height: TapTargets.compact,
            child: AgentCardEdgeRow(
              leadingInset: 72,
              playing: playing,
              listen: ({required showsSpeed}) => SizedBox(
                width: playing ? 220 : 72,
                child: Text(showsSpeed ? 'with speed' : 'without speed'),
              ),
              tag: shown,
              status: status,
              onUpdate: () {},
            ),
          ),
        ),
      ),
    );
  }

  group('words go in this order as the card narrows', () {
    testWidgets('all of them fit a wide card', (tester) async {
      await pump(tester, width: 700);
      expect(find.text('Out of date · Update'), findsOneWidget);
      expect(find.text('At risk'), findsOneWidget);
    });

    testWidgets('first "Out of date"', (tester) async {
      await pump(tester, width: 356);
      expect(find.text('Update'), findsOneWidget);
      expect(find.byIcon(LottiIcons.warning), findsOneWidget);
      expect(find.text('At risk'), findsOneWidget);
    });

    testWidgets("then the verdict's word, whose glyph and name stay", (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, width: 280);
      expect(find.text('Update'), findsOneWidget);
      expect(find.text('At risk'), findsNothing);
      expect(find.byIcon(LottiIcons.schedule), findsOneWidget);
      expect(find.bySemanticsLabel('At risk'), findsOneWidget);
      // The full wording is still what a screen reader hears.
      expect(
        find.bySemanticsLabel('Out of date. Update now'),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('and then the pills shrink rather than overflow', (
      tester,
    ) async {
      await pump(tester, width: 220);
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byKey(const ValueKey('agent-card-status'))).right,
        lessThanOrEqualTo(220),
      );
    });
  });

  group('while reading aloud', () {
    testWidgets('a narrow card gives the edge to the transport', (
      tester,
    ) async {
      await pump(tester, width: 360, playing: true);
      expect(find.text('without speed'), findsOneWidget);
      expect(find.byType(AgentCardStatusPill), findsNothing);
      expect(find.byType(AgentCardTagPill), findsNothing);
    });

    testWidgets('a wide card keeps all of it', (tester) async {
      await pump(
        tester,
        width: AgentCardEdgeRow.roomyWidth + 220,
        playing: true,
      );
      expect(find.text('with speed'), findsOneWidget);
      expect(find.byType(AgentCardStatusPill), findsOneWidget);
    });
  });

  testWidgets('a current summary without a verdict shows Listen alone', (
    tester,
  ) async {
    await pump(tester, width: 360, shown: null, status: null);
    expect(find.text('with speed'), findsOneWidget);
    expect(find.byType(AgentCardStatusPill), findsNothing);
    expect(find.byType(AgentCardTagPill), findsNothing);
  });
}
