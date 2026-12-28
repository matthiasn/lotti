import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/workflow/task_agent_workflow.dart';
import 'package:lotti/features/agents/workflow/wake_result.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_week_context_service.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_workflow_providers.dart';
import 'package:lotti/features/daily_os_next/agents/workflow/day_agent_workflow.dart';
import 'package:lotti/features/daily_os_next/agents/workflow/day_agent_workflow_models.dart';
import 'package:lotti/features/daily_os_next/services/day_recap_keeper.dart';
import 'package:lotti/features/daily_os_next/state/day_processing_runtime_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_task_notes_provider.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/tasks/repository/task_dependency_resolver.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart'
    show domainLoggerProvider, journalDbProvider;
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../helpers/test_get_it.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/entity_factories.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  group('dayAgentWorkflowProvider', () {
    setUp(() async {
      await setUpTestGetIt(
        additionalSetup: () {
          getIt
            ..registerSingleton<Fts5Db>(MockFts5Db())
            ..registerSingleton<Directory>(Directory.systemTemp);
        },
      );
    });

    tearDown(tearDownTestGetIt);

    late MockAgentRepository repository;
    late MockAgentSyncService syncService;
    late MockJournalDb journalDb;
    late MockJournalRepository journalRepository;
    late MockDomainLogger domainLogger;
    late MockUpdateNotifications notifications;
    late MockDayProcessingOutboxRepository dayProcessingOutbox;

    /// A container with every collaborator of the workflow mocked, plus
    /// [extra] overrides.
    ProviderContainer buildContainer([List<Override> extra = const []]) {
      repository = MockAgentRepository();
      syncService = MockAgentSyncService();
      journalDb = MockJournalDb();
      journalRepository = MockJournalRepository();
      domainLogger = MockDomainLogger();
      notifications = MockUpdateNotifications();
      dayProcessingOutbox = MockDayProcessingOutboxRepository();
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          dayRecapKeeperProvider.overrideWithValue(MockDayRecapKeeper()),
          dayProcessingOutboxRepositoryProvider.overrideWithValue(
            dayProcessingOutbox,
          ),
          agentRepositoryProvider.overrideWithValue(repository),
          conversationRepositoryProvider.overrideWith(
            ConversationRepository.new,
          ),
          aiConfigRepositoryProvider.overrideWithValue(
            MockAiConfigRepository(),
          ),
          cloudInferenceRepositoryProvider.overrideWithValue(
            MockCloudInferenceRepository(),
          ),
          agentSyncServiceProvider.overrideWithValue(syncService),
          journalDbProvider.overrideWithValue(journalDb),
          journalRepositoryProvider.overrideWithValue(journalRepository),
          wakeOrchestratorProvider.overrideWithValue(MockWakeOrchestrator()),
          agentTemplateServiceProvider.overrideWithValue(
            MockAgentTemplateService(),
          ),
          soulDocumentServiceProvider.overrideWithValue(
            MockSoulDocumentService(),
          ),
          domainLoggerProvider.overrideWithValue(domainLogger),
          updateNotificationsProvider.overrideWithValue(notifications),
          ...extra,
        ]),
      );
      addTearDown(container.dispose);
      return container;
    }

    test('a day that is over gets its task lines', () {
      final notes = MockDayTaskNotesService();
      when(() => notes.ensure(any())).thenAnswer((_) async => const {});
      final container = buildContainer([
        dayTaskNotesServiceProvider.overrideWithValue(notes),
      ]);

      container.read(dayAgentWorkflowProvider).onDayOver!(DateTime(2026, 6, 8));

      verify(() => notes.ensure(DateTime(2026, 6, 8))).called(1);
    });

    test('tells the planner the goals the Goals page calls behind', () {
      const row = GoalHomeRow(
        group: GoalHomeGroup.today,
        openHabits: [
          GoalHabitProgressView(
            habitId: 'stretch',
            name: 'Stretch',
            targetCount: 3,
            days: [],
            successfulWeeks: null,
          ),
        ],
      );
      final container = buildContainer([
        goalHomeSettledEntriesProvider.overrideWithBuild(
          (ref, notifier) => (
            entries: const [
              (agentId: 'g-1', title: 'On track', row: row, behind: false),
              (agentId: 'g-2', title: 'Fit', row: row, behind: true),
            ],
            resolved: true,
          ),
        ),
      ]);

      final told = container
          .read(dayAgentWorkflowProvider)
          .chatContextService!
          .goalsBehind!();

      expect(told.single.goalId, 'g-2');
      expect(told.single.item, 'Stretch');
    });

    test('resolves dependencies and wires persisted-state notifications', () {
      final container = buildContainer();

      final workflow = container.read(dayAgentWorkflowProvider);

      expect(workflow, isA<DayAgentWorkflow>());
      expect(workflow.captureService, isA<DayAgentCaptureService>());
      expect(workflow.planService, isA<DayAgentPlanService>());
      expect(workflow.captureService?.domainLogger, same(domainLogger));
      expect(workflow.planService?.agentRepository, same(repository));
      expect(workflow.planService?.syncService, same(syncService));
      expect(workflow.planService?.journalDb, same(journalDb));
      expect(workflow.planService?.domainLogger, same(domainLogger));
      expect(workflow.weekContextService, isA<DayAgentWeekContextService>());
      expect(workflow.weekContextService?.agentRepository, same(repository));
      expect(workflow.weekContextService?.syncService, same(syncService));
      expect(workflow.weekContextService?.journalDb, same(journalDb));
      expect(workflow.weekContextService?.domainLogger, same(domainLogger));
      expect(workflow.dayAudioEntryContextService?.journalDb, same(journalDb));
      expect(
        workflow.dayAudioEntryContextService?.assetRoot?.path,
        Directory.systemTemp.path,
      );
      expect(workflow.dependencyResolver, isA<TaskDependencyResolver>());
      expect(
        workflow.dependencyResolver?.journalRepository,
        same(journalRepository),
      );
      workflow.onPersistedStateChanged?.call('day-agent-001');
      verify(
        () => notifications.notifyUiOnly({
          'day-agent-001',
          agentNotification,
        }),
      ).called(1);
    });

    test('the deadlines are the fixed policy, with nothing user-set', () {
      final workflow = buildContainer().read(dayAgentWorkflowProvider);

      expect(
        workflow.inferenceTimeouts.forKind(DayAgentWakeKind.chat),
        const Duration(seconds: 90),
      );
    });
  });

  group('dayAgentWakeRunnersProvider', () {
    test('registers exactly the day_agent kind', () {
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          dayRecapKeeperProvider.overrideWithValue(MockDayRecapKeeper()),
          dayAgentWorkflowProvider.overrideWithValue(MockDayAgentWorkflow()),
        ]),
      );
      addTearDown(container.dispose);

      expect(
        container.read(dayAgentWakeRunnersProvider).keys,
        [AgentKinds.dayAgent],
      );
    });

    test(
      'its runner forwards every wake argument to the day workflow',
      () async {
        // The registry is the seam the shared runtime dispatches through, so an
        // argument dropped here would silently change wake behaviour.
        final workflow = MockDayAgentWorkflow();
        when(
          () => workflow.execute(
            agentIdentity: any(named: 'agentIdentity'),
            runKey: any(named: 'runKey'),
            triggerTokens: any(named: 'triggerTokens'),
            threadId: any(named: 'threadId'),
          ),
        ).thenAnswer((_) async => const WakeResult(success: true));

        final container = ProviderContainer(
          overrides: withServiceOverrides([
            dayRecapKeeperProvider.overrideWithValue(MockDayRecapKeeper()),
            dayAgentWorkflowProvider.overrideWithValue(workflow),
          ]),
        );
        addTearDown(container.dispose);

        final identity = makeTestIdentity(
          agentId: 'day_agent:dayplan-2026-08-06',
        );
        final result =
            await container.read(
              dayAgentWakeRunnersProvider,
            )[AgentKinds.dayAgent]!(
              agentIdentity: identity,
              runKey: 'run-7',
              triggerTokens: const {'planning_day:dayplan-2026-08-06'},
              threadId: 'thread-7',
            );

        expect(result.success, isTrue);
        verify(
          () => workflow.execute(
            agentIdentity: identity,
            runKey: 'run-7',
            triggerTokens: const {'planning_day:dayplan-2026-08-06'},
            threadId: 'thread-7',
          ),
        ).called(1);
      },
    );

    test('its runner surfaces a failed WakeResult unchanged', () async {
      // The runtime turns `success: false` into a thrown StateError carrying
      // `error`, so the runner must not swallow or rewrite either field.
      final workflow = MockDayAgentWorkflow();
      when(
        () => workflow.execute(
          agentIdentity: any(named: 'agentIdentity'),
          runKey: any(named: 'runKey'),
          triggerTokens: any(named: 'triggerTokens'),
          threadId: any(named: 'threadId'),
        ),
      ).thenAnswer(
        (_) async => const WakeResult(success: false, error: 'plan write lost'),
      );

      final container = ProviderContainer(
        overrides: withServiceOverrides([
          dayRecapKeeperProvider.overrideWithValue(MockDayRecapKeeper()),
          dayAgentWorkflowProvider.overrideWithValue(workflow),
        ]),
      );
      addTearDown(container.dispose);

      final result =
          await container.read(
            dayAgentWakeRunnersProvider,
          )[AgentKinds.dayAgent]!(
            agentIdentity: makeTestIdentity(agentId: 'day_agent:d'),
            runKey: 'r',
            triggerTokens: const {},
            threadId: 't',
          );

      expect(result.success, isFalse);
      expect(result.error, 'plan write lost');
    });
  });
}
