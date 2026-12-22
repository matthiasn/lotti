import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/progress_bars/design_system_progress_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/model/goal_surface.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/a2ui/goal_block_catalog.dart';
import 'package:lotti/features/goals/ui/unified/goal_today_block.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_row.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:lotti/widgets/day_indicators/day_mark_strip.dart';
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

  Future<void> pump(
    WidgetTester tester,
    AgentReplySurface surface, {
    GoalProgressView? progress,
    Map<String, GoalHomeRow>? shown,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        GoalSurfaceView(surface: surface),
        overrides: [
          domainLoggerProvider.overrideWithValue(logger),
          habitsNowProvider.overrideWithValue(() => _now),
          ...goalHomeBlockOverrides([swim, dive], shown ?? rows),
          // A goal no single count measures.
          goalHomeRowProvider('goal-countless').overrideWithValue((
            row: GoalHomeRow.none,
            behind: false,
            resolved: true,
          )),
          // The week a progress block draws; never resolved when the test
          // gives none.
          for (final goal in [swim, dive])
            goalAgentProgressViewForSpanProvider(
              goalHomeProgressRequest(goal.agentId),
            ).overrideWith(
              (ref) => progress == null
                  ? Completer<GoalProgressView?>().future
                  : Future.syncValue(progress),
            ),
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

  group("a read's blocks", () {
    AgentReplySurface report(List<GoalSurfaceBlock> blocks) =>
        goalReportSurface(surfaceId: goalReportSurfaceId, blocks: blocks);
    GoalSurfaceBlock callout(String tone) => (
      component: GoalBlockComponents.callout,
      goalId: swim.agentId,
      text: 'Three swims in a row.',
      tone: tone,
    );
    final progress = (
      component: GoalBlockComponents.progress,
      goalId: swim.agentId,
      text: null,
      tone: null,
    );

    testWidgets("a callout shows the coach's line with the mark of its "
        'tone; a tone this build does not know reads as steady', (
      tester,
    ) async {
      for (final (tone, icon) in [
        (GoalCalloutTones.celebrate, LottiIcons.celebrate),
        (GoalCalloutTones.nudge, LottiIcons.tip),
        (GoalCalloutTones.steady, LottiIcons.info),
        ('later-tone', LottiIcons.info),
      ]) {
        await pump(tester, report([callout(tone)]));

        final shown = tester.widget<DesignSystemInlineCallout>(
          find.byKey(const ValueKey('goal-callout-block')),
        );
        expect(shown.text, 'Three swims in a row.', reason: tone);
        expect(shown.icon, icon, reason: tone);
        // A fresh scope for the next surface.
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('a callout without a line draws nothing', (tester) async {
      await pump(
        tester,
        report([
          (
            component: GoalBlockComponents.callout,
            goalId: swim.agentId,
            text: null,
            tone: GoalCalloutTones.celebrate,
          ),
        ]),
      );

      expect(find.byType(DesignSystemInlineCallout), findsNothing);
    });

    testWidgets("progress draws the goal's own count as a bar under the "
        'days of its week, read live', (tester) async {
      await pump(
        tester,
        report([callout(GoalCalloutTones.celebrate), progress]),
        progress: GoalProgressView(
          today: _today,
          compositeCompactWindow: const [
            DayMarkState.none,
            DayMarkState.full,
            DayMarkState.none,
            DayMarkState.none,
            DayMarkState.none,
            DayMarkState.full,
            DayMarkState.none,
          ],
        ),
      );

      final bar = tester.widget<DesignSystemProgressBar>(
        find.byType(DesignSystemProgressBar),
      );
      expect(bar.label, '1 of 3 this week');
      expect(bar.value, closeTo(1 / 3, 0.001));
      final marks = tester
          .widget<DayMarkStrip>(find.byType(DayMarkStrip))
          .marks;
      expect(marks.map((mark) => mark.state), [
        DayMarkState.none,
        DayMarkState.full,
        DayMarkState.none,
        DayMarkState.none,
        DayMarkState.none,
        DayMarkState.full,
        DayMarkState.none,
      ]);
      // Dated, ending today: each square is a day the user can name.
      expect(marks.last.day, _today);
      expect(marks.last.isToday, isTrue);
      expect(marks.first.day, _today.subtract(const Duration(days: 6)));
      // The callout comes first, as the surface orders them.
      expect(
        tester.getTopLeft(find.byType(DesignSystemInlineCallout)).dy,
        lessThan(tester.getTopLeft(find.byType(DesignSystemProgressBar)).dy),
      );
    });

    testWidgets('a week that met its count draws the bar full, in the '
        'colour of a thing done', (tester) async {
      await pump(
        tester,
        report([progress]),
        shown: {
          ...rows,
          swim.agentId: goalTestOpenRow('Morning swim', today: _today, done: 3),
        },
        progress: GoalProgressView(
          today: _today,
          compositeCompactWindow: const [
            DayMarkState.none,
            DayMarkState.full,
            DayMarkState.full,
            DayMarkState.none,
            DayMarkState.none,
            DayMarkState.full,
            DayMarkState.none,
          ],
        ),
      );

      final bar = tester.widget<DesignSystemProgressBar>(
        find.byType(DesignSystemProgressBar),
      );
      expect(bar.value, 1);
      expect(
        bar.progressColor,
        tester
            .element(find.byType(DesignSystemProgressBar))
            .designTokens
            .colors
            .alert
            .success
            .defaultColor,
      );
    });

    testWidgets('progress keeps its bar while the week is still being read, '
        'and draws nothing for a goal no single count measures', (
      tester,
    ) async {
      await pump(tester, report([progress]));

      expect(find.byType(DesignSystemProgressBar), findsOneWidget);
      expect(find.byType(DayMarkStrip), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await pump(
        tester,
        report([
          (
            component: GoalBlockComponents.progress,
            goalId: 'goal-countless',
            text: null,
            tone: null,
          ),
        ]),
      );

      expect(find.byType(DesignSystemProgressBar), findsNothing);
    });

    test('are heard as they are drawn: the line, then the count', () {
      expect(
        goalSurfaceSpokenText(
          report([callout(GoalCalloutTones.celebrate), progress]),
          reading(),
        ),
        'Three swims in a row. 1 of 3 this week',
      );
      // A goal without a single count has no count to say.
      expect(
        goalSurfaceSpokenText(
          report([progress]),
          reading([goalTestHomeEntry(swim, GoalHomeRow.none)]),
        ),
        isEmpty,
      );
    });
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
      final shown = (
        component: block.name,
        goalId: swim.agentId,
        text: 'Three swims in a row.',
        tone: GoalCalloutTones.celebrate,
      );
      expect(drawn, contains(block.name));
      expect(block.build(shown), isA<Widget>());
      expect(
        block.spoken(reading(), shown),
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
