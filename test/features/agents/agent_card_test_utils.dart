import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_menu.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The pill on an agent card's edge that says how current its summary is.
final Finder agentCardStatus = find.byKey(const ValueKey('agent-card-status'));

/// A row of an open agent card menu: `ask`, `update`, `skip` or `details`.
Finder agentCardMenuRow(String name) =>
    find.byKey(ValueKey('agent-card-menu-$name'));

/// Opens the ⋮ of the one agent card on screen.
Future<void> openAgentCardMenu(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(AgentCardMenu),
      matching: find.byIcon(LottiIcons.moreVertical),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}
