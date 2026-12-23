import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_menu.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_status_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  final now = DateTime(2026, 12, 24, 10);
  const scope = QueryScope(kind: QueryScopeKind.task, id: 'task-1');
  Finder row(String name) => find.byKey(ValueKey('agent-card-menu-$name'));

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byIcon(LottiIcons.moreVertical));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  AgentCardFreshness freshness({
    DateTime? nextWakeAt,
    bool isRunning = false,
    VoidCallback? onUpdate,
  }) => AgentCardFreshness(
    hasReport: true,
    isRunning: isRunning,
    isStale: false,
    updatedAt: now.subtract(const Duration(hours: 3)),
    nextWakeAt: nextWakeAt,
    onUpdate: onUpdate,
  );

  Future<void> pump(
    WidgetTester tester,
    AgentCardMenu menu, {
    bool chat = true,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Align(alignment: Alignment.topRight, child: menu),
        overrides: [queryChatEnabledProvider.overrideWithValue(chat)],
      ),
    );
    await tester.pump();
  }

  testWidgets('heads the actions with the age and runs each', (tester) async {
    await withClock(Clock.fixed(now), () async {
      final done = <String>[];
      await pump(
        tester,
        AgentCardMenu(
          freshness: freshness(
            nextWakeAt: now.add(const Duration(seconds: 59)),
            onUpdate: () => done.add('update'),
          ),
          skip: () => done.add('skip'),
          askScope: scope,
          onOpenDetails: () => done.add('details'),
        ),
      );
      await open(tester);
      expect(find.text('Summary updated 3 h ago'), findsOneWidget);
      final tops = [
        for (final name in ['ask', 'update', 'skip', 'details'])
          tester.getTopLeft(row(name)).dy,
      ];
      expect(tops, [...tops]..sort());
      // The time stands on the row that can stop it, and nowhere else.
      expect(
        find.descendant(of: row('skip'), matching: find.text('in 0:59')),
        findsOneWidget,
      );
      expect(find.text('in 0:59'), findsOneWidget);

      await tester.tap(row('update'));
      await tester.pump(const Duration(milliseconds: 300));
      await open(tester);
      await tester.tap(row('skip'));
      await tester.pump(const Duration(milliseconds: 300));
      await open(tester);
      await tester.tap(row('details'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(done, ['update', 'skip', 'details']);
    });
  });

  testWidgets('Ask opens the chat beside the subject', (tester) async {
    final (:widget, :container) = makeTestableWidgetWithContainer(
      const Scaffold(body: AgentCardMenu(askScope: scope)),
      overrides: [queryChatEnabledProvider.overrideWithValue(true)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(widget);
    await open(tester);
    await tester.tap(find.text('Ask about this task'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(container.read(queryPaneOpenProvider(scope)), isTrue);
  });

  testWidgets('a run that cannot be skipped counts down on Update now, and a '
      'screen reader hears both', (tester) async {
    final semantics = tester.ensureSemantics();
    var time = now;
    await withClock(Clock(() => time), () async {
      await pump(
        tester,
        AgentCardMenu(
          freshness: freshness(
            nextWakeAt: now.add(const Duration(seconds: 2)),
            onUpdate: () {},
          ),
          onOpenDetails: () {},
        ),
      );
      await open(tester);
      expect(row('skip'), findsNothing);
      expect(
        find.descendant(of: row('update'), matching: find.text('in 0:02')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Update now, in 0:02'), findsOneWidget);

      time = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('in 0:01'), findsOneWidget);
      // Once due there is no time left to say.
      time = now.add(const Duration(seconds: 3));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.textContaining('in 0:0'), findsNothing);
    });
    semantics.dispose();
  });

  testWidgets('Update now is there but disabled while the agent writes', (
    tester,
  ) async {
    var updates = 0;
    await pump(
      tester,
      AgentCardMenu(
        freshness: freshness(isRunning: true, onUpdate: () => updates++),
      ),
    );
    await open(tester);
    await tester.tap(row('update'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));
    expect(updates, 0);
  });

  testWidgets('with nothing to offer there is no button', (tester) async {
    await pump(tester, const AgentCardMenu(askScope: scope), chat: false);
    expect(find.byIcon(LottiIcons.moreVertical), findsNothing);
  });
}
