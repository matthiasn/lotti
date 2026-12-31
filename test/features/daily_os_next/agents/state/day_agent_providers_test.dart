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
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart';
import 'package:lotti/features/agents/wake/wake_queue.dart';
import 'package:lotti/features/agents/wake/wake_runner.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_providers.dart';
import 'package:lotti/features/daily_os_next/services/day_recap_keeper.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  /// Builds a [ProviderContainer] with [overrides], disposed automatically
  /// at test teardown — shared by every provider-wiring test below.
  ProviderContainer buildContainer(List<Override> overrides) {
    final container = ProviderContainer(
      overrides: withServiceOverrides([
        dayRecapKeeperProvider.overrideWithValue(MockDayRecapKeeper()),
        ...overrides,
      ]),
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
    test('wires the journal and logger it reads the corpus through', () async {
      final journalDb = MockJournalDb();
      final domainLogger = MockDomainLogger();
      when(() => journalDb.getTasksDueOnOrBefore(any())).thenAnswer(
        (_) async => const <Task>[],
      );
      when(
        () => journalDb.getOpenTasksForDayAgentCorpus(
          categoryIds: any(named: 'categoryIds'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => const <Task>[]);

      // Fts5Db is resolved through getIt rather than a Riverpod provider.
      await setUpTestGetIt(
        additionalSetup: () {
          getIt.registerSingleton<Fts5Db>(MockFts5Db());
        },
      );
      addTearDown(tearDownTestGetIt);

      final container = buildContainer([
        agentRepositoryProvider.overrideWithValue(MockAgentRepository()),
        journalDbProvider.overrideWithValue(journalDb),
        domainLoggerProvider.overrideWithValue(domainLogger),
      ]);

      final service = container.read(dayAgentCaptureServiceProvider);
      await service.buildTaskCorpusSnapshot(
        allowedCategoryIds: {'work'},
        day: DateTime(2026, 5, 25),
      );

      expect(service.domainLogger, same(domainLogger));
      verify(
        () => journalDb.getOpenTasksForDayAgentCorpus(
          categoryIds: any(named: 'categoryIds'),
          limit: any(named: 'limit'),
        ),
      ).called(1);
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

  test('a planned block becomes a planned event at its time, in its '
      'category', () async {
    final persistence = MockPersistenceLogic();
    final start = DateTime(2026, 6, 8, 18);
    final end = DateTime(2026, 6, 8, 19);
    Future<JournalEvent?> create() => persistence.createEventEntry(
      data: any(named: 'data'),
      entryText: any(named: 'entryText'),
      categoryId: 'life',
      dateFrom: start,
      dateTo: end,
    );
    // No category, so no agent is looked for.
    when(create).thenAnswer((_) async => testRehearsalEvent);
    final container = buildContainer([
      persistenceLogicProvider.overrideWithValue(persistence),
      eventAgentServiceProvider.overrideWithValue(MockEventAgentService()),
      domainLoggerProvider.overrideWithValue(MockDomainLogger()),
    ]);

    final event = await container.read(dayAgentEventFactoryProvider)(
      title: 'Walk along the ice shelf',
      categoryId: 'life',
      start: start,
      end: end,
    );

    expect(event, testRehearsalEvent);
    final data =
        verify(
              () => persistence.createEventEntry(
                data: captureAny(named: 'data'),
                entryText: any(named: 'entryText'),
                categoryId: 'life',
                dateFrom: start,
                dateTo: end,
              ),
            ).captured.single
            as EventData;
    expect(data.title, 'Walk along the ice shelf');
    expect(data.status, EventStatus.planned);

    // One that could not be created starts no agent and is null.
    when(create).thenAnswer((_) async => null);
    expect(
      await container.read(dayAgentEventFactoryProvider)(
        title: 'Walk along the ice shelf',
        categoryId: 'life',
        start: start,
        end: end,
      ),
      isNull,
    );
  });
}
