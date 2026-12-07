import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_agent_trigger_tokens.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart';
import 'package:lotti/features/agents/wake/wake_queue.dart';
import 'package:lotti/features/agents/wake/wake_runner.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_providers.dart';
import 'package:lotti/features/daily_os_next/agents/tools/day_agent_tool_names.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_processing_runtime_provider.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/utils/consts.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  /// Builds a [ProviderContainer] with [overrides], disposed automatically
  /// at test teardown — shared by every provider-wiring test below.
  ProviderContainer buildContainer(List<Override> overrides) {
    final container = ProviderContainer(
      overrides: withServiceOverrides(overrides),
    );
    addTearDown(container.dispose);
    return container;
  }

  /// Fires a wired service's [onPersistedStateChanged] callback for [agentId]
  /// and asserts it forwards a UI-only notification carrying that id plus the
  /// shared [agentNotification] marker. Every day-agent service provider wires
  /// this callback identically via `persistedStateChangedNotifier`, so the
  /// assertion is factored out here.
  void expectPersistedStateNotification({
    required void Function(String)? callback,
    required MockUpdateNotifications notifications,
    required String agentId,
  }) {
    expect(callback, isNotNull);
    callback!(agentId);
    verify(
      () => notifications.notifyUiOnly({agentId, agentNotification}),
    ).called(1);
  }

  test('dayPlannerChatServiceProvider stores a turn through the sync '
      'service and wakes the day through the orchestrator', () async {
    final dayAgentService = MockDayAgentService();
    final syncService = MockAgentSyncService();
    final orchestrator = MockWakeOrchestrator();
    final notifications = MockUpdateNotifications();
    const agentId = 'day_agent:dayplan-2026-06-08';
    when(
      () => dayAgentService.getOrCreateDayAgentForDate(any()),
    ).thenAnswer(
      (_) async => makeTestIdentity(id: agentId, agentId: agentId),
    );
    when(() => syncService.upsertEntity(any())).thenAnswer((_) async {});
    when(
      () => orchestrator.enqueueManualWake(
        agentId: any(named: 'agentId'),
        reason: any(named: 'reason'),
        triggerTokens: any(named: 'triggerTokens'),
        workspaceKey: any(named: 'workspaceKey'),
        supersede: any(named: 'supersede'),
        initiator: any(named: 'initiator'),
      ),
    ).thenReturn('run-1');
    when(() => orchestrator.runCompletions).thenAnswer(
      (_) => Stream.value(
        const WakeRunCompletion(
          runKey: 'run-1',
          status: WakeRunStatus.completed,
        ),
      ),
    );
    final container = buildContainer([
      dayAgentServiceProvider.overrideWithValue(dayAgentService),
      agentSyncServiceProvider.overrideWithValue(syncService),
      wakeOrchestratorProvider.overrideWithValue(orchestrator),
      updateNotificationsProvider.overrideWithValue(notifications),
    ]);

    await container
        .read(dayPlannerChatServiceProvider)
        .send(day: DateTime(2026, 6, 8), text: 'Plan the launch');

    verify(() => syncService.upsertEntity(any())).called(2);
    verify(() => notifications.notifyUiOnly(any())).called(1);
    verify(
      () => orchestrator.enqueueManualWake(
        agentId: agentId,
        reason: any(named: 'reason'),
        triggerTokens: any(named: 'triggerTokens'),
        workspaceKey: any(named: 'workspaceKey'),
        supersede: any(named: 'supersede'),
        initiator: any(named: 'initiator'),
      ),
    ).called(1);
  });

  group('dayAgentServiceProvider', () {
    test('wires dependencies and persisted-state notifications', () {
      final agentService = MockAgentService();
      final repository = MockAgentRepository();
      final orchestrator = MockWakeOrchestrator();
      final syncService = MockAgentSyncService();
      final templateService = MockAgentTemplateService();
      final domainLogger = MockDomainLogger();
      final notifications = MockUpdateNotifications();
      final container = buildContainer([
        agentServiceProvider.overrideWithValue(agentService),
        agentRepositoryProvider.overrideWithValue(repository),
        wakeOrchestratorProvider.overrideWithValue(orchestrator),
        agentSyncServiceProvider.overrideWithValue(syncService),
        agentTemplateServiceProvider.overrideWithValue(templateService),
        domainLoggerProvider.overrideWithValue(domainLogger),
        updateNotificationsProvider.overrideWithValue(notifications),
      ]);

      final service = container.read(dayAgentServiceProvider);

      expect(service.agentService, same(agentService));
      expect(service.repository, same(repository));
      expect(service.orchestrator, same(orchestrator));
      expect(service.syncService, same(syncService));
      expect(service.templateService, same(templateService));
      expect(service.domainLogger, same(domainLogger));

      expectPersistedStateNotification(
        callback: service.onPersistedStateChanged,
        notifications: notifications,
        agentId: 'day-agent-001',
      );
    });

    test('wires the orchestrator coordinator-work probe', () async {
      final agentService = MockAgentService();
      final repository = MockAgentRepository();
      final syncService = MockAgentSyncService();
      final queue = WakeQueue();
      final runner = WakeRunner();
      final orchestrator = WakeOrchestrator(
        domainLogger: MockDomainLogger(),
        repository: repository,
        queue: queue,
        runner: runner,
      );
      final digestRecordId = scheduledWakeRecordId(
        dailyOsPlannerAgentId,
        workspaceKey: coordinatorDigestWorkspaceKey,
      );
      when(
        () => agentService.getAgent(dailyOsPlannerAgentId),
      ).thenAnswer(
        (_) async => makeTestIdentity(
          id: dailyOsPlannerAgentId,
          agentId: dailyOsPlannerAgentId,
          kind: AgentKinds.dayAgent,
        ),
      );
      when(() => repository.getEntity(digestRecordId)).thenAnswer(
        (_) async => AgentDomainEntity.scheduledWake(
          id: digestRecordId,
          agentId: dailyOsPlannerAgentId,
          scheduledAt: DateTime(2026, 8, 3, 6),
          status: ScheduledWakeStatus.consumed,
          reason: dayAgentDigestReason,
          updatedAt: DateTime(2026, 8, 3, 6),
          vectorClock: null,
          workspaceKey: coordinatorDigestWorkspaceKey,
        ),
      );
      when(
        () => repository.getMessagesByKind(
          dailyOsPlannerAgentId,
          AgentMessageKind.system,
        ),
      ).thenAnswer((_) async => []);
      when(() => syncService.upsertEntity(any())).thenAnswer((_) async {});
      queue.enqueue(
        WakeJob(
          runKey: 'digest-run',
          agentId: dailyOsPlannerAgentId,
          reason: dayAgentDigestReason,
          triggerTokens: const {'digest'},
          createdAt: DateTime(2026, 8, 3, 6),
          workspaceKey: coordinatorDigestWorkspaceKey,
        ),
      );
      addTearDown(() async {
        await orchestrator.stop();
        runner.dispose();
      });
      final container = buildContainer([
        agentServiceProvider.overrideWithValue(agentService),
        agentRepositoryProvider.overrideWithValue(repository),
        wakeOrchestratorProvider.overrideWithValue(orchestrator),
        agentSyncServiceProvider.overrideWithValue(syncService),
        agentTemplateServiceProvider.overrideWithValue(
          MockAgentTemplateService(),
        ),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
        updateNotificationsProvider.overrideWithValue(
          MockUpdateNotifications(),
        ),
      ]);

      await withClock(
        Clock.fixed(DateTime(2026, 8, 3, 8)),
        container.read(dayAgentServiceProvider).ensureCoordinatorDigestWake,
      );

      verifyNever(() => syncService.upsertEntity(any()));
    });
  });

  group('dayAgentPlanServiceProvider', () {
    test('wires dependencies and persisted-state notifications', () {
      final repository = MockAgentRepository();
      final syncService = MockAgentSyncService();
      final journalDb = MockJournalDb();
      final domainLogger = MockDomainLogger();
      final notifications = MockUpdateNotifications();
      final container = buildContainer([
        agentRepositoryProvider.overrideWithValue(repository),
        agentSyncServiceProvider.overrideWithValue(syncService),
        journalDbProvider.overrideWithValue(journalDb),
        domainLoggerProvider.overrideWithValue(domainLogger),
        updateNotificationsProvider.overrideWithValue(notifications),
      ]);

      final service = container.read(dayAgentPlanServiceProvider);

      expect(service.agentRepository, same(repository));
      expect(service.syncService, same(syncService));
      expect(service.journalDb, same(journalDb));
      expect(service.domainLogger, same(domainLogger));

      expectPersistedStateNotification(
        callback: service.onPersistedStateChanged,
        notifications: notifications,
        agentId: 'dayplan-2026-05-25',
      );
    });
  });

  group('dayAgentWeekContextServiceProvider', () {
    test('wires dependencies and persisted-state notifications', () {
      final repository = MockAgentRepository();
      final syncService = MockAgentSyncService();
      final journalDb = MockJournalDb();
      final domainLogger = MockDomainLogger();
      final notifications = MockUpdateNotifications();
      final container = buildContainer([
        agentRepositoryProvider.overrideWithValue(repository),
        agentSyncServiceProvider.overrideWithValue(syncService),
        journalDbProvider.overrideWithValue(journalDb),
        domainLoggerProvider.overrideWithValue(domainLogger),
        updateNotificationsProvider.overrideWithValue(notifications),
      ]);

      final service = container.read(dayAgentWeekContextServiceProvider);

      expect(service.agentRepository, same(repository));
      expect(service.syncService, same(syncService));
      expect(service.journalDb, same(journalDb));
      expect(service.domainLogger, same(domainLogger));
      // No injected resolver: production resolves category names through the
      // getIt-guarded EntitiesCacheService lookup.
      expect(service.categoryNameResolver, isNull);

      expectPersistedStateNotification(
        callback: service.onPersistedStateChanged,
        notifications: notifications,
        agentId: 'daily_os_planner',
      );
    });
  });

  group('dayAgentCaptureServiceProvider', () {
    test('wires dependencies and persisted-state notifications', () async {
      final repository = MockAgentRepository();
      final syncService = MockAgentSyncService();
      final journalDb = MockJournalDb();
      final journalRepository = MockJournalRepository();
      final fts5Db = MockFts5Db();
      final orchestrator = MockWakeOrchestrator();
      final domainLogger = MockDomainLogger();
      final taskAgentService = MockTaskAgentService();
      final notifications = MockUpdateNotifications();
      final outbox = MockDayProcessingOutboxRepository();
      final runtime = MockDayProcessingRuntime();
      when(runtime.nudge).thenAnswer((_) async {});

      // Fts5Db is resolved through getIt rather than a Riverpod provider.
      await setUpTestGetIt(
        additionalSetup: () {
          getIt.registerSingleton<Fts5Db>(fts5Db);
        },
      );
      addTearDown(tearDownTestGetIt);

      final container = buildContainer([
        agentRepositoryProvider.overrideWithValue(repository),
        agentSyncServiceProvider.overrideWithValue(syncService),
        journalDbProvider.overrideWithValue(journalDb),
        journalRepositoryProvider.overrideWithValue(journalRepository),
        wakeOrchestratorProvider.overrideWithValue(orchestrator),
        domainLoggerProvider.overrideWithValue(domainLogger),
        taskAgentServiceProvider.overrideWithValue(taskAgentService),
        updateNotificationsProvider.overrideWithValue(notifications),
        dayProcessingOutboxRepositoryProvider.overrideWithValue(outbox),
        dayProcessingRuntimeProvider.overrideWithValue(runtime),
      ]);

      final service = container.read(dayAgentCaptureServiceProvider);

      expect(service.agentRepository, same(repository));
      expect(service.syncService, same(syncService));
      expect(service.journalDb, same(journalDb));
      expect(service.journalRepository, same(journalRepository));
      expect(service.fts5Db, same(fts5Db));
      expect(service.outbox, same(outbox));
      expect(service.domainLogger, same(domainLogger));
      expect(service.taskAgentService, same(taskAgentService));

      // The nudge closure defers the runtime read (provider-cycle guard);
      // invoking it must poke the runtime's drain.
      service.nudgeProcessing!();
      verify(runtime.nudge).called(1);

      expectPersistedStateNotification(
        callback: service.onPersistedStateChanged,
        notifications: notifications,
        agentId: 'capture-2026-05-25',
      );
    });

    test(
      'production provider createTaskFromPhrase assigns category default agent',
      () async {
        final repository = MockAgentRepository();
        final syncService = MockAgentSyncService();
        final journalDb = MockJournalDb();
        final journalRepository = MockJournalRepository();
        final fts5Db = MockFts5Db();
        final orchestrator = MockWakeOrchestrator();
        final domainLogger = MockDomainLogger();
        final taskAgentService = MockTaskAgentService();
        final notifications = MockUpdateNotifications();
        final persistenceLogic = MockPersistenceLogic();
        final outbox = MockDayProcessingOutboxRepository();

        await setUpTestGetIt(
          additionalSetup: () {
            getIt
              ..registerSingleton<Fts5Db>(fts5Db)
              ..registerSingleton<PersistenceLogic>(persistenceLogic);
          },
        );
        addTearDown(tearDownTestGetIt);

        const agentId = 'day-agent-001';
        final identity = makeTestIdentity(
          id: agentId,
          agentId: agentId,
          kind: AgentKinds.dayAgent,
          allowedCategoryIds: {'work'},
        );
        final category = EntityDefinition.categoryDefinition(
          id: 'work',
          createdAt: DateTime(2026, 5, 25, 8),
          updatedAt: DateTime(2026, 5, 25, 8),
          name: 'Work',
          vectorClock: null,
          private: false,
          active: true,
          defaultProfileId: 'profile-work',
          defaultTemplateId: 'template-work',
        ) as CategoryDefinition;
        when(() => repository.getEntity(agentId)).thenAnswer(
          (_) async => identity,
        );
        when(() => journalDb.getCategoryById('work')).thenAnswer(
          (_) async => category,
        );
        when(
          () => persistenceLogic.createTaskEntry(
            data: any(named: 'data'),
            entryText: any(named: 'entryText'),
            categoryId: any(named: 'categoryId'),
          ),
        ).thenAnswer((invocation) async {
          final data = invocation.namedArguments[#data] as TaskData;
          final entryText = invocation.namedArguments[#entryText] as EntryText;
          final categoryId = invocation.namedArguments[#categoryId] as String?;
          return TestTaskFactory.create(
            id: 'created-task-001',
            title: data.title,
            plainText: entryText.plainText,
            categoryId: categoryId,
            estimate: data.estimate,
          );
        });
        when(
          () => taskAgentService.createTaskAgent(
            taskId: any(named: 'taskId'),
            templateId: any(named: 'templateId'),
            profileId: any(named: 'profileId'),
            setupOrigin: any(named: 'setupOrigin'),
            setupOriginEntityId: any(named: 'setupOriginEntityId'),
            allowedCategoryIds: any(named: 'allowedCategoryIds'),
          ),
        ).thenAnswer(
          (_) async => makeTestIdentity(
            id: 'task-agent-001',
            agentId: 'task-agent-001',
          ),
        );

        final container = buildContainer([
          agentRepositoryProvider.overrideWithValue(repository),
          agentSyncServiceProvider.overrideWithValue(syncService),
          journalDbProvider.overrideWithValue(journalDb),
          journalRepositoryProvider.overrideWithValue(journalRepository),
          wakeOrchestratorProvider.overrideWithValue(orchestrator),
          domainLoggerProvider.overrideWithValue(domainLogger),
          taskAgentServiceProvider.overrideWithValue(taskAgentService),
          updateNotificationsProvider.overrideWithValue(notifications),
          dayProcessingOutboxRepositoryProvider.overrideWithValue(outbox),
        ]);

        final result = await container
            .read(dayAgentCaptureServiceProvider)
            .executeTool(
              agentId: agentId,
              threadId: 'thread-001',
              runKey: 'run-key-001',
              toolName: DayAgentToolNames.createTaskFromPhrase,
              args: const {'phrase': 'Run provider test', 'category': 'work'},
            );

        expect(result.success, isTrue);
        expect(result.output, contains('"agentAssignmentStatus": "assigned"'));
        expect(result.output, contains('"agentAssigned": true'));
        expect(result.output, contains('"agentId": "task-agent-001"'));
        verify(
          () => taskAgentService.createTaskAgent(
            taskId: 'created-task-001',
            templateId: 'template-work',
            profileId: 'profile-work',
            setupOrigin: AgentInferenceSetupOrigin.categorySnapshot,
            setupOriginEntityId: 'work',
            allowedCategoryIds: {'work'},
          ),
        ).called(1);
      },
    );
  });

  group('dayAgentShutdownServiceProvider', () {
    test('wires the day, plan, triage and journal collaborators', () async {
      final dayAgentService = MockDayAgentService();
      final planService = MockDayAgentPlanService();
      final captureService = MockDayAgentCaptureService();
      final journalDb = MockJournalDb();
      await setUpTestGetIt(
        additionalSetup: () => getIt.registerSingleton<PersistenceLogic>(
          MockPersistenceLogic(),
        ),
      );
      addTearDown(tearDownTestGetIt);
      final planner = makeTestIdentity(agentId: 'planner');
      when(
        dayAgentService.getOrCreatePlannerAgent,
      ).thenAnswer((_) async => planner);
      when(
        () => dayAgentService.getDayAgentForDate(any()),
      ).thenAnswer((_) async => null);
      when(
        () => captureService.applyTriage(
          agentId: any(named: 'agentId'),
          taskId: any(named: 'taskId'),
          action: any(named: 'action'),
          deferTo: any(named: 'deferTo'),
        ),
      ).thenAnswer((_) async => throw StateError('unused result'));
      when(
        () => journalDb.getConfigFlag(enableEventsFlag),
      ).thenAnswer((_) async => true);
      when(
        () => journalDb.sortedCalendarEntries(
          rangeStart: any(named: 'rangeStart'),
          rangeEnd: any(named: 'rangeEnd'),
        ),
      ).thenAnswer((_) async => []);
      when(() => journalDb.basicLinksForEntryIds(any())).thenAnswer(
        (_) async => [],
      );
      when(() => journalDb.linksForEntryIds(any())).thenAnswer((_) async => []);
      when(() => journalDb.getTasksDueOn(any())).thenAnswer((_) async => []);
      when(
        () => journalDb.getTasksClosedSince(any()),
      ).thenAnswer((_) async => []);
      when(
        () => journalDb.getJournalEntitiesForIdsUnordered(any()),
      ).thenAnswer((_) async => []);
      final container = buildContainer([
        dayAgentServiceProvider.overrideWithValue(dayAgentService),
        dayAgentPlanServiceProvider.overrideWithValue(planService),
        dayAgentCaptureServiceProvider.overrideWithValue(captureService),
        agentRepositoryProvider.overrideWithValue(MockAgentRepository()),
        agentSyncServiceProvider.overrideWithValue(MockAgentSyncService()),
        agentTemplateServiceProvider.overrideWithValue(
          MockAgentTemplateService(),
        ),
        aiConfigRepositoryProvider.overrideWithValue(MockAiConfigRepository()),
        cloudInferenceRepositoryProvider.overrideWithValue(
          MockCloudInferenceRepository(),
        ),
        journalDbProvider.overrideWithValue(journalDb),
      ]);

      final service = container.read(dayAgentShutdownServiceProvider);
      await expectLater(
        service.recordCarryoverDecision(
          forDate: DateTime(2026, 10, 3),
          taskId: 'task-1',
          action: CarryoverAction.drop,
        ),
        throwsStateError,
      );
      final day = await service.shutdownDay(DateTime(2026, 10, 3));

      verify(
        () => captureService.applyTriage(
          agentId: 'planner',
          taskId: 'task-1',
          action: 'drop',
        ),
      ).called(1);
      // The events flag is read from the journal the provider was given.
      verify(() => journalDb.getConfigFlag(enableEventsFlag)).called(1);
      expect(day.completed, isEmpty);
    });
  });

  group('dayAgentProvider', () {
    test('fetches the day agent for the normalized local day', () async {
      final service = MockDayAgentService();
      final notifications = UpdateNotifications();
      final requestedDate = DateTime(2026, 5, 25, 9, 30);
      final identity = makeTestIdentity(
        id: 'day-agent-001',
        agentId: 'day-agent-001',
        kind: AgentKinds.dayAgent,
      );
      when(
        () => service.getDayAgentForDate(requestedDate),
      ).thenAnswer((_) async => identity);
      final container = buildContainer([
        dayAgentServiceProvider.overrideWithValue(service),
        updateNotificationsProvider.overrideWithValue(notifications),
      ]);

      final result = await container.read(
        dayAgentProvider(requestedDate).future,
      );

      expect(result, identity);
      verify(() => service.getDayAgentForDate(requestedDate)).called(1);
    });

    test('propagates null when no day agent exists for the date', () async {
      final service = MockDayAgentService();
      final notifications = UpdateNotifications();
      final requestedDate = DateTime(2026, 5, 25, 9, 30);
      when(
        () => service.getDayAgentForDate(requestedDate),
      ).thenAnswer((_) async => null);
      final container = buildContainer([
        dayAgentServiceProvider.overrideWithValue(service),
        updateNotificationsProvider.overrideWithValue(notifications),
      ]);

      final result = await container.read(
        dayAgentProvider(requestedDate).future,
      );

      expect(result, isNull);
      verify(() => service.getDayAgentForDate(requestedDate)).called(1);
    });
  });

  group('draftedPlanForDateProvider', () {
    test('returns null when no day agent exists', () async {
      final service = MockDayAgentService();
      final planService = MockDayAgentPlanService();
      final notifications = UpdateNotifications();
      final date = DateTime(2026, 5, 25, 9);
      when(
        () => service.getDayAgentForDate(date),
      ).thenAnswer((_) async => null);
      final container = buildContainer([
        dayAgentServiceProvider.overrideWithValue(service),
        dayAgentPlanServiceProvider.overrideWithValue(planService),
        updateNotificationsProvider.overrideWithValue(notifications),
      ]);

      final result = await container.read(
        draftedPlanForDateProvider(date).future,
      );

      expect(result, isNull);
      verifyNever(
        () => planService.draftPlanForDay(
          agentId: any(named: 'agentId'),
          dayId: any(named: 'dayId'),
        ),
      );
    });

    test('loads the drafted plan for the active day agent', () async {
      final service = MockDayAgentService();
      final planService = MockDayAgentPlanService();
      final notifications = UpdateNotifications();
      final date = DateTime(2026, 5, 25, 9);
      final agent = makeTestIdentity(
        id: 'day-agent-001',
        agentId: 'day-agent-001',
        kind: AgentKinds.dayAgent,
      );
      final plan = AgentDomainEntity.dayPlan(
        id: 'day_agent_plan:dayplan-2026-05-25',
        agentId: 'day-agent-001',
        dayId: 'dayplan-2026-05-25',
        planDate: DateTime(2026, 5, 25),
        data: DayPlanData(
          planDate: DateTime(2026, 5, 25),
          status: const DayPlanStatus.draft(),
        ),
        createdAt: DateTime(2026, 5, 25, 8),
        updatedAt: DateTime(2026, 5, 25, 8),
        vectorClock: null,
      ) as DayPlanEntity;
      when(
        () => service.getDayAgentForDate(date),
      ).thenAnswer((_) async => agent);
      when(
        () => planService.draftPlanForDay(
          agentId: 'day-agent-001',
          dayId: 'dayplan-2026-05-25',
        ),
      ).thenAnswer((_) async => plan);
      final container = buildContainer([
        dayAgentServiceProvider.overrideWithValue(service),
        dayAgentPlanServiceProvider.overrideWithValue(planService),
        updateNotificationsProvider.overrideWithValue(notifications),
      ]);

      final result = await container.read(
        draftedPlanForDateProvider(date).future,
      );

      expect(result, plan);
      verify(
        () => planService.draftPlanForDay(
          agentId: 'day-agent-001',
          dayId: 'dayplan-2026-05-25',
        ),
      ).called(1);
    });
  });
}
