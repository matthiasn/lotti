/// Deterministic design-review captures of the Goals list
/// (`UnifiedGoalsPage`): three goals over penguin-world habits with one habit
/// in no goal, the same list scrolled under its pinned header, the first-run
/// invitation, and a failed first load — at phone and desktop widths, dark
/// and light.
///
/// PNGs are written to `LOTTI_SCREENSHOT_DIR`, or `screenshots/goals_list`
/// when only `LOTTI_CAPTURE_SCREENSHOTS=true` is set. Run with:
///
/// ```sh
/// LOTTI_SCREENSHOT_DIR=/tmp/lotti-goals-list \
///   fvm flutter test \
///   test/features/goals/ui/pages/unified_goals_page_screenshots_test.dart
/// ```
library;

import 'package:clock/clock.dart';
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
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/goals/logic/goal_today_session.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_assessment_state.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/state/goal_task_providers.dart';
import 'package:lotti/features/goals/state/goal_today_session_providers.dart';
import 'package:lotti/features/goals/ui/pages/unified_goals_page.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:lotti/features/habits/state/heatmap/habit_heatmap_controller.dart';
import 'package:lotti/features/habits/state/heatmap/habit_heatmap_data.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/device_region.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/entity_factories.dart';
import '../../../companion/companion_overrides.dart';
import '../../../daily_os_next/screenshot_harness.dart';
import '../../../habits/test_utils.dart';
import '../../../tts/test_utils.dart';
import '../../helpers/goal_task_fixtures.dart';

const _subdir = 'goals_list';

/// A Saturday afternoon, the card suite's week.
final _now = DateTime(2026, 8, 15, 14);

/// Penguin-world habits, built from the shared test habit.
HabitDefinition _habit(String id, String name) =>
    habitFlossing.copyWith(id: id, name: name);

final HabitDefinition _swim = _habit('habit-swim', 'Swim before breakfast');
final HabitDefinition _stretch = _habit(
  'habit-stretch',
  'Stretch on the ice shelf',
);
final HabitDefinition _read = _habit('habit-read', 'Read to the chicks');
final HabitDefinition _krill = _habit('habit-krill', 'Log the krill catch');

final HabitDefinition _dive = _habit('habit-dive', 'Diving lesson');
final HabitDefinition _scout = _habit('habit-scout', 'Scout the shelf edge');

/// One goal on the page: what it counts, which of the last days were done
/// (days ago, 0 = today) and the task that is its next step.
typedef _Goal = ({
  String id,
  String title,
  GoalTrackStatus status,
  HabitDefinition habit,
  GoalWindow window,
  int target,
  List<int> doneDaysAgo,
  Task? step,
});

/// One goal per place on the page: done today, behind, due today, free for
/// any day, and one whose week is done with a next step ahead.
final _goals = <_Goal>[
  (
    id: 'goal-swim',
    title: 'Swim before breakfast',
    status: GoalTrackStatus.onTrack,
    habit: _swim,
    window: const GoalWindow.day(),
    target: 1,
    doneDaysAgo: [0, 1, 2, 3, 4],
    step: null,
  ),
  (
    id: 'goal-stretch',
    title: 'Stretch three times a week',
    status: GoalTrackStatus.atRisk,
    habit: _stretch,
    window: const GoalWindow.calendarWeek(),
    target: 3,
    doneDaysAgo: [3],
    step: null,
  ),
  (
    id: 'goal-read',
    title: 'Read every evening',
    status: GoalTrackStatus.offTrack,
    habit: _read,
    window: const GoalWindow.day(),
    target: 1,
    doneDaysAgo: [],
    step: null,
  ),
  (
    id: 'goal-dive',
    title: 'Teach the chicks to dive',
    status: GoalTrackStatus.onTrack,
    habit: _dive,
    window: const GoalWindow.rollingDays(count: 7),
    target: 4,
    doneDaysAgo: [1, 2, 5],
    step: null,
  ),
  (
    id: 'goal-map',
    title: 'Map the krill grounds',
    status: GoalTrackStatus.onTrack,
    habit: _scout,
    window: const GoalWindow.calendarWeek(),
    target: 2,
    doneDaysAgo: [1, 4],
    step: goalTestTask(
      'task-chart',
      title: 'Chart the north shelf',
      // Due on the captured day: the row ticks it.
      due: DateTime(2026, 8, 15),
    ),
  ),
];

AgentIdentityEntity _identity(String id, String name) =>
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

/// Today's standing report for a goal: what its agent wrote on the day's
/// first tick, which the list's Today briefing quotes.
AgentReportEntity? _briefing(String agentId) {
  final (read, step) = switch (agentId) {
    'goal-stretch' => (
      'Two of four stretching sessions this week, and the weekend is still '
          'open. One more by Sunday keeps the goal on its feet.',
      'Stretch for ten minutes after the morning swim.',
    ),
    'goal-read' => (
      'No reading logged for three evenings; the ice shelf has been busy.',
      'Read one chapter before the krill feed tonight.',
    ),
    _ => (null, null),
  };
  if (read == null) return null;
  return makeTestReport(
    agentId: agentId,
    oneLiner: read,
    provenance: {
      'periodKey': '2026-08-15',
      'specVersionId': '$agentId:spec-v1',
      GoalReportProvenanceKeys.sections: {
        GoalReportSectionKeys.nextActions: [step],
      },
    },
  );
}

GoalSpecVersionEntity _spec(_Goal goal) => AgentDomainEntity.goalSpecVersion(
  id: '${goal.id}:spec-v1',
  agentId: goal.id,
  version: 1,
  status: GoalSpecVersionStatus.active,
  authoredBy: 'user',
  title: goal.title,
  statement: goal.title,
  criteria: GoalCriterion.habit(
    criterionId: 'c1',
    habitId: goal.habit.id,
    window: goal.window,
    targetCount: goal.target,
  ),
  createdAt: DateTime(2026),
  vectorClock: null,
) as GoalSpecVersionEntity;

/// The goal's last seven days.
GoalProgressView _progress(_Goal goal) {
  final today = DateTime.utc(2026, 8, 15);
  return GoalProgressView(
    today: today,
    habits: [
      GoalHabitProgressView(
        habitId: goal.habit.id,
        criterionId: 'c1',
        name: goal.habit.name,
        targetCount: goal.target,
        window: goal.window,
        days: [
          for (var ago = 6; ago >= 0; ago--)
            GoalProgressDay(
              day: today.subtract(Duration(days: ago)),
              value: goal.doneDaysAgo.contains(ago) ? 1 : 0,
              targetSatisfied: goal.doneDaysAgo.contains(ago),
            ),
        ],
        successfulWeeks: 0,
      ),
    ],
  );
}

class _FakeHeatmapController extends HabitHeatmapController {
  @override
  HabitHeatmapData build() => const HabitHeatmapData(
    days: [],
    hasHabits: true,
    isLoading: false,
    streaksByHabit: {'habit-swim': 5},
  );

  @override
  Future<void> refreshNow() async {}
}

enum _Face { goals, empty, loadFailed }

Future<void> _capture(
  WidgetTester tester, {
  required ScreenshotDevice device,
  required Brightness brightness,
  required _Face face,
  required String name,
  Locale? locale,
  double scrolledBy = 0,
  bool goneThrough = false,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  applyScreenshotDevice(tester, device);
  final habits = [_swim, _stretch, _read, _krill, _dive, _scout];
  final state = HabitsState.initial().copyWith(
    habitDefinitions: habits,
    openNowAll: [_stretch, _read, _krill, _dive, _scout],
    completedAll: [_swim],
    successfulToday: {_swim.id},
    completedToday: {_swim.id},
    successfulByDay: {
      '2026-08-15': {_swim.id},
    },
  );
  final goals = face == _Face.goals ? _goals : const <_Goal>[];
  final overrides = <Override>[
    habitsControllerProvider.overrideWith(() => FakeHabitsController(state)),
    habitsNowProvider.overrideWithValue(() => _now),
    if (goneThrough)
      goalTodaySessionDayProvider.overrideWithBuild(
        (_, _) => goalTodaySessionDayKey(_now),
      ),
    habitHeatmapControllerProvider.overrideWith(_FakeHeatmapController.new),
    firstDayOfWeekIndexProvider.overrideWith((ref) => 1),
    // The coach as the page shows her: her figure and the play control.
    configFlagProvider.overrideWith(
      (ref, flagName) => Stream.value(
        flagName == enableCompanionFlag || flagName == enableAiSummaryTtsFlag,
      ),
    ),
    ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
    spokenTrackLoaderProvider.overrideWithValue(
      (clip, text) async => throw StateError('no voice in captures'),
    ),
    // Her everyday outfit, not the session's random one.
    ...companionLookOverrides(),
    for (final goal in goals)
      goalAgentResolvedSetupProvider(
        goal.id,
      ).overrideWith((ref) async => null),
    if (face == _Face.loadFailed)
      activeGoalAgentsProvider.overrideWith(
        (ref) async => throw StateError('agent database unavailable'),
      )
    else
      activeGoalAgentsProvider.overrideWith(
        (ref) async => [
          for (final goal in goals) _identity(goal.id, goal.title),
        ],
      ),
    dormantGoalAgentsProvider.overrideWith((ref) async => []),
    for (final goal in goals) ...[
      goalAgentHealthProvider(goal.id).overrideWith(
        (ref) async => (
          trackStatus: goal.status,
          attainment: null,
          reportOneLiner: null,
          pendingProposals: 0,
          spec: _spec(goal),
          direction: null,
          deficit: goal.status == GoalTrackStatus.atRisk ? 2 : null,
          buffer: null,
        ),
      ),
      goalAgentProgressViewProvider(
        goal.id,
      ).overrideWith((ref) async => _progress(goal)),
      goalAgentProgressViewForSpanProvider(
        (agentId: goal.id, historyDays: 7),
      ).overrideWith((ref) async => _progress(goal)),
      goalTasksProvider(
        goal.id,
      ).overrideWith((ref) async => [?goal.step]),
      goalAssessmentHistoryProvider(goal.id).overrideWith((ref) async => []),
      agentReportProvider(goal.id)
          .overrideWith((ref) async => _briefing(goal.id)),
    ],
  ];

  await tester.pumpWidget(
    RepaintBoundary(
      key: screenshotBoundaryKey,
      child: makeTestableWidgetNoScroll(
        const UnifiedGoalsPage(),
        theme: brightness == Brightness.dark
            ? DesignSystemTheme.dark()
            : DesignSystemTheme.light(),
        mediaQueryData: MediaQueryData(size: device.size),
        locale: locale,
        overrides: overrides,
      ),
    ),
  );
  await withClock(Clock.fixed(_now), () => settleFrames(tester, 30));
  if (goneThrough) {
    expect(
      find.byKey(const ValueKey('goal-today-session-open')),
      findsOneWidget,
    );
  }
  if (scrolledBy > 0) {
    await tester.drag(find.byType(CustomScrollView), Offset(0, -scrolledBy));
    await withClock(Clock.fixed(_now), () => settleFrames(tester, 10));
  }
  await captureScreenshot(tester, name, subdir: _subdir);
}

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'goals-list screenshot harness (opt-in)',
      () {},
      skip:
          'Design-review screenshots are opt-in: run with '
          'LOTTI_SCREENSHOT_DIR=<dir> (or LOTTI_CAPTURE_SCREENSHOTS=true).',
    );
    return;
  }

  final cache = MockEntitiesCacheService();
  setUpAll(loadScreenshotFonts);
  setUp(() {
    for (final habit in [_swim, _stretch, _read, _krill, _dive, _scout]) {
      when(() => cache.getHabitById(habit.id)).thenReturn(habit);
    }
    getIt
      ..registerSingleton<EntitiesCacheService>(cache)
      ..registerSingleton<UserActivityService>(UserActivityService());
  });
  tearDown(getIt.reset);

  for (final device in [proDevice, desktopDevice]) {
    final viewport = device.isPhone ? 'mobile' : 'desktop';
    for (final brightness in [Brightness.dark, Brightness.light]) {
      final theme = brightness == Brightness.dark ? 'dark' : 'light';
      testWidgets('$viewport goals list — $theme', (tester) async {
        await _capture(
          tester,
          device: device,
          brightness: brightness,
          face: _Face.goals,
          name: 'goals_list_${viewport}_$theme',
        );
      });
      // The header stays put while the list moves beneath it.
      // Gone through today, with goals that still need the user.
      testWidgets('$viewport goals list gone through — $theme', (tester) async {
        await _capture(
          tester,
          device: device,
          brightness: brightness,
          face: _Face.goals,
          name: '${viewport}_goals_gone_through_$theme',
          goneThrough: true,
        );
      });

      testWidgets('$viewport goals list scrolled — $theme', (tester) async {
        await _capture(
          tester,
          device: device,
          brightness: brightness,
          face: _Face.goals,
          name: 'goals_list_scrolled_${viewport}_$theme',
          scrolledBy: 240,
        );
      });
    }
    testWidgets('$viewport goals list — dark, German', (tester) async {
      await _capture(
        tester,
        device: device,
        brightness: Brightness.dark,
        face: _Face.goals,
        name: 'goals_list_${viewport}_dark_de',
        locale: const Locale('de'),
      );
    });
    testWidgets('$viewport goals list empty — dark', (tester) async {
      await _capture(
        tester,
        device: device,
        brightness: Brightness.dark,
        face: _Face.empty,
        name: 'goals_list_empty_${viewport}_dark',
      );
    });
    testWidgets('$viewport goals list, load failed — dark', (tester) async {
      await _capture(
        tester,
        device: device,
        brightness: Brightness.dark,
        face: _Face.loadFailed,
        name: 'goals_list_load_failed_${viewport}_dark',
      );
    });
  }
}
