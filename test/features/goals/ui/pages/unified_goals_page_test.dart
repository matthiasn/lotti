import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/habit_completion_record.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_floating_action_button.dart';
import 'package:lotti/features/design_system/components/cards/ds_rows_card.dart';
import 'package:lotti/features/design_system/components/headers/ds_page_header_band.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/evaluation/goal_signal_window.dart';
import 'package:lotti/features/goals/service/goal_health_refresh_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_assessment_state.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/pages/unified_goals_page.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_row.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:lotti/features/habits/state/heatmap/habit_heatmap_controller.dart';
import 'package:lotti/features/habits/state/heatmap/habit_heatmap_data.dart';
import 'package:lotti/features/habits/ui/widgets/habit_action_row.dart';
import 'package:lotti/features/habits/ui/widgets/habits_chart_card.dart';
import 'package:lotti/features/habits/ui/widgets/habits_summary_card.dart';
import 'package:lotti/features/habits/ui/widgets/heatmap/habit_heatmap_card.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/device_region.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:lotti/widgets/nav_bar/design_system_bottom_navigation_bar.dart';
import 'package:lotti/widgets/nav_bar/mobile_navigation_launcher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/entity_factories.dart';
import '../../../habits/habit_completion_record_fixtures.dart';
import '../../../habits/test_utils.dart';
import '../../../lockdown/lockdown_test_utils.dart';

/// Deterministic "now" for the page's success-only today derivation.
final _now = DateTime(2026, 8, 15, 14);

/// Serves a fixed [HabitHeatmapData] so the page's heatmap card renders
/// without the database-backed controller. Counts the preserve-state
/// refreshes so the midnight test can assert the projection was asked to
/// recompute WITHOUT being invalidated (no empty-grid flash).
int _heatmapRefreshes = 0;
int _heatmapBuilds = 0;

class _FakeHeatmapController extends HabitHeatmapController {
  new([this.streaks = const {}]);

  final Map<String, int> streaks;

  @override
  HabitHeatmapData build() {
    _heatmapBuilds++;
    return HabitHeatmapData(
      days: const [],
      hasHabits: streaks.isNotEmpty,
      isLoading: false,
      streaksByHabit: streaks,
    );
  }

  @override
  Future<void> refreshNow() async {
    _heatmapRefreshes++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final mockEntitiesCacheService = MockEntitiesCacheService();

  AgentIdentityEntity identity(
    String id,
    String name, {
    AgentLifecycle lifecycle = AgentLifecycle.active,
    Set<String> categoryIds = const {},
  }) => AgentDomainEntity.agent(
    id: id,
    agentId: id,
    kind: AgentKinds.goalAgent,
    displayName: name,
    lifecycle: lifecycle,
    mode: AgentInteractionMode.autonomous,
    allowedCategoryIds: categoryIds,
    currentStateId: '$id:state',
    config: const AgentConfig(),
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
    vectorClock: null,
  ) as AgentIdentityEntity;

  /// A goal spec claiming [habitFlossing] — [habitFlossingDueLater] stays
  /// unclaimed, so it must land in the "not in a goal" group.
  GoalSpecVersionEntity spec(String agentId, {GoalCriterion? criteria}) =>
      AgentDomainEntity.goalSpecVersion(
        id: '$agentId:spec-v1',
        agentId: agentId,
        version: 1,
        status: GoalSpecVersionStatus.active,
        authoredBy: 'user',
        title: 'Fitness',
        statement: 'Stay in motion.',
        criteria:
            criteria ??
            GoalCriterion.habit(
              criterionId: 'c1',
              habitId: habitFlossing.id,
              window: const GoalWindow.rollingDays(count: 7),
              targetCount: 4,
            ),
        createdAt: DateTime(2026),
        vectorClock: null,
      ) as GoalSpecVersionEntity;

  GoalAgentHealth health(String agentId, {GoalCriterion? criteria}) => (
    trackStatus: GoalTrackStatus.onTrack,
    attainment: null,
    reportOneLiner: null,
    pendingProposals: 0,
    spec: spec(agentId, criteria: criteria),
    direction: null,
    deficit: null,
    buffer: null,
  );

  GoalProgressView progress() => GoalProgressView(
    today: DateTime.utc(2026, 8, 15),
    habits: [
      GoalHabitProgressView(
        habitId: habitFlossing.id,
        criterionId: 'c1',
        name: habitFlossing.name,
        targetCount: 4,
        days: const [],
        successfulWeeks: 1,
        evaluatedSuccesses: 4,
      ),
    ],
  );

  setUp(() {
    _heatmapBuilds = 0;
    _heatmapRefreshes = 0;
    when(
      () => mockEntitiesCacheService.getHabitById(habitFlossing.id),
    ).thenAnswer((_) => habitFlossing);
    when(
      () => mockEntitiesCacheService.getHabitById(habitFlossingDueLater.id),
    ).thenAnswer((_) => habitFlossingDueLater);
    getIt
      ..registerSingleton<EntitiesCacheService>(mockEntitiesCacheService)
      ..registerSingleton<UserActivityService>(UserActivityService());
  });

  tearDown(getIt.reset);

  Future<FakeHabitsController> pump(
    WidgetTester tester,
    HabitsState state, {
    bool agentsNeverResolve = false,
    bool agentsFail = false,
    bool healthFails = false,
    GoalProgressView? Function()? progressOverride,
    DateTime Function()? now,
    Map<String, int> streaks = const {},
    Size viewport = const Size(800, 2600),
    TextScaler textScaler = TextScaler.noScaling,
    Locale? locale,
    GoalCriterion? goalCriteria,
    List<AgentIdentityEntity>? activeAgents,
    List<AgentIdentityEntity> archivedAgents = const [],
    List<Override> extraOverrides = const [],
  }) async {
    // A tall surface puts the whole page on screen at once; the page builds
    // all of it either way (see the phone-viewport scrolling group).
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = FakeHabitsController(state);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const UnifiedGoalsPage(),
        // Mirror the real view size into MediaQuery: the page computes its
        // centered-column padding from MediaQuery.sizeOf.
        mediaQueryData: MediaQueryData(size: viewport, textScaler: textScaler),
        locale: locale,
        overrides: [
          habitsControllerProvider.overrideWith(() => controller),
          habitsNowProvider.overrideWithValue(now ?? () => _now),
          habitHeatmapControllerProvider.overrideWith(
            () => _FakeHeatmapController(streaks),
          ),
          firstDayOfWeekIndexProvider.overrideWith((ref) => 1),
          if (agentsNeverResolve)
            activeGoalAgentsProvider.overrideWith(
              (ref) => Completer<List<AgentIdentityEntity>>().future,
            )
          else if (agentsFail)
            activeGoalAgentsProvider.overrideWith(
              (ref) async => throw StateError('agent db unavailable'),
            )
          else
            activeGoalAgentsProvider.overrideWith(
              (ref) async => activeAgents ?? [identity('goal-1', 'Fitness')],
            ),
          dormantGoalAgentsProvider.overrideWith(
            (ref) async => archivedAgents,
          ),
          if (healthFails)
            goalAgentHealthProvider('goal-1').overrideWith(
              (ref) async => throw StateError('health unavailable'),
            )
          else
            goalAgentHealthProvider('goal-1').overrideWith(
              (ref) async => health('goal-1', criteria: goalCriteria),
            ),
          goalAgentProgressViewProvider('goal-1').overrideWith(
            (ref) async =>
                progressOverride != null ? progressOverride() : progress(),
          ),
          goalAssessmentHistoryProvider(
            'goal-1',
          ).overrideWith((ref) async => []),
          ...extraOverrides,
        ],
      ),
    );
    if (agentsNeverResolve) {
      await tester.pump(const Duration(milliseconds: 100));
    } else {
      await tester.pumpAndSettle();
    }
    return controller;
  }

  HabitsState baseState({
    HabitDisplayFilter filter = HabitDisplayFilter.all,
    Set<String> successfulToday = const {},
    Set<String> successOnlyToday = const {},
  }) => HabitsState.initial().copyWith(
    habitDefinitions: [habitFlossing, habitFlossingDueLater],
    // The page must read the category-UNFILTERED buckets; the filtered ones
    // are left empty here so any accidental read renders nothing and fails
    // the assertions below.
    openNowAll: [habitFlossing, habitFlossingDueLater],
    displayFilter: filter,
    successfulToday: successfulToday,
    successfulByDay: {
      if (successOnlyToday.isNotEmpty) '2026-08-15': successOnlyToday,
    },
  );

  testWidgets('zero goals renders a first-run invitation and create action', (
    tester,
  ) async {
    final navigated = <String>[];
    beamToNamedOverride = navigated.add;
    addTearDown(() => beamToNamedOverride = null);
    await pump(tester, baseState(), activeAgents: const []);

    expect(
      find.textContaining('Create a goal to bring habits'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('unified-goals-empty-cta')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('unified-goals-empty-cta')));
    expect(navigated, [goalCreatePath]);
  });

  testWidgets('dormant goals remain reachable through the archive doorway', (
    tester,
  ) async {
    final archived = identity(
      'goal-old',
      'Old goal',
      lifecycle: AgentLifecycle.dormant,
    );
    final olderArchived = identity(
      'goal-older',
      'Older goal',
      lifecycle: AgentLifecycle.dormant,
    );
    await pump(
      tester,
      baseState(),
      activeAgents: const [],
      archivedAgents: [archived, olderArchived],
      extraOverrides: [
        goalAgentHealthProvider(
          'goal-old',
        ).overrideWith((ref) async => health('goal-old')),
        goalAgentProgressViewProvider(
          'goal-old',
        ).overrideWith((ref) async => progress()),
        goalAssessmentHistoryProvider(
          'goal-old',
        ).overrideWith((ref) async => []),
        goalAgentHealthProvider(
          'goal-older',
        ).overrideWith((ref) async => health('goal-older')),
        goalAgentProgressViewProvider(
          'goal-older',
        ).overrideWith((ref) async => progress()),
        goalAssessmentHistoryProvider(
          'goal-older',
        ).overrideWith((ref) async => []),
      ],
    );

    expect(find.text('Archived goals · 2'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('unified-goals-empty-cta')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('unified-archived-goal-card-goal-old')),
      findsNothing,
    );

    await tester.ensureVisible(find.text('Archived goals · 2'));
    await tester.tap(find.text('Archived goals · 2'));
    await tester.pumpAndSettle();

    final firstCard = find.byKey(
      const Key('unified-archived-goal-card-goal-old'),
    );
    final secondCard = find.byKey(
      const Key('unified-archived-goal-card-goal-older'),
    );
    expect(firstCard, findsOneWidget);
    expect(secondCard, findsOneWidget);
    // One rows card for the archive: the two rows meet at its divider.
    final archiveCard = find.ancestor(
      of: firstCard,
      matching: find.byType(DsRowsCard),
    );
    expect(archiveCard, findsOneWidget);
    expect(
      find.descendant(of: archiveCard, matching: secondCard),
      findsOneWidget,
    );
    expect(
      tester.getRect(secondCard).top - tester.getRect(firstCard).bottom,
      lessThanOrEqualTo(1),
    );
  });

  testWidgets('renders the summary card, the goal card, the orphan group '
      'and the aggregate dashboard cards', (tester) async {
    await pump(tester, baseState());

    // Page header + reused Done-today summary card.
    expect(find.text('Goals'), findsOneWidget);
    expect(find.byType(HabitsSummaryCard), findsOneWidget);

    // The goal card is its header: a claimed habit's own record is read on
    // the detail page, not restated as a row under the pill that already
    // summarises it.
    expect(find.byType(UnifiedGoalRow), findsOneWidget);
    expect(find.text('Fitness'), findsOneWidget);
    expect(find.text(habitFlossing.name), findsNothing);

    // The unclaimed habit still lands in the "not in a goal" group with its
    // one-tap action row — that group IS the Habits-tab daily loop, and it
    // is the only place a row remains.
    expect(find.text('Not in a goal'), findsOneWidget);
    expect(find.text(habitFlossingDueLater.name), findsOneWidget);
    expect(find.byType(HabitActionRow), findsOneWidget);

    // Aggregate dashboard band at the foot, reused as-is.
    expect(find.byType(HabitHeatmapCard), findsOneWidget);
    expect(find.byType(HabitsChartCard), findsOneWidget);
  });

  testWidgets('the done filter hides open rows everywhere while the goal '
      'header survives — filters act on rows, never on goals', (tester) async {
    await pump(
      tester,
      baseState(filter: HabitDisplayFilter.completed),
    );

    // No habit is completed, so no rows anywhere — but the goal card header
    // stays (pill, strip, summary keep reflecting full state).
    expect(find.byType(HabitActionRow), findsNothing);
    expect(find.text('Fitness'), findsOneWidget);
    // An empty selection must leave the other filters reachable.
    expect(find.text('Not in a goal'), findsOneWidget);
    expect(find.text('Recorded'), findsWidgets);
    expect(find.text('All'), findsWidgets);
  });

  testWidgets('the filter tabs drive the shared habits controller', (
    tester,
  ) async {
    final controller = await pump(tester, baseState());

    // The sizing duplicate does not participate in hit testing.
    await tester.tap(find.text('Recorded').hitTestable());
    await tester.pump();

    expect(
      controller.displayFilterCalls,
      contains(HabitDisplayFilter.completed),
    );
  });

  testWidgets('the FAB opens the goal creation wizard', (tester) async {
    final navigated = <String>[];
    beamToNamedOverride = navigated.add;
    addTearDown(() => beamToNamedOverride = null);

    // Desktop-wide: on a phone the launcher docks the create action and the
    // page floats no button of its own.
    await pump(tester, baseState(), viewport: const Size(1280, 2600));

    await tester.tap(find.byType(DesignSystemFloatingActionButton));
    await tester.pump();
    expect(navigated, ['/goals/create']);
  });

  group('the mobile navigation launcher owns the create action', () {
    testWidgets('the goals list drops its floating button so the launcher '
        'can dock the same action on its own row', (tester) async {
      // The default viewport is 800 wide — below `kDesktopBreakpoint`, so the
      // page is in its mobile layout where the launcher exists.
      await pump(tester, baseState());

      expect(find.byType(DesignSystemFloatingActionButton), findsNothing);
      expect(find.byType(DesignSystemBottomNavigationFabPadding), findsNothing);
    });

    testWidgets('a desktop window keeps the floating button — the sidebar '
        'replaces the launcher there', (tester) async {
      await pump(tester, baseState(), viewport: const Size(1280, 2600));

      expect(find.byType(DesignSystemFloatingActionButton), findsOneWidget);
      expect(
        find.byType(DesignSystemBottomNavigationFabPadding),
        findsOneWidget,
      );
    });

    // Read off the page's own scroll padding: the first SliverPadding is the
    // one wrapping the goals column.
    double listBottomPadding(WidgetTester tester) => tester
        .widgetList<SliverPadding>(find.byType(SliverPadding))
        .first
        .padding
        .resolve(TextDirection.ltr)
        .bottom;

    testWidgets(
      "a desktop list reserves the floating button's own footprint while it "
      'floats one',
      (tester) async {
        await pump(tester, baseState(), viewport: const Size(1280, 2600));

        final context = tester.element(find.byType(UnifiedGoalsPage));
        final tokens = context.designTokens;
        // Desktop reserves nothing for a bottom bar; what is left of the
        // allowance is the button's footprint alone.
        expect(DesignSystemBottomNavigationBar.occupiedHeight(context), 0);
        expect(
          listBottomPadding(tester),
          tokens.spacing.step6 + tokens.spacing.step12,
        );
      },
    );

    testWidgets(
      "a phone list reserves the launcher's height but not a button's "
      'footprint, so the docked chip leaves no empty gutter above it',
      (tester) async {
        await pump(tester, baseState());

        final context = tester.element(find.byType(UnifiedGoalsPage));
        final tokens = context.designTokens;
        final occupied = DesignSystemBottomNavigationBar.occupiedHeight(
          context,
        );
        expect(occupied, greaterThan(0));
        // The bar's own height stays reserved; only the button's footprint
        // goes, because there is no button.
        expect(listBottomPadding(tester), tokens.spacing.step6 + occupied);
      },
    );

    testWidgets('unifiedGoalsDockAction is a glyph action opening the same '
        'wizard as the floating button', (tester) async {
      final navigated = <String>[];
      beamToNamedOverride = navigated.add;
      addTearDown(() => beamToNamedOverride = null);

      MobileNavDockAction? action;
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Consumer(
            builder: (context, ref, _) {
              action = unifiedGoalsDockAction(context, ref);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pump();

      // Glyph, not worded: the page is titled Goals and lists goals.
      expect(action!.worded, isFalse);
      expect(action!.icon, LottiIcons.add);
      expect(
        action!.label,
        tester.element(find.byType(Consumer)).messages.agentsCreateGoal,
      );

      action!.onPressed();
      expect(navigated, ['/goals/create']);
    });
  });

  testWidgets('the later filter arm selects the pending-later bucket', (
    tester,
  ) async {
    // Flossing-due-later is pending later; the goal-claimed habit is due
    // now. Under the later filter the goal card collapses to its header and
    // the orphan group shows only the pending habit.
    final state = baseState(filter: HabitDisplayFilter.pendingLater).copyWith(
      openNowAll: [habitFlossing],
      pendingLaterAll: [habitFlossingDueLater],
    );
    await pump(tester, state);

    expect(find.text(habitFlossing.name), findsNothing);
    expect(find.text(habitFlossingDueLater.name), findsOneWidget);
    expect(find.text('Fitness'), findsOneWidget);
  });

  testWidgets('while the agent list is still loading, cached habits are NOT '
      'presented as ungrouped', (tester) async {
    await pump(tester, baseState(), agentsNeverResolve: true);
    final links = tester.widgetList<DesignSystemButton>(
      find.descendant(
        of: find.byType(DsPageHeaderBand),
        matching: find.byType(DesignSystemButton),
      ),
    );
    expect(
      links.where((link) => link.onPressed == null).map((link) => link.label),
      ['Goals'],
    );

    // No goal cards yet — and crucially no orphan group either: the habits
    // would jump into their goal cards the moment the agents resolve.
    expect(find.byType(UnifiedGoalRow), findsNothing);
    expect(find.text('Not in a goal'), findsNothing);
    expect(find.byType(HabitActionRow), findsNothing);
  });

  Finder jump(String label) => find.descendant(
    of: find.byType(DsPageHeaderBand),
    matching: find.text(label),
  );

  testWidgets(
    'jumps move focus and scroll to the mounted sections without a briefing',
    (tester) async {
      await pump(tester, baseState(), viewport: const Size(402, 550));
      final summary = find.byType(HabitsSummaryCard);
      final rows = find.byType(DsRowsCard).first;
      final history = find.byType(HabitHeatmapCard);
      final list = find.byType(CustomScrollView);
      final rowElement = tester.element(find.byType(UnifiedGoalRow));
      final start = tester.getTopLeft(summary);
      final header = tester.getRect(find.byType(DsPageHeaderBand));
      expect(
        tester.getTopLeft(history).dy,
        greaterThan(tester.getRect(list).bottom),
      );
      expect(
        find.descendant(
          of: find.byType(DsPageHeaderBand),
          matching: find.bySemanticsLabel('Habit history'),
        ),
        findsOneWidget,
      );
      for (final (label, target) in [
        ('History', history),
        ('Goals', rows),
        ('Today', summary),
      ]) {
        await tester.tap(jump(label));
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byType(DsPageHeaderBand)), header);
        expect(tester.getRect(list).contains(tester.getCenter(target)), isTrue);
        expect(Focus.of(tester.element(target)).hasPrimaryFocus, isTrue);
        expect(tester.element(find.byType(UnifiedGoalRow)), same(rowElement));
      }
      expect(tester.getTopLeft(summary), start);
      expect(_heatmapBuilds, 1);
    },
  );

  testWidgets(
    'German jumps stay reachable with enlarged text on a phone',
    (tester) async {
      await pump(
        tester,
        baseState(),
        viewport: const Size(402, 812),
        textScaler: const TextScaler.linear(2),
        locale: const Locale('de'),
      );
      final messages = tester.element(find.byType(UnifiedGoalsPage)).messages;
      for (final label in [
        messages.goalTodayBriefingTitle,
        messages.navTabTitleGoals,
        messages.historyTitle,
      ]) {
        expect(jump(label).hitTestable(), findsOneWidget);
      }
      await tester.tap(jump(messages.historyTitle));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(HabitHeatmapCard)).dy,
        lessThan(812),
      );
    },
  );

  testWidgets('a jump to Goals finds the invitation when the list is empty', (
    tester,
  ) async {
    final navigated = <String>[];
    beamToNamedOverride = navigated.add;
    addTearDown(() => beamToNamedOverride = null);
    await pump(
      tester,
      baseState(),
      activeAgents: [],
      viewport: const Size(402, 520),
    );
    final invite = find.byKey(const ValueKey('unified-goals-empty-cta'));
    await tester.tap(jump('History'));
    await tester.pumpAndSettle();
    expect(invite.hitTestable(), findsNothing);
    await tester.tap(jump('Goals'));
    await tester.pumpAndSettle();
    expect(invite.hitTestable(), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(navigated, [goalCreatePath]);
    expect(find.byType(UnifiedGoalRow), findsNothing);
  });

  testWidgets('a window wider than the reading measure centers the column', (
    tester,
  ) async {
    await pump(
      tester,
      baseState(),
      // Wider than the 1100 measure plus its gutters, so the cap binds and
      // centering is observable.
      viewport: const Size(1600, 2600),
    );

    // The column is capped at the unified reading measure and centered:
    // the header starts well inside the left edge.
    final headerRect = tester.getRect(
      find.byKey(const ValueKey('goals-section-links')),
    );
    expect(headerRect.left, greaterThan(200));
  });

  testWidgets('on a phone the list sits on the side gutter Tasks and People '
      'use, so the cards line up from one tab to the next', (tester) async {
    await pump(tester, baseState(), viewport: const Size(430, 2600));

    final tokens = tester.element(find.byType(UnifiedGoalsPage)).designTokens;
    final padding = tester
        .widgetList<SliverPadding>(find.byType(SliverPadding))
        .first
        .padding
        .resolve(TextDirection.ltr);
    expect(
      (padding.left, padding.right),
      (
        tokens.spacing.step5,
        tokens.spacing.step5,
      ),
    );
    // The navigation starts on that gutter, and a goals card ends on it.
    expect(
      tester.getRect(find.byKey(const ValueKey('goals-section-links'))).left,
      tokens.spacing.step5,
    );
    expect(
      tester.getRect(find.byType(DsRowsCard).first).right,
      430 - tokens.spacing.step5,
    );
  });

  testWidgets('a narrow window places filters under the ungrouped heading', (
    tester,
  ) async {
    await pump(
      tester,
      baseState(),
      viewport: const Size(430, 2600),
    );

    // Nothing overflows even under the wide FlutterTest fallback font: the
    // folded tabs pan horizontally, the chart headline wraps, and the
    // summary card's streak pill drops under the fraction.
    expect(tester.takeException(), isNull);

    final titleRect = tester.getRect(find.text('Not in a goal'));
    final tabsRect = tester.getRect(find.text('Due').first);
    expect(tabsRect.top, greaterThan(titleRect.bottom - 1));
  });

  testWidgets('the header stays put while the list scrolls under its '
      'hairline', (tester) async {
    // A phone-height viewport: the page is several screens long.
    await pump(tester, baseState(), viewport: const Size(430, 600));

    final band = find.byType(DsPageHeaderBand);
    final title = jump('Goals');
    final tabs = find.text('Due').first;
    final scrollView = find.byType(CustomScrollView);
    final rows = find.byType(DsRowsCard).first;

    // Only the section links stay pinned.
    expect(find.descendant(of: band, matching: title), findsOneWidget);
    expect(find.descendant(of: band, matching: tabs), findsNothing);
    expect(find.descendant(of: scrollView, matching: title), findsNothing);
    // The list starts where the band's hairline ends.
    expect(tester.getRect(scrollView).top, tester.getRect(band).bottom);

    final titleBefore = tester.getRect(title);
    final tabsBefore = tester.getRect(tabs);
    final rowsTopBefore = tester.getRect(rows).top;

    await tester.drag(scrollView, const Offset(0, -300));
    await tester.pump();

    // The list moved; the header did not.
    expect(tester.getRect(rows).top, lessThan(rowsTopBefore - 200));
    expect(tester.getRect(title), titleBefore);
    expect(tester.getRect(tabs).top, lessThan(tabsBefore.top));
  });

  testWidgets('a FAILED first agent load says so instead of silently hiding '
      'goals and ungrouped habits', (tester) async {
    await pump(tester, baseState(), agentsFail: true);

    expect(find.text("Your goals didn't load."), findsOneWidget);
    expect(find.byKey(const ValueKey('unified-goals-retry')), findsOneWidget);
    expect(find.byType(UnifiedGoalRow), findsNothing);
    // Try again reads the goals again; the read still fails here, so the
    // failure stays rather than an empty list.
    await tester.tap(find.byKey(const ValueKey('unified-goals-retry')));
    await tester.pumpAndSettle();
    expect(find.text("Your goals didn't load."), findsOneWidget);
    // Without the goal claims, orphan classification would be guesswork —
    // the error line carries the state instead of a misgrouped list.
    expect(find.text('Not in a goal'), findsNothing);
  });

  testWidgets('one goal whose health errored does not black out the orphan '
      'section — it settles as claiming nothing', (tester) async {
    await pump(tester, baseState(), healthFails: true);

    // Both habits render as ungrouped: the failing goal's claims are
    // unknowable, and hiding every habit indefinitely would be worse. The
    // goal card still renders header-only (no false verdict).
    expect(find.text('Not in a goal'), findsOneWidget);
    expect(find.text(habitFlossing.name), findsOneWidget);
    expect(find.text(habitFlossingDueLater.name), findsOneWidget);
    expect(find.text('Fitness'), findsOneWidget);
  });

  testWidgets('a goal criterion referencing a deactivated habit renders no '
      'actionable row under the all filter', (tester) async {
    // The goal claims a habit that is no longer among the ACTIVE
    // definitions: its quick-complete would bypass the goal recording
    // path's lifecycle checks, so no row may render for it.
    await pump(
      tester,
      baseState(),
      progressOverride: () => GoalProgressView(
        today: DateTime.utc(2026, 8, 15),
        habits: [
          const GoalHabitProgressView(
            habitId: 'habit-retired',
            criterionId: 'c-retired',
            name: 'Retired habit',
            targetCount: 4,
            days: [],
            successfulWeeks: 0,
            evaluatedSuccesses: 1,
          ),
        ],
      ),
    );

    expect(find.byType(UnifiedGoalRow), findsOneWidget);
    expect(
      find.byKey(const Key('unified-goal-goal-1-c-retired-habit-retired')),
      findsNothing,
    );
  });

  testWidgets('a habit whose activeUntil has passed renders no actionable '
      'row even while its definition is still flagged active', (tester) async {
    // The boolean `active` flag alone is not the lifecycle: the goal
    // recording path also enforces the activeFrom/activeUntil window, and
    // the rows must not offer what the service would reject.
    final expired = habitFlossing.copyWith(
      activeUntil: DateTime(2026, 8, 10),
    );
    final expiredOrphan = habitFlossingDueLater.copyWith(
      id: 'habit-expired-orphan',
      name: 'Expired orphan',
      activeUntil: DateTime(2026, 8, 10),
    );
    when(
      () => mockEntitiesCacheService.getHabitById(expired.id),
    ).thenAnswer((_) => expired);
    when(
      () => mockEntitiesCacheService.getHabitById(expiredOrphan.id),
    ).thenAnswer((_) => expiredOrphan);
    final state = baseState().copyWith(
      habitDefinitions: [expired, expiredOrphan, habitFlossingDueLater],
      openNowAll: [expired, expiredOrphan, habitFlossingDueLater],
    );
    await pump(tester, state);

    expect(find.byType(UnifiedGoalRow), findsOneWidget);
    expect(
      find.byKey(Key('unified-goal-goal-1-c1-${expired.id}')),
      findsNothing,
    );
    // The same gate covers the orphan group: an out-of-window orphan gets no
    // actionable row either.
    expect(find.text(expiredOrphan.name), findsNothing);
    // The in-window habit keeps its row in the orphan group.
    expect(find.text(habitFlossingDueLater.name), findsOneWidget);
  });

  testWidgets('the aggregate heatmap opts out of the category filter', (
    tester,
  ) async {
    await pump(tester, baseState());

    final heatmapCard = tester.widget<HabitHeatmapCard>(
      find.byType(HabitHeatmapCard),
    );
    expect(heatmapCard.ignoreCategoryFilter, isTrue);
  });

  testWidgets('the Done-today card is scoped to the recordable definitions', (
    tester,
  ) async {
    final expired = habitFlossing.copyWith(
      activeUntil: DateTime(2026, 8, 10),
    );
    final state = baseState().copyWith(
      habitDefinitions: [expired, habitFlossingDueLater],
      openNowAll: [habitFlossingDueLater],
    );
    await pump(tester, state);

    final summaryCard = tester.widget<HabitsSummaryCard>(
      find.byType(HabitsSummaryCard),
    );
    // Only the in-window definition counts — the expired one is invisible
    // and unrecordable on this surface, so it must not inflate "to go" —
    // and done counts SUCCESS-ONLY, matching the rows.
    expect(summaryCard.visibleHabitIds, {habitFlossingDueLater.id});
    expect(summaryCard.doneHabitIds, isNotNull);
  });

  testWidgets('the streak badge is scoped to recordable habits — a hidden '
      "out-of-window habit's streak is not advertised", (tester) async {
    final expired = habitFlossing.copyWith(
      activeUntil: DateTime(2026, 8, 10),
    );
    final state = baseState().copyWith(
      habitDefinitions: [expired, habitFlossingDueLater],
      openNowAll: [habitFlossingDueLater],
    );
    // The EXPIRED habit carries the only long streak.
    await pump(
      tester,
      state,
      streaks: {expired.id: 9, habitFlossingDueLater.id: 4},
    );

    final summaryCard = tester.widget<HabitsSummaryCard>(
      find.byType(HabitsSummaryCard),
    );
    expect(summaryCard.streakCounts, (short: 1, long: 0));
  });

  testWidgets('skips and misses close the day without counting as successes', (
    tester,
  ) async {
    final state = baseState().copyWith(
      completedToday: {habitFlossing.id, habitFlossingDueLater.id},
      openNowAll: [],
      completedAll: [habitFlossing, habitFlossingDueLater],
      skippedByDay: {
        '2026-08-15': {habitFlossing.id},
      },
      failedByDay: {
        '2026-08-15': {habitFlossingDueLater.id},
      },
    );
    await pump(tester, state);
    expect(
      tester
          .widget<HabitsSummaryCard>(find.byType(HabitsSummaryCard))
          .doneHabitIds,
      isEmpty,
    );
    expect(find.text('0 to go · Skipped 1 · Missed 1'), findsOneWidget);
    expect(find.text('All done today'), findsNothing);
    expect(
      find.bySemanticsLabel('0 / 2. 0 to go · Skipped 1 · Missed 1'),
      findsOneWidget,
    );
  });

  testWidgets('no filter when every visible habit belongs to a goal', (
    tester,
  ) async {
    await pump(
      tester,
      baseState().copyWith(
        habitDefinitions: [habitFlossing],
        openNowAll: [habitFlossing],
      ),
    );
    expect(find.text('Not in a goal'), findsNothing);
    expect(find.text('Due'), findsNothing);
    expect(find.text('Fitness'), findsOneWidget);
  });

  testWidgets(
    'a synced skip retires old advice and clearing it reopens the habit',
    (tester) async {
      await withClock(Clock.fixed(_now), () async {
        const id = 'goal-1';
        final controller = await pump(
          tester,
          baseState(),
          progressOverride: () => buildGoalProgressView(
            criteria: spec(id).criteria,
            signals: const GoalSignalWindow(),
            reference: _now,
            habitNames: {habitFlossing.id: habitFlossing.name},
          ),
          extraOverrides: [
            agentReportProvider(id).overrideWith(
              (_) async => makeTestReport(
                agentId: id,
                oneLiner: 'Nothing logged yet.',
                provenance: const {
                  'periodKey': '2026-08-15',
                  'specVersionId': 'goal-1:spec-v1',
                },
              ).copyWith(createdAt: _now.subtract(const Duration(hours: 1))),
            ),
            agentStateProvider(id)
                .overrideWith((_) async => makeTestState(agentId: id)),
            goalOpenQuestionProvider(id).overrideWithValue(null),
          ],
        );
        final card = find.byKey(const ValueKey('goal-today-briefing-goal-1'));
        final element = tester.element(card);
        expect(find.text('Nothing logged yet.'), findsOneWidget);
        controller.emit(
          controller.state.copyWith(
            habitCompletions: [
              HabitCompletionRecord(
                habitId: habitFlossing.id,
                // The sheet opened before the report and saved after it.
                dateFrom: _now.subtract(const Duration(hours: 2)),
                writtenAt: _now.toUtc(),
                completionType: HabitCompletionType.skip,
              ),
            ],
            skippedByDay: {
              '2026-08-15': {habitFlossing.id},
            },
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.element(card), same(element));
        expect(find.text('Nothing logged yet.'), findsNothing);
        expect(find.text('Recorded today'), findsOneWidget);
        expect(find.text('Mark done'), findsNothing);

        // A clear wins the day with a null outcome. The legacy habits
        // projection retains its row in allByDay.
        controller.emit(
          controller.state.copyWith(
            habitCompletions: [
              HabitCompletionRecord(habitId: habitFlossing.id, dateFrom: _now),
            ],
            skippedByDay: {},
            allByDay: {
              '2026-08-15': {habitFlossing.id},
            },
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.element(card), same(element));
        expect(find.text('Recorded today'), findsNothing);
        expect(find.text('Mark done'), findsOneWidget);
        expect(find.text('Nothing logged yet.'), findsOneWidget);
      });
    },
  );

  testWidgets('a completion refetch invalidates the mounted goal progress '
      'projections, so window readings recompute in the same beat', (
    tester,
  ) async {
    var progressReads = 0;
    final controller = FakeHabitsController(baseState());
    tester.view.physicalSize = const Size(800, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        const UnifiedGoalsPage(),
        mediaQueryData: const MediaQueryData(size: Size(800, 2600)),
        overrides: [
          habitsControllerProvider.overrideWith(() => controller),
          habitsNowProvider.overrideWithValue(() => _now),
          habitHeatmapControllerProvider.overrideWith(
            _FakeHeatmapController.new,
          ),
          firstDayOfWeekIndexProvider.overrideWith((ref) => 1),
          activeGoalAgentsProvider.overrideWith(
            (ref) async => [identity('goal-1', 'Fitness')],
          ),
          dormantGoalAgentsProvider.overrideWith((ref) async => []),
          goalAgentHealthProvider(
            'goal-1',
          ).overrideWith((ref) async => health('goal-1')),
          goalAgentProgressViewProvider('goal-1').overrideWith((ref) async {
            progressReads++;
            return progress();
          }),
          goalAssessmentHistoryProvider(
            'goal-1',
          ).overrideWith((ref) async => []),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(progressReads, 1);

    // The controller refetched completions (a quick-complete, a sync): the
    // mounted projection must recompute instead of serving its cached
    // pre-completion read. A REAL record, because the notifier only emits
    // when freezed equality changes.
    controller.emit(
      controller.state.copyWith(
        habitCompletions: habitCompletionRecordsFrom([
          testHabitCompletionEntry,
        ]),
      ),
    );
    await tester.pumpAndSettle();
    expect(progressReads, 2);
  });

  testWidgets('the done filter shows a goal habit only for a REAL success, '
      'not a skip', (tester) async {
    final state =
        baseState(
          successfulToday: {habitFlossing.id},
        ).copyWith(
          displayFilter: HabitDisplayFilter.completed,
          completedAll: [habitFlossing],
        );
    await pump(tester, state);

    // Skipped ≠ done here: the goal card collapses to its header.
    expect(
      find.byKey(Key('unified-goal-goal-1-c1-${habitFlossing.id}')),
      findsNothing,
    );
    expect(find.text('Fitness'), findsOneWidget);
  });

  testWidgets('crossing midnight retires rows whose active window ended, '
      'without any new data event', (tester) async {
    var currentNow = DateTime(2026, 8, 15, 23);
    // The ORPHAN habit is the one retiring: goal cards no longer render
    // habit rows, so the "not in a goal" group is where a row's retirement
    // is observable. The behaviour under test — the midnight rebuild, the
    // controller rebucket and the preserved heatmap — is unchanged.
    final endsTonight = habitFlossingDueLater.copyWith(
      activeUntil: DateTime(2026, 8, 16),
    );
    when(
      () => mockEntitiesCacheService.getHabitById(endsTonight.id),
    ).thenAnswer((_) => endsTonight);
    final state = baseState().copyWith(
      habitDefinitions: [habitFlossing, endsTonight],
      openNowAll: [habitFlossing, endsTonight],
    );
    final controller = await pump(tester, state, now: () => currentNow);

    expect(
      find.byKey(Key('unified-orphan-${endsTonight.id}')),
      findsOneWidget,
    );

    // Midnight passes while the page stays mounted: the timer rebuild must
    // retire the row the recording path would now reject.
    currentNow = DateTime(2026, 8, 16, 0, 0, 30);
    await tester.pump(const Duration(hours: 1, minutes: 2));

    expect(
      find.byKey(Key('unified-orphan-${endsTonight.id}')),
      findsNothing,
    );
    expect(find.text('Fitness'), findsOneWidget);

    // And the CONTROLLER was asked to rebucket: `showFrom` bucketing and the
    // per-day maps are time-derived, so a bare rebuild would keep serving
    // yesterday's split. The heatmap projection has no clock of its own, so
    // it is asked to refresh too — PRESERVING its state: a provider
    // invalidation would flash the populated grid to the empty placeholder
    // (no-flash rule), so the controller must not have been rebuilt.
    expect(controller.refreshNowCalls, 1);
    expect(_heatmapRefreshes, 1);
    expect(_heatmapBuilds, 1);
  });

  testWidgets('entering Goals re-imports the health signals its goals watch', (
    tester,
  ) async {
    final healthImport = MockHealthImport();
    when(
      () => healthImport.fetchHealthDataDelta(any()),
    ).thenAnswer((_) async {});

    await pump(
      tester,
      HabitsState.initial(now: _now),
      goalCriteria: const GoalCriterion.metric(
        criterionId: 'steps',
        dataType: 'cumulative_step_count',
        window: GoalWindow.rollingDays(count: 7),
        aggregation: GoalAggregation.dailySumThenAverage,
        target: 10000,
      ),
      extraOverrides: [
        goalHealthRefreshServiceProvider.overrideWithValue(
          GoalHealthRefreshService(healthImport),
        ),
      ],
    );

    // Nothing on this surface would otherwise import: the goals list can
    // therefore show a step count the phone stopped agreeing with hours ago.
    verify(
      () => healthImport.fetchHealthDataDelta('cumulative_step_count'),
    ).called(1);
    // Once per visit — this page rebuilds on every controller tick.
    await tester.pump();
    await tester.pumpAndSettle();
    verifyNoMoreInteractions(healthImport);
  });

  testWidgets('lockdown hides goals and orphan habits outside the locked '
      'category, and keeps the ones inside it', (tester) async {
    final workHabit = habitFlossingDueLater.copyWith(
      id: 'habit-work-stretch',
      name: 'Work stretch',
      categoryId: 'work',
    );
    // Rows resolve their definition through the cache.
    when(
      () => mockEntitiesCacheService.getHabitById(workHabit.id),
    ).thenAnswer((_) => workHabit);
    final state = baseState().copyWith(
      habitDefinitions: [habitFlossing, habitFlossingDueLater, workHabit],
      openNowAll: [habitFlossing, habitFlossingDueLater, workHabit],
    );
    await pump(
      tester,
      state,
      activeAgents: [
        identity('g-work', 'Work goal', categoryIds: const {'work'}),
        identity('g-health', 'Health goal', categoryIds: const {'health'}),
        identity('g-none', 'Uncategorised goal'),
      ],
      extraOverrides: [
        lockdownOverride(const {'work'}),
      ],
    );

    expect(find.byType(UnifiedGoalRow), findsOneWidget);
    expect(find.text('Work goal'), findsOneWidget);
    expect(find.text('Health goal'), findsNothing);
    expect(find.text('Uncategorised goal'), findsNothing);

    // Orphan rows: the in-scope habit stays, the unassigned one is gone.
    expect(find.text('Work stretch'), findsOneWidget);
    expect(find.text(habitFlossingDueLater.name), findsNothing);
  });

  group('scrolling on a phone', () {
    const phone = Size(390, 844);
    // More goals than a phone shows at once, so the last start below the
    // fold — numbered past goal-1, whose reads the shared pump overrides.
    final goalIds = [for (var i = 2; i < 10; i++) 'goal-$i'];

    /// Loads and disposals of the providers only a goal card watches —
    /// the ones a lazily built list threw away when a card scrolled off.
    late Map<String, int> loads;
    late Map<String, int> disposals;
    void counted(Ref ref, String name) {
      loads[name] = (loads[name] ?? 0) + 1;
      ref.onDispose(() => disposals[name] = (disposals[name] ?? 0) + 1);
    }

    List<Override> fourGoals() => [
      for (final id in goalIds) ...[
        goalAgentHealthProvider(id).overrideWith((ref) async => health(id)),
        goalAgentProgressViewProvider(id).overrideWith((ref) async {
          counted(ref, 'progress');
          return progress();
        }),
        goalAssessmentHistoryProvider(id).overrideWith((ref) async {
          counted(ref, 'assessments');
          return [];
        }),
      ],
    ];

    Future<void> openOnPhone(WidgetTester tester) => pump(
      tester,
      baseState(),
      viewport: phone,
      activeAgents: [for (final id in goalIds) identity(id, 'Goal $id')],
      extraOverrides: fourGoals(),
    );

    Future<void> scrollBy(WidgetTester tester, double dy, int steps) async {
      for (var i = 0; i < steps; i++) {
        await tester.drag(find.byType(CustomScrollView), Offset(0, dy));
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    setUp(() {
      loads = {};
      disposals = {};
    });

    testWidgets('the page is built whole when it opens: the cards at the '
        'bottom do not wait to be scrolled to', (tester) async {
      await openOnPhone(tester);

      // Far below the fold on a phone, yet already built — scrolling to them
      // must not build them mid-gesture (the stall this page used to have).
      expect(
        find.byType(HabitHeatmapCard, skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.byType(HabitsChartCard, skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.byType(UnifiedGoalRow, skipOffstage: false),
        findsNWidgets(goalIds.length),
      );
      expect(loads, {
        'progress': goalIds.length,
        'assessments': goalIds.length,
      });
    });

    testWidgets('scrolling to the bottom and back unloads and reloads '
        'nothing', (tester) async {
      await openOnPhone(tester);

      await scrollBy(tester, -150, 30);
      // At the bottom, the goal cards are far above the viewport — and
      // still mounted, their reads still alive.
      expect(
        find.byType(UnifiedGoalRow, skipOffstage: false),
        findsNWidgets(goalIds.length),
      );
      await tester.pump(const Duration(seconds: 5));
      await scrollBy(tester, 150, 30);

      expect(disposals, isEmpty);
      expect(loads, {
        'progress': goalIds.length,
        'assessments': goalIds.length,
      });
    });

    testWidgets("an off-screen goal card's animations wait until it scrolls "
        'into view', (tester) async {
      await openOnPhone(tester);

      bool animating(String id) => TickerMode.valuesOf(
        tester.element(
          find.byKey(Key('unified-goal-card-$id'), skipOffstage: false),
        ),
      ).enabled;

      // The first card is on screen; the last sits below the fold.
      expect(animating(goalIds.first), isTrue);
      expect(animating(goalIds.last), isFalse);

      // To the last card rather than to the page's end: the charts under
      // the goals are taller than the list's viewport, so the very bottom
      // has scrolled every goal card away.
      await tester.ensureVisible(
        find.byKey(Key('unified-goal-card-${goalIds.last}')),
      );
      await tester.pumpAndSettle();

      expect(animating(goalIds.first), isFalse);
      expect(animating(goalIds.last), isTrue);
    });
  });
}
