import 'package:clock/clock.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_health_data_types.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/companion/ui/companion_view.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/lists/grouped_card_row_surface.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/evaluation/goal_reading_verdict.dart';
import 'package:lotti/features/goals/logic/goal_checkin_panel.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_panel_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_week.dart';
import 'package:lotti/features/goals/ui/goal_health_direction.dart';
import 'package:lotti/features/goals/ui/unified/goal_today_block.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_row.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_status.dart';
import 'package:lotti/features/habits/ui/widgets/habit_action_row.dart';
import 'package:lotti/features/nudges/ui/nudge_banner_widgets.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/widgets/day_indicators/day_mark_strip.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../helpers/goal_check_in_fixtures.dart';
import '../../helpers/goal_task_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final mockEntitiesCacheService = MockEntitiesCacheService();
  final today = DateTime.utc(2026, 8, 15);
  late MockGoalHabitCompletionService service;

  setUpAll(registerAllFallbackValues);

  AgentIdentityEntity identity(String id, String name) =>
      AgentDomainEntity.agent(
        id: id,
        agentId: id,
        kind: AgentKinds.goalAgent,
        displayName: name,
        lifecycle: AgentLifecycle.active,
        mode: AgentInteractionMode.autonomous,
        allowedCategoryIds: const {},
        currentStateId: '$id:state',
        config: const AgentConfig(),
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        vectorClock: null,
      ) as AgentIdentityEntity;

  GoalSpecVersionEntity spec(String agentId) =>
      AgentDomainEntity.goalSpecVersion(
        id: '$agentId:spec-v1',
        agentId: agentId,
        version: 1,
        status: GoalSpecVersionStatus.active,
        authoredBy: 'user',
        title: 'Fitness',
        statement: 'Stay in motion.',
        criteria: GoalCriterion.allOf(
          criterionId: 'root',
          criteria: [
            GoalCriterion.habit(
              criterionId: 'c1',
              habitId: habitFlossing.id,
              window: const GoalWindow.rollingDays(count: 7),
              targetCount: 4,
            ),
            GoalCriterion.habit(
              criterionId: 'c2',
              habitId: habitFlossingDueLater.id,
              window: const GoalWindow.rollingDays(count: 7),
              targetCount: 4,
            ),
          ],
        ),
        createdAt: DateTime(2026),
        vectorClock: null,
      ) as GoalSpecVersionEntity;

  GoalAgentHealth health({
    required String agentId,
    GoalTrackStatus? trackStatus,
    String? reportOneLiner,
    int? deficit,
    GoalHealthDirection? direction,
    bool withSpec = true,
    int pendingProposals = 0,
  }) => (
    trackStatus: trackStatus,
    attainment: null,
    reportOneLiner: reportOneLiner,
    pendingProposals: pendingProposals,
    spec: withSpec ? spec(agentId) : null,
    direction: direction,
    deficit: deficit,
    buffer: null,
  );

  GoalProgressView progress() => GoalProgressView(
    today: DateTime.utc(2026, 8, 15),
    habits: [
      GoalHabitProgressView(
        habitId: habitFlossing.id,
        name: habitFlossing.name,
        targetCount: 4,
        days: const [],
        successfulWeeks: 1,
        evaluatedSuccesses: 4,
      ),
      GoalHabitProgressView(
        habitId: habitFlossingDueLater.id,
        name: habitFlossingDueLater.name,
        targetCount: 4,
        days: const [],
        successfulWeeks: 0,
        evaluatedSuccesses: 2,
      ),
    ],
  );

  setUp(() {
    when(
      () => mockEntitiesCacheService.getHabitById(habitFlossing.id),
    ).thenAnswer((_) => habitFlossing);
    when(
      () => mockEntitiesCacheService.getHabitById(habitFlossingDueLater.id),
    ).thenAnswer((_) => habitFlossingDueLater);
    getIt.registerSingleton<EntitiesCacheService>(mockEntitiesCacheService);
    service = MockGoalHabitCompletionService();
  });

  tearDown(getIt.reset);

  Future<void> pump(
    WidgetTester tester, {
    required GoalAgentHealth agentHealth,
    GoalProgressView? progressView,
    bool progressFails = false,
    bool healthFails = false,
    ThemeData? theme,
    GoalHomeRow? home,
    bool primary = false,
    List<Override> more = const [],
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        UnifiedGoalRow(
          identity: identity('goal-1', 'Fitness'),
          home: home,
          today: home == null ? null : today,
          primary: primary,
        ),
        theme: theme,
        overrides: [
          goalHabitCompletionServiceProvider.overrideWithValue(service),
          goalAgentHealthProvider('goal-1').overrideWith(
            (ref) async => healthFails
                ? throw StateError('health read failed')
                : agentHealth,
          ),
          goalAgentProgressViewForSpanProvider(
            goalHomeProgressRequest('goal-1'),
          ).overrideWith(
            (ref) async => progressFails
                ? throw StateError('progress read failed')
                : progressView,
          ),
          ...more,
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  // A single-habit goal's place on the page, as the page hands it over.
  final run = GoalHabitProgressView(
    habitId: 'run',
    name: 'Easy 5 km run',
    targetCount: 3,
    days: [GoalProgressDay(day: today, value: 0)],
    successfulWeeks: null,
  );
  const week = GoalWindow.calendarWeek();
  GoalHomeRow openRow({Task? nextStep, bool nextStepDue = false}) =>
      GoalHomeRow(
        group: GoalHomeGroup.today,
        count: (done: 1, target: 3, window: week),
        openHabits: [run],
        nextStep: nextStep,
        nextStepDue: nextStepDue,
      );

  for (final theme in [DesignSystemTheme.light(), DesignSystemTheme.dark()]) {
    testWidgets('draws no frame of its own in ${theme.brightness.name} mode '
        "— the list's rows card is its surface", (tester) async {
      await pump(
        tester,
        agentHealth: health(
          agentId: 'goal-1',
          trackStatus: GoalTrackStatus.onTrack,
        ),
        progressView: progress(),
        theme: theme,
      );

      expect(find.byType(GroupedCardRowSurface), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(UnifiedGoalRow),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Material &&
                widget.shape is RoundedRectangleBorder &&
                (widget.shape! as RoundedRectangleBorder).side !=
                    BorderSide.none,
          ),
        ),
        findsNothing,
      );
    });
  }

  testWidgets('the title has its line to itself: the status sits under it '
      'as a glyph and a word, never a pill beside it', (tester) async {
    await pump(
      tester,
      agentHealth: health(
        agentId: 'goal-1',
        trackStatus: GoalTrackStatus.offTrack,
        deficit: 1,
      ),
      progressView: progress(),
    );

    final title = tester.getRect(
      find.byKey(const ValueKey('unified-goal-row-title')),
    );
    final status = tester.getRect(find.byType(UnifiedGoalStatusMark));
    expect(status.top, greaterThanOrEqualTo(title.bottom));
    expect(find.textContaining('Behind'), findsOneWidget);
  });

  testWidgets('assistive tech meets the row as one button: title, status '
      'and summary in one sentence', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      agentHealth: health(
        agentId: 'goal-1',
        trackStatus: GoalTrackStatus.offTrack,
        deficit: 1,
      ),
      progressView: progress(),
    );

    final data = tester
        .getSemantics(find.bySemanticsLabel(RegExp('^Fitness')))
        .getSemanticsData();
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    expect(
      data.label,
      'Fitness, Behind · 1 successful day needed to recover, '
      '1 of 2 habits on track',
    );
    handle.dispose();
  });

  testWidgets('the spoken label carries the trend and a waiting proposal, '
      'which the caption line shows', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      agentHealth: health(
        agentId: 'goal-1',
        trackStatus: GoalTrackStatus.onTrack,
        direction: GoalHealthDirection.down,
        pendingProposals: 1,
      ),
      progressView: progress(),
    );

    final label = tester
        .getSemantics(find.bySemanticsLabel(RegExp('^Fitness')))
        .getSemanticsData()
        .label;
    expect(label, contains('Trending down'));
    expect(label, contains('Proposal awaiting review'));
    handle.dispose();
  });

  testWidgets('a failed health read says so on the row instead of leaving it '
      'blank', (tester) async {
    await pump(
      tester,
      agentHealth: health(
        agentId: 'goal-1',
        trackStatus: GoalTrackStatus.onTrack,
      ),
      healthFails: true,
    );

    expect(
      find.byKey(const ValueKey('unified-goal-row-health-failed')),
      findsOneWidget,
    );
    expect(find.byType(UnifiedGoalStatusMark), findsNothing);
  });

  testWidgets('carries no figure of its own: the coach is one, in her card '
      'above the rows', (tester) async {
    await pump(
      tester,
      agentHealth: health(
        agentId: 'goal-1',
        trackStatus: GoalTrackStatus.onTrack,
      ),
      progressView: progress(),
    );

    expect(find.byType(CompanionView), findsNothing);
    expect(find.byType(NudgeBannerPersonaChip), findsNothing);
    expect(find.byIcon(LottiIcons.chevronRight), findsOneWidget);
  });

  testWidgets('renders the pill with the folded recovery hint and the '
      'templated summary — and no habit rows', (tester) async {
    await pump(
      tester,
      agentHealth: health(
        agentId: 'goal-1',
        trackStatus: GoalTrackStatus.offTrack,
        reportOneLiner: 'The gym has been quiet.',
        deficit: 2,
      ),
      progressView: progress(),
    );

    expect(find.text('Fitness'), findsOneWidget);
    // Behind pill with the deterministic recovery door folded in.
    expect(
      find.text('Behind · 2 successful days needed to recover'),
      findsOneWidget,
    );
    // The summary is TEMPLATED from live state — the agent's one-liner does
    // not reach the list level for habit goals.
    expect(find.text('1 of 2 habits on track'), findsOneWidget);
    expect(find.text('The gym has been quiet.'), findsNothing);

    // The card is its header. Embedding every linked habit as a full row —
    // glyph, streak chain, flame count, window fraction, check circle — cost
    // several rows of a LIST card to restate what the pill above already
    // says in two words. A habit's own record is read on the detail page.
    expect(find.byType(HabitActionRow), findsNothing);
    expect(find.text(habitFlossing.name), findsNothing);
    expect(find.text(habitFlossingDueLater.name), findsNothing);
    expect(find.textContaining('this window'), findsNothing);
  });

  testWidgets('the status never stands alone over a reading above its target, '
      'on screen or spoken, and names no days to recover for a medicine', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      agentHealth: health(
        agentId: 'goal-1',
        trackStatus: GoalTrackStatus.atRisk,
        deficit: 2,
      ),
      progressView: GoalProgressView(
        today: today,
        habits: [
          const GoalHabitProgressView(
            habitId: 'tablet',
            name: 'Evening tablet',
            targetCount: 7,
            days: [],
            successfulWeeks: null,
            isMedicine: true,
          ),
        ],
        metrics: [
          const GoalMetricProgressView(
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
    );

    expect(find.text('At risk · Blood Pressure: above target'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        RegExp('At risk · Blood Pressure: above target'),
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('no-data with a standing one-liner shows the one-liner and '
      'suppresses the pill (never contradict a standing assessment)', (
    tester,
  ) async {
    await pump(
      tester,
      agentHealth: health(
        agentId: 'goal-1',
        reportOneLiner: 'Waiting on the first samples.',
        withSpec: false,
      ),
    );

    expect(find.text('Not enough data'), findsNothing);
    expect(find.text('Waiting on the first samples.'), findsOneWidget);
  });

  testWidgets('tapping the header opens the goal detail route', (
    tester,
  ) async {
    final navigated = <String>[];
    beamToNamedOverride = navigated.add;
    addTearDown(() => beamToNamedOverride = null);

    await pump(
      tester,
      agentHealth: health(
        agentId: 'goal-1',
        trackStatus: GoalTrackStatus.onTrack,
      ),
      progressView: progress(),
    );

    await tester.tap(find.text('Fitness'));
    await tester.pump();
    expect(navigated, ['/goals/details/goal-1']);
  });

  testWidgets('keyboard focus fills the row like hover does', (tester) async {
    await pump(
      tester,
      agentHealth: health(
        agentId: 'goal-1',
        trackStatus: GoalTrackStatus.onTrack,
      ),
      progressView: progress(),
    );
    final tokens = tester.element(find.byType(UnifiedGoalRow)).designTokens;
    Finder fill() => find.descendant(
      of: find.byType(GroupedCardRowSurface),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            (widget.decoration as BoxDecoration).color ==
                tokens.colors.surface.hover,
      ),
    );
    expect(fill(), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(fill(), findsOneWidget);
  });

  testWidgets('a significant trend renders the shared direction chip', (
    tester,
  ) async {
    await pump(
      tester,
      agentHealth: health(
        agentId: 'goal-1',
        trackStatus: GoalTrackStatus.onTrack,
        direction: GoalHealthDirection.up,
      ),
      progressView: progress(),
    );

    // The same chip the agents list and detail header use — one trend
    // vocabulary across every goal surface.
    expect(find.byType(GoalHealthDirectionChip), findsOneWidget);
    expect(find.byIcon(LottiIcons.trendingUp), findsOneWidget);
  });

  testWidgets('a pending revision proposal surfaces as a header chip — the '
      'list-level signal that the goal needs approval', (tester) async {
    await pump(
      tester,
      agentHealth: health(
        agentId: 'goal-1',
        trackStatus: GoalTrackStatus.onTrack,
        pendingProposals: 1,
      ),
      progressView: progress(),
    );
    expect(find.text('Proposal awaiting review'), findsOneWidget);
  });

  testWidgets('no pending proposal, no chip', (tester) async {
    await pump(
      tester,
      agentHealth: health(
        agentId: 'goal-1',
        trackStatus: GoalTrackStatus.onTrack,
      ),
      progressView: progress(),
    );
    expect(find.text('Proposal awaiting review'), findsNothing);
  });

  group('a goal the page has placed', () {
    testWidgets('shows its slots and count under the title, and what today '
        'asks for beside Done', (tester) async {
      await pump(
        tester,
        agentHealth: health(
          agentId: 'goal-1',
          trackStatus: GoalTrackStatus.onTrack,
        ),
        home: openRow(),
        primary: true,
      );

      final title = tester.getRect(
        find.byKey(const ValueKey('unified-goal-row-title')),
      );
      final slots = tester.getRect(find.byType(DayMarkStrip));
      final count = tester.getRect(find.text('1 of 3 this week'));
      final item = tester.getRect(find.text('Today: Easy 5 km run'));
      expect(slots.top, greaterThanOrEqualTo(title.bottom));
      // Slots and count share their line.
      expect(count.left, greaterThanOrEqualTo(slots.right));
      expect(count.center.dy, closeTo(slots.center.dy, 4));
      expect(item.top, greaterThanOrEqualTo(count.bottom));
      expect(
        tester
            .widget<DesignSystemButton>(
              find.byKey(const ValueKey('goal-today-done')),
            )
            .variant,
        DesignSystemButtonVariant.primary,
      );
      // The count stands in for the templated summary and for "On track".
      expect(find.byType(UnifiedGoalStatusMark), findsNothing);
      expect(find.textContaining('habits on track'), findsNothing);
    });

    testWidgets('Done marks today without opening the goal; the rest of the '
        'row still opens it', (tester) async {
      final navigated = <String>[];
      beamToNamedOverride = navigated.add;
      addTearDown(() => beamToNamedOverride = null);
      when(
        () => service.markDoneIfOpen(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
        ),
      ).thenAnswer((_) async => GoalHabitWriteResult.saved);
      await pump(
        tester,
        agentHealth: health(
          agentId: 'goal-1',
          trackStatus: GoalTrackStatus.onTrack,
        ),
        home: openRow(),
      );

      await withClock(Clock.fixed(DateTime(2026, 8, 15, 9)), () async {
        await tester.tap(find.byKey(const ValueKey('goal-today-done')));
        await tester.pump();
      });
      verify(
        () => service.markDoneIfOpen(
          agentId: 'goal-1',
          habitId: 'run',
          day: any(named: 'day'),
        ),
      ).called(1);
      expect(navigated, isEmpty);

      await tester.tap(find.text('Today: Easy 5 km run'));
      await tester.pump();
      expect(navigated, ['/goals/details/goal-1']);
    });

    testWidgets('a goal that is behind says so beside its count, without the '
        'recovery arithmetic the slots already show', (tester) async {
      await pump(
        tester,
        agentHealth: health(
          agentId: 'goal-1',
          trackStatus: GoalTrackStatus.offTrack,
          deficit: 2,
        ),
        home: openRow(),
      );

      expect(find.text('Behind'), findsOneWidget);
      expect(find.textContaining('needed to recover'), findsNothing);
      final count = tester.getRect(find.text('1 of 3 this week'));
      final mark = tester.getRect(find.byType(UnifiedGoalStatusMark));
      expect(mark.left, greaterThanOrEqualTo(count.right));
    });

    testWidgets('shows its next step whole, with the day it is due', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const long =
          'Glaze the two bowls and the large serving plate before the kiln '
          'is loaded for the weekend firing';
      await pump(
        tester,
        agentHealth: health(
          agentId: 'goal-1',
          trackStatus: GoalTrackStatus.onTrack,
        ),
        home: GoalHomeRow(
          group: GoalHomeGroup.notToday,
          count: (done: 3, target: 3, window: week),
          nextStep: goalTestTask(
            'glaze',
            title: long,
            due: DateTime(2026, 8, 18),
          ),
        ),
      );

      final step = tester.widget<Text>(
        find.byKey(const ValueKey('unified-goal-row-step')),
      );
      expect(step.data, 'Tue: $long');
      // Wraps rather than being cut: it is the one thing to do next.
      expect(step.maxLines, isNull);
      expect(step.overflow, isNull);
      expect(find.byType(DesignSystemButton), findsNothing);
    });

    testWidgets('a next step that is due is marked done on the row, beside '
        "the habit's own button", (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await pump(
          tester,
          agentHealth: health(
            agentId: 'goal-1',
            trackStatus: GoalTrackStatus.onTrack,
          ),
          home: openRow(
            nextStep: goalTestTask(
              'shoes',
              title: 'Buy shoes',
              due: DateTime(2026, 8, 15),
            ),
            nextStepDue: true,
          ),
        );

        final due = tester.widget<GoalStepDue>(find.byType(GoalStepDue));
        expect(due.step.meta.id, 'shoes');
        expect(due.line, 'Today, next step: Buy shoes');
        expect(find.bySemanticsLabel('Mark done: Buy shoes'), findsOneWidget);
        expect(find.byKey(const ValueKey('goal-today-done')), findsOneWidget);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('a next step that is not due yet is only named', (
      tester,
    ) async {
      await pump(
        tester,
        agentHealth: health(
          agentId: 'goal-1',
          trackStatus: GoalTrackStatus.onTrack,
        ),
        home: openRow(
          nextStep: goalTestTask(
            'shoes',
            title: 'Buy shoes',
            due: DateTime(2026, 8, 18),
          ),
        ),
      );

      expect(find.byType(GoalStepDue), findsNothing);
      expect(find.byKey(const ValueKey('goal-step-done')), findsNothing);
      // Named in the row's one label instead.
      expect(
        find.bySemanticsLabel(RegExp(r'^Fitness, .*, Tue: Buy shoes\n')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('unified-goal-row-step')),
        findsOneWidget,
      );
    });

    testWidgets('reads as one button to assistive tech: title, count, status '
        "and next step, then today's item, said once", (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await pump(
          tester,
          agentHealth: health(
            agentId: 'goal-1',
            trackStatus: GoalTrackStatus.offTrack,
          ),
          home: openRow(
            nextStep: goalTestTask(
              'shoes',
              title: 'Buy shoes',
              due: DateTime(2026, 8, 15),
            ),
            nextStepDue: true,
          ),
        );

        final data = tester
            .getSemantics(find.bySemanticsLabel(RegExp('^Fitness')))
            .getSemanticsData();
        expect(
          data.label,
          // The due step is said after the row's label, as the item its own
          // button marks.
          'Fitness, 1 of 3 this week, Behind\n'
          'Today, next step: Buy shoes\n'
          'Today: Easy 5 km run',
        );
        expect(data.flagsCollection.isButton, isTrue);
        // Each Done is a button of its own, named for what it marks.
        expect(
          find.bySemanticsLabel('Mark done: Easy 5 km run'),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel('Mark done: Buy shoes'), findsOneWidget);
      } finally {
        handle.dispose();
      }
    });
  });

  group('a goal with the check-in panel', () {
    /// The week as the panel has it, with a recording that waits on [waits].
    GoalCheckInPanel panel({int? waits}) {
      final entries = [
        if (waits != null)
          goalRecording(
            'w',
            DateTime(2026, 8, 16, 9),
            day: DateTime(2026, 8, waits),
            unconfirmed: true,
          ),
      ];
      const journal = (habitId: kJournalHabitId);
      final days = goalCheckInDays(
        today: DateTime(2026, 8, 16),
        entries: entries,
        journal: journal,
        progress: journalProgress(const {}),
      );
      return GoalCheckInPanel(
        journal: journal,
        week: days.week,
        selected: days.week.last,
        stage: GoalCheckInStage.record,
      );
    }

    Future<void> pumpPanel(
      WidgetTester tester, {
      int? waits,
      ({DateTime day, bool paused})? take,
    }) => pump(
      tester,
      agentHealth: health(
        agentId: 'goal-1',
        trackStatus: GoalTrackStatus.onTrack,
      ),
      home: openRow(),
      more: [
        goalJournalProvider(
          'goal-1',
        ).overrideWithValue((habitId: kJournalHabitId)),
        goalCheckInPanelProvider(
          'goal-1',
        ).overrideWithValue(panel(waits: waits)),
        goalCheckInTakeProvider('goal-1').overrideWithValue(take),
      ],
    );

    testWidgets('is never ticked off on the list: its day is spoken', (
      tester,
    ) async {
      await pumpPanel(tester);
      expect(find.byKey(const ValueKey('goal-today-done')), findsNothing);
      expect(find.byType(GoalCheckInMarkIcon), findsNothing);
    });

    testWidgets('says which day a recording waits for, to the eye and to a '
        'screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPanel(tester, waits: 15);
      const words = 'Review recording for yesterday';
      expect(find.text(words), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(words)), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('never says it records while the take is paused', (
      tester,
    ) async {
      await pumpPanel(tester, take: (day: DateTime(2026, 8, 15), paused: true));
      expect(find.text('Paused for yesterday'), findsOneWidget);
      expect(find.textContaining('Recording for'), findsNothing);
    });

    testWidgets('says which day a running take is for, before what waits', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        waits: 15,
        take: (day: DateTime(2026, 8, 16), paused: false),
      );
      expect(find.text('Recording for today'), findsOneWidget);
      expect(find.textContaining('Review '), findsNothing);
      expect(
        tester
            .widget<GoalCheckInMarkIcon>(find.byType(GoalCheckInMarkIcon))
            .mark,
        GoalCheckInMark.recording,
      );
    });
  });

  testWidgets('a FAILED first progress read still renders the goal, header '
      'and all — there is nothing left for it to lose', (tester) async {
    await pump(
      tester,
      agentHealth: health(
        agentId: 'goal-1',
        trackStatus: GoalTrackStatus.onTrack,
      ),
      progressFails: true,
    );

    // The card used to carry a spec-derived fallback so a failed progress
    // read could not make every linked habit vanish from the page. With the
    // habit rows gone there is no fallback to keep: the header is sourced
    // from health, not progress, so it survives the failure on its own.
    expect(find.text('Fitness'), findsOneWidget);
    expect(find.text('On track'), findsOneWidget);
    expect(find.byType(HabitActionRow), findsNothing);
    expect(
      find.byKey(Key('unified-goal-goal-1-fallback-${habitFlossing.id}')),
      findsNothing,
    );
  });
}
