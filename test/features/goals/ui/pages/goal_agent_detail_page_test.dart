import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_health_data_types.dart';
import 'package:lotti/classes/goal_trigger_tokens.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/agent_surface_menu.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_stage_page.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposal_row_part.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposals_section_part.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart'
    show WakeRunCompletion;
import 'package:lotti/features/agents/workflow/wake_result.dart';
import 'package:lotti/features/ai/repository/inference_http_exception.dart';
import 'package:lotti/features/ai_consumption/state/consumption_providers.dart';
import 'package:lotti/features/ai_consumption/ui/widgets/consumption_summary_pill.dart';
import 'package:lotti/features/categories/ui/widgets/category_crumb.dart';
import 'package:lotti/features/companion/animation/mouth_track.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/evaluation/goal_reading_verdict.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/model/goal_assessment.dart';
import 'package:lotti/features/goals/model/goal_surface.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/service/goal_health_refresh_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_charter_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/state/goal_promise_providers.dart';
import 'package:lotti/features/goals/state/goal_task_providers.dart';
import 'package:lotti/features/goals/ui/charter/goal_charter_card.dart';
import 'package:lotti/features/goals/ui/charter/goal_charter_sheet.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_composer.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_panel_card.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_timeline.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkins_section.dart';
import 'package:lotti/features/goals/ui/goal_action_bar.dart';
import 'package:lotti/features/goals/ui/goal_agent_chat_pane.dart';
import 'package:lotti/features/goals/ui/goal_assessment_widgets.dart';
import 'package:lotti/features/goals/ui/goal_banner_card.dart';
import 'package:lotti/features/goals/ui/goal_earlier_days_sheet.dart';
import 'package:lotti/features/goals/ui/goal_log_today_sheet.dart';
import 'package:lotti/features/goals/ui/goal_next_step_card.dart';
import 'package:lotti/features/goals/ui/goal_progress_card.dart';
import 'package:lotti/features/goals/ui/goal_promise_card.dart';
import 'package:lotti/features/goals/ui/goal_promise_sheet.dart';
import 'package:lotti/features/goals/ui/goal_suggestions_band.dart';
import 'package:lotti/features/goals/ui/pages/goal_agent_detail_page.dart';
import 'package:lotti/features/goals/ui/unified/goal_companion.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_status.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:lotti/features/habits/ui/charts/habit_completion_rate_chart.dart';
import 'package:lotti/features/habits/ui/widgets/habits_chart_card.dart';
import 'package:lotti/features/nudges/model/nudge_banner_entry.dart';
import 'package:lotti/features/nudges/model/nudge_entity_view.dart';
import 'package:lotti/features/nudges/state/nudge_banner_providers.dart';
import 'package:lotti/features/nudges/ui/nudge_banner_exposure_tracker.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/repositories/entry_category_move.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:lotti/widgets/day_indicators/day_mark_cell.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:lotti/widgets/misc/timespan_segmented_control.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:lotti/widgets/nav_bar/design_system_bottom_navigation_bar.dart';
import 'package:lotti/widgets/transcript/folded_words.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../test_utils/material_ui_finders.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/agent_card_test_utils.dart';
import '../../../agents/test_data/change_set_factories.dart';
import '../../../ai_consumption/test_utils.dart';
import '../../../habits/test_utils.dart';
import '../../../relationships/helpers/check_in_speech_fakes.dart';
import '../../../tts/test_utils.dart';
import '../../helpers/goal_check_in_fixtures.dart';
import '../../helpers/goal_task_fixtures.dart';

void main() {
  late FakeAudioRecorderController recorder;
  setUp(() => recorder = FakeAudioRecorderController());

  /// For a sheet that is recording: the visualizer never settles.
  Future<void> pumpFrames(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  final goalIdentity = AgentDomainEntity.agent(
    id: 'goal-1',
    agentId: 'goal-1',
    kind: AgentKinds.goalAgent,
    displayName: 'Move more',
    lifecycle: AgentLifecycle.active,
    mode: AgentInteractionMode.autonomous,
    allowedCategoryIds: const {},
    currentStateId: 'goal-1:state',
    config: const AgentConfig(),
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
    vectorClock: null,
  ) as AgentIdentityEntity;
  testWidgets('renders the health header and one-line read without an empty '
      'timeline section', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final completionService = MockGoalHabitCompletionService();
    when(
      () => completionService.requestReportRefresh('goal-1'),
    ).thenReturn('refresh-run');
    final navigated = <String>[];
    beamToNamedOverride = navigated.add;
    addTearDown(() => beamToNamedOverride = null);
    final spec = AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec-v1',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Move more',
      statement: 'Average 10,000 steps per day over a rolling week.',
      criteria: const GoalCriterion.metric(
        criterionId: 'steps',
        dataType: 'cumulative_step_count',
        window: GoalWindow.rollingDays(count: 7),
        aggregation: GoalAggregation.dailySumThenAverage,
        target: 10000,
      ),
      createdAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalSpecVersionEntity;

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        // As the shell renders a goal page: its launcher slid away, so the
        // page's own bar is the only thing at the bottom edge.
        const DesignSystemBottomNavigationOverlayHeight(
          height: 0,
          barDocked: false,
          child: GoalAgentDetailPage(agentId: 'goal-1'),
        ),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.atRisk,
              attainment: 0.64,
              reportOneLiner: 'Two short days this week.',
              pendingProposals: 0,
              spec: spec,
              direction: GoalHealthDirection.up,
              deficit: null,
              buffer: null,
            ),
          ),
          goalAgentProgressViewForSpanProvider((
            agentId: 'goal-1',
            historyDays: 14,
          )).overrideWith(
            (ref) async => GoalProgressView(
              today: DateTime.utc(2026, 8, 11),
              metric: GoalMetricProgressView(
                name: 'Daily steps',
                target: 10000,
                days: [
                  for (var day = 5; day <= 11; day++)
                    GoalProgressDay(
                      day: DateTime.utc(2026, 8, day),
                      value: day.isEven ? 11000 : 7000,
                    ),
                ],
              ),
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
          goalHabitCompletionServiceProvider.overrideWithValue(
            completionService,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // App bar + detail header.
    expect(find.text('Move more'), findsNWidgets(2));
    // The SAME four-pill vocabulary as the unified Goals list: runtime
    // atRisk reads "At risk" here exactly as it does on the list row — and
    // the detail surface never displays a percentage.
    expect(find.text('At risk'), findsNWidgets(2));
    expect(find.text('Trending up'), findsOneWidget);
    expect(find.byIcon(LottiIcons.trendingUp), findsOneWidget);
    expect(find.textContaining('% of target'), findsNothing);
    // The metric card (the §4b Signals section) carries the dimension name
    // under its section heading; the old Watching list is gone.
    expect(find.text('Daily steps'), findsOneWidget);
    expect(find.text('Measured'), findsOneWidget);
    expect(find.text('Watching'), findsNothing);
    expect(find.text('Health data'), findsOneWidget);
    // The statement no longer repeats in the header — the title carries the
    // goal's identity, and the full definition lives behind Edit goal.
    expect(
      find.textContaining(
        'Average 10,000 steps per day over a rolling week.',
      ),
      findsNothing,
    );
    // The narrative hero card wears the task agent section's shared panel
    // (same title, same chrome) with the one-line fallback.
    expect(
      find.byKey(const ValueKey('goal-agent-read-card')),
      findsOneWidget,
    );
    expect(
      find.text('Two short days this week.'),
      findsOneWidget,
    );
    expect(find.text('Interactions'), findsNothing);
    expect(find.text('Automatic updates'), findsNothing);
    expect(find.text('About this agent'), findsNothing);

    // The read's own menu updates it.
    final update = find.byKey(const ValueKey('goal-agent-read-card'));
    await tester.ensureVisible(update);
    await openAgentCardMenu(tester);
    await tester.tap(agentCardMenuRow('update'));
    await tester.pumpAndSettle();
    verify(
      () => completionService.requestReportRefresh('goal-1'),
    ).called(1);

    // The menu every agent surface shares — the person page's too.
    expect(
      tester.widget(find.byKey(const ValueKey('goal-menu'))),
      isA<AgentSurfaceMenuButton>(),
    );
    await tester.tap(find.byKey(const ValueKey('goal-menu-trigger')));
    await tester.pumpAndSettle();
    expect(find.text('Automatic updates'), findsOneWidget);
    // Over a dimmed page, not floating on an undimmed one.
    expect(
      tester
          .widgetList<ModalBarrier>(find.byType(ModalBarrier))
          .any((barrier) => (barrier.color?.a ?? 0) > 0),
      isTrue,
    );
    await tester.tap(find.text('Edit goal'));
    expect(navigated, ['/goals/details/goal-1/edit']);
    navigated.clear();

    final scrollable = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(CustomScrollView).first,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    // The page sits on the app's content gutter, as a task's and a
    // person's page do: its cards line up with theirs.
    final gutter = tester
        .element(find.byType(GoalAgentDetailPage))
        .designTokens
        .spacing
        .step5;
    final pagePadding = tester
        .widget<SliverPadding>(find.byType(SliverPadding).first)
        .padding
        .resolve(TextDirection.ltr);
    expect((pagePadding.left, pagePadding.right), (gutter, gutter));

    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pump();
    expect(find.text('Measured'), findsOneWidget);
    // Scrolled to the end, the page's last card stands clear of the docked
    // bar rather than under its glass.
    expect(
      tester
          .getRect(
            find
                .descendant(
                  of: find.byType(CustomScrollView).first,
                  matching: find.byType(Column),
                )
                .first,
          )
          .bottom,
      lessThanOrEqualTo(
        tester.getRect(find.byType(GoalActionBar)).top,
      ),
    );
    // One doorway to the conversation — no second button at the page's foot.
    expect(find.text('Talk to your coach'), findsOneWidget);
    // The phone header's labelled doorway, as on the person page.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('goal-detail-chat-action')),
        matching: find.text('Talk to your coach'),
      ),
      findsOneWidget,
    );
    // It may take up to half the bar, which its label needs: more than the
    // spacing step that used to cut it off, whichever font the run has.
    expect(
      tester
          .getSize(find.byKey(const ValueKey('goal-detail-chat-action')))
          .width,
      allOf(
        greaterThan(
          tester
              .element(find.byType(GoalAgentDetailPage))
              .designTokens
              .spacing
              .step13,
        ),
        lessThanOrEqualTo(
          tester.getSize(find.byType(GoalAgentDetailPage)).width / 2,
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('goal-detail-chat-action')));
    await tester.pump();
    expect(navigated, ['/goals/details/goal-1/chat']);
  });

  testWidgets('opening a goal re-imports the health signals it watches', (
    tester,
  ) async {
    final healthImport = MockHealthImport();
    when(
      () => healthImport.fetchHealthDataDelta(any()),
    ).thenAnswer((_) async {});
    final spec = AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec-v1',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Move more',
      statement: 'Average 10,000 steps per day over a rolling week.',
      criteria: const GoalCriterion.metric(
        criterionId: 'steps',
        dataType: 'cumulative_step_count',
        window: GoalWindow.rollingDays(count: 7),
        aggregation: GoalAggregation.dailySumThenAverage,
        target: 10000,
      ),
      createdAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalSpecVersionEntity;

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 0.9,
              reportOneLiner: null,
              pendingProposals: 0,
              spec: spec,
              direction: GoalHealthDirection.flat,
              deficit: null,
              buffer: null,
            ),
          ),
          goalAgentProgressViewForSpanProvider((
            agentId: 'goal-1',
            historyDays: 14,
          )).overrideWith((ref) async => null),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
          goalHealthRefreshServiceProvider.overrideWithValue(
            GoalHealthRefreshService(healthImport),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Health samples reach the journal only through an import, and nothing
    // else on this page triggers one: without this the card can show
    // yesterday's steps beside today's date and be entirely correct about the
    // database while wrong about the user.
    verify(
      () => healthImport.fetchHealthDataDelta('cumulative_step_count'),
    ).called(1);

    // ...and exactly once per visit. This page rebuilds on every provider
    // tick, and a fetch per rebuild would hammer the health store.
    await tester.pump();
    await tester.pumpAndSettle();
    verifyNoMoreInteractions(healthImport);
  });

  testWidgets(
    "the goal's category sits above its name as the person page's selector, "
    'and a pick moves the goal there',
    (tester) async {
      final cache = MockEntitiesCacheService();
      final fitness = CategoryDefinition(
        id: 'cat-fit',
        name: 'Fitness',
        color: '#3A7BD5',
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        vectorClock: null,
        private: false,
        active: true,
      );
      final crew = fitness.copyWith(id: 'cat-crew', name: 'Launch crew');
      when(() => cache.getCategoryById(any())).thenReturn(null);
      when(() => cache.getCategoryById('cat-fit')).thenReturn(fitness);
      when(() => cache.getCategoryById('cat-crew')).thenReturn(crew);
      when(() => cache.sortedCategories).thenReturn([fitness, crew]);
      await setUpTestGetIt(
        additionalSetup: () =>
            getIt.registerSingleton<EntitiesCacheService>(cache),
      );
      addTearDown(tearDownTestGetIt);
      final move = MockEntryCategoryMove();
      when(() => move.move(any(), any())).thenAnswer((_) async => true);
      var categoryReads = 0;

      final overrides = <Override>[
        habitsControllerProvider.overrideWith(
          () => FakeHabitsController(
            HabitsState.initial(now: DateTime(2026, 8, 11)),
          ),
        ),
        agentIdentityProvider(
          'goal-1',
        ).overrideWith((ref) async => goalIdentity),
        goalAgentHealthProvider('goal-1').overrideWith(
          (ref) async => (
            trackStatus: GoalTrackStatus.onTrack,
            attainment: 1.0,
            reportOneLiner: null,
            pendingProposals: 0,
            spec: null,
            direction: null,
            deficit: null,
            buffer: null,
          ),
        ),
        selfTargetedSuggestionListProvider('goal-1')
            .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
        agentMessagesByThreadProvider(
          'goal-1',
        ).overrideWith((ref) async => {}),
        agentReportProvider('goal-1').overrideWith((ref) async => null),
        entitiesCacheServiceProvider.overrideWithValue(cache),
        entryCategoryMoveProvider.overrideWithValue(move),
        goalEntryIdProvider('goal-1').overrideWithValue('goal-row-1'),
        audioRecorderControllerProvider.overrideWith(() => recorder),
        goalCategoryIdProvider('goal-1').overrideWith((ref) async {
          categoryReads++;
          return 'cat-fit';
        }),
      ];
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const GoalAgentDetailPage(agentId: 'goal-1'),
          overrides: overrides,
        ),
      );
      await tester.pumpAndSettle();

      final crumb = find.byKey(const ValueKey('goal-category-crumb'));
      expect(
        find.descendant(of: crumb, matching: find.text('Fitness')),
        findsOneWidget,
      );
      // Above the goal's name, as the person's category sits above theirs.
      expect(
        tester.getTopLeft(crumb).dy,
        lessThan(tester.getTopLeft(find.text('Move more').first).dy),
      );

      await tester.tap(crumb);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Launch crew'));
      await tester.pumpAndSettle();

      verify(() => move.move('goal-row-1', 'cat-crew')).called(1);
      // The header reads the goal's category again once the move landed.
      expect(categoryReads, 2);

      // The user leaves the goal while the toast's Undo is still live; the
      // move it undoes then reports back to a page that is gone.
      final onMoved = tester.widget<CategoryCrumb>(crumb).onMoved!;
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const SizedBox.shrink(),
          overrides: overrides,
        ),
      );
      onMoved('cat-ops');
      await tester.pump();

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    "on a wide window the goal's category and name share the cards' left "
    'edge, whatever the title length',
    (tester) async {
      tester.view.physicalSize = const Size(1600, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cache = MockEntitiesCacheService();
      final fitness = CategoryDefinition(
        id: 'cat-fit',
        name: 'Fitness',
        color: '#3A7BD5',
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        vectorClock: null,
        private: false,
        active: true,
      );
      final crew = fitness.copyWith(id: 'cat-crew', name: 'Launch crew');
      when(() => cache.getCategoryById(any())).thenReturn(null);
      when(() => cache.getCategoryById('cat-fit')).thenReturn(fitness);
      when(() => cache.getCategoryById('cat-crew')).thenReturn(crew);
      when(() => cache.sortedCategories).thenReturn([fitness, crew]);
      await setUpTestGetIt(
        additionalSetup: () =>
            getIt.registerSingleton<EntitiesCacheService>(cache),
      );
      addTearDown(tearDownTestGetIt);
      final move = MockEntryCategoryMove();
      when(() => move.move(any(), any())).thenAnswer((_) async => true);

      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const GoalAgentDetailPage(agentId: 'goal-1'),
          overrides: [
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(
                HabitsState.initial(now: DateTime(2026, 8, 11)),
              ),
            ),
            agentIdentityProvider(
              'goal-1',
            ).overrideWith((ref) async => goalIdentity),
            goalAgentHealthProvider('goal-1').overrideWith(
              (ref) async => (
                trackStatus: GoalTrackStatus.onTrack,
                attainment: 1.0,
                reportOneLiner: null,
                pendingProposals: 0,
                spec: null,
                direction: null,
                deficit: null,
                buffer: null,
              ),
            ),
            selfTargetedSuggestionListProvider(
              'goal-1',
            ).overrideWith((ref) async => const UnifiedSuggestionList.empty()),
            agentMessagesByThreadProvider(
              'goal-1',
            ).overrideWith((ref) async => {}),
            agentReportProvider('goal-1').overrideWith((ref) async => null),
            entitiesCacheServiceProvider.overrideWithValue(cache),
            entryCategoryMoveProvider.overrideWithValue(move),
            goalEntryIdProvider('goal-1').overrideWithValue('goal-row-1'),
            audioRecorderControllerProvider.overrideWith(() => recorder),
            goalCategoryIdProvider(
              'goal-1',
            ).overrideWith((ref) async => 'cat-fit'),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final crumb = find.byKey(const ValueKey('goal-category-crumb'));
      final card = find.byType(GoalCharterCard);
      expect(card, findsOneWidget);
      // The crumb hangs its hover wash a step outside the gutter, so its
      // icon — not its box — starts where the cards do.
      final tokens = tester.element(crumb).designTokens;
      expect(
        tester.getTopLeft(crumb).dx + tokens.spacing.step1,
        moreOrLessEquals(
          tester.getTopLeft(card).dx,
          epsilon: tokens.spacing.step1,
        ),
      );
    },
  );

  group('update-failure feedback on the read card', () {
    Future<void> pump(
      WidgetTester tester, {
      required WakeRunCompletion outcome,
      AgentStateEntity? agentState,
      AgentReportEntity? report,
      GoalSpecVersionEntity? spec,
    }) => tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalReportWakeOutcomeProvider(
            'goal-1',
          ).overrideWith((ref) => Stream.value(outcome)),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: 'Seven for seven.',
              pendingProposals: 0,
              spec: spec,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => report),
          agentStateProvider('goal-1').overrideWith((ref) async => agentState),
        ],
      ),
    );

    testWidgets('a failed update surfaces its reason on the read card', (
      tester,
    ) async {
      await pump(
        tester,
        outcome: WakeRunCompletion(
          runKey: 'run-fail',
          agentId: 'goal-1',
          status: WakeRunStatus.failed,
          triggerTokens: const {goalReportRefreshTriggerToken},
          finishedAt: DateTime(2026, 8, 16, 19, 14),
          error: StateError(
            'InferenceHttpException (HTTP 429): Insufficient balance '
            'for request. Required: 74, Available: 0',
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Fourteen silent failures cost a debugging session: the card must
      // SAY the update died, and say why in the provider's own words (the
      // "Bad state: " executor wrapping stripped).
      expect(
        find.byKey(const ValueKey('goal-agent-update-failed')),
        findsOneWidget,
      );
      expect(find.textContaining('Last update failed'), findsOneWidget);
      expect(find.textContaining('Insufficient balance'), findsOneWidget);
      expect(find.textContaining('Bad state'), findsNothing);
    });

    // Regression: a real failed wake reaches the card as a type-only
    // WakeFailedException, so the card said "workflow failed
    // (InferenceHttpException)" instead of the provider's words.
    testWidgets("a failed wake's provider words reach the read card", (
      tester,
    ) async {
      await pump(
        tester,
        outcome: WakeRunCompletion(
          runKey: 'run-fail',
          agentId: 'goal-1',
          status: WakeRunStatus.failed,
          triggerTokens: const {goalReportRefreshTriggerToken},
          finishedAt: DateTime(2026, 8, 16, 19, 14),
          error: const WakeFailedException(
            kind: 'goal',
            reason: 'Goal Phase B workflow failed (InferenceHttpException)',
            cause: InferenceHttpException(
              'Insufficient balance for request',
              provider: 'Melious',
              statusCode: 429,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Last update failed — Insufficient balance for request'),
        findsOneWidget,
      );
      expect(find.textContaining('workflow failed'), findsNothing);
    });

    testWidgets('a successful update surfaces nothing — completed outcomes '
        'clear the failure line', (tester) async {
      await pump(
        tester,
        outcome: const WakeRunCompletion(
          runKey: 'run-ok',
          agentId: 'goal-1',
          status: WakeRunStatus.completed,
          triggerTokens: {goalReportRefreshTriggerToken},
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('goal-agent-update-failed')),
        findsNothing,
      );
    });

    testWidgets('one mounted page walks failed → retrying → completed: the '
        'line shows, steps aside for the running state, and stays gone '
        'after the retry lands', (tester) async {
      final outcomes = StreamController<WakeRunCompletion>.broadcast();
      addTearDown(outcomes.close);
      final running = StreamController<bool>.broadcast();
      addTearDown(running.close);
      final refreshRunning = StreamController<bool>.broadcast();
      addTearDown(refreshRunning.close);
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const GoalAgentDetailPage(agentId: 'goal-1'),
          overrides: [
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(
                HabitsState.initial(now: DateTime(2026, 8, 11)),
              ),
            ),
            agentIdentityProvider(
              'goal-1',
            ).overrideWith((ref) async => goalIdentity),
            goalReportWakeOutcomeProvider(
              'goal-1',
            ).overrideWith((ref) => outcomes.stream),
            agentIsRunningProvider(
              'goal-1',
            ).overrideWith((ref) => running.stream),
            goalReportWakeInFlightProvider(
              'goal-1',
            ).overrideWith((ref) => refreshRunning.stream),
            goalAgentHealthProvider('goal-1').overrideWith(
              (ref) async => (
                trackStatus: GoalTrackStatus.onTrack,
                attainment: 1.0,
                reportOneLiner: 'Seven for seven.',
                pendingProposals: 0,
                spec: null,
                direction: null,
                deficit: null,
                buffer: null,
              ),
            ),
            selfTargetedSuggestionListProvider(
              'goal-1',
            ).overrideWith((ref) async => const UnifiedSuggestionList.empty()),
            agentMessagesByThreadProvider(
              'goal-1',
            ).overrideWith((ref) async => {}),
            agentReportProvider('goal-1').overrideWith((ref) async => null),
            agentStateProvider('goal-1').overrideWith((ref) async => null),
          ],
        ),
      );
      await tester.pumpAndSettle();
      final failureLine = find.byKey(
        const ValueKey('goal-agent-update-failed'),
      );
      expect(failureLine, findsNothing);

      // The refresh dies: the line appears.
      running.add(false);
      outcomes.add(
        WakeRunCompletion(
          runKey: 'run-fail',
          agentId: 'goal-1',
          status: WakeRunStatus.failed,
          triggerTokens: const {goalReportRefreshTriggerToken},
          error: StateError('Insufficient balance for request'),
        ),
      );
      await tester.pumpAndSettle();
      expect(failureLine, findsOneWidget);

      // An UNRELATED wake for the same agent starts — a chat reply, a
      // Phase A subscription tick. The agent-wide running flag flips, but
      // the failure line must not blink away: only a report refresh
      // (workspace-scoped) takes its stage.
      running.add(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(failureLine, findsOneWidget);

      // A report-refresh RETRY starts: the running state takes the stage.
      // Bounded pumps — the automation row's progress affordance animates,
      // so the tree never settles while a run is active.
      refreshRunning.add(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(failureLine, findsNothing);

      // The retry lands: completed clears the failure for good.
      running.add(false);
      refreshRunning.add(false);
      outcomes.add(
        const WakeRunCompletion(
          runKey: 'run-ok',
          agentId: 'goal-1',
          status: WakeRunStatus.completed,
          triggerTokens: {goalReportRefreshTriggerToken},
        ),
      );
      await tester.pumpAndSettle();
      expect(failureLine, findsNothing);
    });

    testWidgets('a run says the coach is thinking, a chat reply too, and never '
        'that the read is out of date', (
      tester,
    ) async {
      final running = StreamController<bool>.broadcast();
      addTearDown(running.close);
      final refreshRunning = StreamController<bool>.broadcast();
      addTearDown(refreshRunning.close);
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const GoalAgentDetailPage(agentId: 'goal-1'),
          overrides: [
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(
                HabitsState.initial(now: DateTime(2026, 8, 11)),
              ),
            ),
            agentIdentityProvider(
              'goal-1',
            ).overrideWith((ref) async => goalIdentity),
            goalReportWakeOutcomeProvider(
              'goal-1',
            ).overrideWith((ref) => const Stream<WakeRunCompletion>.empty()),
            agentIsRunningProvider(
              'goal-1',
            ).overrideWith((ref) => running.stream),
            goalReportWakeInFlightProvider(
              'goal-1',
            ).overrideWith((ref) => refreshRunning.stream),
            goalAgentHealthProvider('goal-1').overrideWith(
              (ref) async => (
                trackStatus: GoalTrackStatus.onTrack,
                attainment: 1.0,
                reportOneLiner: 'Seven for seven.',
                pendingProposals: 0,
                spec: null,
                direction: null,
                deficit: null,
                buffer: null,
              ),
            ),
            selfTargetedSuggestionListProvider(
              'goal-1',
            ).overrideWith((ref) async => const UnifiedSuggestionList.empty()),
            agentMessagesByThreadProvider(
              'goal-1',
            ).overrideWith((ref) async => {}),
            agentReportProvider('goal-1').overrideWith((ref) async => null),
            agentStateProvider('goal-1').overrideWith((ref) async => null),
          ],
        ),
      );
      await tester.pumpAndSettle();
      final thinking = find.descendant(
        of: agentCardStatus,
        matching: find.text('Thinking…'),
      );

      // An UNRELATED wake — a chat reply, a Phase A subscription tick —
      // holds the agent lock: the read cannot be updated meanwhile, but it is
      // not being replaced either, so it must not be declared out of date.
      // Bounded pumps: the pill's spinner animates.
      running.add(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(thinking, findsOneWidget);
      expect(find.textContaining('Out of date'), findsNothing);

      // A report refresh, whether or not the lock is reported beside it.
      running.add(false);
      refreshRunning.add(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(thinking, findsOneWidget);

      // It lands with nothing stale: fresh again, and only now.
      refreshRunning.add(false);
      await tester.pumpAndSettle();
      expect(agentCardStatus, findsNothing);
    });

    testWidgets('a timed-out run that publishes LATE clears its own timeout '
        'error — the displayed report outranks the aborted outcome', (
      tester,
    ) async {
      await pump(
        tester,
        outcome: WakeRunCompletion(
          runKey: 'run-timeout',
          agentId: 'goal-1',
          status: WakeRunStatus.aborted,
          triggerTokens: const {goalReportRefreshTriggerToken},
          startedAt: DateTime(2026, 8, 16, 19),
          finishedAt: DateTime(2026, 8, 16, 19, 10),
          error: TimeoutException('timeout'),
        ),
        // The executor future was allowed to finish after the cap: its
        // report lands by notification, with no completed outcome and no
        // fresh watermark.
        report: AgentDomainEntity.agentReport(
          id: 'report-late',
          agentId: 'goal-1',
          scope: AgentReportScopes.current,
          createdAt: DateTime(2026, 8, 16, 19, 12),
          vectorClock: null,
          oneLiner: 'Late but landed.',
          tldr: 'Late but landed.',
          content: 'The slow run finished after the cap.',
          provenance: const {'specVersionId': 'goal-1:spec-v1'},
        ) as AgentReportEntity,
        spec: AgentDomainEntity.goalSpecVersion(
          id: 'goal-1:spec-v1',
          agentId: 'goal-1',
          version: 1,
          status: GoalSpecVersionStatus.active,
          authoredBy: 'user',
          title: 'Move more',
          statement: 'Walk this week.',
          criteria: const GoalCriterion.habit(
            criterionId: 'walk',
            habitId: 'walk',
            window: GoalWindow.rollingDays(count: 7),
            targetCount: 3,
          ),
          createdAt: DateTime(2026, 8),
          vectorClock: null,
        ) as GoalSpecVersionEntity,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Late but landed.'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('goal-agent-update-failed')),
        findsNothing,
      );
    });

    testWidgets('a success synced from ANOTHER device outranks an older '
        'local failure — the freshness watermark hides the line', (
      tester,
    ) async {
      await pump(
        tester,
        outcome: WakeRunCompletion(
          runKey: 'run-fail',
          agentId: 'goal-1',
          status: WakeRunStatus.failed,
          triggerTokens: const {goalReportRefreshTriggerToken},
          startedAt: DateTime(2026, 8, 16, 19, 13),
          finishedAt: DateTime(2026, 8, 16, 19, 14),
          error: StateError('Insufficient balance for request'),
        ),
        // The other device's successful refresh arrives by sync as agent
        // state whose freshness watermark (the successful run's START)
        // postdates this failure's start.
        agentState: AgentDomainEntity.agentState(
          id: 'goal-1:state',
          agentId: 'goal-1',
          slots: const AgentSlots(),
          updatedAt: DateTime(2026, 8, 16, 19, 30),
          vectorClock: null,
          reportFreshAt: DateTime(2026, 8, 16, 19, 30),
          reportStaleAt: DateTime(2026, 8, 16, 19, 13),
        ) as AgentStateEntity,
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('goal-agent-update-failed')),
        findsNothing,
      );
    });
  });

  testWidgets('a banner snoozed from the shell dock STAYS on its goal page, '
      'captioned with when it returns to the bar', (tester) async {
    final now = DateTime(2026, 8, 11, 12);
    final snoozed = AgentDomainEntity.goalNudge(
      id: 'ad-goal-1',
      agentId: 'goal-1',
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'Two walks left this window.',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd',
      createdAt: DateTime(2026, 8, 10),
      updatedAt: DateTime(2026, 8, 10),
      vectorClock: null,
    ) as GoalNudgeEntity;
    await withClock(Clock.fixed(now), () async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const GoalAgentDetailPage(agentId: 'goal-1'),
          overrides: [
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(
                HabitsState.initial(now: DateTime(2026, 8, 11)),
              ),
            ),
            agentIdentityProvider(
              'goal-1',
            ).overrideWith((ref) async => goalIdentity),
            goalAgentHealthProvider('goal-1').overrideWith(
              (ref) async => (
                trackStatus: GoalTrackStatus.onTrack,
                attainment: 1.0,
                reportOneLiner: 'Seven for seven.',
                pendingProposals: 0,
                spec: null,
                direction: null,
                deficit: null,
                buffer: null,
              ),
            ),
            activeGoalNudgesProvider.overrideWith(
              (ref) async => [
                (
                  nudge: NudgeEntityView.of(
                    snoozed.copyWith(
                      snoozedUntil: now.add(const Duration(hours: 1)),
                    ),
                  )!,
                  subjectTitle: 'Move more',
                  kind: NudgeBannerKind.goal,
                  tapRoute: '/goals/details/goal-1',
                ),
              ],
            ),
            nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
            selfTargetedSuggestionListProvider(
              'goal-1',
            ).overrideWith((ref) async => const UnifiedSuggestionList.empty()),
            agentMessagesByThreadProvider(
              'goal-1',
            ).overrideWith((ref) async => {}),
            agentReportProvider('goal-1').overrideWith((ref) async => null),
          ],
        ),
      );
      // Bounded pumps: the return countdown runs a real second-tick.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // The shell dock filters this banner out (visibleNudgeBannerEntries),
      // but the goal page does NOT: the banner card stays, and the caption
      // says when it returns to the bar instead of letting it vanish.
      expect(find.text('Two walks left this window.'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('goal-banner-shell-return-countdown')),
        findsOneWidget,
      );
      expect(
        find.textContaining('Hidden from the banner bar'),
        findsOneWidget,
      );
      expect(find.textContaining('1:00:00'), findsOneWidget);
    });
  });

  testWidgets('the return countdown ticks down, disappears when the quiet '
      'interval passes, and re-arms when a new snooze lands on the same '
      'banner', (tester) async {
    var current = DateTime(2026, 8, 11, 12);
    final entriesNotifier = ValueNotifier<List<NudgeBannerEntry>>([]);
    addTearDown(entriesNotifier.dispose);
    NudgeBannerEntry snoozedEntry(DateTime until) => (
      nudge: NudgeEntityView.of(
        AgentDomainEntity.goalNudge(
          id: 'ad-goal-1',
          agentId: 'goal-1',
          status: NudgeStatus.active,
          brief: const NudgeBrief(
            headline: 'Two walks left this window.',
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.steady,
          ),
          briefDigest: 'd',
          snoozedUntil: until,
          createdAt: DateTime(2026, 8, 10),
          updatedAt: DateTime(2026, 8, 10),
          vectorClock: null,
        ),
      )!,
      subjectTitle: 'Move more',
      kind: NudgeBannerKind.goal,
      tapRoute: '/goals/details/goal-1',
    );
    entriesNotifier.value = [
      snoozedEntry(current.add(const Duration(seconds: 2))),
    ];
    await withClock(Clock(() => current), () async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const GoalAgentDetailPage(agentId: 'goal-1'),
          overrides: [
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(
                HabitsState.initial(now: DateTime(2026, 8, 11)),
              ),
            ),
            agentIdentityProvider(
              'goal-1',
            ).overrideWith((ref) async => goalIdentity),
            goalAgentHealthProvider('goal-1').overrideWith(
              (ref) async => (
                trackStatus: GoalTrackStatus.onTrack,
                attainment: 1.0,
                reportOneLiner: 'Seven for seven.',
                pendingProposals: 0,
                spec: null,
                direction: null,
                deficit: null,
                buffer: null,
              ),
            ),
            activeGoalNudgesProvider.overrideWith((ref) async {
              final listener = entriesNotifier;
              void refresh() => ref.invalidateSelf();
              listener.addListener(refresh);
              ref.onDispose(() => listener.removeListener(refresh));
              return listener.value;
            }),
            nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
            selfTargetedSuggestionListProvider(
              'goal-1',
            ).overrideWith((ref) async => const UnifiedSuggestionList.empty()),
            agentMessagesByThreadProvider(
              'goal-1',
            ).overrideWith((ref) async => {}),
            agentReportProvider('goal-1').overrideWith((ref) async => null),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final countdown = find.byKey(
        const ValueKey('goal-banner-shell-return-countdown'),
      );
      expect(countdown, findsOneWidget);

      // The deadline passes: the next tick recomputes zero remaining and
      // the caption disappears — it must never state a falsehood about a
      // banner the bar is already showing again.
      current = current.add(const Duration(seconds: 3));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(countdown, findsNothing);
      // The banner card itself stays, of course.
      expect(find.text('Two walks left this window.'), findsOneWidget);

      // A NEW snooze lands on the same banner: the same countdown element
      // gets the later deadline (didUpdateWidget resync) and re-arms.
      entriesNotifier.value = [
        snoozedEntry(current.add(const Duration(hours: 1))),
      ];
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(countdown, findsOneWidget);
      expect(find.textContaining('1:00:00'), findsOneWidget);

      // Extending the snooze while the caption is VISIBLE updates the same
      // element in place — the displayed remaining time jumps to the new
      // deadline, proving the resync rather than a remount.
      entriesNotifier.value = [
        snoozedEntry(current.add(const Duration(hours: 2))),
      ];
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('2:00:00'), findsOneWidget);
    });
  });

  testWidgets('a standing report renders its one-liner instead of the '
      'no-report hint', (tester) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          agentConsumptionTotalsProvider.overrideWith(
            (ref, agentId) => Stream.value(
              makeConsumptionTotals(
                callCount: 3,
                inputTokens: 1200,
                outputTokens: 800,
                totalTokens: 2000,
                credits: 0.42,
              ),
            ),
          ),
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: 'Seven for seven. Keep coasting.',
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
          agentStateProvider('goal-1').overrideWith(
            (ref) async => AgentDomainEntity.agentState(
              id: 'goal-1:state',
              agentId: 'goal-1',
              slots: const AgentSlots(),
              updatedAt: DateTime(2026, 8, 12, 18, 30),
              vectorClock: null,
              reportFreshAt: DateTime(2026, 8, 12, 18),
              reportStaleAt: DateTime(2026, 8, 12, 18, 30),
            ) as AgentStateEntity,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Seven for seven. Keep coasting.'), findsOneWidget);
    expect(find.text('Out of date · Update'), findsOneWidget);
    expect(find.textContaining('No report yet'), findsNothing);
    // The cost pill is not on the card — it lives in Agent internals with
    // the rest of the agent's bookkeeping.
    expect(find.byType(ConsumptionSummaryPill), findsNothing);
  });

  testWidgets('a sections payload with nothing in it falls back to the flat '
      'text, and a malformed one does not crash the card', (tester) async {
    final probeSpec = AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec-probe',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Move more',
      statement: 'Walk this week.',
      criteria: const GoalCriterion.habit(
        criterionId: 'walk',
        habitId: 'walk',
        window: GoalWindow.rollingDays(count: 7),
        targetCount: 3,
      ),
      createdAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    Future<void> pump(Object? sections) => tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: 'Two days in.',
              pendingProposals: 0,
              spec: probeSpec,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith(
            (ref) async => AgentDomainEntity.agentReport(
              id: 'report-x',
              agentId: 'goal-1',
              scope: AgentReportScopes.current,
              createdAt: DateTime(2026, 8, 10),
              vectorClock: null,
              oneLiner: 'Two days in.',
              tldr: 'Two days in.',
              content: 'The rolling window is still filling up.',
              provenance: {
                'specVersionId': 'goal-1:spec-probe',
                GoalReportProvenanceKeys.sections: sections,
              },
            ) as AgentReportEntity,
          ),
        ],
      ),
    );

    // Every slot empty is not a sectioned report. Treated as one, the card
    // rendered zero headings and zero actions while `content` still held the
    // real text — an empty expansion instead of a fallback.
    await pump({
      GoalReportSectionKeys.currentPeriod: '',
      GoalReportSectionKeys.nextActions: <Object?>[],
    });
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    // No section headings: an all-empty payload is not a sectioned report,
    // and treating it as one rendered an empty expansion while `content`
    // still held the real text.
    expect(find.text('Where things stand'), findsNothing);
    expect(find.text('Data coverage'), findsNothing);

    // Provenance arrives from persisted or synced JSON, so another client
    // version could write a String where a List belongs. That used to be a
    // TypeError the first time the card was expanded.
    await pump({
      GoalReportSectionKeys.currentPeriod: 'Logged today.',
      GoalReportSectionKeys.nextActions: 'walk more',
    });
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    // A String where a List belongs used to be a TypeError the first time
    // the card built its sections.
    expect(tester.takeException(), isNull);
  });

  testWidgets('a goal holding a criterion this version cannot read says so at '
      'the top and offers no edit (ADR 0145)', (tester) async {
    final spec = AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec-v1',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Sleep better',
      statement: 'Sleep better.',
      criteria: const GoalCriterion.allOf(
        criterionId: 'root',
        criteria: [
          GoalCriterion.unsupported(criterionId: 'from-a-newer-build'),
        ],
      ),
      createdAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.insufficientData,
              attainment: 0.0,
              reportOneLiner: null,
              pendingProposals: 0,
              spec: spec,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          goalAgentProgressViewForSpanProvider((
            agentId: 'goal-1',
            historyDays: 14,
          )).overrideWith(
            (ref) async => GoalProgressView(today: DateTime.utc(2026, 8, 11)),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('goal-unsupported-criterion-callout')),
      findsOneWidget,
    );
    expect(find.text('Update to see this goal in full'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('goal-menu-trigger')));
    await tester.pumpAndSettle();
    // Editing rebuilds the criteria from what this build decoded, which for
    // the unknown leaf is its id alone.
    expect(find.text('Edit goal'), findsNothing);
  });

  testWidgets('an active goal with nothing pending has no proposals section '
      "in the coach's card", (tester) async {
    Future<void> pump({required int pendingProposals}) => tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: 'All good.',
              pendingProposals: pendingProposals,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
        ],
      ),
    );

    // The band is in the coach's card for an active goal and draws nothing
    // while nothing is pending: no heading, no rows, no gap.
    await pump(pendingProposals: 0);
    await tester.pumpAndSettle();
    final band = find.byType(GoalSuggestionsBand);
    expect(band, findsOneWidget);
    expect(find.byType(ProposalsSection), findsNothing);
    expect(tester.getSize(band).height, 0);
  });

  testWidgets('a published assessment silences the Not-enough-data chip, and '
      'a sectionless report still expands to its flat text', (tester) async {
    final legacySpec = AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec-v1',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Move more',
      statement: 'Walk this week.',
      criteria: const GoalCriterion.habit(
        criterionId: 'walk',
        habitId: 'walk',
        window: GoalWindow.rollingDays(count: 7),
        targetCount: 3,
      ),
      createdAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    final legacyReport = AgentDomainEntity.agentReport(
      id: 'report-legacy',
      agentId: 'goal-1',
      scope: AgentReportScopes.current,
      createdAt: DateTime(2026, 8, 10),
      vectorClock: null,
      oneLiner: 'Two days in.',
      tldr: 'Two days in.',
      content: 'The rolling window is still filling up.',
      provenance: const {'specVersionId': 'goal-1:spec-v1'},
    ) as AgentReportEntity;

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.insufficientData,
              attainment: 0.3,
              reportOneLiner: 'Two days in.',
              pendingProposals: 0,
              spec: legacySpec,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider(
            'goal-1',
          ).overrideWith((ref) async => legacyReport),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // The header sits directly above a report that assesses the goal, so it
    // must not also claim there is not enough data to have written one.
    expect(find.text('Not enough data'), findsNothing);
    expect(find.textContaining('Two days in.'), findsOneWidget);

    // No sections persisted — a report written before they existed — so the
    // composed flat text remains the fallback rendering.
    await tester.tap(find.text('more'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('The rolling window is still filling up.'),
      findsOneWidget,
    );
    expect(find.text('Where things stand'), findsNothing);
    // No verdict, no pill on the card's edge.
    expect(
      find.byKey(const ValueKey('goal-agent-read-status')),
      findsNothing,
    );
  });

  testWidgets('a stale goal report updates from its edge and skips its '
      'scheduled update from the menu; the switch is in the page menu', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1200, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final now = DateTime(2026, 8, 13, 12);
    var stateReads = 0;
    var agentState = AgentDomainEntity.agentState(
      id: 'goal-1:state',
      agentId: 'goal-1',
      slots: const AgentSlots(),
      updatedAt: now,
      vectorClock: null,
      nextWakeAt: now.add(
        const Duration(minutes: 1, seconds: 30),
      ),
      reportFreshAt: now.subtract(const Duration(hours: 1)),
      reportStaleAt: now,
    ) as AgentStateEntity;
    final completionService = MockGoalHabitCompletionService();
    final goalService = MockGoalAgentService();
    when(
      () => completionService.requestReportRefresh('goal-1'),
    ).thenReturn('refresh-run');
    when(
      () => goalService.updateAutomaticUpdates(
        agentId: 'goal-1',
        enabled: false,
      ),
    ).thenAnswer((_) async {});
    when(() => goalService.skipPendingReportRefresh('goal-1')).thenReturn(null);

    var fakeNow = now;
    await withClock(Clock(() => fakeNow), () async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const GoalAgentDetailPage(agentId: 'goal-1'),
          mediaQueryData: const MediaQueryData(size: Size(1200, 900)),
          overrides: [
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(
                HabitsState.initial(now: DateTime(2026, 8, 11)),
              ),
            ),
            agentIdentityProvider('goal-1').overrideWith(
              (ref) async => goalIdentity.copyWith(
                config: const AgentConfig(automaticUpdatesEnabled: true),
              ),
            ),
            goalAgentHealthProvider('goal-1').overrideWith(
              (ref) async => (
                trackStatus: GoalTrackStatus.onTrack,
                attainment: 1.0,
                reportOneLiner: 'Seven for seven. Keep coasting.',
                pendingProposals: 0,
                spec: null,
                direction: null,
                deficit: null,
                buffer: null,
              ),
            ),
            selfTargetedSuggestionListProvider(
              'goal-1',
            ).overrideWith((ref) async => const UnifiedSuggestionList.empty()),
            agentMessagesByThreadProvider(
              'goal-1',
            ).overrideWith((ref) async => {}),
            agentReportProvider('goal-1').overrideWith((ref) async => null),
            agentStateProvider('goal-1').overrideWith((ref) async {
              stateReads++;
              return agentState;
            }),
            goalHabitCompletionServiceProvider.overrideWithValue(
              completionService,
            ),
            goalAgentServiceProvider.overrideWithValue(goalService),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Out of date · Update'), findsOneWidget);
      await tester.tap(agentCardStatus);
      verify(
        () => completionService.requestReportRefresh('goal-1'),
      ).called(1);

      await openAgentCardMenu(tester);
      expect(find.text('in 1:30'), findsOneWidget);
      await tester.tap(agentCardMenuRow('skip'));
      await tester.pumpAndSettle();
      verify(() => goalService.skipPendingReportRefresh('goal-1')).called(1);
      await openAgentCardMenu(tester);
      expect(agentCardMenuRow('skip'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      // A later evidence change can schedule fresh work after a skip. The
      // local cancellation must not hide that new persisted deadline.
      agentState = agentState.copyWith(
        nextWakeAt: now.add(const Duration(minutes: 2)),
      );
      ProviderScope.containerOf(
        tester.element(find.byType(GoalAgentDetailPage)),
        listen: false,
      ).invalidate(agentStateProvider('goal-1'));
      await tester.pump();
      await tester.pump();
      await openAgentCardMenu(tester);
      expect(find.text('in 2:00'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      // The deadline passing must re-read persisted state, so the card can
      // leave its scheduled state once the wake runner clears nextWakeAt.
      final readsBeforeExpiry = stateReads;
      fakeNow = now.add(const Duration(minutes: 2, seconds: 1));
      await tester.pump(const Duration(minutes: 2, seconds: 1));
      await tester.pump();
      expect(stateReads, greaterThan(readsBeforeExpiry));

      await tester.tap(find.byKey(const ValueKey('goal-menu-trigger')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text('Automatic updates').last,
        warnIfMissed: false,
      );
      await tester.pump();
      verify(
        () => goalService.updateAutomaticUpdates(
          agentId: 'goal-1',
          enabled: false,
        ),
      ).called(1);

      when(
        () => goalService.updateAutomaticUpdates(
          agentId: 'goal-1',
          enabled: false,
        ),
      ).thenThrow(StateError('write failed'));
      await tester.tap(find.byKey(const ValueKey('goal-menu-trigger')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text('Automatic updates').last,
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(find.text("That didn't save — please try again."), findsOneWidget);
    });
  });

  testWidgets('the initial health load shows a spinner, not the no-report '
      'hint', (tester) async {
    final never = Completer<GoalAgentHealth>();
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          goalAgentHealthProvider(
            'goal-1',
          ).overrideWith((ref) => never.future),
        ],
      ),
    );
    await tester.pump();
    // The design system's spinner, under the page's own way back.
    expect(find.byType(DesignSystemSpinner), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byKey(const ValueKey('goal-page-state-back')), findsOneWidget);
    expect(find.textContaining('No report yet'), findsNothing);
  });

  for (final (name, read) in <(String, Future<AgentDomainEntity?> Function())>[
    ('loading', () => Completer<AgentDomainEntity?>().future),
    ('failed', () async => throw StateError('agent database unavailable')),
    ('not found', () async => null),
  ]) {
    testWidgets('a $name page keeps its way back to the goals list', (
      tester,
    ) async {
      final beamed = <String>[];
      beamToNamedOverride = beamed.add;
      addTearDown(() => beamToNamedOverride = null);
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const GoalAgentDetailPage(agentId: 'goal-1'),
          overrides: [
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(
                HabitsState.initial(now: DateTime(2026, 8, 11)),
              ),
            ),
            agentIdentityProvider('goal-1').overrideWith((ref) => read()),
            goalAgentHealthProvider('goal-1').overrideWith(
              (ref) async => throw StateError('health unavailable'),
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      if (name == 'failed') {
        expect(find.text("This goal's page didn't load."), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('goal-page-retry')));
        await tester.pump();
      }
      if (name == 'not found') {
        expect(
          find.byKey(const ValueKey('goal-page-not-found')),
          findsOneWidget,
        );
      }
      await tester.tap(find.byKey(const ValueKey('goal-page-state-back')));
      expect(beamed, contains(goalsRootPath));
    });
  }

  testWidgets('a failed health load says so instead of claiming there is '
      'no report', (tester) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          goalAgentHealthProvider(
            'goal-1',
          ).overrideWith((ref) async => throw StateError('db gone')),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("This goal's page didn't load."), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-page-retry')), findsOneWidget);
    expect(find.textContaining('No report yet'), findsNothing);
  });

  testWidgets("the standing report stays surfaced while the goal's active "
      'banners render uncapped — only its own', (tester) async {
    NudgeBannerEntry entry(String agentId, String headline) => (
      nudge: NudgeEntityView.of(
        AgentDomainEntity.goalNudge(
          id: 'ad-$agentId-$headline',
          agentId: agentId,
          status: NudgeStatus.active,
          brief: NudgeBrief(
            headline: headline,
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.steady,
          ),
          briefDigest: 'd',
          createdAt: DateTime(2026, 8, 10),
          updatedAt: DateTime(2026, 8, 10),
          vectorClock: null,
        ) as GoalNudgeEntity,
      )!,
      subjectTitle: agentId,
      kind: NudgeBannerKind.goal,
      tapRoute: '/goals/details/$agentId',
    );
    final report = AgentDomainEntity.agentReport(
      id: 'report-goal-1',
      agentId: 'goal-1',
      scope: AgentReportScopes.current,
      createdAt: DateTime(2026, 8, 10),
      vectorClock: null,
      oneLiner: 'Three walks remain before Sunday.',
      tldr: '**Three walks** remain before Sunday.',
      content: '## Full report\n\nThe current routine needs three walks.',
      provenance: const {
        GoalReportProvenanceKeys.sections: {
          GoalReportSectionKeys.reflection:
              'You said the stairs feel easier on cool mornings.',
          GoalReportSectionKeys.currentPeriod: 'One walk logged today.',
          GoalReportSectionKeys.rollingWindow: 'Two of three so far.',
          GoalReportSectionKeys.coverage: '',
          GoalReportSectionKeys.nextActions: [
            'Walk on Saturday.',
            'Stretch after.',
          ],
        },
        // The block the coach chose for this read, as the report keeps it.
        GoalReportProvenanceKeys.surface: {
          'version': '1.0',
          'createSurface': {
            'surfaceId': 'goal_report',
            'catalogId': goalBlockCatalogId,
            'components': [
              {
                'id': 'root',
                'component': 'Reply',
                'children': ['block_0'],
              },
              {
                'id': 'block_0',
                'component': 'GoalCallout',
                'goalId': 'goal-1',
                'text': 'Cool mornings suit you.',
                'tone': 'celebrate',
              },
            ],
          },
        },
        // Two check-ins on one day name that day once; junk is
        // skipped rather than breaking the caption.
        GoalReportProvenanceKeys.checkInsAnswered: [
          '2026-08-09T12:00:00.000Z',
          '2026-08-08T12:00:00.000Z',
          '2026-08-09T13:00:00.000Z',
          'not a date',
          42,
        ],
      },
    ) as AgentReportEntity;
    final delayedHistoricalReport = report.copyWith(
      id: 'report-delayed-history',
      createdAt: DateTime(2026, 8, 11),
      oneLiner: 'Delayed historical report must not replace the head.',
      tldr: 'Delayed historical report must not replace the head.',
      content: 'Delayed historical report must not replace the head.',
    );
    final spec = AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec-v1',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Move more',
      statement: 'Walk this week.',
      criteria: const GoalCriterion.habit(
        criterionId: 'walk',
        habitId: 'walk',
        window: GoalWindow.rollingDays(count: 7),
        targetCount: 3,
      ),
      createdAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.offTrack,
              attainment: 0.4,
              reportOneLiner: 'Three walks remain before Sunday.',
              pendingProposals: 0,
              spec: spec,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          activeGoalNudgesProvider.overrideWith(
            (ref) async => [
              entry('goal-1', 'Shoes miss you.'),
              entry('goal-1', 'Third day on the couch.'),
              entry('goal-1', 'The stairs filed a complaint.'),
              entry('goal-2', 'Sleep is a skill too.'),
            ],
          ),
          nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider(
            'goal-1',
          ).overrideWith((ref) async => report),
          agentReportHistoryProvider('goal-1').overrideWith(
            (ref) async => [delayedHistoricalReport, report],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    // All three of THIS goal's banners — more than the host strips'
    // two-visible cap — and none of the other goal's. Each is wrapped in
    // the shared exposure tracker: detail views count too.
    expect(find.byType(GoalBannerCard), findsNWidgets(3));
    expect(find.byType(NudgeBannerExposureTracker), findsNWidgets(3));
    expect(find.textContaining('Three walks'), findsOneWidget);
    expect(find.textContaining('Delayed historical report'), findsNothing);
    expect(find.text('more'), findsOneWidget);
    expect(find.textContaining('The current routine needs'), findsNothing);
    // ...but the action is already on screen, unexpanded, under the
    // heading that names it: the briefing leads with what comes next.
    expect(find.textContaining('Walk on Saturday.'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('goal-report-next-heading')),
      findsOneWidget,
    );
    // The read's own block leads the card: the coach's one line, drawn from
    // the surface the report keeps, above its words.
    final callout = find.byKey(const ValueKey('goal-callout-block'));
    expect(callout, findsOneWidget);
    expect(find.text('Cool mornings suit you.'), findsOneWidget);
    expect(
      tester.getTopLeft(callout).dy,
      lessThan(tester.getTopLeft(find.textContaining('Three walks')).dy),
    );
    // Collapsed, the card is a glance: only the first thing that comes
    // next, and what the coach made of the check-ins waits behind Read more.
    expect(find.textContaining('Stretch after.'), findsNothing);
    final reflectionHeading = find.byKey(
      const ValueKey('goal-report-reflection-heading'),
    );
    final reflection = find.textContaining('stairs feel easier on cool');
    expect(reflectionHeading, findsNothing);
    expect(reflection, findsNothing);
    final rulesCollapsed = find.byType(DesignSystemDivider).evaluate().length;
    expect(rulesCollapsed, greaterThanOrEqualTo(1));
    await tester.tap(find.text('more'));
    await tester.pumpAndSettle();
    // Nothing the coach wrote is dropped: the other actions carry on the
    // list, then what the user said, answered, under its own heading.
    expect(find.textContaining('Stretch after.'), findsOneWidget);
    expect(reflectionHeading, findsOneWidget);
    expect(tester.widget<Text>(reflectionHeading).data, 'From your check-ins');
    expect(reflection, findsOneWidget);
    // Which check-ins it answers, oldest first, between heading and text.
    final answers = find.byKey(
      const ValueKey('goal-report-reflection-answers'),
    );
    expect(
      tester.widget<Text>(answers).data,
      'About your check-ins on Aug 8, Aug 9',
    );
    expect(
      tester.getTopLeft(answers).dy,
      allOf(
        greaterThan(tester.getTopLeft(reflectionHeading).dy),
        lessThan(tester.getTopLeft(reflection).dy),
      ),
    );
    expect(
      tester.getTopLeft(find.textContaining('Stretch after.')).dy,
      allOf(
        greaterThan(
          tester.getTopLeft(find.textContaining('Walk on Saturday.')).dy,
        ),
        lessThan(tester.getTopLeft(reflectionHeading).dy),
      ),
    );
    // Sections, under headings the APP supplies — the sentences are authored
    // in the user's language, so the composer could never wrap them in
    // headings without injecting English.
    // Expanding adds the rules above the reflection, the sections and
    // between them.
    expect(
      find.byType(DesignSystemDivider).evaluate().length,
      greaterThan(rulesCollapsed),
    );
    expect(find.text('Where things stand'), findsOneWidget);
    expect(find.text('One walk logged today.'), findsOneWidget);
    expect(find.text('The wider window'), findsOneWidget);
    expect(
      tester.getTopLeft(reflection).dy,
      lessThan(tester.getTopLeft(find.text('Where things stand')).dy),
    );
    // The first action sits with the summary in the COLLAPSED card, because
    // an action reachable only behind "Read more" is one most readers never
    // see. Expanding adds no second "What's next" heading of its own.
    expect(find.text("What's next"), findsOneWidget);
    // Nor is the reflection repeated among the expanded sections.
    expect(find.textContaining('stairs feel easier on cool'), findsOneWidget);
    // A slot the model left empty gets no heading rather than an empty one.
    expect(find.text('Data coverage'), findsNothing);
    // ...and it closes again, easing shut rather than snapping.
    // The rules lengthen the open card, so bring the toggle into view.
    await tester.ensureVisible(find.text('less'));
    await tester.tap(find.text('less'));
    await tester.pumpAndSettle();
    expect(find.text('Where things stand'), findsNothing);
    expect(reflectionHeading, findsNothing);
    expect(find.text('more'), findsOneWidget);
    // The flat composed text is the fallback, not the rendering.
    expect(find.textContaining('The current routine needs'), findsNothing);
    expect(find.text('The stairs filed a complaint.'), findsOneWidget);
    expect(find.text('Sleep is a skill too.'), findsNothing);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(GoalAgentDetailPage)),
      listen: false,
    );
    container
        .read(locallySnoozedNudgeDeadlinesProvider.notifier)
        .add(
          'ad-goal-1-The stairs filed a complaint.',
          1,
          DateTime.utc(2099),
        );
    await tester.pump();

    // Snooze quiets the SHELL dock, never this page: the goal's own page
    // keeps the banner and captions it with the return countdown instead.
    expect(find.byType(GoalBannerCard), findsNWidgets(3));
    expect(find.text('The stairs filed a complaint.'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('goal-banner-shell-return-countdown')),
      findsOneWidget,
    );
    expect(find.text('Shoes miss you.'), findsOneWidget);
    expect(find.text('Third day on the couch.'), findsOneWidget);
  });

  testWidgets('the read card offers Read more alone, with no hover fill and '
      'no caption restating the automatic-updates switch', (tester) async {
    final report = AgentDomainEntity.agentReport(
      id: 'report-goal-1',
      agentId: 'goal-1',
      scope: AgentReportScopes.current,
      createdAt: DateTime(2026, 8, 10),
      vectorClock: null,
      oneLiner: 'Three walks remain before Sunday.',
      tldr: '**Three walks** remain before Sunday.',
      content: '## Full report\n\nThe current routine needs three walks.',
    ) as AgentReportEntity;
    final spec = AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec-v1',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Move more',
      statement: 'Walk this week.',
      criteria: const GoalCriterion.habit(
        criterionId: 'walk',
        habitId: 'walk',
        window: GoalWindow.rollingDays(count: 7),
        targetCount: 3,
      ),
      createdAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.offTrack,
              attainment: 0.4,
              reportOneLiner: 'Three walks remain before Sunday.',
              pendingProposals: 0,
              spec: spec,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => report),
          agentReportHistoryProvider(
            'goal-1',
          ).overrideWith((ref) async => [report]),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Read more is the summary's only action now. "Ask why" was a third
    // doorway into a conversation the header already offers twice — a mic
    // for a check-in and a chat button — and it was the least discoverable
    // of the three, set in the middle of a paragraph.
    final showMore = find.text('more');
    expect(showMore, findsOneWidget);
    expect(find.byKey(const ValueKey('goal-detail-ask-why')), findsNothing);
    expect(find.text('Ask why'), findsNothing);

    // "Updates on changes" only restates the switch that governs it.
    expect(find.text('Updates on changes'), findsNothing);
    expect(agentCardStatus, findsNothing);

    // The summary reads at the size of the check-ins in the timeline, not
    // a step larger than every other AI card.
    final summary = tester.widget<AgentMarkdownView>(
      find.byWidgetPredicate(
        (w) => w is AgentMarkdownView && w.text.startsWith(report.tldr!),
      ),
    );
    expect(
      summary.style?.fontSize,
      FoldedWords.wordsStyle(tester.element(showMore)).fontSize,
    );
  });

  testWidgets("the agent's report and banners sit above the progress "
      'evidence — goal definition first, charts last', (tester) async {
    final spec = AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec-v1',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Move more',
      statement: 'Walk this week.',
      criteria: const GoalCriterion.habit(
        criterionId: 'walk',
        habitId: 'walk',
        window: GoalWindow.rollingDays(count: 7),
        targetCount: 3,
      ),
      createdAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    final today = DateTime.utc(2026, 8, 11);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.offTrack,
              attainment: 0.4,
              reportOneLiner: 'Three walks remain before Sunday.',
              pendingProposals: 0,
              spec: spec,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          goalAgentProgressViewForSpanProvider((
            agentId: 'goal-1',
            historyDays: 14,
          )).overrideWith(
            (ref) async => GoalProgressView(
              today: today,
              habits: [
                GoalHabitProgressView(
                  habitId: 'walk',
                  name: 'Walk',
                  targetCount: 3,
                  days: [
                    for (var offset = 6; offset >= 0; offset--)
                      GoalProgressDay(
                        day: today.subtract(Duration(days: offset)),
                        value: 0,
                      ),
                  ],
                  successfulWeeks: 0,
                ),
              ],
            ),
          ),
          activeGoalNudgesProvider.overrideWith((ref) async => []),
          nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final readTop = tester
        .getTopLeft(find.byKey(const ValueKey('goal-agent-read-card')))
        .dy;
    final progressTop = tester.getTopLeft(find.byType(GoalProgressCard)).dy;
    expect(
      readTop,
      lessThan(progressTop),
      reason:
          'the hero stack (this week + the read) belongs directly under the '
          'goal definition, with the habit and chart evidence below it',
    );
  });

  testWidgets('on desktop the hero cards stack at the FULL content width — '
      'the week strip and the read never share a row', (tester) async {
    const desktopSize = Size(1400, 1000);
    setTestSurfaceSize(tester, desktopSize);
    final spec = AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec-v1',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Move more',
      statement: 'Walk this week.',
      criteria: const GoalCriterion.habit(
        criterionId: 'walk',
        habitId: 'walk',
        window: GoalWindow.rollingDays(count: 7),
        targetCount: 3,
      ),
      createdAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    final today = DateTime.utc(2026, 8, 11);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        mediaQueryData: const MediaQueryData(size: desktopSize),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: 'Two walks landed.',
              pendingProposals: 0,
              spec: spec,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          goalAgentProgressViewForSpanProvider((
            agentId: 'goal-1',
            historyDays: 14,
          )).overrideWith(
            (ref) async => GoalProgressView(
              today: today,
              habits: [
                GoalHabitProgressView(
                  habitId: 'walk',
                  name: 'Walk',
                  targetCount: 3,
                  days: [
                    for (var offset = 6; offset >= 0; offset--)
                      GoalProgressDay(
                        day: today.subtract(Duration(days: offset)),
                        value: 0,
                      ),
                  ],
                  successfulWeeks: 0,
                ),
              ],
            ),
          ),
          activeGoalNudgesProvider.overrideWith((ref) async => []),
          nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentChatProjectionProvider(
            'goal-1',
          ).overrideWith((ref) async => const []),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final weekCard = find.byType(GoalThisWeekCard);
    final readCard = find.byKey(const ValueKey('goal-agent-read-card'));
    // Stacked, not paired — and the read LEADS: the agent's judgement
    // opens the page, with the deterministic day strip beneath it.
    expect(
      tester.getTopLeft(weekCard).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(readCard).dy),
    );
    // Both span the SAME full content measure the evidence cards use — a
    // shared row would halve them.
    final measure = tester.getSize(find.byType(GoalProgressCard)).width;
    expect(tester.getSize(weekCard).width, moreOrLessEquals(measure));
    expect(tester.getSize(readCard).width, moreOrLessEquals(measure));
    // The goal's status stands on the card's edge, in the colour the goal's
    // card has in the Goals list — this goal is on track.
    final status = find.byKey(const ValueKey('goal-agent-read-status'));
    expect(find.descendant(of: readCard, matching: status), findsOneWidget);
    expect(
      find.descendant(of: status, matching: find.text('On track')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Icon>(
            find.descendant(of: status, matching: find.byType(Icon)),
          )
          .color,
      unifiedGoalStatusColor(
        UnifiedGoalStatus.onTrack,
        tester.element(readCard).designTokens.colors,
      ),
    );
  });

  testWidgets('the app-bar chat action opens the conversation, the banner '
      'CTA opens the one-tap logging sheet, and the app-bar title only '
      'appears once the header scrolls away', (tester) async {
    await setUpTestGetIt();
    addTearDown(tearDownTestGetIt);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final navigated = <String>[];
    beamToNamedOverride = navigated.add;
    addTearDown(() => beamToNamedOverride = null);
    final spec = AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec-v1',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Move more',
      statement: 'Walk this week.',
      criteria: const GoalCriterion.habit(
        criterionId: 'walk',
        habitId: 'walk',
        window: GoalWindow.rollingDays(count: 7),
        targetCount: 3,
      ),
      createdAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    final today = DateTime.utc(2026, 8, 11);
    final banner = AgentDomainEntity.goalNudge(
      id: 'ad-goal-1',
      agentId: 'goal-1',
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'Two walks left this window.',
        cta: 'Log today',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd',
      createdAt: DateTime(2026, 8, 10),
      updatedAt: DateTime(2026, 8, 10),
      vectorClock: null,
    ) as GoalNudgeEntity;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.offTrack,
              attainment: 0.4,
              reportOneLiner: 'Two walks left.',
              pendingProposals: 0,
              spec: spec,
              direction: null,
              deficit: 2,
              buffer: null,
            ),
          ),
          goalAgentProgressViewForSpanProvider((
            agentId: 'goal-1',
            historyDays: 14,
          )).overrideWith(
            (ref) async => GoalProgressView(
              today: today,
              habits: [
                GoalHabitProgressView(
                  habitId: 'walk',
                  name: 'Walk',
                  targetCount: 3,
                  days: [
                    for (var offset = 6; offset >= 0; offset--)
                      GoalProgressDay(
                        day: today.subtract(Duration(days: offset)),
                        value: 0,
                      ),
                  ],
                  successfulWeeks: 0,
                ),
              ],
            ),
          ),
          activeGoalNudgesProvider.overrideWith(
            (ref) async => [
              (
                nudge: NudgeEntityView.of(banner)!,
                subjectTitle: 'Move more',
                kind: NudgeBannerKind.goal,
                tapRoute: '/goals/details/goal-1',
              ),
            ],
          ),
          nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // At rest the header H1 owns the name; the app bar copy is transparent.
    AnimatedOpacity appBarTitle() => tester.widget<AnimatedOpacity>(
      find
          .ancestor(
            of: find.descendant(
              of: find.byType(AppBar),
              matching: find.text('Move more'),
            ),
            matching: find.byType(AnimatedOpacity),
          )
          .first,
    );
    expect(appBarTitle().opacity, 0);

    // Capture is the docked bar's, never an app-bar mic: its write button
    // opens the sheet with the text field up.
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(LottiIcons.mic),
      ),
      findsNothing,
    );
    await tester.tap(find.byKey(GoalActionBar.writeKey));
    await tester.pumpAndSettle();
    expect(find.byType(GoalCheckInComposer), findsOneWidget);
    Navigator.of(tester.element(find.byType(GoalCheckInComposer))).pop();
    await tester.pumpAndSettle();

    // The same + logs today's habits, and reflects on today — each opening
    // once the menu is gone, never stacked on it.
    await tester.tap(find.byKey(GoalActionBar.addKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('goal-create-logToday')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('goal-create-logToday')), findsNothing);
    expect(find.byType(GoalLogTodaySheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(GoalLogTodaySheet))).pop();
    await tester.pumpAndSettle();

    // Today is read from the clock when the choice is made, not from the
    // progress the page built earlier (11 August here): a menu left open
    // past midnight must not file the reflection under yesterday. The
    // handler keeps the zone of the tap that opened the menu, so that tap
    // carries the later clock.
    final nextDay = DateTime(2026, 8, 12, 0, 5);
    await withClock(Clock.fixed(nextDay), () async {
      await tester.tap(find.byKey(GoalActionBar.addKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('goal-create-reflectToday')));
      await tester.pumpAndSettle();
    });
    expect(
      tester
          .widget<GoalDayAssessmentSheet>(find.byType(GoalDayAssessmentSheet))
          .day,
      GoalWindow.dayUtc(nextDay),
    );
    Navigator.of(tester.element(find.byType(GoalDayAssessmentSheet))).pop();
    await tester.pumpAndSettle();

    // Dismissed without a choice, the menu opens nothing.
    await tester.tap(find.byKey(GoalActionBar.addKey));
    await tester.pumpAndSettle();
    Navigator.of(
      tester.element(find.byKey(const ValueKey('goal-create-reflectToday'))),
    ).pop();
    await tester.pumpAndSettle();
    expect(find.byType(GoalCheckInComposer), findsNothing);
    expect(find.byType(GoalLogTodaySheet), findsNothing);

    // The banner CTA performs the verb: it opens the one-tap logging
    // sheet instead of navigating to the route the page is already on.
    await tester.ensureVisible(find.text('Log today'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log today'));
    await tester.pumpAndSettle();
    expect(navigated, isEmpty);
    expect(find.byType(GoalLogTodaySheet), findsOneWidget);
    expect(
      find.byKey(const ValueKey('goal-log-today-mark-walk')),
      findsOneWidget,
    );
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(GoalLogTodaySheet), findsNothing);

    // Scrolled away from the header, the app bar reveals the name.
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(appBarTitle().opacity, 1);

    // The persistent chat doorway beside the overflow menu.
    await tester.tap(find.byKey(const ValueKey('goal-detail-chat-action')));
    await tester.pump();
    expect(navigated, ['/goals/details/goal-1/chat']);
  });

  testWidgets('a habit-less goal falls back to the anchor scroll and the '
      'reflect row opens the day assessment sheet', (tester) async {
    await setUpTestGetIt();
    addTearDown(tearDownTestGetIt);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final navigated = <String>[];
    beamToNamedOverride = navigated.add;
    addTearDown(() => beamToNamedOverride = null);
    final spec = AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec-v1',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Move more',
      statement: 'Average 10,000 steps.',
      criteria: const GoalCriterion.metric(
        criterionId: 'steps',
        dataType: 'cumulative_step_count',
        window: GoalWindow.rollingDays(count: 7),
        aggregation: GoalAggregation.dailySumThenAverage,
        target: 10000,
      ),
      createdAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    final today = DateTime.utc(2026, 8, 11);
    final banner = AgentDomainEntity.goalNudge(
      id: 'ad-goal-1',
      agentId: 'goal-1',
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'Two averages left to move.',
        cta: 'Log today',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd',
      createdAt: DateTime(2026, 8, 10),
      updatedAt: DateTime(2026, 8, 10),
      vectorClock: null,
    ) as GoalNudgeEntity;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.offTrack,
              attainment: 0.4,
              reportOneLiner: 'Averages need work.',
              pendingProposals: 0,
              spec: spec,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          goalAgentProgressViewForSpanProvider((
            agentId: 'goal-1',
            historyDays: 14,
          )).overrideWith(
            (ref) async => GoalProgressView(
              today: today,
              metric: GoalMetricProgressView(
                name: 'Daily steps',
                target: 10000,
                days: [
                  for (var day = 5; day <= 11; day++)
                    GoalProgressDay(
                      day: DateTime.utc(2026, 8, day),
                      value: day.isEven ? 11000 : 7000,
                    ),
                ],
              ),
            ),
          ),
          activeGoalNudgesProvider.overrideWith(
            (ref) async => [
              (
                nudge: NudgeEntityView.of(banner)!,
                subjectTitle: 'Move more',
                kind: NudgeBannerKind.goal,
                tapRoute: '/goals/details/goal-1',
              ),
            ],
          ),
          nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          goalTimelineItemsProvider('goal-1').overrideWithValue([
            GoalReflectionItem(
              GoalAssessmentRecord(
                id: 'reflection-aug-10',
                day: DateTime.utc(2026, 8, 10),
                specVersionId: 'goal-1:spec-v1',
                rating: DayVerdict.met,
                createdAt: DateTime(2026, 8, 10, 21),
                provenance: DayVerdictProvenance.ratedByUser,
              ),
            ),
          ]),
          goalCaptureTargetProvider(
            'goal-1',
          ).overrideWith((ref) async => 'goal-entry-1'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // No habit dimensions, so there is nothing to tick off: the CTA opens the
    // check-in composer — "can't do it right now? say when you will" — rather
    // than the logging sheet, and never navigates to the route it is already
    // on.
    await tester.ensureVisible(find.text('Log today'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log today'));
    await tester.pumpAndSettle();
    expect(find.byType(GoalLogTodaySheet), findsNothing);
    expect(find.byType(GoalCheckInComposer), findsOneWidget);
    expect(navigated, isEmpty);

    // Dismiss the composer before continuing.
    Navigator.of(tester.element(find.byType(GoalCheckInComposer))).pop();
    await tester.pumpAndSettle();

    // With no habit to tick off, the + does not offer to log one.
    await tester.tap(find.byKey(GoalActionBar.addKey));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('goal-create-logToday')), findsNothing);
    expect(
      find.byKey(const ValueKey('goal-create-reflectToday')),
      findsOneWidget,
    );
    Navigator.of(
      tester.element(find.byKey(const ValueKey('goal-create-reflectToday'))),
    ).pop();
    await tester.pumpAndSettle();

    // The reflect row opens the day assessment sheet for today.
    await tester.scrollUntilVisible(
      find.text('Reflect on today'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView).first,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump();
    await tester.tap(find.text('Reflect on today'));
    await tester.pumpAndSettle();
    expect(find.byType(GoalDayAssessmentSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(GoalDayAssessmentSheet))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(GoalDayAssessmentSheet), findsNothing);

    // A reflection beat in the check-ins card reopens that day's sheet —
    // the same sheet the strip opens.
    await tester.ensureVisible(find.textContaining('Daily reflection'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Daily reflection'));
    await tester.pumpAndSettle();
    expect(find.byType(GoalDayAssessmentSheet), findsOneWidget);
  });

  testWidgets('the banner CTA never self-navigates while progress is still '
      'resolving', (tester) async {
    final navigated = <String>[];
    beamToNamedOverride = navigated.add;
    addTearDown(() => beamToNamedOverride = null);
    final banner = AgentDomainEntity.goalNudge(
      id: 'ad-goal-1',
      agentId: 'goal-1',
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'Still warming up.',
        cta: 'Log today',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd',
      createdAt: DateTime(2026, 8, 10),
      updatedAt: DateTime(2026, 8, 10),
      vectorClock: null,
    ) as GoalNudgeEntity;
    final settings = MockSettingsDb();
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          settingsDbProvider.overrideWithValue(settings),
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.offTrack,
              attainment: 0.4,
              reportOneLiner: 'Loading evidence.',
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          // Progress never resolves: the first load is still in flight.
          goalAgentProgressViewForSpanProvider((
            agentId: 'goal-1',
            historyDays: 14,
          )).overrideWith(
            (ref) => Completer<GoalProgressView?>().future,
          ),
          activeGoalNudgesProvider.overrideWith(
            (ref) async => [
              (
                nudge: NudgeEntityView.of(banner)!,
                subjectTitle: 'Move more',
                kind: NudgeBannerKind.goal,
                tapRoute: '/goals/details/goal-1',
              ),
            ],
          ),
          nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('Log today'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Neither a navigation to the route we are on, nor a sheet for
    // evidence that has not resolved: saying something always works.
    expect(navigated, isEmpty);
    expect(find.byType(GoalLogTodaySheet), findsNothing);
    expect(find.byType(GoalCheckInComposer), findsOneWidget);
  });

  testWidgets('a banner past its staleAt is filtered out at render time even '
      'while still active — the fresh sibling still renders', (tester) async {
    final now = DateTime(2026, 8, 10, 12);
    NudgeBannerEntry entry(String id, String headline, DateTime staleAt) => (
      nudge: NudgeEntityView.of(
        AgentDomainEntity.goalNudge(
          id: id,
          agentId: 'goal-1',
          status: NudgeStatus.active,
          brief: NudgeBrief(
            headline: headline,
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.steady,
          ),
          briefDigest: 'd-$id',
          createdAt: DateTime(2026, 8, 9),
          updatedAt: DateTime(2026, 8, 9),
          vectorClock: null,
          staleAt: staleAt,
        ) as GoalNudgeEntity,
      )!,
      subjectTitle: 'goal-1',
      kind: NudgeBannerKind.goal,
      tapRoute: '/goals/details/goal-1',
    );

    await withClock(Clock.fixed(now), () async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const GoalAgentDetailPage(agentId: 'goal-1'),
          overrides: [
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(
                HabitsState.initial(now: DateTime(2026, 8, 11)),
              ),
            ),
            agentIdentityProvider(
              'goal-1',
            ).overrideWith((ref) async => goalIdentity),
            goalAgentHealthProvider('goal-1').overrideWith(
              (ref) async => (
                trackStatus: GoalTrackStatus.offTrack,
                attainment: 0.4,
                reportOneLiner: null,
                pendingProposals: 0,
                spec: null,
                direction: null,
                deficit: null,
                buffer: null,
              ),
            ),
            activeGoalNudgesProvider.overrideWith(
              (ref) async => [
                entry(
                  'ad-stale',
                  'This one already expired.',
                  now.subtract(const Duration(minutes: 1)),
                ),
                entry(
                  'ad-fresh',
                  'This one is still current.',
                  now.add(const Duration(hours: 1)),
                ),
              ],
            ),
            nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
            selfTargetedSuggestionListProvider(
              'goal-1',
            ).overrideWith((ref) async => const UnifiedSuggestionList.empty()),
            agentMessagesByThreadProvider(
              'goal-1',
            ).overrideWith((ref) async => {}),
            agentReportProvider(
              'goal-1',
            ).overrideWith((ref) async => null),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GoalBannerCard), findsOneWidget);
      expect(find.text('This one is still current.'), findsOneWidget);
      expect(find.text('This one already expired.'), findsNothing);
    });
  });

  testWidgets('an error-only health load with a resolved goal identity shows '
      'the unavailable notice under the report section — the not-found '
      'shell is reserved for identity failures', (tester) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider(
            'goal-1',
          ).overrideWith((ref) async => throw StateError('health db gone')),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // The identity resolved fine, so the page renders the normal detail
    // shell (title from goalIdentity's displayName — spec is null) rather
    // than the "no longer exists" not-found state.
    expect(find.text('This goal no longer exists.'), findsNothing);
    expect(
      find.text("Couldn't load this goal's health right now."),
      findsOneWidget,
    );
  });

  testWidgets('past ads never render on the dashboard — the retired-banner '
      'timeline is gone', (tester) async {
    final past = AgentDomainEntity.goalNudge(
      id: 'ad-past',
      agentId: 'goal-1',
      status: NudgeStatus.dismissed,
      brief: const NudgeBrief(
        headline: 'Six days of quiet soles.',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd',
      createdAt: DateTime(2026, 8, 9),
      updatedAt: DateTime(2026, 8, 9),
      vectorClock: null,
    ) as GoalNudgeEntity;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: null,
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          goalNudgeHistoryProvider(
            'goal-1',
          ).overrideWith((ref) async => [past]),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
        ],
      ),
    );
    await tester.pumpAndSettle();
    // Retired banners are agent bookkeeping, not day-to-day reading: even
    // with history present the page renders none of it.
    expect(find.textContaining('Six days of quiet soles.'), findsNothing);
    expect(find.text('Dismissed'), findsNothing);
  });

  testWidgets('on a desktop pane too narrow to split, a banner arriving '
      'above the check-ins keeps the same check-ins section', (tester) async {
    // A desktop window, so the cards take the capped measure — each section
    // wrapped for it — in a pane narrower than the split's threshold, so the
    // check-ins are the list's last section, below the banners.
    setTestSurfaceSize(tester, const Size(1400, 1000));
    final entriesNotifier = ValueNotifier<List<NudgeBannerEntry>>([]);
    addTearDown(entriesNotifier.dispose);
    final banner = (
      nudge: NudgeEntityView.of(
        AgentDomainEntity.goalNudge(
          id: 'ad-goal-1',
          agentId: 'goal-1',
          status: NudgeStatus.active,
          brief: const NudgeBrief(
            headline: 'Two walks left this window.',
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.steady,
          ),
          briefDigest: 'd',
          createdAt: DateTime(2026, 8, 10),
          updatedAt: DateTime(2026, 8, 10),
          vectorClock: null,
        ),
      )!,
      subjectTitle: 'Move more',
      kind: NudgeBannerKind.goal,
      tapRoute: '/goals/details/goal-1',
    );
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const Center(
          child: SizedBox(
            width: 800,
            child: GoalAgentDetailPage(agentId: 'goal-1'),
          ),
        ),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: null,
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          activeGoalNudgesProvider.overrideWith((ref) async {
            final listener = entriesNotifier;
            void refresh() => ref.invalidateSelf();
            listener.addListener(refresh);
            ref.onDispose(() => listener.removeListener(refresh));
            return listener.value;
          }),
          nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.byKey(const ValueKey('detail-split-timeline')),
      findsNothing,
      reason: 'the fixture must not split the pane',
    );
    final before = tester.element(find.byType(GoalCheckInsSection));

    entriesNotifier.value = [banner];
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Two walks left this window.'), findsOneWidget);
    // The same element: matched by identity, not torn down and built again
    // with whatever the reader had opened in it.
    expect(tester.element(find.byType(GoalCheckInsSection)), same(before));
  });

  testWidgets('the page opens in AUTO span mode: the shared range is driven '
      'to the day count that fits the PANE width', (tester) async {
    // The pane is deliberately narrower than the window: a navigation
    // sidebar or the check-in rail shrinks the pane, and fitting from the
    // window width would select too many days and defeat the no-scroll
    // contract.
    const paneWidth = 520.0;
    final habitsController = FakeHabitsController(
      HabitsState.initial(now: DateTime(2026, 8, 11)),
    );
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const Center(
          child: SizedBox(
            width: paneWidth,
            child: GoalAgentDetailPage(agentId: 'goal-1'),
          ),
        ),
        overrides: [
          habitsControllerProvider.overrideWith(() => habitsController),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: null,
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // The fitted span: as many authored-pitch day columns as the content
    // column holds — computed here from the same tokens the page reads, so
    // the test tracks the density rather than a magic number. From the PANE
    // width, never the (wider) MediaQuery width.
    final tokens = tester
        .element(find.byType(GoalAgentDetailPage))
        .designTokens;
    final pitch = kDaySquareSize + tokens.spacing.step2;
    final contentWidth =
        math.min(
          kUnifiedGoalsContentMaxWidth,
          paneWidth - tokens.spacing.step5 * 2,
        ) -
        tokens.spacing.cardPadding * 2;
    final expectedFit = (contentWidth / pitch).floor().clamp(7, 90);
    expect(
      expectedFit,
      isNot(HabitsState.initial(now: DateTime(2026)).timeSpanDays),
      reason: 'the fixture must actually exercise the auto request',
    );
    expect(habitsController.lastTimeSpan, expectedFit);
  });

  testWidgets('desktop keeps chat beside watched habits', (tester) async {
    const desktopSize = Size(1400, 1000);
    setTestSurfaceSize(tester, desktopSize);
    final completionService = MockGoalHabitCompletionService();
    when(
      () => completionService.record(
        agentId: 'goal-1',
        habitId: 'walk',
        day: DateTime.utc(2026, 8, 8),
        outcome: HabitCompletionType.fail,
      ),
    ).thenAnswer((_) async => true);
    final spec = AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec-v1',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Move more',
      statement: 'Walk twice each rolling week.',
      criteria: const GoalCriterion.habit(
        criterionId: 'walk',
        habitId: 'walk',
        window: GoalWindow.rollingDays(count: 7),
        targetCount: 2,
      ),
      createdAt: DateTime(2026),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    GoalNudgeEntity history(
      String id,
      String headline,
      NudgeStatus status,
    ) => AgentDomainEntity.goalNudge(
      id: id,
      agentId: 'goal-1',
      status: status,
      brief: NudgeBrief(
        headline: headline,
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'digest-$id',
      createdAt: DateTime(2026, 8, 10),
      updatedAt: DateTime(2026, 8, 10),
      vectorClock: null,
    ) as GoalNudgeEntity;
    final today = DateTime.utc(2026, 8, 11);
    var progressReads = 0;

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        mediaQueryData: const MediaQueryData(size: desktopSize),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: 'Two walks landed this week.',
              pendingProposals: 0,
              spec: spec,
              direction: null,
              deficit: 0,
              buffer: 1,
            ),
          ),
          goalAgentProgressViewForSpanProvider((
            agentId: 'goal-1',
            historyDays: 14,
          )).overrideWith(
            (ref) async {
              progressReads++;
              return GoalProgressView(
                today: today,
                habits: [
                  GoalHabitProgressView(
                    habitId: 'walk',
                    name: 'Morning walk',
                    targetCount: 2,
                    days: [
                      for (var offset = 7; offset >= 0; offset--)
                        GoalProgressDay(
                          day: today.subtract(Duration(days: offset)),
                          value: offset == 6 || offset == 0 ? 1 : 0,
                        ),
                    ],
                    successfulWeeks: 5,
                  ),
                  GoalHabitProgressView(
                    habitId: 'monthly-walk',
                    name: 'Monthly walk',
                    targetCount: 20,
                    window: const GoalWindow.calendarMonth(),
                    days: [
                      for (var day = 1; day <= 31; day++)
                        GoalProgressDay(
                          day: DateTime.utc(2026, 8, day),
                          value: day <= 10 ? 1 : 0,
                        ),
                    ],
                    successfulWeeks: null,
                  ),
                ],
              );
            },
          ),
          goalNudgeHistoryProvider('goal-1').overrideWith(
            (ref) async => [
              history('old-1', 'Shoes by the door.', NudgeStatus.retired),
              history(
                'old-2',
                'One lap still counts.',
                NudgeStatus.dismissed,
              ),
            ],
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
          agentChatProjectionProvider(
            'goal-1',
          ).overrideWith((ref) async => const []),
          goalHabitCompletionServiceProvider.overrideWithValue(
            completionService,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // §4b: no permanent chat column — a closed conversation is not on the
    // page at all; the dashboard owns the width, capped at the unified-Goals
    // measure.
    expect(find.byType(GoalAgentChatPane), findsNothing);
    expect(find.byType(VerticalDivider), findsNothing);
    expect(
      tester.getSize(find.byType(GoalProgressCard)).width,
      lessThanOrEqualTo(kUnifiedGoalsContentMaxWidth),
    );
    // The pane splits half and half, as a person's page does: the goal's
    // column on the left with its cards centred in it, the check-ins on the
    // right, running from the top of the page beside the goal's app bar.
    final closedCenter = tester.getCenter(find.byType(GoalProgressCard)).dx;
    expect(closedCenter, moreOrLessEquals(desktopSize.width / 4, epsilon: 1));
    final timelineColumn = tester.getRect(
      find.byKey(const ValueKey('detail-split-timeline')),
    );
    expect(timelineColumn.left, desktopSize.width / 2);
    expect(timelineColumn.width, desktopSize.width / 2);
    expect(timelineColumn.top, 0);
    expect(
      tester.getRect(find.byType(AppBar)).right,
      moreOrLessEquals(desktopSize.width / 2, epsilon: 1),
    );
    // The capture bar docks under the dashboard column it adds to: it ends
    // where the rail begins, and its buttons are centred on the cards.
    final bar = tester.getRect(find.byType(GoalActionBar));
    expect(
      bar.right,
      lessThanOrEqualTo(
        tester.getTopLeft(find.byType(GoalCheckInsSection)).dx,
      ),
    );
    expect(bar.center.dx, moreOrLessEquals(closedCenter, epsilon: 1));
    final closedCardWidth = tester.getSize(find.byType(GoalProgressCard)).width;

    // The conversation opens from the named app-bar doorway in the shared
    // side sheet: it slides in over the page and never reflows it —
    // reserving its span beside the cards squeezed the column into what was
    // left of the window.
    await tester.tap(find.text('Talk to your coach'));
    await tester.pumpAndSettle();
    expect(find.byType(GoalAgentChatPane), findsOneWidget);
    expect(tester.getCenter(find.byType(GoalProgressCard)).dx, closedCenter);
    expect(
      tester.getSize(find.byType(GoalProgressCard)).width,
      closedCardWidth,
    );
    expect(
      tester.getTopLeft(find.byType(GoalAgentChatPane)).dx,
      moreOrLessEquals(desktopSize.width - kAgentChatSheetWidth, epsilon: 1),
      reason: 'the sheet docks at the window edge at the drawer width',
    );
    // The page behind dims under the app's one modal scrim.
    final pageContext = tester.element(find.byType(GoalProgressCard));
    final scrim = ModalUtils.getModalBarrierColor(
      isDark: Theme.of(pageContext).brightness == Brightness.dark,
      context: pageContext,
    );
    expect(
      find.byWidgetPredicate((w) => w is ModalBarrier && w.color == scrim),
      findsOneWidget,
    );
    // The sheet header carries the same computed pill as the page: the
    // same widget fed the same status, twice on screen, never disagreeing.
    expect(find.byType(UnifiedGoalStatusMark), findsNWidgets(2));
    expect(
      find.descendant(
        of: find.byType(UnifiedGoalStatusMark),
        matching: find.text('On track'),
      ),
      findsNWidgets(2),
    );
    await tester.tap(find.byKey(const ValueKey('goal-chat-drawer-close')));
    await tester.pumpAndSettle();
    expect(find.byType(GoalAgentChatPane), findsNothing);

    // The evidence sections: Habits heading over the habit cards, Signals
    // over the data dimensions (this goal has none), the old Watching list
    // gone — each habit renders once, on its own card.
    await tester.scrollUntilVisible(
      find.text('Habits'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Watching'), findsNothing);
    expect(find.text('Morning walk'), findsOneWidget);
    expect(find.text('Monthly walk'), findsOneWidget);
    expect(find.textContaining('· calendar month'), findsOneWidget);
    expect(find.textContaining('null / 6'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('goal-habit-day-walk-2026-08-08')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('goal-habit-day-missed')));
    await tester.pumpAndSettle();
    verify(
      () => completionService.record(
        agentId: 'goal-1',
        habitId: 'walk',
        day: DateTime.utc(2026, 8, 8),
        outcome: HabitCompletionType.fail,
      ),
    ).called(1);
    expect(progressReads, 2);

    // Retired banners never render — the "Interactions" list is gone from
    // the dashboard even when history exists.
    expect(
      find.textContaining('Shoes by the door.', skipOffstage: false),
      findsNothing,
    );
    expect(
      find.textContaining('One lap still counts.', skipOffstage: false),
      findsNothing,
    );
  });

  testWidgets('desktop withholds chat from a dormant goal agent', (
    tester,
  ) async {
    const desktopSize = Size(1400, 1000);
    final today = DateTime.utc(2026, 8, 11);
    setTestSurfaceSize(tester, desktopSize);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        mediaQueryData: const MediaQueryData(size: desktopSize),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider('goal-1').overrideWith(
            (ref) async => goalIdentity.copyWith(
              lifecycle: AgentLifecycle.dormant,
            ),
          ),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: 'Three walks.',
              pendingProposals: 0,
              spec: AgentDomainEntity.goalSpecVersion(
                id: 'goal-1:spec-v1',
                agentId: 'goal-1',
                version: 1,
                status: GoalSpecVersionStatus.active,
                authoredBy: 'user',
                title: 'Move more',
                statement: 'Walk three times a week.',
                criteria: const GoalCriterion.habit(
                  criterionId: 'walk',
                  habitId: 'walk',
                  window: GoalWindow.rollingDays(count: 7),
                  targetCount: 3,
                ),
                createdAt: DateTime(2026, 8),
                vectorClock: null,
              ) as GoalSpecVersionEntity,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          activeGoalNudgesProvider.overrideWith((ref) async => []),
          goalAgentProgressViewForSpanProvider((
            agentId: 'goal-1',
            historyDays: 14,
          )).overrideWith(
            (ref) async => GoalProgressView(
              today: today,
              habits: [
                GoalHabitProgressView(
                  habitId: 'walk',
                  name: 'Walk',
                  targetCount: 3,
                  successfulWeeks: null,
                  days: [
                    for (var offset = 6; offset >= 0; offset--)
                      GoalProgressDay(
                        day: today.subtract(Duration(days: offset)),
                        value: 0,
                      ),
                  ],
                ),
              ],
            ),
          ),
          goalNudgeHistoryProvider('goal-1').overrideWith((ref) async => []),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Move more'), findsNWidgets(2));
    // No Edit doorway on a dormant goal, so the header keeps the statement
    // visible — otherwise the goal's definition has no surface at all.
    expect(find.text('Walk three times a week.'), findsOneWidget);
    expect(find.byType(GoalAgentChatPane), findsNothing);
    expect(find.text('Talk to your coach'), findsNothing);
    // A dormant goal takes nothing new: no capture bar.
    expect(find.byType(GoalActionBar), findsNothing);
    expect(agentCardStatus, findsNothing);
    expect(find.byType(PopupMenuButton<HabitCompletionType>), findsNothing);
    expect(find.byType(GoalSuggestionsBand), findsNothing);

    // The desktop reading measure holds without chat: a dormant goal's
    // cards must not stretch across the whole 1400px pane.
    expect(
      tester.getSize(find.byKey(const ValueKey('goal-agent-read-card'))).width,
      lessThanOrEqualTo(kUnifiedGoalsContentMaxWidth),
    );
  });

  testWidgets('a first health load failure does not claim a data-gap verdict', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider(
            'goal-1',
          ).overrideWith((ref) => Future.error(StateError('unavailable'))),
          activeGoalNudgesProvider.overrideWith((ref) async => []),
          goalNudgeHistoryProvider('goal-1').overrideWith((ref) async => []),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text("Couldn't load this goal's health right now."),
      findsOneWidget,
    );
    expect(find.text('Not enough data'), findsNothing);
  });

  testWidgets('a completed system-back pop persists the Agents root '
      'through NavService — and canPop stays true for the iOS gesture', (
    tester,
  ) async {
    final navigated = <String>[];
    beamToNamedOverride = navigated.add;
    addTearDown(() => beamToNamedOverride = null);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const SizedBox.shrink(),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: null,
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
        ],
      ),
    );
    // Stacked like the real Agents delegate stacks the detail page.
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<void>(
            builder: (_) => const GoalAgentDetailPage(agentId: 'goal-1'),
          ),
        );
    await tester.pumpAndSettle();
    final popScope = tester.widget(
      find.byWidgetPredicate((w) => w is PopScope),
    ) as PopScope;
    expect(popScope.canPop, isTrue, reason: 'false kills the iOS gesture');

    await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
    await tester.pumpAndSettle();
    expect(navigated, ['/goals']);
  });

  testWidgets('the AppBar back button routes to the unified Goals root', (
    tester,
  ) async {
    final navigated = <String>[];
    beamToNamedOverride = navigated.add;
    addTearDown(() => beamToNamedOverride = null);

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: null,
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pump();
    expect(navigated, ['/goals']);
  });

  testWidgets('delete failures stay on the goal and a later success returns '
      'to the list', (
    tester,
  ) async {
    final service = MockGoalAgentService();
    var attempts = 0;
    when(
      () => service.deleteGoalAgent('goal-1'),
    ).thenAnswer((_) async {
      attempts++;
      if (attempts == 1) throw StateError('database unavailable');
      return true;
    });
    final navigated = <String>[];
    beamToNamedOverride = navigated.add;
    addTearDown(() => beamToNamedOverride = null);

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          goalAgentServiceProvider.overrideWithValue(service),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: null,
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('goal-menu-trigger')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete goal'));
    await tester.pumpAndSettle();

    expect(find.text('Delete this goal?'), findsOneWidget);
    verifyNever(() => service.deleteGoalAgent(any()));

    await tester.tap(find.widgetWithText(DesignSystemButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this goal?'), findsNothing);
    verifyNever(() => service.deleteGoalAgent(any()));

    await tester.tap(find.byKey(const ValueKey('goal-menu-trigger')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete goal'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.widgetWithText(DesignSystemButton, 'Delete goal'),
    );
    await tester.pumpAndSettle();

    expect(find.text("That didn't save — please try again."), findsOneWidget);
    expect(navigated, isEmpty);

    await tester.tap(find.byKey(const ValueKey('goal-menu-trigger')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete goal'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(DesignSystemButton, 'Delete goal'),
    );
    await tester.pumpAndSettle();

    verify(() => service.deleteGoalAgent('goal-1')).called(2);
    expect(navigated, ['/goals']);
  });

  testWidgets('the overflow menu opens the shared agent internals panel', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          agentStateProvider('goal-1').overrideWith((ref) async => null),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: null,
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider(
            'goal-1',
          ).overrideWith((ref) async => null),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('goal-menu-trigger')));
    await tester.pumpAndSettle();
    // The same entry, in the same words, as the person page's menu — and
    // the title of the panel it opens.
    final entry = find.byKey(const ValueKey('goal-menu-internals'));
    expect(
      find.descendant(of: entry, matching: find.text('Agent details')),
      findsOneWidget,
    );

    await tester.tap(entry);
    await tester.pumpAndSettle();

    expect(find.byType(AgentInternalsPanel), findsOneWidget);
    expect(find.text('Agent details'), findsOneWidget);
  });

  testWidgets('tapping the read card header opens the same internals panel', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          agentStateProvider('goal-1').overrideWith((ref) async => null),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: 'Seven for seven.',
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider(
            'goal-1',
          ).overrideWith((ref) async => null),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await openAgentCardMenu(tester);
    await tester.tap(agentCardMenuRow('details'));
    await tester.pumpAndSettle();

    expect(find.byType(AgentInternalsPanel), findsOneWidget);
    expect(find.text('Agent details'), findsOneWidget);
  });

  testWidgets('a stale link or non-goal agent renders the not-found state '
      'instead of a blank healthy page', (tester) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'task-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider('task-1').overrideWith((ref) async => null),
          goalAgentHealthProvider('task-1').overrideWith(
            (ref) async => (
              trackStatus: null,
              attainment: null,
              reportOneLiner: null,
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('This goal no longer exists.'),
      findsOneWidget,
    );
    expect(find.textContaining('No report yet'), findsNothing);
  });

  testWidgets('the overflow menu refreshes the read and jumps to the About '
      'section', (tester) async {
    final completionService = MockGoalHabitCompletionService();
    when(
      () => completionService.requestReportRefresh('goal-1'),
    ).thenReturn('refresh-run');
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: 'Seven for seven.',
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
          goalHabitCompletionServiceProvider.overrideWithValue(
            completionService,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Update read: the §4b overflow shortcut to the refresh the read card's
    // own menu offers.
    await tester.tap(find.byKey(const ValueKey('goal-menu-trigger')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update now'));
    await tester.pumpAndSettle();
    verify(() => completionService.requestReportRefresh('goal-1')).called(1);
    expect(find.text('About this agent'), findsNothing);
  });

  testWidgets('a goal with habit dimensions renders the goal-scoped '
      'completion-rate card — scoped from the SAME retained progress '
      'snapshot, not the (possibly newer) spec', (tester) async {
    // A metric-only spec beside habit progress models the mid-revision
    // window: health has advanced to a new spec while the progress
    // deliberately retains the old one. The chart must gate AND scope from
    // the progress, or it flashes an empty chart scoped by habits the
    // visible rows do not show.
    final spec = AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec-v1',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Move more',
      statement: 'Walk this week.',
      criteria: const GoalCriterion.metric(
        criterionId: 'steps',
        dataType: 'cumulative_step_count',
        window: GoalWindow.rollingDays(count: 7),
        aggregation: GoalAggregation.dailySumThenAverage,
        target: 10000,
      ),
      createdAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    final today = DateTime.utc(2026, 8, 11);
    final progress30 = Completer<GoalProgressView?>();
    final progress90 = Completer<GoalProgressView?>();
    final progressV2 = Completer<GoalProgressView?>();
    var currentSpec = spec;
    GoalProgressView progressFor(int targetCount) => GoalProgressView(
      today: today,
      habits: [
        GoalHabitProgressView(
          habitId: 'walk',
          name: 'Walk',
          targetCount: targetCount,
          days: [
            for (var offset = 6; offset >= 0; offset--)
              GoalProgressDay(
                day: today.subtract(Duration(days: offset)),
                value: 0,
              ),
          ],
          successfulWeeks: 0,
        ),
      ],
    );
    final habitsController = FakeHabitsController(
      HabitsState.initial(now: DateTime(2026, 8, 11)).copyWith(
        // An ACTIVE definition for the goal's habit: the scoped chart
        // suppresses itself when every referenced habit is deactivated.
        habitDefinitions: [habitFlossing.copyWith(id: 'walk', name: 'Walk')],
      ),
    );
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(() => habitsController),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: 'Two walks landed.',
              pendingProposals: 0,
              spec: currentSpec,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          goalAgentProgressViewForSpanProvider((
            agentId: 'goal-1',
            historyDays: 14,
          )).overrideWith((ref) async => progressFor(3)),
          goalAgentProgressViewForSpanProvider((
            agentId: 'goal-1',
            historyDays: 30,
          )).overrideWith(
            (ref) => currentSpec.id == 'goal-1:spec-v2'
                ? progressV2.future
                : progress30.future,
          ),
          goalAgentProgressViewForSpanProvider((
            agentId: 'goal-1',
            historyDays: 90,
          )).overrideWith((ref) => progress90.future),
          activeGoalNudgesProvider.overrideWith((ref) async => []),
          nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // The "Also in {goal}" suffix is gone — a card lists its own evidence,
    // not the other goals watching the same habit.
    expect(find.textContaining('Also in'), findsNothing);

    // ONE page-level range picker on the Habits heading governs every day
    // track and the chart — the chart card's own picker is hidden here, so
    // the page never renders two controls fighting over one shared span.
    expect(find.byType(TimeSpanSegmentedControl), findsOneWidget);
    expect(find.textContaining('0 of 3 · rolling 7 days'), findsOneWidget);
    // The full-width hero stack pushes the evidence sections below the fold
    // on the default test surface.
    tester
        .widget<TimeSpanSegmentedControl>(
          find.byType(TimeSpanSegmentedControl),
        )
        .onValueChanged(30);
    await tester.pump();
    expect(habitsController.lastTimeSpan, 30);
    habitsController.emit(
      habitsController.state.copyWith(timeSpanDays: 30),
    );
    await tester.pump();

    // The new provider-family key is unresolved, but established evidence
    // remains on screen instead of flashing the whole progress section away.
    expect(find.textContaining('0 of 3 · rolling 7 days'), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-habit-plot-walk')), findsOneWidget);

    progress30.complete(progressFor(5));
    await tester.pumpAndSettle();
    expect(find.textContaining('0 of 5 · rolling 7 days'), findsOneWidget);
    expect(find.textContaining('0 of 3 · rolling 7 days'), findsNothing);

    tester
        .widget<TimeSpanSegmentedControl>(
          find.byType(TimeSpanSegmentedControl),
        )
        .onValueChanged(90);
    habitsController.emit(
      habitsController.state.copyWith(timeSpanDays: 90),
    );
    await tester.pump();
    expect(find.textContaining('0 of 5 · rolling 7 days'), findsOneWidget);

    progress90.completeError(StateError('range unavailable'));
    await tester.pump();
    await tester.pump();

    // A failed replacement cannot leave 30-day evidence under a 90-day
    // selector. The page snaps back to the last settled span and suppresses
    // the controller-backed chart until that rollback lands.
    expect(habitsController.lastTimeSpan, 30);
    expect(
      tester
          .widget<TimeSpanSegmentedControl>(
            find.byType(TimeSpanSegmentedControl),
          )
          .timeSpanDays,
      30,
    );
    expect(find.textContaining('0 of 5 · rolling 7 days'), findsOneWidget);
    expect(find.byType(HabitCompletionRateChart), findsNothing);

    habitsController.emit(
      habitsController.state.copyWith(timeSpanDays: 30),
    );
    await tester.pump();

    // The goal-scoped chart card: same shell as the habits page, its
    // own title, the chart scoped to this goal's criterion habit ids.
    expect(find.text('Goal completion rate'), findsOneWidget);
    expect(
      tester
          .widget<HabitCompletionRateChart>(
            find.byType(HabitCompletionRateChart),
          )
          .habitIds,
      {'walk'},
    );

    currentSpec = spec.copyWith(id: 'goal-1:spec-v2', version: 2);
    ProviderScope.containerOf(
        tester.element(find.byType(GoalAgentDetailPage)),
        listen: false,
      )
      ..invalidate(goalAgentHealthProvider('goal-1'))
      ..invalidate(
        goalAgentProgressViewForSpanProvider((
          agentId: 'goal-1',
          historyDays: 30,
        )),
      );
    await tester.pump();
    await tester.pump();

    // A same-family-key reload after the active spec changes must not promote
    // the previous spec's AsyncValue as though it belonged to the new spec.
    expect(find.textContaining('0 of 5 · rolling 7 days'), findsNothing);
    expect(find.byKey(const ValueKey('goal-habit-plot-walk')), findsNothing);

    progressV2.complete(progressFor(7));
    await tester.pumpAndSettle();
    expect(find.textContaining('0 of 7 · rolling 7 days'), findsOneWidget);
  });

  group('a completion rate is only shown for a goal that is one habit', () {
    final today = DateTime.utc(2026, 8, 11);
    GoalHabitProgressView habit(String id, {bool isMedicine = false}) =>
        GoalHabitProgressView(
          habitId: id,
          name: id,
          targetCount: 7,
          days: [GoalProgressDay(day: today, value: 0)],
          successfulWeeks: null,
          isMedicine: isMedicine,
        );
    const pressure = GoalMetricProgressView(
      sourceId: GoalHealthDataTypes.bloodPressureSystolic,
      name: 'Systolic',
      target: 130,
      direction: GoalDirection.atMost,
      days: [],
      judgedApart: true,
      readingVerdict: GoalReadingVerdict.offTarget,
    );

    for (final (name, progress, status) in [
      (
        'two habits',
        GoalProgressView(today: today, habits: [habit('walk'), habit('run')]),
        'At risk · 2 successful days needed to recover',
      ),
      (
        'a habit and a reading',
        GoalProgressView(
          today: today,
          habits: [habit('walk')],
          metrics: const [pressure],
        ),
        'At risk · 2 successful days needed to recover · '
            'Blood Pressure: above target',
      ),
      (
        'a medicine',
        GoalProgressView(
          today: today,
          habits: [habit('walk', isMedicine: true)],
        ),
        'At risk',
      ),
    ]) {
      testWidgets('not for $name; the header reads "$status"', (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            const GoalAgentDetailPage(agentId: 'goal-1'),
            overrides: [
              habitsControllerProvider.overrideWith(
                () => FakeHabitsController(
                  HabitsState.initial(now: DateTime(2026, 8, 11)).copyWith(
                    habitDefinitions: [
                      habitFlossing.copyWith(id: 'walk', name: 'Walk'),
                    ],
                  ),
                ),
              ),
              agentIdentityProvider(
                'goal-1',
              ).overrideWith((ref) async => goalIdentity),
              goalAgentHealthProvider('goal-1').overrideWith(
                (ref) async => (
                  trackStatus: GoalTrackStatus.atRisk,
                  attainment: 0.8,
                  reportOneLiner: null,
                  pendingProposals: 0,
                  spec: AgentDomainEntity.goalSpecVersion(
                    id: 'goal-1:spec-v1',
                    agentId: 'goal-1',
                    version: 1,
                    status: GoalSpecVersionStatus.active,
                    authoredBy: 'user',
                    title: 'Move more',
                    statement: 'Walk this week.',
                    criteria: const GoalCriterion.habit(
                      criterionId: 'walk',
                      habitId: 'walk',
                      window: GoalWindow.rollingDays(count: 7),
                      targetCount: 7,
                    ),
                    createdAt: DateTime(2026, 8),
                    vectorClock: null,
                  ) as GoalSpecVersionEntity,
                  direction: null,
                  deficit: 2,
                  buffer: null,
                ),
              ),
              goalAgentProgressViewForSpanProvider((
                agentId: 'goal-1',
                historyDays: 14,
              )).overrideWith((ref) async => progress),
              activeGoalNudgesProvider.overrideWith((ref) async => []),
              nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
              selfTargetedSuggestionListProvider('goal-1').overrideWith(
                (ref) async => const UnifiedSuggestionList.empty(),
              ),
              agentMessagesByThreadProvider(
                'goal-1',
              ).overrideWith((ref) async => {}),
              agentReportProvider('goal-1').overrideWith((ref) async => null),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(status), findsOneWidget);
        expect(find.byType(HabitCompletionRateChart), findsNothing);
        expect(find.text('Goal completion rate'), findsNothing);
      });
    }
  });

  testWidgets('a marathon-length agent name cannot overflow the desktop '
      'toolbar or the chat drawer, and the Talk-to button shows its label in '
      'full', (
    tester,
  ) async {
    const desktopSize = Size(1400, 1000);
    setTestSurfaceSize(tester, desktopSize);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        mediaQueryData: const MediaQueryData(size: desktopSize),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider('goal-1').overrideWith(
            (ref) async => goalIdentity.copyWith(
              displayName:
                  'The Grand Unified Everything Fitness Longevity '
                  'Mobility And General Flourishing Programme',
            ),
          ),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.atRisk,
              attainment: 0.8,
              reportOneLiner: 'Close, not there.',
              pendingProposals: 0,
              spec: AgentDomainEntity.goalSpecVersion(
                id: 'goal-1:spec-v1',
                agentId: 'goal-1',
                version: 1,
                status: GoalSpecVersionStatus.active,
                authoredBy: 'user',
                title: 'Move more',
                statement: 'Walk this week.',
                criteria: const GoalCriterion.metric(
                  criterionId: 'systolic',
                  dataType: GoalHealthDataTypes.bloodPressureSystolic,
                  window: GoalWindow.rollingDays(count: 7),
                  aggregation: GoalAggregation.dailySumThenAverage,
                  target: 130,
                ),
                createdAt: DateTime(2026, 8),
                vectorClock: null,
              ) as GoalSpecVersionEntity,
              direction: null,
              // A deficit folds the recovery hint into the drawer pill too.
              deficit: 2,
              buffer: null,
            ),
          ),
          goalAgentProgressViewForSpanProvider((
            agentId: 'goal-1',
            historyDays: 14,
          )).overrideWith(
            (ref) async => GoalProgressView(
              today: DateTime.utc(2026, 8, 11),
              metrics: const [
                GoalMetricProgressView(
                  sourceId: GoalHealthDataTypes.bloodPressureSystolic,
                  name: 'Systolic',
                  target: 130,
                  direction: GoalDirection.atMost,
                  days: [],
                  judgedApart: true,
                  readingVerdict: GoalReadingVerdict.offTarget,
                ),
              ],
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
          agentChatProjectionProvider(
            'goal-1',
          ).overrideWith((ref) async => const []),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // The doorway's label is fixed, so it is shown in full, not cut off.
    expect(
      tester
          .renderObject<RenderParagraph>(
            find.descendant(
              of: find.byKey(const ValueKey('goal-detail-talk-to')),
              matching: find.text('Talk to your coach'),
            ),
          )
          .didExceedMaxLines,
      isFalse,
    );

    // The drawer header carries the same unbounded name over an Expanded
    // chat pane — capped at two lines, it cannot overflow the drawer's
    // column either.
    await tester.tap(find.byKey(const ValueKey('goal-detail-talk-to')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // And it folds the recovery hint into its pill, like the page header.
    expect(
      find.text(
        'At risk · 2 successful days needed to recover · '
        'Blood Pressure: above target',
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('a stale flag with NO displayed read renders no card '
      'at all: there is nothing whose freshness could be judged', (
    tester,
  ) async {
    final now = DateTime(2026, 8, 13, 12);
    final agentState = AgentDomainEntity.agentState(
      id: 'goal-1:state',
      agentId: 'goal-1',
      slots: const AgentSlots(),
      updatedAt: now,
      vectorClock: null,
      reportStaleAt: now,
    ) as AgentStateEntity;
    await withClock(Clock.fixed(now), () async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const GoalAgentDetailPage(agentId: 'goal-1'),
          overrides: [
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(
                HabitsState.initial(now: DateTime(2026, 8, 11)),
              ),
            ),
            agentIdentityProvider(
              'goal-1',
            ).overrideWith((ref) async => goalIdentity),
            goalAgentHealthProvider('goal-1').overrideWith(
              (ref) async => (
                trackStatus: null,
                attainment: null,
                reportOneLiner: null,
                pendingProposals: 0,
                spec: null,
                direction: null,
                deficit: null,
                buffer: null,
              ),
            ),
            agentStateProvider(
              'goal-1',
            ).overrideWith((ref) async => agentState),
            selfTargetedSuggestionListProvider(
              'goal-1',
            ).overrideWith((ref) async => const UnifiedSuggestionList.empty()),
            agentMessagesByThreadProvider(
              'goal-1',
            ).overrideWith((ref) async => {}),
            agentReportProvider('goal-1').overrideWith((ref) async => null),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('goal-agent-read-card')),
        findsNothing,
      );
      expect(find.textContaining('Out of date'), findsNothing);
    });
  });

  testWidgets('a legacy report with content but no one-liner still counts as '
      "report content for the About section's freshness state", (
    tester,
  ) async {
    final now = DateTime(2026, 8, 13, 12);
    final spec = AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec-v1',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Move more',
      statement: 'Walk this week.',
      criteria: const GoalCriterion.habit(
        criterionId: 'walk',
        habitId: 'walk',
        window: GoalWindow.rollingDays(count: 7),
        targetCount: 3,
      ),
      createdAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    final agentState = AgentDomainEntity.agentState(
      id: 'goal-1:state',
      agentId: 'goal-1',
      slots: const AgentSlots(),
      updatedAt: now,
      vectorClock: null,
      reportStaleAt: now,
    ) as AgentStateEntity;
    await withClock(Clock.fixed(now), () async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const GoalAgentDetailPage(agentId: 'goal-1'),
          overrides: [
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(
                HabitsState.initial(now: DateTime(2026, 8, 13)),
              ),
            ),
            agentIdentityProvider('goal-1').overrideWith(
              (ref) async => goalIdentity.copyWith(
                config: const AgentConfig(automaticUpdatesEnabled: true),
              ),
            ),
            goalAgentHealthProvider('goal-1').overrideWith(
              (ref) async => (
                trackStatus: GoalTrackStatus.onTrack,
                attainment: 1.0,
                reportOneLiner: null,
                pendingProposals: 0,
                spec: spec,
                direction: null,
                deficit: null,
                buffer: null,
              ),
            ),
            goalAgentProgressViewForSpanProvider((
              agentId: 'goal-1',
              historyDays: 14,
            )).overrideWith(
              (ref) async => GoalProgressView(today: DateTime.utc(2026, 8, 13)),
            ),
            agentStateProvider(
              'goal-1',
            ).overrideWith((ref) async => agentState),
            selfTargetedSuggestionListProvider(
              'goal-1',
            ).overrideWith((ref) async => const UnifiedSuggestionList.empty()),
            agentMessagesByThreadProvider(
              'goal-1',
            ).overrideWith((ref) async => {}),
            agentReportProvider('goal-1').overrideWith(
              (ref) async => AgentDomainEntity.agentReport(
                id: 'report-1',
                agentId: 'goal-1',
                scope: AgentReportScopes.current,
                createdAt: now.subtract(const Duration(hours: 3)),
                vectorClock: null,
                // No oneLiner/tldr: the legacy report shape.
                content: 'Two walks landed this week.',
                provenance: const {
                  'specVersionId': 'goal-1:spec-v1',
                },
              ) as AgentReportEntity,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Out of date · Update'), findsOneWidget);
    });
  });

  testWidgets("a pending proposal is a row in the coach's card, in the task "
      "card's grammar", (tester) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: 'Seven for seven.',
              pendingProposals: 1,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1').overrideWith(
            (ref) async => makeTestSuggestionList([
              makeTestChangeSet(
                agentId: 'goal-1',
                taskId: 'goal-1',
                items: const [
                  ChangeItem(
                    toolName: 'propose_goal_habit_done',
                    args: {
                      'habitId': 'habit-walk',
                      'day': '2026-08-09',
                      'title': 'Evening walk',
                    },
                    humanSummary: 'Mark done: Evening walk on 2026-08-09',
                  ),
                ],
              ),
            ]),
          ),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
        ],
      ),
    );
    await tester.pumpAndSettle();
    // What the coach asks the user to decide is a row of its own card, as a
    // task agent's proposals are, above the next step and everything else on
    // the page: nothing is recorded until they answer (ADR 0201).
    final row = find.descendant(
      of: find.byKey(const ValueKey('goal-agent-read-card')),
      matching: find.byType(ProposalRow),
    );
    expect(row, findsOneWidget);
    expect(
      find.descendant(
        of: row,
        matching: find.text(
          'Habit · Mark done: Evening walk, Sunday, August 9',
        ),
      ),
      findsOneWidget,
    );
    double top(Type card) =>
        tester.getTopLeft(find.byType(card, skipOffstage: false)).dy;
    expect(tester.getTopLeft(row).dy, lessThan(top(GoalNextStepCard)));
    expect(tester.getTopLeft(row).dy, lessThan(top(GoalCharterCard)));
  });

  testWidgets('the inline check-ins card reaches the full timeline', (
    tester,
  ) async {
    // The goal's page is the one on screen, so its bar holds the take.
    final nav = MockNavService();
    final active = ValueNotifier<String>('/goals/details/goal-1');
    addTearDown(active.dispose);
    when(() => nav.activeRoute).thenAnswer((_) => active.value);
    when(() => nav.activeRouteChanges).thenReturn(active);
    // Phone-sized on purpose: the card previews three beats inline here,
    // whereas a wide window hoists the whole rail and needs no way through.
    const phoneSize = Size(390, 1400);
    setTestSurfaceSize(tester, phoneSize);
    final navigated = <String>[];
    beamToNamedOverride = navigated.add;
    addTearDown(() => beamToNamedOverride = null);

    final at = DateTime(2026, 8, 11, 9);
    GoalAudioCheckIn beat(String id, int minutesAgo) => GoalAudioCheckIn(
      JournalAudio(
        meta: Metadata(
          id: id,
          createdAt: at.subtract(Duration(minutes: minutesAgo)),
          updatedAt: at,
          dateFrom: at.subtract(Duration(minutes: minutesAgo)),
          dateTo: at,
        ),
        data: AudioData(
          dateFrom: at,
          dateTo: at,
          audioFile: '$id.m4a',
          audioDirectory: '/audio/',
          duration: const Duration(seconds: 10),
        ),
        entryText: EntryText(plainText: 'note $id'),
      ),
    );

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        mediaQueryData: const MediaQueryData(size: phoneSize),
        overrides: [
          navServiceProvider.overrideWithValue(nav),
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider(
            'goal-1',
          ).overrideWith((ref) async => throw StateError('db gone')),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
          agentChatProjectionProvider(
            'goal-1',
          ).overrideWith((ref) async => const []),
          goalTimelineItemsProvider('goal-1').overrideWithValue([
            for (var i = 0; i < 5; i++) beat('c$i', i),
          ]),
          goalCaptureTargetProvider(
            'goal-1',
          ).overrideWith((ref) async => 'goal-entry-1'),
          goalCategoryIdProvider('goal-1').overrideWith((ref) async => null),
          goalEntryIdProvider('goal-1').overrideWithValue('goal-entry-1'),
          audioRecorderControllerProvider.overrideWith(() => recorder),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // The preview hides two beats, so the way through to the rest is offered
    // — and it goes to the timeline route, not back to the goals list.
    await tester.ensureVisible(
      find.byKey(const ValueKey('goal-checkin-see-all')),
    );
    await tester.tap(find.byKey(const ValueKey('goal-checkin-see-all')));
    await tester.pumpAndSettle();
    expect(navigated, ['/goals/details/goal-1/timeline']);

    // The mic records in the bar itself: no sheet, the take linked to the
    // goal's row.
    await tester.tap(find.byKey(GoalActionBar.micKey));
    await pumpFrames(tester);
    expect(find.byType(GoalCheckInComposer), findsNothing);
    expect(recorder.recordCalls.map((call) => call.linkedId), [
      'goal-entry-1',
    ]);
    await recorder.stop();
    await pumpFrames(tester);
  });

  testWidgets('desktop still offers the drawer while health is erroring — '
      'the header pill is simply absent', (tester) async {
    const desktopSize = Size(1400, 1000);
    setTestSurfaceSize(tester, desktopSize);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        mediaQueryData: const MediaQueryData(size: desktopSize),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider(
            'goal-1',
          ).overrideWith((ref) async => throw StateError('db gone')),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
          agentChatProjectionProvider(
            'goal-1',
          ).overrideWith((ref) async => const []),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // A verdictless page keeps the conversation reachable; neither the page
    // header nor the drawer wears a pill it cannot back.
    await tester.tap(find.byKey(const ValueKey('goal-detail-talk-to')));
    await tester.pumpAndSettle();
    expect(find.byType(GoalAgentChatPane), findsOneWidget);
    expect(find.byType(UnifiedGoalStatusMark), findsNothing);
  });

  testWidgets('a narrow desktop pane keeps the drawer a pure overlay — the '
      'column never gets squeezed below a usable width', (tester) async {
    const desktopSize = Size(1400, 1000);
    setTestSurfaceSize(tester, desktopSize);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        // A 500px sidebar stand-in: the page pane is 900px wide, so
        // subtracting the 400px drawer would leave 500 — under the fold
        // width — and the shift must not happen.
        const Row(
          children: [
            SizedBox(width: 500),
            Expanded(child: GoalAgentDetailPage(agentId: 'goal-1')),
          ],
        ),
        mediaQueryData: const MediaQueryData(size: desktopSize),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: 'Seven for seven.',
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
          agentChatProjectionProvider(
            'goal-1',
          ).overrideWith((ref) async => const []),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final closedCenter = tester
        .getCenter(find.byKey(const ValueKey('goal-agent-read-card')))
        .dx;
    await tester.tap(find.byKey(const ValueKey('goal-detail-talk-to')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getCenter(find.byKey(const ValueKey('goal-agent-read-card'))).dx,
      moreOrLessEquals(closedCenter, epsilon: 1),
      reason:
          'below the fold width the drawer overlays instead of shifting '
          'the column into a sliver',
    );
  });

  testWidgets('the desktop chat sheet closes on Escape and on a tap on the '
      'scrim', (tester) async {
    const desktopSize = Size(1400, 1000);
    setTestSurfaceSize(tester, desktopSize);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        mediaQueryData: const MediaQueryData(size: desktopSize),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: null,
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
          agentChatProjectionProvider(
            'goal-1',
          ).overrideWith((ref) async => const []),
        ],
      ),
    );
    await tester.pumpAndSettle();

    Future<void> openSheet() async {
      await tester.tap(find.byKey(const ValueKey('goal-detail-talk-to')));
      await tester.pumpAndSettle();
      expect(find.byType(GoalAgentChatPane), findsOneWidget);
    }

    await openSheet();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(GoalAgentChatPane), findsNothing);

    await openSheet();
    // A tap on the dimmed dashboard, left of the sheet, dismisses it.
    await tester.tapAt(const Offset(40, 500));
    await tester.pumpAndSettle();
    expect(find.byType(GoalAgentChatPane), findsNothing);
  });

  testWidgets('on a dormant goal with nothing to tick off, the banner CTA '
      'scrolls the evidence into view instead of opening a composer', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final navigated = <String>[];
    beamToNamedOverride = navigated.add;
    addTearDown(() => beamToNamedOverride = null);
    final stepsSpec = AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec-v1',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Move more',
      statement: 'Average 10,000 steps.',
      criteria: const GoalCriterion.metric(
        criterionId: 'steps',
        dataType: 'cumulative_step_count',
        window: GoalWindow.rollingDays(count: 7),
        aggregation: GoalAggregation.dailySumThenAverage,
        target: 10000,
      ),
      createdAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    final banner = AgentDomainEntity.goalNudge(
      id: 'ad-goal-1',
      agentId: 'goal-1',
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'Look at how the week went.',
        cta: 'See progress',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd',
      createdAt: DateTime(2026, 8, 10),
      updatedAt: DateTime(2026, 8, 10),
      vectorClock: null,
    ) as GoalNudgeEntity;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider('goal-1').overrideWith(
            (ref) async => goalIdentity.copyWith(
              lifecycle: AgentLifecycle.dormant,
            ),
          ),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.offTrack,
              attainment: 0.4,
              reportOneLiner: 'Quiet week.',
              pendingProposals: 0,
              spec: stepsSpec,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          goalAgentProgressViewForSpanProvider((
            agentId: 'goal-1',
            historyDays: 14,
          )).overrideWith(
            (ref) async => GoalProgressView(
              today: DateTime.utc(2026, 8, 11),
              metric: GoalMetricProgressView(
                name: 'Daily steps',
                target: 10000,
                days: [
                  for (var day = 5; day <= 11; day++)
                    GoalProgressDay(
                      day: DateTime.utc(2026, 8, day),
                      value: 8000,
                    ),
                ],
              ),
            ),
          ),
          activeGoalNudgesProvider.overrideWith(
            (ref) async => [
              (
                nudge: NudgeEntityView.of(banner)!,
                subjectTitle: 'Move more',
                kind: NudgeBannerKind.goal,
                tapRoute: '/goals/details/goal-1',
              ),
            ],
          ),
          nudgeExposureFlushProvider.overrideWithValue((_, _) {}),
          goalNudgeHistoryProvider('goal-1').overrideWith((ref) async => []),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = find
        .descendant(
          of: find.byType(CustomScrollView).first,
          matching: find.byType(Scrollable),
        )
        .first;
    final position = tester.state<ScrollableState>(scrollable).position;
    expect(position.pixels, 0);
    final viewportTop = tester.getTopLeft(scrollable).dy;
    final viewportHeight = tester.getSize(scrollable).height;
    // The section is held at 2% of the room left around it.
    final inset =
        (viewportHeight -
            tester.getSize(find.byType(GoalProgressCard)).height) *
        0.02;
    final cardOffset =
        tester.getTopLeft(find.byType(GoalProgressCard)).dy - viewportTop;
    // Below the fold on a phone before the CTA is used.
    expect(cardOffset, greaterThan(inset));

    await tester.tap(find.text('See progress'));
    await tester.pumpAndSettle();

    expect(navigated, isEmpty);
    expect(find.byType(GoalCheckInComposer), findsNothing);
    expect(find.byType(GoalLogTodaySheet), findsNothing);
    // The page scrolls the progress section toward the top of the viewport
    // (2% inset), as far as the content allows.
    expect(position.pixels, greaterThan(0));
    expect(
      position.pixels,
      moreOrLessEquals(
        (cardOffset - inset).clamp(
          0,
          position.maxScrollExtent,
        ),
        epsilon: 1,
      ),
    );
  });

  testWidgets("the agent's open question rides the bar, and the standing "
      "read's summary is never repeated there", (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final spec = AgentDomainEntity.goalSpecVersion(
      id: 'goal-1:spec-v1',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Move more',
      statement: 'Walk this week.',
      criteria: const GoalCriterion.habit(
        criterionId: 'walk',
        habitId: 'walk',
        window: GoalWindow.rollingDays(count: 7),
        targetCount: 3,
      ),
      createdAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    final report = AgentDomainEntity.agentReport(
      id: 'report-1',
      agentId: 'goal-1',
      scope: AgentReportScopes.current,
      createdAt: DateTime(2026, 8, 10),
      vectorClock: null,
      oneLiner: 'One walk short of the week.',
      tldr: 'One walk short of the week.',
      content: 'Two walks logged; one more keeps the window green.',
      provenance: const {'specVersionId': 'goal-1:spec-v1'},
    ) as AgentReportEntity;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.offTrack,
              attainment: 0.6,
              reportOneLiner: 'One walk short of the week.',
              pendingProposals: 0,
              spec: spec,
              direction: null,
              deficit: 1,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          goalOpenQuestionProvider('goal-1').overrideWithValue(
            AgentChatMessage(
              id: 'question-1',
              role: AgentChatRole.agent,
              text: 'Did the Thursday walk happen?',
              createdAt: DateTime(2026, 8, 16, 7),
            ),
          ),
          agentReportProvider('goal-1').overrideWith((ref) async => report),
          goalCaptureTargetProvider(
            'goal-1',
          ).overrideWith((ref) async => 'goal-entry-1'),
          goalCategoryIdProvider('goal-1').overrideWith((ref) async => null),
          audioRecorderControllerProvider.overrideWith(() => recorder),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // The agent's question rides the bar, in view before and while the
    // answer is recorded, with no sheet in the way. The read card's summary
    // stays on the card alone.
    expect(
      find.descendant(
        of: find.byType(GoalActionBar),
        matching: find.text('Did the Thursday walk happen?'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(GoalActionBar),
        matching: find.text('One walk short of the week.'),
      ),
      findsNothing,
    );
  });

  testWidgets("the goal page carries its charter under the agent's read", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final charter = testTextEntryNoGeo.copyWith(
      meta: testTextEntryNoGeo.meta.copyWith(id: 'charter-1'),
      entryText: const EntryText(
        plainText: 'Ask me one guided question each morning.',
      ),
    );

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: 'Seven for seven.',
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
          goalCharterEntriesProvider(
            'goal-1',
          ).overrideWith((ref) async => [charter]),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('About this goal'), findsOneWidget);
    expect(
      find.text('Ask me one guided question each morning.'),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.byType(GoalCharterCard)).dy,
      greaterThan(
        tester
            .getTopLeft(find.byKey(const ValueKey('goal-agent-read-card')))
            .dy,
      ),
    );
    // An active goal's charter is edited from here.
    expect(
      find.byKey(const ValueKey('goal-charter-entry-charter-1')),
      findsOneWidget,
    );
  });

  testWidgets("the goal's promise sits under its next step and above what "
      'the goal is for', (tester) async {
    final promise = habitFlossing.copyWith(
      id: 'promise-1',
      name: 'I take them to the sheltered bay',
      cue: 'When the water is rough',
      goalAgentId: 'goal-1',
    );
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const GoalAgentDetailPage(agentId: 'goal-1'),
        overrides: [
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial(now: DateTime(2026, 8, 11)),
            ),
          ),
          agentIdentityProvider(
            'goal-1',
          ).overrideWith((ref) async => goalIdentity),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => (
              trackStatus: GoalTrackStatus.onTrack,
              attainment: 1.0,
              reportOneLiner: 'Seven for seven.',
              pendingProposals: 0,
              spec: null,
              direction: null,
              deficit: null,
              buffer: null,
            ),
          ),
          selfTargetedSuggestionListProvider('goal-1')
              .overrideWith((ref) async => const UnifiedSuggestionList.empty()),
          agentMessagesByThreadProvider(
            'goal-1',
          ).overrideWith((ref) async => {}),
          agentReportProvider('goal-1').overrideWith((ref) async => null),
          goalCharterEntriesProvider('goal-1')
              .overrideWith((ref) async => [testTextEntryNoGeo]),
          goalTasksProvider(
            'goal-1',
          ).overrideWith((ref) async => [goalTestTask('step', title: 'Swim')]),
          goalPromiseProvider(
            'goal-1',
          ).overrideWith((ref) => Stream.value(promise)),
          goalPromiseKeptProvider(
            promise.id,
          ).overrideWith((ref) async => (thisWeek: 2, today: false)),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('I take them to the sheltered bay'), findsOneWidget);
    expect(find.text('Kept 2 times this week'), findsOneWidget);
    final promiseTop = tester.getTopLeft(find.byType(GoalPromiseCard)).dy;
    expect(
      promiseTop,
      greaterThan(tester.getTopLeft(find.byType(GoalNextStepCard)).dy),
    );
    expect(
      promiseTop,
      lessThan(tester.getTopLeft(find.byType(GoalCharterCard)).dy),
    );
  });

  group('the companion on the read card', () {
    const tldr = 'Two sessions this week; one more by Sunday.';

    Future<void> pump(
      WidgetTester tester, {
      required Size size,
      bool companion = true,
      bool readAloud = true,
      GoalTrackStatus trackStatus = GoalTrackStatus.atRisk,
      Map<String, Object?>? sections,
      FutureOr<String> Function()? words,
    }) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const GoalAgentDetailPage(agentId: 'goal-1'),
          overrides: [
            configFlagProvider.overrideWith(
              (ref, flagName) => Stream.value(switch (flagName) {
                enableCompanionFlag => companion,
                enableAiSummaryTtsFlag => readAloud,
                _ => false,
              }),
            ),
            ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
            spokenTrackLoaderProvider.overrideWithValue(
              (clip, text) => Completer<MouthTrack>().future,
            ),
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(
                HabitsState.initial(now: DateTime(2026, 8, 11)),
              ),
            ),
            agentIdentityProvider(
              'goal-1',
            ).overrideWith((ref) async => goalIdentity),
            goalAgentHealthProvider('goal-1').overrideWith(
              (ref) async => (
                trackStatus: trackStatus,
                attainment: 0.5,
                reportOneLiner: 'Halfway there.',
                pendingProposals: 0,
                // A spec the report predates the change of, so the page
                // shows the report (it hides one written for another spec).
                spec: AgentDomainEntity.goalSpecVersion(
                  id: 'goal-1:spec-v1',
                  agentId: 'goal-1',
                  version: 1,
                  status: GoalSpecVersionStatus.active,
                  authoredBy: 'user',
                  title: 'Stretch',
                  statement: 'Stretch three times a week.',
                  criteria: const GoalCriterion.habit(
                    criterionId: 'c1',
                    habitId: 'habit-stretch',
                    window: GoalWindow.rollingDays(count: 7),
                    targetCount: 3,
                  ),
                  createdAt: DateTime(2026),
                  vectorClock: null,
                ) as GoalSpecVersionEntity,
                direction: null,
                deficit: null,
                buffer: null,
              ),
            ),
            selfTargetedSuggestionListProvider(
              'goal-1',
            ).overrideWith((ref) async => const UnifiedSuggestionList.empty()),
            agentMessagesByThreadProvider(
              'goal-1',
            ).overrideWith((ref) async => {}),
            agentReportProvider('goal-1').overrideWith(
              (ref) async => AgentDomainEntity.agentReport(
                id: 'report-1',
                agentId: 'goal-1',
                scope: 'current',
                createdAt: DateTime(2026, 8, 11),
                vectorClock: null,
                content: '$tldr\n\nMore detail.',
                tldr: await words?.call() ?? tldr,
                provenance: {
                  GoalReportProvenanceKeys.sections: ?sections,
                },
              ),
            ),
          ],
        ),
      );
      // She ticks for as long as she is mounted: pump frames, never settle.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets('the page opens in one step once the read is in, and a read '
        'written again out of sight leaves the page where it is', (
      tester,
    ) async {
      final first = Completer<String>();
      FutureOr<String> words = first.future;
      await pump(
        tester,
        size: const Size(390, 420),
        companion: false,
        readAloud: false,
        words: () => words,
      );
      // 500 ms in, still short of the limit.
      final read = find.byKey(
        const ValueKey('goal-agent-read-card'),
        skipOffstage: false,
      );
      expect(find.byType(DesignSystemSpinner), findsOneWidget);
      expect(read, findsNothing);

      first.complete('Short.');
      await tester.pump();
      await tester.pump();
      expect(find.byType(DesignSystemSpinner), findsNothing);
      expect(read, findsOneWidget);

      final position = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(CustomScrollView),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      expect(tester.getRect(read).bottom, lessThan(0));
      final checkIns = find.byType(GoalCheckInTimeline);
      final before = (
        checkIns: tester.getRect(checkIns).bottom,
        offset: position.pixels,
        read: tester.getSize(read).height,
      );

      words = List.filled(20, 'The coach has much more to say.').join(' ');
      ProviderScope.containerOf(
        tester.element(find.byType(GoalAgentDetailPage)),
      ).invalidate(agentReportProvider('goal-1'));
      for (var frame = 0; frame < 6; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(
          tester.getRect(checkIns).bottom,
          closeTo(before.checkIns, .1),
          reason: 'frame $frame',
        );
      }
      final growth = tester.getSize(read).height - before.read;
      expect(growth, greaterThan(20));
      expect(position.pixels, closeTo(before.offset + growth, .1));
    });

    CompanionSpeaker speaker(WidgetTester tester) =>
        tester.widget<CompanionSpeaker>(find.byType(CompanionSpeaker));

    testWidgets("stands on the read's edge in the goal's own pose", (
      tester,
    ) async {
      await pump(tester, size: const Size(1440, 1000));

      final her = speaker(tester);
      expect(her.framing, CompanionFraming.bust);
      expect(her.sourceId, goalReportSpeechSourceId('goal-1'));
      final pose = goalCompanionPose(GoalTrackStatus.atRisk, resolved: true);
      expect(her.mood, pose.mood);
      expect(her.holding, pose.gesture);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('goal-agent-read-card')),
          matching: find.byIcon(LottiIcons.aiSpark),
        ),
        findsNothing,
      );
    });

    testWidgets('on a narrow window her bust opens her full screen, reading '
        "this goal's report", (tester) async {
      await pump(tester, size: const Size(390, 1600));

      expect(speaker(tester).framing, CompanionFraming.bust);
      await tester.tap(findMaterialTooltip('View companion full screen'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      final stage = tester.widget<CompanionStagePage>(
        find.byType(CompanionStagePage),
      );
      expect(stage.sourceId, goalReportSpeechSourceId('goal-1'));
      expect(stage.spokenText, tldr);
      // She stands up in the goal's pose, as the bust wore it.
      final pose = goalCompanionPose(GoalTrackStatus.atRisk, resolved: true);
      expect(stage.mood, pose.mood);
      expect(stage.holding, pose.gesture);
    });

    testWidgets('offers to read the report aloud while there is a voice', (
      tester,
    ) async {
      await pump(tester, size: const Size(1440, 1000));

      final readAloud = tester.widget<SummaryReadAloudTransport>(
        find.byType(SummaryReadAloudTransport),
      );
      expect(readAloud.sourceId, goalReportSpeechSourceId('goal-1'));
      expect(readAloud.text, tldr);
    });

    testWidgets('read-aloud speaks the whole report the card shows, '
        'and the sections behind Read more once it is open', (tester) async {
      await pump(
        tester,
        size: const Size(1440, 1000),
        sections: {
          GoalReportSectionKeys.reflection: 'You said mornings are hard.',
          GoalReportSectionKeys.nextActions: ['Stretch before lunch'],
          GoalReportSectionKeys.currentPeriod: 'Two of three done.',
          GoalReportSectionKeys.coverage: 'Every day logged.',
        },
      );
      String spoken() => tester
          .widget<SummaryReadAloudTransport>(
            find.byType(SummaryReadAloudTransport),
          )
          .text;

      // Collapsed: the summary and what comes next — everything on the
      // card, not its first paragraph.
      const collapsed =
          '$tldr\n\n'
          "What's next.\n\nStretch before lunch.";
      expect(spoken(), collapsed);

      await tester.tap(find.text('more'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        spoken(),
        '$collapsed\n\n'
        'From your check-ins.\n\nYou said mornings are hard.\n\n'
        'Where things stand.\n\nTwo of three done.\n\n'
        'Data coverage.\n\nEvery day logged.',
      );
      await tester.tap(find.text('less'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(spoken(), collapsed);
    });

    testWidgets(
      'read-aloud off: no control and no companion, who would only stand '
      'there',
      (
        tester,
      ) async {
        await pump(tester, size: const Size(1440, 1000), readAloud: false);

        expect(find.byType(SummaryReadAloudTransport), findsNothing);
        expect(find.byType(CompanionSpeaker), findsNothing);
      },
    );

    testWidgets('her flag off puts the sparkle in her place', (
      tester,
    ) async {
      await pump(tester, size: const Size(1440, 1000), companion: false);

      expect(find.byType(CompanionSpeaker), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('goal-agent-read-card')),
          matching: find.byIcon(LottiIcons.aiSpark),
        ),
        findsOneWidget,
      );
    });
  });

  group("today's block at the top of the page", () {
    const run = GoalHabitProgressView(
      habitId: 'run',
      name: 'Easy 5 km run',
      targetCount: 3,
      days: [],
      successfulWeeks: null,
    );

    Future<void> pumpPage(
      WidgetTester tester, {
      AgentLifecycle lifecycle = AgentLifecycle.active,
    }) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const GoalAgentDetailPage(agentId: 'goal-1'),
          overrides: [
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(
                HabitsState.initial(now: DateTime(2026, 8, 11)),
              ),
            ),
            agentIdentityProvider('goal-1').overrideWith(
              (ref) async => goalIdentity.copyWith(lifecycle: lifecycle),
            ),
            goalAgentHealthProvider('goal-1').overrideWith(
              (ref) async => (
                trackStatus: GoalTrackStatus.onTrack,
                attainment: null,
                reportOneLiner: 'One run in.',
                pendingProposals: 0,
                spec: null,
                direction: null,
                deficit: null,
                buffer: null,
              ),
            ),
            goalHomeRowProvider('goal-1').overrideWithValue((
              row: const GoalHomeRow(
                group: GoalHomeGroup.today,
                count: (done: 1, target: 3, window: GoalWindow.calendarWeek()),
                openHabits: [run],
              ),
              behind: false,
              resolved: true,
            )),
            selfTargetedSuggestionListProvider(
              'goal-1',
            ).overrideWith((ref) async => const UnifiedSuggestionList.empty()),
            agentMessagesByThreadProvider(
              'goal-1',
            ).overrideWith((ref) async => {}),
            agentReportProvider('goal-1').overrideWith((ref) async => null),
            goalHabitCompletionServiceProvider.overrideWithValue(
              MockGoalHabitCompletionService(),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('an active goal opens with its count and what today asks for, '
        "above the agent's read", (tester) async {
      await pumpPage(tester);

      final card = find.byKey(const ValueKey('goal-today-card'));
      expect(
        find.descendant(of: card, matching: find.text('1 of 3 this week')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('Today: Easy 5 km run')),
        findsOneWidget,
      );
      expect(
        tester.getRect(card).bottom,
        lessThanOrEqualTo(
          tester
              .getRect(find.byKey(const ValueKey('goal-agent-read-card')))
              .top,
        ),
      );
    });

    testWidgets('a goal that is put away offers nothing to record', (
      tester,
    ) async {
      await pumpPage(tester, lifecycle: AgentLifecycle.dormant);

      expect(find.byKey(const ValueKey('goal-today-card')), findsNothing);
      expect(find.byKey(const ValueKey('goal-today-done')), findsNothing);
    });
  });

  group('the page of a goal agreed today', () {
    final today = DateTime.utc(2026, 8, 11);
    final now = DateTime(2026, 8, 11, 12);

    Future<void> pumpPage(
      WidgetTester tester, {
      required DateTime agreed,
      HabitDefinition? promise,
    }) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const criteria = GoalCriterion.habit(
        criterionId: 'walk',
        habitId: 'walk',
        window: GoalWindow.rollingDays(count: 7),
        targetCount: 3,
      );
      await withClock(Clock.fixed(now), () async {
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            const GoalAgentDetailPage(agentId: 'goal-1'),
            overrides: [
              habitsControllerProvider.overrideWith(
                () => FakeHabitsController(HabitsState.initial(now: now)),
              ),
              agentIdentityProvider(
                'goal-1',
              ).overrideWith((ref) async => goalIdentity),
              goalAgentHealthProvider('goal-1').overrideWith(
                (ref) async => (
                  trackStatus: null,
                  attainment: null,
                  reportOneLiner: null,
                  pendingProposals: 0,
                  spec: AgentDomainEntity.goalSpecVersion(
                    id: 'goal-1:spec-v1',
                    agentId: 'goal-1',
                    version: 1,
                    status: GoalSpecVersionStatus.active,
                    authoredBy: 'user',
                    title: 'Move more',
                    statement: 'Walk.',
                    criteria: criteria,
                    createdAt: agreed,
                    vectorClock: null,
                  ) as GoalSpecVersionEntity,
                  direction: null,
                  deficit: null,
                  buffer: null,
                ),
              ),
              goalAgentProgressViewForSpanProvider.overrideWith(
                (ref, asked) async => GoalProgressView(
                  today: today,
                  habits: [
                    GoalHabitProgressView(
                      habitId: 'walk',
                      criterionId: 'walk',
                      name: 'Walk',
                      targetCount: 3,
                      successfulWeeks: 0,
                      days: [
                        for (var ago = 6; ago >= 0; ago--)
                          GoalProgressDay(
                            day: today.subtract(Duration(days: ago)),
                            value: 0,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              goalHomeRowProvider('goal-1').overrideWithValue((
                row: GoalHomeRow.none,
                behind: false,
                resolved: true,
              )),
              selfTargetedSuggestionListProvider('goal-1').overrideWith(
                (ref) async => const UnifiedSuggestionList.empty(),
              ),
              agentMessagesByThreadProvider(
                'goal-1',
              ).overrideWith((ref) async => {}),
              agentReportProvider('goal-1').overrideWith((ref) async => null),
              goalCharterEntriesProvider(
                'goal-1',
              ).overrideWith((ref) async => []),
              goalTasksProvider('goal-1').overrideWith((ref) async => []),
              goalPromiseProvider(
                'goal-1',
              ).overrideWith((ref) => Stream.value(promise)),
              if (promise != null)
                goalPromiseKeptProvider(
                  promise.id,
                ).overrideWith((ref) async => (thisWeek: 0, today: false)),
            ],
          ),
        );
        await tester.pumpAndSettle();
      });
    }

    final cards = [
      'goal-agent-read-card',
      'goal-next-step-card',
      'goal-promise-card',
      'goal-charter-card',
    ];

    testWidgets('shows its habits with how often, and no card that has '
        'nothing to say', (tester) async {
      await pumpPage(tester, agreed: now);

      expect(find.text('Walk'), findsOneWidget);
      expect(find.text('3 times a week'), findsOneWidget);
      expect(find.byType(GoalThisWeekCard), findsNothing);
      expect(find.byType(HabitsChartCard), findsNothing);
      for (final card in cards) {
        expect(find.byKey(ValueKey(card)), findsNothing, reason: card);
      }
    });

    testWidgets('after its first week an unmarked goal shows its days and '
        'its rate again', (tester) async {
      await pumpPage(tester, agreed: now.subtract(const Duration(days: 8)));

      expect(find.byType(GoalThisWeekCard), findsOneWidget);
      expect(find.byType(HabitsChartCard), findsOneWidget);
    });

    testWidgets('everything the cards no longer offer is in the one + menu, '
        'and each row opens its own flow', (tester) async {
      await pumpPage(tester, agreed: now);
      Future<void> choose(String choice) async {
        await tester.tap(find.byKey(GoalActionBar.addKey));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey('goal-create-$choice')));
        await tester.pumpAndSettle();
      }

      await choose('promise');
      expect(find.byType(GoalPromiseForm), findsOneWidget);
      Navigator.of(tester.element(find.byType(GoalPromiseForm))).pop();
      await tester.pumpAndSettle();

      await choose('writeAbout');
      expect(find.byType(GoalCharterForm), findsOneWidget);
      Navigator.of(tester.element(find.byType(GoalCharterForm))).pop();
      await tester.pumpAndSettle();

      await choose('earlierDay');
      expect(find.byType(GoalEarlierDaysSheet), findsOneWidget);
      Navigator.of(tester.element(find.byType(GoalEarlierDaysSheet))).pop();
      await tester.pumpAndSettle();

      // Without a journal there is no goal row to add to, and each says so.
      for (final photos in ['photos', 'pastePhoto']) {
        await choose(photos);
        expect(find.byType(DesignSystemToast), findsOneWidget);
        await tester.pumpAndSettle(const Duration(seconds: 10));
        expect(find.byType(DesignSystemToast), findsNothing);
      }
      await choose('nextStep');
      expect(find.text('Could not add the next step.'), findsOneWidget);
    });

    testWidgets('a goal with a promise is not offered a second one', (
      tester,
    ) async {
      await pumpPage(
        tester,
        agreed: now,
        promise: habitFlossing.copyWith(id: 'promise-1', goalAgentId: 'goal-1'),
      );
      await tester.tap(find.byKey(GoalActionBar.addKey));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('goal-create-nextStep')), findsOne);
      expect(find.byKey(const ValueKey('goal-create-promise')), findsNothing);
    });
  });

  testWidgets('a journaling goal has its check-in in one card: no progress '
      'card and no reflect row beside it, + records another for the day it '
      'shows, and the bar steps aside for the take', (tester) async {
    await setUpTestGetIt();
    addTearDown(tearDownTestGetIt);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The goal's journal row could not be written yet.
    String? goalEntry;
    final store = GoalRecordingStore([
      goalRecording('said', DateTime(2026, 8, 16, 9), words: 'A calm day.'),
    ]);
    final nav = MockNavService();
    when(() => nav.activeRoute).thenReturn('/goals/$kJournalAgentId');
    when(
      () => nav.activeRouteChanges,
    ).thenReturn(ValueNotifier('/goals/$kJournalAgentId'));
    await withClock(Clock.fixed(kJournalNow), () async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const GoalAgentDetailPage(agentId: kJournalAgentId),
          overrides: [
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(HabitsState.initial(now: kJournalNow)),
            ),
            habitsNowProvider.overrideWithValue(() => kJournalNow),
            navServiceProvider.overrideWithValue(nav),
            journalRepositoryProvider.overrideWithValue(store),
            goalHabitCompletionServiceProvider.overrideWithValue(
              GoalHabitDays({16}),
            ),
            audioRecorderControllerProvider.overrideWith(() => recorder),
            agentIdentityProvider(
              kJournalAgentId,
            ).overrideWith((ref) async => journalIdentity()),
            goalHealthWith(journalSpec()),
            goalAgentProgressViewForSpanProvider.overrideWith(
              (ref, request) async => journalProgress({16}),
            ),
            goalCheckInEntriesProvider(
              kJournalAgentId,
            ).overrideWithValue(store.entries.value),
            goalEntryIdProvider(
              kJournalAgentId,
            ).overrideWithValue(kJournalGoalId),
            goalCaptureTargetProvider(
              kJournalAgentId,
            ).overrideWith((ref) async => goalEntry),
            goalCategoryIdProvider(
              kJournalAgentId,
            ).overrideWith((ref) async => null),
            goalTasksProvider(
              kJournalAgentId,
            ).overrideWith((ref) async => const []),
            activeGoalNudgesProvider.overrideWith((ref) async => []),
            selfTargetedSuggestionListProvider(kJournalAgentId).overrideWith(
              (ref) async => const UnifiedSuggestionList.empty(),
            ),
            agentMessagesByThreadProvider(
              kJournalAgentId,
            ).overrideWith((ref) async => {}),
            agentReportProvider(
              kJournalAgentId,
            ).overrideWith((ref) async => null),
          ],
        ),
      );
      await pumpFrames(tester);

      expect(find.byType(GoalCheckInPanelCard), findsOneWidget);
      expect(find.byType(GoalProgressCard), findsNothing);
      expect(find.byKey(GoalActionBar.micKey), findsNothing);

      await tester.tap(find.byKey(GoalActionBar.addKey));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('goal-create-reflectToday')),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey('goal-create-recordAnother')));
      await pumpFrames(tester);
      await pumpFrames(tester);
      expect(recorder.recordDays, isEmpty);
      expect(find.byType(GoalActionBar), findsOneWidget);
      expect(find.byType(DesignSystemToast), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      goalEntry = kJournalGoalId;
      ProviderScope.containerOf(
        tester.element(find.byType(GoalCheckInPanelCard)),
      ).invalidate(goalCaptureTargetProvider(kJournalAgentId));
      await tester.tap(find.byKey(GoalActionBar.addKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('goal-create-recordAnother')));
      await pumpFrames(tester);
      await pumpFrames(tester);

      expect(recorder.recordDays, [DateTime(2026, 8, 16)]);
      expect(find.byType(GoalActionBar), findsNothing);
    });
  });
}
