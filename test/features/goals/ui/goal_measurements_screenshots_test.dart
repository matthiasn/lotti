/// Deterministic design-review captures of a goal that counts both what the
/// user does and what they measure: a walk, a tablet and a blood pressure
/// average, over synthetic readings. The status is derived by the real
/// evaluator and policy, so a capture shows what the app would say. Also the
/// tablet's own surfaces: its editor and the sheet that records it.
///
/// PNGs are written to `LOTTI_SCREENSHOT_DIR`, or
/// `screenshots/goal_measurements` when only `LOTTI_CAPTURE_SCREENSHOTS=true`
/// is set.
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
import 'package:lotti/classes/goal_health_data_types.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/knowledge/agent_knowledge_providers.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/dashboards/ui/pages/measurables/measurables_page.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/goals/evaluation/goal_progress_evaluator.dart';
import 'package:lotti/features/goals/evaluation/goal_signal_window.dart';
import 'package:lotti/features/goals/evaluation/goal_track_policy.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_assessment_state.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/state/goal_promise_providers.dart';
import 'package:lotti/features/goals/state/goal_task_providers.dart';
import 'package:lotti/features/goals/ui/pages/goal_agent_detail_page.dart';
import 'package:lotti/features/goals/ui/pages/unified_goals_page.dart';
import 'package:lotti/features/habits/state/habit_editor_providers.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:lotti/features/habits/state/heatmap/habit_heatmap_controller.dart';
import 'package:lotti/features/habits/state/heatmap/habit_heatmap_data.dart';
import 'package:lotti/features/habits/ui/pages/habit_editor_page.dart';
import 'package:lotti/features/habits/ui/sheets/habit_completion_sheet.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/apple_medications.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/notification_service.dart';
import 'package:lotti/utils/device_region.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../widget_test_utils.dart';
import '../../agents/test_data/change_set_factories.dart';
import '../../agents/test_data/entity_factories.dart';
import '../../companion/companion_overrides.dart';
import '../../daily_os_next/screenshot_harness.dart';
import '../../habits/test_utils.dart';
import '../../relationships/helpers/check_in_speech_fakes.dart';

const _subdir = 'goal_measurements';

/// A Sunday evening: the calendar week has only today left.
final _now = DateTime(2026, 8, 16, 18);
final _today = DateTime.utc(2026, 8, 16);

final HabitDefinition _walk = habitFlossing.copyWith(
  id: 'habit-walk',
  name: 'Walk after dinner',
  description: '',
);
final HabitDefinition _tablet = habitFlossing.copyWith(
  isMedicine: true,
  id: 'habit-tablet',
  name: 'Evening tablet',
  description: '',
);

const _week = GoalWindow.calendarWeek();
const _rolling = GoalWindow.rollingDays(count: 7);

const _criteria = GoalCriterion.allOf(
  criterionId: 'root',
  criteria: [
    GoalCriterion.habit(
      criterionId: 'walk',
      habitId: 'habit-walk',
      window: _week,
      targetCount: 3,
    ),
    GoalCriterion.habit(
      criterionId: 'tablet',
      habitId: 'habit-tablet',
      window: _week,
      targetCount: 7,
    ),
    GoalCriterion.metric(
      criterionId: 'systolic',
      dataType: GoalHealthDataTypes.bloodPressureSystolic,
      window: _rolling,
      aggregation: GoalAggregation.dailySumThenAverage,
      target: 130,
      direction: GoalDirection.atMost,
    ),
    GoalCriterion.metric(
      criterionId: 'diastolic',
      dataType: GoalHealthDataTypes.bloodPressureDiastolic,
      window: _rolling,
      aggregation: GoalAggregation.dailySumThenAverage,
      target: 80,
      direction: GoalDirection.atMost,
    ),
  ],
);

/// One goal: its id, title, the days (ago) its tablet was missed and the
/// days it has readings for.
typedef _Goal = ({
  String id,
  String title,
  Set<int> tabletMissed,
  Set<int> readingDays,
});

/// Everything done and the average still above target; one tablet missed;
/// everything done and hardly any readings.
const _goals = <_Goal>[
  (
    id: 'goal-done',
    title: 'Get my blood pressure under control',
    tabletMissed: {},
    readingDays: {0, 1, 2, 3, 4, 5, 6},
  ),
  (
    id: 'goal-missed',
    title: 'Be fit for the long march',
    tabletMissed: {4},
    readingDays: {0, 1, 2, 3, 4, 5, 6},
  ),
  (
    id: 'goal-thin',
    title: 'Keep up with the chicks',
    tabletMissed: {},
    readingDays: {5},
  ),
];

DateTime _day(int ago) => _today.subtract(Duration(days: ago));

/// Synthetic pairs, newest first; their average is 133 / 84.
const _systolic = [142, 129, 131, 134, 130, 132, 133];
const _diastolic = [90, 82, 83, 84, 82, 83, 84];

GoalSignalWindow _signals(_Goal goal) {
  Map<DateTime, num> daily(List<int> values) => {
    for (final ago in goal.readingDays) _day(ago): values[ago],
  };
  List<GoalMetricObservation> raw(List<int> values) => [
    for (final ago in goal.readingDays.toList()..sort((a, b) => b - a))
      GoalMetricObservation(
        recordedAt: DateTime(2026, 8, 16 - ago, 8),
        value: values[ago],
      ),
  ];
  Map<DateTime, HabitCompletionType> outcomes(Iterable<int> ago) => {
    for (final day in ago) _day(day): HabitCompletionType.success,
  };
  final tabletDays = [
    for (var ago = 6; ago >= 0; ago--)
      if (!goal.tabletMissed.contains(ago)) ago,
  ];
  const walkDays = [5, 3, 0];
  return GoalSignalWindow(
    quantitativeDailySums: {
      GoalHealthDataTypes.bloodPressureSystolic: daily(_systolic),
      GoalHealthDataTypes.bloodPressureDiastolic: daily(_diastolic),
    },
    quantitativeObservationsByType: {
      GoalHealthDataTypes.bloodPressureSystolic: raw(_systolic),
      GoalHealthDataTypes.bloodPressureDiastolic: raw(_diastolic),
    },
    habitSuccessesByDay: {
      _walk.id: {for (final ago in walkDays) _day(ago): 1},
      _tablet.id: {for (final ago in tabletDays) _day(ago): 1},
    },
    habitCompletionsByDay: {
      _walk.id: outcomes(walkDays),
      _tablet.id: outcomes(tabletDays),
    },
  );
}

GoalProgressView _view(_Goal goal, int days) => buildGoalProgressView(
  criteria: _criteria,
  signals: _signals(goal),
  reference: _now,
  historyDays: days,
  habitNames: {_walk.id: _walk.name, _tablet.id: _tablet.name},
  medicineHabitIds: {_tablet.id},
);

GoalTrackStatus _status(_Goal goal) => const GoalTrackPolicy().derive(
  evaluation: const GoalProgressEvaluator().evaluate(
    _criteria,
    _signals(goal),
    _now,
  ),
  priorAttainments: const [0.7],
);

AgentIdentityEntity _identity(_Goal goal) => AgentDomainEntity.agent(
  id: goal.id,
  agentId: goal.id,
  kind: AgentKinds.goalAgent,
  displayName: goal.title,
  lifecycle: AgentLifecycle.active,
  mode: AgentInteractionMode.autonomous,
  allowedCategoryIds: const {},
  currentStateId: '${goal.id}:state',
  config: const AgentConfig(),
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  vectorClock: null,
) as AgentIdentityEntity;

GoalSpecVersionEntity _spec(_Goal goal) => AgentDomainEntity.goalSpecVersion(
  id: '${goal.id}:spec-v1',
  agentId: goal.id,
  version: 1,
  status: GoalSpecVersionStatus.active,
  authoredBy: 'user',
  title: goal.title,
  statement: goal.title,
  criteria: _criteria,
  createdAt: DateTime(2026),
  vectorClock: null,
) as GoalSpecVersionEntity;

class _FakeHeatmap extends HabitHeatmapController {
  @override
  HabitHeatmapData build() =>
      const HabitHeatmapData(days: [], hasHabits: true, isLoading: false);

  @override
  Future<void> refreshNow() async {}
}

List<Override> _overrides() => [
  habitsControllerProvider.overrideWith(
    () => FakeHabitsController(
      HabitsState.initial(now: _now).copyWith(
        habitDefinitions: [_walk, _tablet],
        successfulToday: {_walk.id, _tablet.id},
        completedToday: {_walk.id, _tablet.id},
      ),
    ),
  ),
  habitsNowProvider.overrideWithValue(() => _now),
  habitHeatmapControllerProvider.overrideWith(_FakeHeatmap.new),
  firstDayOfWeekIndexProvider.overrideWith((ref) => 1),
  configFlagProvider.overrideWith((ref, flagName) => Stream.value(false)),
  ...companionLookOverrides(),
  activeGoalAgentsProvider.overrideWith(
    (ref) async => [for (final goal in _goals) _identity(goal)],
  ),
  dormantGoalAgentsProvider.overrideWith((ref) async => []),
  audioRecorderControllerProvider.overrideWith(
    FakeAudioRecorderController.new,
  ),
  for (final goal in _goals) ...[
    agentIdentityProvider(goal.id).overrideWith((ref) async => _identity(goal)),
    goalAgentResolvedSetupProvider(goal.id).overrideWith((ref) async => null),
    goalAgentHealthProvider(goal.id).overrideWith(
      (ref) async => (
        trackStatus: _status(goal),
        attainment: null,
        reportOneLiner: null,
        pendingProposals: 0,
        spec: _spec(goal),
        direction: null,
        deficit: null,
        buffer: null,
      ),
    ),
    goalAgentProgressViewProvider(
      goal.id,
    ).overrideWith((ref) async => _view(goal, 7)),
    for (final days in [7, 14, 30, 90])
      goalAgentProgressViewForSpanProvider(
        (agentId: goal.id, historyDays: days),
      ).overrideWith((ref) async => _view(goal, days)),
    goalTasksProvider(goal.id).overrideWith((ref) async => []),
    goalAssessmentHistoryProvider(goal.id).overrideWith((ref) async => []),
    agentReportProvider(goal.id).overrideWith((ref) async => null),
    goalCategoryIdProvider(goal.id).overrideWith((ref) async => null),
    selfTargetedSuggestionListProvider(
      goal.id,
    ).overrideWith((ref) async => makeTestSuggestionList([])),
    agentMessagesByThreadProvider(goal.id).overrideWith((ref) async => {}),
    agentKnowledgeProvider(goal.id).overrideWith(
      (ref) async => const AgentKnowledgeView(confirmed: [], proposed: []),
    ),
    agentStateProvider(goal.id).overrideWith(
      (ref) async => makeTestState(agentId: goal.id, updatedAt: _now),
    ),
    goalTimelineItemsProvider(goal.id).overrideWith((ref) => const []),
    goalCheckInsLoadProvider(
      goal.id,
    ).overrideWithValue(GoalCheckInsLoad.settled),
    goalOpenQuestionProvider(goal.id).overrideWithValue(null),
    goalEntryIdProvider(goal.id).overrideWithValue('${goal.id}-row'),
    goalPromiseProvider(goal.id).overrideWith((ref) => Stream.value(null)),
  ],
];

Future<void> _capture(
  WidgetTester tester, {
  required Widget page,
  required String name,
  required ScreenshotDevice device,
  required Brightness brightness,
  Locale? locale,
  AppleMedications medications = const AppleMedications(),
  Future<void> Function()? then,
}) async {
  applyScreenshotDevice(tester, device);
  final cache = MockEntitiesCacheService();
  when(() => cache.getCategoryById(any())).thenReturn(null);
  when(() => cache.sortedCategories).thenReturn(const []);
  when(() => cache.getHabitById(_walk.id)).thenReturn(_walk);
  when(() => cache.getHabitById(_tablet.id)).thenReturn(_tablet);
  final mocks = await setUpTestGetIt(
    additionalSetup: () => getIt
      ..registerSingleton<PersistenceLogic>(MockPersistenceLogic())
      ..registerSingleton<EntitiesCacheService>(cache)
      ..registerSingleton<NotificationService>(MockNotificationService())
      ..registerSingleton<UserActivityService>(UserActivityService()),
  );
  when(
    () => mocks.journalDb.getHabitById(_tablet.id),
  ).thenAnswer((_) async => _tablet);
  addTearDown(tearDownTestGetIt);
  final nav = MockNavService();
  final route = ValueNotifier<String>('/goals');
  addTearDown(route.dispose);
  when(() => nav.activeRoute).thenAnswer((_) => route.value);
  when(() => nav.activeRouteChanges).thenReturn(route);
  await withClock(Clock.fixed(_now), () async {
    await tester.pumpWidget(
      RepaintBoundary(
        key: screenshotBoundaryKey,
        child: makeTestableWidgetNoScroll(
          page,
          theme: brightness == Brightness.dark
              ? DesignSystemTheme.dark()
              : DesignSystemTheme.light(),
          mediaQueryData: MediaQueryData(size: device.size),
          locale: locale,
          overrides: [
            ..._overrides(),
            ...getItServiceOverrides(),
            measurableDataTypesStreamProvider.overrideWith(
              (ref) => Stream.value(const <MeasurableDataType>[]),
            ),
            workoutTypesProvider.overrideWith((ref) async => const []),
            navServiceProvider.overrideWithValue(nav),
            appleMedicationsProvider.overrideWithValue(medications),
          ],
        ),
      ),
    );
    await settleFrames(tester, 30);
    await then?.call();
  });
  await captureScreenshot(tester, name, subdir: _subdir);
}

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'goal-measurements screenshot harness (opt-in)',
      () {},
      skip:
          'Design-review screenshots are opt-in: run with '
          'LOTTI_SCREENSHOT_DIR=<dir> (or LOTTI_CAPTURE_SCREENSHOTS=true).',
    );
    return;
  }

  setUpAll(loadScreenshotFonts);

  // Tall, so the page's cards are in one picture.
  const phone = ScreenshotDevice('pro', Size(402, 2200), 2);
  const desktop = ScreenshotDevice('desktop', Size(1440, 1700), 1.5);

  for (final (device, tall) in [
    (proDevice, phone),
    (desktopDevice, desktop),
  ]) {
    final viewport = device.isPhone ? 'mobile' : 'desktop';
    for (final brightness in [Brightness.dark, Brightness.light]) {
      final theme = brightness == Brightness.dark ? 'dark' : 'light';
      testWidgets('$viewport goals list — $theme', (tester) async {
        await _capture(
          tester,
          page: const UnifiedGoalsPage(),
          name: 'list_${viewport}_$theme',
          device: device,
          brightness: brightness,
        );
      });
      for (final goal in _goals) {
        testWidgets('$viewport ${goal.id} — $theme', (tester) async {
          await _capture(
            tester,
            page: GoalAgentDetailPage(agentId: goal.id),
            name: '${goal.id}_${viewport}_$theme',
            device: tall,
            brightness: brightness,
          );
        });
      }
    }
    testWidgets('$viewport tablet editor — dark', (tester) async {
      await _capture(
        tester,
        page: HabitEditorPage(habitId: _tablet.id),
        name: 'editor_${viewport}_dark',
        device: device.isPhone
            ? const ScreenshotDevice('pro', Size(402, 1500), 2)
            : device,
        brightness: Brightness.dark,
      );
    });
    testWidgets('$viewport medicines from Apple Health — dark', (tester) async {
      final medications = MockAppleMedications();
      when(medications.isSupported).thenAnswer((_) async => true);
      when(medications.shared).thenAnswer(
        (_) async => const [
          AppleMedication(id: 'krill', name: 'Krill oil', dose: 2, unit: 'mL'),
          AppleMedication(id: 'kelp', name: 'Kelp tablet', dose: 1),
          AppleMedication(id: 'ice', name: 'Ice mint', dose: 1),
        ],
      );
      await _capture(
        tester,
        page: HabitEditorPage(habitId: _tablet.id),
        name: 'medicines_${viewport}_dark',
        device: device,
        brightness: Brightness.dark,
        medications: medications,
        then: () async {
          final row = find.byKey(
            const ValueKey('habit-signal-medications-row'),
          );
          await tester.ensureVisible(row);
          await settleFrames(tester, 5);
          await tester.tap(row);
          await settleFrames(tester, 30);
          for (final id in ['krill', 'kelp']) {
            await tester.tap(find.byKey(ValueKey('medication-$id')));
            await settleFrames(tester, 5);
          }
          expect(find.byKey(const ValueKey('medication-dose-krill')), findsOne);
          expect(
            find.byKey(const ValueKey('medication-dose-ice')),
            findsNothing,
          );
        },
      );
    });
    testWidgets('$viewport tablet sheet — dark', (tester) async {
      await _capture(
        tester,
        page: Scaffold(
          body: HabitCompletionSheet(
            habitId: _tablet.id,
            themeData: DesignSystemTheme.dark(),
          ),
        ),
        name: 'sheet_${viewport}_dark',
        device: device,
        brightness: Brightness.dark,
      );
    });
    testWidgets('$viewport goal — dark, German', (tester) async {
      await _capture(
        tester,
        page: const GoalAgentDetailPage(agentId: 'goal-done'),
        name: 'goal-done_${viewport}_dark_de',
        device: tall,
        brightness: Brightness.dark,
        locale: const Locale('de'),
      );
    });
  }
}
