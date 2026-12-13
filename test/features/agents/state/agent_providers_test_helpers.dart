import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/agent_runtime_registry.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/agents/state/project_agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart';
import 'package:lotti/features/agents/wake/wake_queue.dart';
import 'package:lotti/features/agents/wake/wake_runner.dart';
import 'package:lotti/features/agents/workflow/task_agent_workflow.dart';
import 'package:lotti/features/ai/backfill/inference_backfill_queue.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/daily_os_next/agents/state/daily_os_runtime_maintenance.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_providers.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_workflow_providers.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart';
import 'package:lotti/features/sync/state/agent_sync_attachment.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart'
    show
        domainLoggerProvider,
        journalDbProvider,
        outboxServiceProvider,
        syncDatabaseProvider;
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/logging_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../ui/ai_summary_card/test_bench.dart';

// ── Agent initialization provider test bench ────────────────────────────────

/// Collects all mocks needed for `agentInitializationProvider` tests and
/// provides a single [createContainer] method that wires them up.
///
/// Usage:
/// ```dart
/// late InitProviderBench bench;
///
/// setUp(() async {
///   bench = await InitProviderBench.create();
/// });
/// tearDown(tearDownTestGetIt);
/// ```
class InitProviderBench {
  new _({
    required this.mockService,
    required this.mockRepository,
    required this.mockOrchestrator,
    required this.mockWorkflow,
    required this.mockImproverWorkflow,
    required this.mockProjectWorkflow,
    required this.mockDayWorkflow,
    required this.mockTaskAgentService,
    required this.mockTaskAgentRetirement,
    required this.mockProjectAgentService,
    required this.mockDayAgentService,
    required this.mockTemplateService,
    required this.mockAiConfigRepo,
    required this.mockScheduledWakeManager,
    required this.mockProjectActivityMonitor,
    required this.mockProjectRepository,
    required this.mockSoulDocumentService,
    required this.mockSyncService,
    required this.mockOutboxService,
    required this.mockTaskConfirmations,
    required this.mockProjectConfirmations,
    required this.mockEventConfirmations,
    required this.mockEventAgentService,
    required this.backfillQueue,
  });

  /// Creates a fully-stubbed bench.  Calls [setUpTestGetIt] internally, so
  /// callers must call [tearDownTestGetIt] in their own tearDown.
  static Future<InitProviderBench> create() async {
    await setUpTestGetIt();

    final bench = InitProviderBench._(
      mockService: MockAgentService(),
      mockRepository: MockAgentRepository(),
      mockOrchestrator: MockWakeOrchestrator(),
      mockWorkflow: MockTaskAgentWorkflow(),
      mockImproverWorkflow: MockImproverAgentWorkflow(),
      mockProjectWorkflow: MockProjectAgentWorkflow(),
      mockDayWorkflow: MockDayAgentWorkflow(),
      mockTaskAgentService: MockTaskAgentService(),
      mockTaskAgentRetirement: MockTaskAgentRetirement(),
      mockProjectAgentService: MockProjectAgentService(),
      mockDayAgentService: MockDayAgentService(),
      mockTemplateService: MockAgentTemplateService(),
      mockAiConfigRepo: MockAiConfigRepository(),
      mockScheduledWakeManager: MockScheduledWakeManager(),
      mockProjectActivityMonitor: MockProjectActivityMonitor(),
      mockProjectRepository: MockProjectRepository(),
      mockSoulDocumentService: MockSoulDocumentService(),
      mockSyncService: MockAgentSyncService(),
      mockOutboxService: MockOutboxService(),
      mockTaskConfirmations: MockChangeSetConfirmationService(),
      mockProjectConfirmations: MockChangeSetConfirmationService(),
      mockEventConfirmations: MockChangeSetConfirmationService(),
      mockEventAgentService: MockEventAgentService(),
      backfillQueue: RecordingBackfillQueue(),
    ).._stubDefaults();
    return bench;
  }

  final MockAgentService mockService;

  /// The event agents' restore pass; restores none by default.
  final MockEventAgentService mockEventAgentService;

  /// Records the events whose media the start catches up.
  final RecordingBackfillQueue backfillQueue;
  final MockAgentRepository mockRepository;
  final MockWakeOrchestrator mockOrchestrator;
  final MockTaskAgentWorkflow mockWorkflow;
  final MockImproverAgentWorkflow mockImproverWorkflow;
  final MockProjectAgentWorkflow mockProjectWorkflow;
  final MockDayAgentWorkflow mockDayWorkflow;
  final MockTaskAgentService mockTaskAgentService;

  /// The task service's retirement pass: the wake gate keeps every agent
  /// unless a test says otherwise.
  final MockTaskAgentRetirement mockTaskAgentRetirement;
  final MockProjectAgentService mockProjectAgentService;
  final MockDayAgentService mockDayAgentService;
  final MockAgentTemplateService mockTemplateService;
  final MockAiConfigRepository mockAiConfigRepo;
  final MockScheduledWakeManager mockScheduledWakeManager;
  final MockProjectActivityMonitor mockProjectActivityMonitor;
  final MockProjectRepository mockProjectRepository;
  final MockSoulDocumentService mockSoulDocumentService;
  final MockAgentSyncService mockSyncService;

  /// Receives the wake coordinator's broadcasts.
  final MockOutboxService mockOutboxService;

  /// The task, project and event agents' confirmations, whose interrupted
  /// dispatches initialization resumes.
  final MockChangeSetConfirmationService mockTaskConfirmations;
  final MockChangeSetConfirmationService mockProjectConfirmations;
  final MockChangeSetConfirmationService mockEventConfirmations;

  void _stubDefaults() {
    when(() => mockOrchestrator.start(any())).thenAnswer((_) async {});
    when(mockOrchestrator.restoreWakeIntents).thenAnswer((_) async => 0);
    when(mockOrchestrator.stop).thenAnswer((_) async {});
    when(mockTaskAgentService.restoreSubscriptions).thenAnswer((_) async {});
    // Startup hands category-switched-off task agents back first; none here.
    when(() => mockTaskAgentService.agentService).thenReturn(mockService);
    when(
      () => mockService.listAgents(lifecycle: AgentLifecycle.dormant),
    ).thenAnswer((_) async => const []);
    when(
      () => mockTaskAgentService.retirement,
    ).thenReturn(mockTaskAgentRetirement);
    when(
      () => mockTaskAgentRetirement.retireIfSuperseded(any()),
    ).thenAnswer((_) async => false);
    when(
      () => mockTaskAgentRetirement.retireSuperseded(any()),
    ).thenAnswer((_) async => const <String>{});
    when(mockProjectAgentService.restoreSubscriptions).thenAnswer((_) async {});
    when(
      mockEventAgentService.restoreSubscriptions,
    ).thenAnswer((_) async => const <String>{});
    when(mockDayAgentService.restoreSubscriptions).thenAnswer((_) async {});
    when(mockTemplateService.seedDefaults).thenAnswer((_) async {});
    when(mockSoulDocumentService.seedDefaults).thenAnswer((_) async {});
    when(
      () => mockTemplateService.getTemplateForAgent(any()),
    ).thenAnswer((_) async => null);
    when(mockRepository.abandonOrphanedWakeRuns).thenAnswer((_) async => 0);
    when(
      () => mockRepository.getLinksFrom(any(), type: any(named: 'type')),
    ).thenAnswer((_) async => []);
    when(
      () => mockProjectRepository.getProjectForTask(any()),
    ).thenAnswer((_) async => null);
    when(mockScheduledWakeManager.start).thenReturn(null);
    when(mockScheduledWakeManager.stop).thenReturn(null);
    when(mockProjectActivityMonitor.start).thenReturn(null);
    when(mockProjectActivityMonitor.stop).thenAnswer((_) async {});
    when(mockTaskConfirmations.resumeInterrupted).thenAnswer((_) async {});
    when(mockProjectConfirmations.resumeInterrupted).thenAnswer((_) async {});
    when(mockEventConfirmations.resumeInterrupted).thenAnswer((_) async {});
    // Profile seeding stubs.
    when(
      () => mockAiConfigRepo.getConfigById(any()),
    ).thenAnswer((_) async => null);
    when(() => mockAiConfigRepo.saveConfig(any())).thenAnswer((_) async {});
    // Model prepopulation stubs (backfill + stale removal).
    when(
      () => mockAiConfigRepo.getConfigsByType(any()),
    ).thenAnswer((_) async => []);
    when(
      () => mockAiConfigRepo.deleteConfig(any()),
    ).thenAnswer((_) async {});
  }

  /// Creates a [ProviderContainer] with all mocks wired in.
  ProviderContainer createContainer({
    DomainLogger? testDomainLogger,
    List<AgentRuntimeMaintenance> Function(Ref)? runtimeMaintenance,
    SyncEventProcessor? syncEventProcessor,
    TaskAgentWorkflow Function(Ref)? taskAgentWorkflow,
  }) {
    final container = ProviderContainer(
      overrides: withServiceOverrides([
        agentServiceProvider.overrideWithValue(mockService),
        agentRepositoryProvider.overrideWithValue(mockRepository),
        wakeOrchestratorProvider.overrideWithValue(mockOrchestrator),
        if (taskAgentWorkflow != null)
          taskAgentWorkflowProvider.overrideWith(taskAgentWorkflow)
        else
          taskAgentWorkflowProvider.overrideWithValue(mockWorkflow),
        improverAgentWorkflowProvider.overrideWithValue(mockImproverWorkflow),
        projectAgentWorkflowProvider.overrideWithValue(mockProjectWorkflow),
        dayAgentWorkflowProvider.overrideWithValue(mockDayWorkflow),
        taskAgentServiceProvider.overrideWithValue(mockTaskAgentService),
        projectAgentServiceProvider.overrideWithValue(
          mockProjectAgentService,
        ),
        dayAgentServiceProvider.overrideWithValue(mockDayAgentService),
        eventAgentServiceProvider.overrideWithValue(mockEventAgentService),
        inferenceBackfillQueueProvider.overrideWith(() => backfillQueue),
        // Mirror buildProviderOverrides: Daily OS plugs its agent kind into the
        // shared runtime through these registries rather than being imported by
        // it. Left un-overridden, the runtime would have no day kind at all and
        // every day-agent assertion below would pass vacuously.
        agentWakeRunnersProvider.overrideWith(
          (ref) => ref.watch(dayAgentWakeRunnersProvider),
        ),
        agentRuntimeMaintenanceProvider.overrideWith(
          runtimeMaintenance ??
              (ref) => ref.watch(dailyOsRuntimeMaintenanceProvider),
        ),
        projectRepositoryProvider.overrideWithValue(mockProjectRepository),
        changeSetConfirmationServiceProvider.overrideWithValue(
          mockTaskConfirmations,
        ),
        projectChangeSetConfirmationServiceProvider.overrideWithValue(
          mockProjectConfirmations,
        ),
        eventChangeSetConfirmationServiceProvider.overrideWithValue(
          mockEventConfirmations,
        ),
        agentTemplateServiceProvider.overrideWithValue(mockTemplateService),
        soulDocumentServiceProvider.overrideWithValue(
          mockSoulDocumentService,
        ),
        agentSyncServiceProvider.overrideWithValue(mockSyncService),
        outboxServiceProvider.overrideWithValue(mockOutboxService),
        aiConfigRepositoryProvider.overrideWithValue(mockAiConfigRepo),
        scheduledWakeManagerProvider.overrideWithValue(
          mockScheduledWakeManager,
        ),
        projectActivityMonitorProvider.overrideWithValue(
          mockProjectActivityMonitor,
        ),
        if (testDomainLogger != null)
          domainLoggerProvider.overrideWithValue(testDomainLogger),
        if (syncEventProcessor != null)
          agentSyncAttachmentProvider.overrideWithValue(
            SyncEventProcessorAgentAttachment(syncEventProcessor),
          ),
      ]),
    );
    addTearDown(container.dispose);
    return container;
  }

  /// Reads [agentInitializationProvider] with a keep-alive subscription.
  ///
  /// Returns the subscription so tests can close it explicitly if needed
  /// (e.g. to test disposal behaviour).
  Future<ProviderSubscription<AsyncValue<void>>> initAndSubscribe(
    ProviderContainer container,
  ) async {
    final sub = container.listen(
      agentInitializationProvider,
      (_, _) {},
    );
    addTearDown(sub.close);
    await container.read(agentInitializationProvider.future);
    return sub;
  }

  /// Captures the [WakeExecutor] set on the mock orchestrator.
  ///
  /// Must be called *before* reading the init provider so that the setter
  /// stub is already in place when the provider runs.
  WakeExecutorCapture captureWakeExecutor() {
    WakeExecutor? captured;
    when(() => mockOrchestrator.wakeExecutor = any()).thenAnswer((inv) {
      captured = inv.positionalArguments[0] as WakeExecutor?;
      return null;
    });
    return WakeExecutorCapture._(() => captured);
  }
}

/// Holds a lazy reference to the [WakeExecutor] captured during init.
class WakeExecutorCapture {
  new _(this._getter);

  final WakeExecutor? Function() _getter;

  WakeExecutor get executor {
    final e = _getter();
    if (e == null) {
      throw StateError(
        'WakeExecutor has not been captured yet. '
        'Make sure agentInitializationProvider has been read.',
      );
    }
    return e;
  }
}

// ── Template / evolution container helpers ───────────────────────────────────

/// Creates a [ProviderContainer] wired for template-provider tests.
ProviderContainer createTemplateContainer({
  required MockAgentTemplateService mockTemplateService,
  required MockAgentService mockService,
  required MockAgentRepository mockRepository,
}) {
  final container = ProviderContainer(
    overrides: withServiceOverrides([
      agentTemplateServiceProvider.overrideWithValue(mockTemplateService),
      agentServiceProvider.overrideWithValue(mockService),
      agentRepositoryProvider.overrideWithValue(mockRepository),
    ]),
  );
  addTearDown(container.dispose);
  return container;
}

// ── Update-stream refetch test helper ───────────────────────────────────────

/// Sets up [UpdateNotifications] in GetIt with a broadcast controller and
/// returns a [ProviderContainer] that includes the given extra overrides.
///
/// Callers should [addTearDown] the returned controller.
Future<
  ({ProviderContainer container, StreamController<Set<String>> controller})
>
setUpUpdateStreamTest({
  ProviderContainer Function()? containerFactory,
}) async {
  final controller = StreamController<Set<String>>.broadcast();
  addTearDown(controller.close);

  final mockNotifications = MockUpdateNotifications();
  when(
    () => mockNotifications.updateStream,
  ).thenAnswer((_) => controller.stream);
  when(
    () => mockNotifications.localUpdateStream,
  ).thenAnswer((_) => const Stream.empty());

  await getIt.reset();
  getIt.registerSingleton<UpdateNotifications>(mockNotifications);
  addTearDown(getIt.reset);

  final container =
      containerFactory?.call() ??
      ProviderContainer(overrides: getItServiceOverrides());
  addTearDown(container.dispose);

  return (container: container, controller: controller);
}

// ── Token-usage container helpers ───────────────────────────────────────────

/// Creates a [ProviderContainer] with a mock repository pre-stubbed to return
/// [records] from `getTokenUsageForAgent` for the given [agentId].
ProviderContainer createAgentTokenContainer({
  required String agentId,
  required List<WakeTokenUsageEntity> records,
}) {
  final repo = MockAgentRepository();
  when(
    () => repo.getTokenUsageForAgent(agentId, limit: any(named: 'limit')),
  ).thenAnswer((_) async => records);

  final container = ProviderContainer(
    overrides: withServiceOverrides([
      agentRepositoryProvider.overrideWithValue(repo),
      agentUpdateStreamProvider.overrideWith(
        (ref, agentId) => const Stream.empty(),
      ),
    ]),
  );
  addTearDown(container.dispose);
  return container;
}

/// Creates a [ProviderContainer] with a mock repository pre-stubbed to return
/// [records] from `getTokenUsageForTemplate` for the given [templateId].
ProviderContainer createTemplateTokenContainer({
  required String templateId,
  required List<WakeTokenUsageEntity> records,
}) {
  final repo = MockAgentRepository();
  when(
    () => repo.getTokenUsageForTemplate(
      templateId,
      limit: any(named: 'limit'),
    ),
  ).thenAnswer((_) async => records);

  final container = ProviderContainer(
    overrides: withServiceOverrides([
      agentRepositoryProvider.overrideWithValue(repo),
      agentUpdateStreamProvider.overrideWith(
        (ref, agentId) => const Stream.empty(),
      ),
    ]),
  );
  addTearDown(container.dispose);
  return container;
}

// ── Wake coordinator container ──────────────────────────────────────────────

/// Creates a [ProviderContainer] for `agentWakeCoordinatorProvider`.
ProviderContainer createCoordinatorContainer({
  required MockAgentRepository mockRepo,
  required MockJournalDb mockDb,
  required MockOutboxService mockOutbox,
  required MockSyncDatabase mockSyncDb,
}) {
  final container = ProviderContainer(
    overrides: withServiceOverrides([
      agentRepositoryProvider.overrideWithValue(mockRepo),
      journalDbProvider.overrideWithValue(mockDb),
      outboxServiceProvider.overrideWithValue(mockOutbox),
      syncDatabaseProvider.overrideWithValue(mockSyncDb),
      domainLoggerProvider.overrideWithValue(
        DomainLogger(loggingService: LoggingService()),
      ),
    ]),
  );
  addTearDown(container.dispose);
  return container;
}

// ── Task content checker container ──────────────────────────────────────────

/// Creates a [ProviderContainer] suitable for testing the `taskContentChecker`
/// callback on [WakeOrchestrator].
ProviderContainer createCheckerContainer({
  required MockAgentRepository mockRepo,
  required MockJournalDb mockDb,
}) {
  final runner = WakeRunner();
  addTearDown(runner.dispose);
  final container = ProviderContainer(
    overrides: withServiceOverrides([
      agentRepositoryProvider.overrideWithValue(mockRepo),
      wakeQueueProvider.overrideWithValue(WakeQueue()),
      wakeRunnerProvider.overrideWithValue(runner),
      domainLoggerProvider.overrideWithValue(
        DomainLogger(loggingService: LoggingService()),
      ),
      journalDbProvider.overrideWithValue(mockDb),
    ]),
  );
  addTearDown(container.dispose);
  return container;
}
