import 'package:clock/clock.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/ui/unified/goal_today_briefing_card.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_status.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/entity_factories.dart';

void main() {
  // The card shows today's briefings; the clock says which day that is.
  final fixedClock = Clock.fixed(DateTime(2026, 8, 15, 9));

  AgentIdentityEntity identity(String id) => makeTestIdentity(
    id: id,
    agentId: id,
    kind: AgentKinds.goalAgent,
    displayName: 'Agent $id',
  );

  GoalAgentHealth health(GoalTrackStatus status) => (
    trackStatus: status,
    attainment: 0.5,
    reportOneLiner: null,
    pendingProposals: 0,
    spec: null,
    direction: null,
    deficit: null,
    buffer: null,
  );

  AgentReportEntity report(String oneLiner, List<String> steps) =>
      makeTestReport(
        oneLiner: oneLiner,
        provenance: {
          'periodKey': '2026-08-15',
          GoalReportProvenanceKeys.sections: {
            GoalReportSectionKeys.nextActions: steps,
          },
        },
      );

  List<Override> overrides({
    required Map<String, GoalTrackStatus> statuses,
    required Map<String, AgentReportEntity?> reports,
  }) => [
    for (final entry in statuses.entries)
      goalAgentHealthProvider(
        entry.key,
      ).overrideWith((ref) async => health(entry.value)),
    for (final entry in reports.entries)
      agentReportProvider(entry.key).overrideWith((ref) async => entry.value),
  ];

  testWidgets("lists each goal's read and first next step, the goal behind "
      'first, and opens a goal on tap', (tester) async {
    final navigated = <String>[];
    beamToNamedOverride = navigated.add;
    addTearDown(() => beamToNamedOverride = null);
    await withClock(
      fixedClock,
      () => tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          SingleChildScrollView(
            child: GoalTodayBriefingCard(
              identities: [identity('walk'), identity('sleep')],
            ),
          ),
          overrides: overrides(
            statuses: {
              'walk': GoalTrackStatus.onTrack,
              'sleep': GoalTrackStatus.offTrack,
            },
            reports: {
              'walk': report('Two walks this week.', ['Walk after lunch.']),
              'sleep': report('Three late nights.', ['Lights out by 23:00.']),
            },
          ),
        ),
      ),
    );
    await withClock(fixedClock, tester.pumpAndSettle);

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Next: Walk after lunch.'), findsOneWidget);
    expect(find.text('Next: Lights out by 23:00.'), findsOneWidget);
    // The goal behind comes first.
    expect(
      tester.getTopLeft(find.text('Agent sleep')).dy,
      lessThan(tester.getTopLeft(find.text('Agent walk')).dy),
    );
    // Each line wears the page's own status vocabulary.
    expect(find.byType(UnifiedGoalStatusMark), findsNWidgets(2));

    await tester.tap(find.byKey(const ValueKey('goal-today-briefing-walk')));
    expect(navigated, ['/goals/details/walk']);
  });

  testWidgets('gives each goal a card of its own and clips a long read', (
    tester,
  ) async {
    final longRead = List.filled(60, 'steady').join(' ');
    await withClock(
      fixedClock,
      () => tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          SingleChildScrollView(
            child: GoalTodayBriefingCard(
              identities: [identity('walk'), identity('sleep')],
            ),
          ),
          overrides: overrides(
            statuses: {
              'walk': GoalTrackStatus.onTrack,
              'sleep': GoalTrackStatus.onTrack,
            },
            reports: {
              'walk': report(longRead, ['Walk.']),
              'sleep': report('Short.', ['Sleep.']),
            },
          ),
        ),
      ),
    );
    await withClock(fixedClock, tester.pumpAndSettle);

    expect(find.byType(DesignSystemSectionCard), findsNWidgets(2));
    final read = tester.widget<Text>(find.text(longRead));
    expect(read.maxLines, 3);
    expect(read.overflow, TextOverflow.ellipsis);
    // The clipped read stays complete in a tooltip.
    expect(
      find.byWidgetPredicate((w) => w is Tooltip && w.message == longRead),
      findsOneWidget,
    );
  });

  testWidgets("each goal's card wears its status as a coloured leading edge, "
      'a card apart from the next', (tester) async {
    await withClock(
      fixedClock,
      () => tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          SingleChildScrollView(
            child: GoalTodayBriefingCard(
              identities: [
                identity('walk'),
                identity('sleep'),
                identity('read'),
              ],
            ),
          ),
          overrides: overrides(
            statuses: {
              'walk': GoalTrackStatus.onTrack,
              'sleep': GoalTrackStatus.offTrack,
              'read': GoalTrackStatus.insufficientData,
            },
            reports: {
              'walk': report('Two walks this week.', ['Walk after lunch.']),
              'sleep': report('Three late nights.', ['Lights out by 23:00.']),
              'read': report('One chapter so far.', ['Read tonight.']),
            },
          ),
        ),
      ),
    );
    await withClock(fixedClock, tester.pumpAndSettle);

    final tokens = tester
        .element(find.byType(GoalTodayBriefingCard))
        .designTokens;
    Finder cardFinder(String agentId) => find.ancestor(
      of: find.byKey(ValueKey('goal-today-briefing-$agentId')),
      matching: find.byType(DesignSystemSectionCard),
    );
    Color? edgeOf(String agentId) =>
        tester.widget<DesignSystemSectionCard>(cardFinder(agentId)).accentColor;

    // Behind in the warning hue, on track in the success hue — the hues the
    // goal's face wears everywhere else.
    expect(edgeOf('sleep'), tokens.colors.alert.warning.defaultColor);
    expect(edgeOf('walk'), tokens.colors.alert.success.defaultColor);
    // A briefed goal with no register shows no status, so no edge either.
    expect(edgeOf('read'), isNull);
    expect(
      find.byKey(DesignSystemSectionCard.accentEdgeKey),
      findsNWidgets(2),
    );

    // The goal behind leads; the next card stands a card-item gap under it.
    final first = tester.getRect(cardFinder('sleep'));
    final nextTop = [
      tester.getRect(cardFinder('walk')).top,
      tester.getRect(cardFinder('read')).top,
    ].reduce((a, b) => a < b ? a : b);
    expect(nextTop - first.bottom, tokens.spacing.cardItemSpacing);
  });

  testWidgets('the next step is the heavier half of its line', (tester) async {
    await withClock(
      fixedClock,
      () => tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          SingleChildScrollView(
            child: GoalTodayBriefingCard(identities: [identity('walk')]),
          ),
          overrides: overrides(
            statuses: {'walk': GoalTrackStatus.onTrack},
            reports: {
              'walk': report('Two walks this week.', ['Walk after lunch.']),
            },
          ),
        ),
      ),
    );
    await withClock(fixedClock, tester.pumpAndSettle);

    final lineFinder = find.text('Next: Walk after lunch.');
    final line = tester.widget<Text>(lineFinder);
    final tokens = tester.element(lineFinder).designTokens;
    final spans = (line.textSpan! as TextSpan).children!.cast<TextSpan>();
    // "Next: " in the line's regular weight, the step semibold after it.
    expect(
      [for (final span in spans) (span.text, span.style?.fontWeight)],
      [
        ('Next: ', null),
        ('Walk after lunch.', tokens.typography.weight.semiBold),
        ('', null),
      ],
    );
    expect(line.style!.color, tokens.colors.interactive.enabled);
    expect(line.maxLines, 3);
  });

  testWidgets('with no goal briefed yet, the card takes no room at all', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        GoalTodayBriefingCard(identities: [identity('walk')]),
        overrides: overrides(
          statuses: {'walk': GoalTrackStatus.onTrack},
          reports: {'walk': null},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('goal-today-briefing')), findsNothing);
    expect(find.text('Today'), findsNothing);
    expect(tester.getSize(find.byType(GoalTodayBriefingCard)), Size.zero);
  });
}
