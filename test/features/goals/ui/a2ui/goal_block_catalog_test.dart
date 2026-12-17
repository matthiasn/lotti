import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/model/goal_surface.dart';
import 'package:lotti/features/goals/ui/a2ui/goal_block_catalog.dart';
import 'package:lotti/features/goals/ui/unified/goal_today_block.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_row.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../helpers/goal_home_fixtures.dart';

final DateTime _now = DateTime(2027, 1, 6, 9);
final DateTime _today = GoalWindow.dayUtc(_now);

void main() {
  final swim = goalTestIdentity('goal-swim', 'Swim to the far floe');
  final dive = goalTestIdentity('goal-dive', 'Teach the chicks to dive');
  final rows = {
    swim.agentId: goalTestOpenRow('Morning swim', today: _today),
    dive.agentId: goalTestOpenRow('Diving lesson', today: _today, done: 2),
  };
  final entries = [
    goalTestHomeEntry(swim, rows[swim.agentId]!),
    goalTestHomeEntry(dive, rows[dive.agentId]!),
  ];
  GoalBlockReading reading([List<GoalHomeEntry>? of]) => (
    messages: AppLocalizationsEn(),
    locale: 'en',
    today: _today,
    entries: of ?? entries,
  );
  late MockDomainLogger logger;

  setUpAll(registerAllFallbackValues);
  setUp(() => logger = MockDomainLogger());

  Future<void> pump(WidgetTester tester, AgentReplySurface surface) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        GoalSurfaceView(surface: surface),
        overrides: [
          domainLoggerProvider.overrideWithValue(logger),
          habitsNowProvider.overrideWithValue(() => _now),
          ...goalHomeBlockOverrides([swim, dive], rows),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  AgentReplySurface today(List<String> goalIds) =>
      goalTodaySurface(surfaceId: 'today', goalIds: goalIds);

  testWidgets('a surface draws each goal it names as the Goals page draws '
      "it, in the surface's order", (tester) async {
    await pump(tester, today([dive.agentId, swim.agentId]));

    final drawn = tester
        .widgetList<UnifiedGoalRow>(find.byType(UnifiedGoalRow))
        .toList();
    expect(drawn.map((row) => row.identity.agentId), [
      dive.agentId,
      swim.agentId,
    ]);
    // The page's own reading of the goal, and the day it is worded for.
    expect(drawn.first.home, rows[dive.agentId]);
    expect(drawn.first.today, _today);
    expect(find.text('2 of 3 this week'), findsOneWidget);
    expect(find.text('Today: Diving lesson'), findsOneWidget);
    expect(find.byType(GoalTodayAction), findsNWidgets(2));
  });

  testWidgets('a surface that changes keeps the blocks it still names '
      'mounted', (tester) async {
    await pump(tester, today([swim.agentId, dive.agentId]));
    final kept = tester.element(
      find.byKey(ValueKey('goal-today-block-${dive.agentId}')),
    );

    await pump(tester, today([dive.agentId]));

    expect(find.byType(UnifiedGoalRow), findsOneWidget);
    expect(
      tester.element(find.byKey(ValueKey('goal-today-block-${dive.agentId}'))),
      same(kept),
    );
  });

  testWidgets('a goal that is no longer active draws nothing, and the rest '
      'of the surface stands', (tester) async {
    await pump(tester, today(['goal-archived', swim.agentId]));

    expect(
      tester
          .widgetList<UnifiedGoalRow>(find.byType(UnifiedGoalRow))
          .map((row) => row.identity.agentId),
      [swim.agentId],
    );
  });

  testWidgets('a surface the processor refuses is logged and shows '
      'nothing', (tester) async {
    await pump(
      tester,
      AgentReplySurface({
        'version': agentReplyProtocolVersion,
        'createSurface': {
          'surfaceId': 'today',
          'catalogId': goalBlockCatalogId,
          'components': [
            const {
              'id': 'root',
              'component': AgentReplyComponents.reply,
              'children': ['not-an-identifier'],
            },
            {
              'id': 'not-an-identifier',
              'component': GoalBlockComponents.today,
              'goalId': swim.agentId,
            },
          ],
        },
      }),
    );

    expect(find.byType(UnifiedGoalRow), findsNothing);
    verify(
      () => logger.error(
        any(),
        any(),
        stackTrace: any(named: 'stackTrace', that: isNotNull),
        subDomain: 'AgentReplySurfaces',
        message: any(named: 'message'),
        errorType: any(named: 'errorType'),
      ),
    ).called(1);
  });

  group('what a surface says aloud', () {
    test('is each of its blocks, in the order they are drawn', () {
      expect(
        goalSurfaceSpokenText(
          today([dive.agentId, swim.agentId]),
          reading(),
        ),
        'Teach the chicks to dive. Today: Diving lesson. '
        'Swim to the far floe. Today: Morning swim.',
      );
    });

    test('leaves out a goal that does not wait, a goal it has no reading '
        'of and a block this build does not know', () {
      final surface = AgentReplySurface({
        'version': agentReplyProtocolVersion,
        'createSurface': {
          'surfaceId': 'today',
          'catalogId': goalBlockCatalogId,
          'components': [
            const {
              'id': 'root',
              'component': AgentReplyComponents.reply,
              'children': ['a', 'b', 'c', 'd'],
            },
            {'id': 'a', 'component': 'GoalFuture', 'goalId': swim.agentId},
            const {
              'id': 'b',
              'component': GoalBlockComponents.today,
              'goalId': 'goal-unread',
            },
            {
              'id': 'c',
              'component': GoalBlockComponents.today,
              'goalId': dive.agentId,
            },
            {
              'id': 'd',
              'component': GoalBlockComponents.today,
              'goalId': swim.agentId,
            },
          ],
        },
      });

      expect(
        goalSurfaceSpokenText(
          surface,
          reading([
            goalTestHomeEntry(dive, GoalHomeRow.none),
            goalTestHomeEntry(swim, rows[swim.agentId]!),
          ]),
        ),
        'Swim to the far floe. Today: Morning swim.',
      );
    });
  });

  test('every block is both drawn and heard: the catalog has a component '
      'for each, and each speaks for a goal that waits', () {
    final drawn = goalBlockCatalog.components.keys.toSet();

    expect(goalBlocks, isNotEmpty);
    for (final block in goalBlocks) {
      expect(drawn, contains(block.name));
      expect(block.build(swim.agentId), isA<Widget>());
      expect(
        block.spoken(reading(), swim.agentId),
        allOf(isNotNull, isNotEmpty),
        reason: '${block.name} has nothing to say',
      );
    }
    // And nothing is drawn that cannot be heard, but the surface's root.
    expect(drawn.difference({for (final block in goalBlocks) block.name}), {
      AgentReplyComponents.reply,
    });
  });
}
