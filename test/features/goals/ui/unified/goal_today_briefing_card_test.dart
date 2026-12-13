import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_health_data_types.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/evaluation/goal_signal_window.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_composer.dart';
import 'package:lotti/features/goals/ui/goal_log_today_sheet.dart';
import 'package:lotti/features/goals/ui/unified/goal_today_briefing_card.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_status.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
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

  GoalAgentHealth health(
    GoalTrackStatus status, {
    GoalSpecVersionEntity? spec,
  }) => (
    trackStatus: status,
    attainment: 0.5,
    reportOneLiner: null,
    pendingProposals: 0,
    spec: spec,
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

  group('live actions', () {
    final today = DateTime.utc(2026, 8, 15);
    late MockGoalHabitCompletionService service;
    late MockEntryCreationService creation;
    setUpAll(registerAllFallbackValues);
    setUp(() async {
      await setUpTestGetIt();
      service = MockGoalHabitCompletionService();
      creation = MockEntryCreationService();
    });
    tearDown(tearDownTestGetIt);

    Future<void> show(
      WidgetTester tester, {
      List<String> ids = const ['walk'],
      Set<String> allowed = const {'walk', 'read'},
      Set<String> recorded = const {},
      bool stale = false,
      DateTime? recordedAt,
      bool question = false,
      bool met = false,
      HabitCompletionType? outcome,
      bool automatic = false,
      ValueNotifier<Set<String>>? outcomes,
    }) async {
      final criteria = [
        for (final id in ids)
          GoalCriterion.habit(
            criterionId: id,
            habitId: id,
            window: const GoalWindow.rollingDays(count: 7),
            targetCount: 3,
          ),
      ];
      final spec = makeTestGoalSpecVersion(
        agentId: 'g',
        title: 'Evenings',
        createdAt: DateTime(2020),
        criteria: automatic
            ? const GoalCriterion.metric(
                criterionId: 'weight',
                dataType: GoalHealthDataTypes.weight,
                window: GoalWindow.rollingDays(count: 7),
                aggregation: GoalAggregation.dailySumThenAverage,
                target: 80,
                direction: GoalDirection.atMost,
                title: 'Weight',
              )
            : criteria.length == 1
            ? criteria.single
            : GoalCriterion.allOf(criterionId: 'all', criteria: criteria),
      );
      final progress = automatic
          ? buildGoalProgressView(
              criteria: spec.criteria,
              reference: today,
              signals: GoalSignalWindow(
                quantitativeDailySums: {
                  GoalHealthDataTypes.weight: {
                    for (var i = 0; i < 7; i++)
                      today.subtract(Duration(days: i)):
                          (met ? 76 : 85) + i * 0.5,
                  },
                },
              ),
            )
          : GoalProgressView(
              today: today,
              rootSatisfied: met,
              habits: [
                for (final id in ids)
                  GoalHabitProgressView(
                    habitId: id,
                    name: 'Habit $id',
                    targetCount: 3,
                    successfulWeeks: 0,
                    evaluatedSuccesses: met ? 3 : 0,
                    days: [
                      GoalProgressDay(
                        day: today,
                        value: 0,
                        habitCompletionType: outcome,
                      ),
                    ],
                  ),
              ],
            );
      final recordedListenable = outcomes ?? ValueNotifier(recorded);
      if (outcomes == null) addTearDown(recordedListenable.dispose);
      await withClock(fixedClock, () async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            ValueListenableBuilder<Set<String>>(
              valueListenable: recordedListenable,
              builder: (_, recordedIds, _) => GoalTodayBriefingCard(
                identities: [identity('g')],
                recordableHabitIds: allowed,
                recordedHabitIds: recordedIds,
                recordedAt: {'walk': ?recordedAt},
              ),
            ),
            overrides: [
              goalAgentHealthProvider('g').overrideWith(
                (_) async => health(
                  automatic
                      ? GoalTrackStatus.onTrack
                      : GoalTrackStatus.offTrack,
                  spec: spec,
                ),
              ),
              agentReportProvider('g').overrideWith(
                (_) async => report(
                  recordedAt == null ? 'No walk yet.' : 'You took a walk.',
                  [
                    if (recordedAt == null) 'Take a walk.',
                  ],
                ).copyWith(createdAt: today.add(const Duration(hours: 9))),
              ),
              agentStateProvider('g').overrideWith(
                (_) async => makeTestState().copyWith(
                  reportStaleAt: stale ? today : null,
                ),
              ),
              goalOpenQuestionProvider('g').overrideWithValue(
                question
                    ? AgentChatMessage(
                        id: 'q',
                        role: AgentChatRole.agent,
                        text: 'What helped?',
                        createdAt: today,
                      )
                    : null,
              ),
              goalAgentProgressViewProvider('g')
                  .overrideWith((_) async => progress),
              goalHabitCompletionServiceProvider.overrideWithValue(service),
              goalCaptureTargetProvider('g').overrideWith((_) async => 'row'),
              goalCategoryIdProvider('g').overrideWith((_) async => 'ice'),
              entryCreationServiceProvider.overrideWithValue(creation),
            ],
          ),
        );
        await tester.pumpAndSettle();
      });
    }

    Future<GoalHabitWriteResult> record() => service.markDoneIfOpen(
      agentId: 'g',
      habitId: 'walk',
      day: today,
    );

    testWidgets(
      'a single named habit records once and retires the old advice immediately',
      (tester) async {
        final gate = Completer<GoalHabitWriteResult>();
        when(record).thenAnswer((_) => gate.future);
        await show(tester);
        expect(find.text('Habit walk'), findsOneWidget);
        await withClock(fixedClock, () async {
          await tester.tap(find.text('Mark done'));
          await tester.tap(find.text('Mark done'));
          gate.complete(GoalHabitWriteResult.saved);
          await tester.pumpAndSettle();
        });
        verify(record).called(1);
        expect(find.text('Recorded today'), findsOneWidget);
        expect(find.text('Mark done'), findsNothing);
        expect(find.text('Next: Take a walk.'), findsNothing);
        expect(find.text('No walk yet.'), findsNothing);
      },
    );

    testWidgets('a late acknowledgement cannot revive a cleared outcome', (
      tester,
    ) async {
      final outcomes = ValueNotifier<Set<String>>({});
      addTearDown(outcomes.dispose);
      final gate = Completer<GoalHabitWriteResult>();
      when(record).thenAnswer((_) => gate.future);
      await show(tester, outcomes: outcomes);
      await withClock(fixedClock, () async {
        await tester.tap(find.text('Mark done'));
        outcomes.value = {'walk'};
        await tester.pump();
        expect(find.text('Recorded today'), findsOneWidget);
        outcomes.value = {};
        await tester.pump();
        gate.complete(GoalHabitWriteResult.saved);
        await tester.pumpAndSettle();
      });
      verify(record).called(1);
      expect(find.text('Recorded today'), findsNothing);
      expect(find.text('Mark done'), findsOneWidget);
    });

    testWidgets('an open chooser respects a skip that synced after opening', (
      tester,
    ) async {
      final outcomes = ValueNotifier<Set<String>>({});
      addTearDown(outcomes.dispose);
      await show(tester, ids: ['walk', 'read'], outcomes: outcomes);
      await withClock(fixedClock, () async {
        await tester.tap(find.text('Log today'));
        await tester.pumpAndSettle();
        final walk = find.byKey(const ValueKey('goal-log-today-mark-walk'));
        final previousTap = tester.widget<DesignSystemButton>(walk).onPressed!;
        outcomes.value = {'walk'};
        await tester.pumpAndSettle();
        previousTap();
        await tester.pumpAndSettle();
        verifyNever(record);
        expect(walk, findsNothing);
        expect(
          find.byKey(const ValueKey('goal-log-today-mark-read')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(GoalLogTodaySheet),
            matching: find.text('Recorded today'),
          ),
          findsOneWidget,
        );
      });
    });

    testWidgets('a failed submission keeps the action available', (
      tester,
    ) async {
      when(record).thenAnswer((_) async => GoalHabitWriteResult.failed);
      await show(tester);
      await withClock(fixedClock, () async {
        await tester.tap(find.text('Mark done'));
        await tester.pumpAndSettle();
      });
      verify(record).called(1);
      expect(find.textContaining('try again'), findsOneWidget);
      expect(find.text('Mark done'), findsOneWidget);
    });

    testWidgets(
      'multiple habits open a chooser restricted to available dimensions',
      (tester) async {
        await show(tester, ids: ['walk', 'read', 'private']);
        await withClock(fixedClock, () async {
          await tester.tap(find.text('Log today'));
          await tester.pumpAndSettle();
        });
        expect(find.byType(GoalLogTodaySheet), findsOneWidget);
        expect(find.text('Habit walk'), findsOneWidget);
        expect(find.text('Habit read'), findsOneWidget);
        expect(find.text('Habit private'), findsNothing);
        verifyNever(record);
        when(record).thenAnswer((_) async => GoalHabitWriteResult.saved);
        await withClock(fixedClock, () async {
          await tester.tap(
            find.byKey(const ValueKey('goal-log-today-mark-walk')),
          );
          await tester.pumpAndSettle();
          Navigator.of(tester.element(find.byType(GoalLogTodaySheet))).pop();
          await tester.pumpAndSettle();
        });
        verify(record).called(1);
        expect(find.text('Recorded today'), findsOneWidget);
        expect(find.text('Next: Take a walk.'), findsNothing);
        // The second visible habit can still be recorded.
        expect(find.text('Log today'), findsOneWidget);
      },
    );

    testWidgets('a live question routes speech and writing to this goal', (
      tester,
    ) async {
      when(() => creation.startRecording(linkedId: 'row', categoryId: 'ice'))
          .thenAnswer((_) async => 'audio');
      await show(tester, question: true);
      expect(find.text('What helped?'), findsOneWidget);
      expect(find.text('Mark done'), findsNothing);
      await tester.tap(find.text('Voice check-in'));
      await tester.pump();
      verify(() => creation.startRecording(linkedId: 'row', categoryId: 'ice'))
          .called(1);
      await tester.tap(find.text('Write a check-in'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<GoalCheckInComposer>(find.byType(GoalCheckInComposer))
            .agentId,
        'g',
      );
    });

    testWidgets('a stale report cannot repeat old instructions', (
      tester,
    ) async {
      await show(tester, stale: true);
      expect(find.text('Out of date'), findsOneWidget);
      expect(find.text('Next: Take a walk.'), findsNothing);
    });

    testWidgets(
      'a newer briefing can speak again without reopening the habit',
      (tester) async {
        await show(
          tester,
          recorded: {'walk'},
          recordedAt: today.add(const Duration(hours: 8)),
        );
        expect(find.text('Recorded today'), findsOneWidget);
        expect(find.text('You took a walk.'), findsOneWidget);
        expect(find.text('Mark done'), findsNothing);
      },
    );

    for (final source in ['overview', 'skip', 'miss']) {
      testWidgets(
        'an outcome from $source replaces instructions and prevents another write',
        (tester) async {
          await show(
            tester,
            recorded: source == 'overview' ? {'walk'} : {},
            outcome: switch (source) {
              'skip' => HabitCompletionType.skip,
              'miss' => HabitCompletionType.fail,
              _ => null,
            },
          );
          expect(find.text('Recorded today'), findsOneWidget);
          expect(find.text('Next: Take a walk.'), findsNothing);
          expect(find.text('Mark done'), findsNothing);
        },
      );
    }
    testWidgets(
      'a projected trend keeps the next step until the target is met',
      (tester) async {
        await show(tester, automatic: true);
        expect(find.text('On track'), findsOneWidget);
        expect(find.text('Next: Take a walk.'), findsOneWidget);
        expect(find.text('Mark done'), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await show(tester, automatic: true, met: true);
        expect(find.text('On track'), findsOneWidget);
        expect(find.text('Next: Take a walk.'), findsNothing);
        expect(find.text('No walk yet.'), findsOneWidget);
      },
    );

    for (final source in ['hidden', 'met']) {
      testWidgets('$source never turns prose into a habit write', (
        tester,
      ) async {
        await show(
          tester,
          allowed: source == 'hidden' ? {} : {'walk'},
          met: source == 'met',
        );
        expect(find.text('Evenings'), findsOneWidget);
        expect(find.text('Mark done'), findsNothing);
        expect(find.text('Log today'), findsNothing);
        expect(find.text('Habit walk'), findsNothing);
        if (source == 'met') {
          expect(find.text('Next: Take a walk.'), findsNothing);
        }
      });
    }
  });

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
