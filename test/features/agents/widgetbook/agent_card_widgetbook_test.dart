import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_shell.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_status_pill.dart';
import 'package:lotti/features/agents/widgetbook/agent_card_widgetbook.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../widget_test_utils.dart';

void main() {
  final component =
      buildAgentsWidgetbookFolder().children!.single as WidgetbookComponent;

  for (final useCase in component.useCases) {
    testWidgets('${useCase.name} draws every state of the card', (
      tester,
    ) async {
      setTestSurfaceSize(tester, const Size(800, 3000));
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(body: Builder(builder: useCase.builder)),
          mediaQueryData: const MediaQueryData(size: Size(800, 3000)),
        ),
      );
      // The flags arrive as streams.
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(tester.takeException(), isNull);
      expect(find.byType(AgentCardShell), findsNWidgets(9));
      // One of them stands without her.
      expect(find.byType(CompanionSpeaker), findsNWidgets(8));
      final shown = tester
          .widgetList<AgentCardStatusPill>(find.byType(AgentCardStatusPill))
          .map((pill) => pill.status)
          .toSet();
      expect(shown, AgentCardStatus.values.toSet());
      expect(find.text('0:42 / 2:10'), findsOneWidget);
    });
  }
}
