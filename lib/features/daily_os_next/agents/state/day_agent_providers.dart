import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_trigger_tokens.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/util/profile_resolver.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_wake_progress.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_directive_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_knowledge_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_shutdown_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_week_context_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_planner_chat_service.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_processing_runtime_provider.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/utils/consts.dart';

/// The Daily OS day-agent service.
final dayAgentServiceProvider = Provider<DayAgentService>(
  dayAgentService,
  name: 'dayAgentServiceProvider',
);
DayAgentService dayAgentService(Ref ref) {
  final notifications = ref.watch(updateNotificationsProvider);
  final orchestrator = ref.watch(wakeOrchestratorProvider);
  return DayAgentService(
    agentService: ref.watch(agentServiceProvider),
    repository: ref.watch(agentRepositoryProvider),
    orchestrator: orchestrator,
    syncService: ref.watch(agentSyncServiceProvider),
    templateService: ref.watch(agentTemplateServiceProvider),
    domainLogger: ref.watch(domainLoggerProvider),
    hasCoordinatorWork: () => orchestrator.hasPendingOrActiveWake(
      dailyOsPlannerAgentId,
      workspaceKey: coordinatorDigestWorkspaceKey,
    ),
    onPersistedStateChanged: persistedStateChangedNotifier(notifications),
  );
}

/// Each day's planning chat: the user's turns to that day's planner.
final dayPlannerChatServiceProvider = Provider<DayPlannerChatService>(
  (ref) => DayPlannerChatService(
    dayAgentService: ref.watch(dayAgentServiceProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    orchestrator: ref.watch(wakeOrchestratorProvider),
    notifications: ref.watch(updateNotificationsProvider),
  ),
  name: 'dayPlannerChatServiceProvider',
);

/// The Daily OS day-agent capture/reconcile service.
final dayAgentCaptureServiceProvider = Provider<DayAgentCaptureService>(
  dayAgentCaptureService,
  name: 'dayAgentCaptureServiceProvider',
);
DayAgentCaptureService dayAgentCaptureService(Ref ref) {
  final notifications = ref.watch(updateNotificationsProvider);
  return DayAgentCaptureService(
    agentRepository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    journalDb: ref.watch(journalDbProvider),
    journalRepository: ref.watch(journalRepositoryProvider),
    fts5Db: getIt<Fts5Db>(),
    outbox: ref.watch(dayProcessingOutboxRepositoryProvider),
    domainLogger: ref.watch(domainLoggerProvider),
    taskAgentService: ref.watch(taskAgentServiceProvider),
    onPersistedStateChanged: persistedStateChangedNotifier(notifications),
    // Deferred read: the runtime's executor depends on this service, so
    // resolving the runtime eagerly here would create a provider cycle.
    nudgeProcessing: () => unawaited(
      ref.read(dayProcessingRuntimeProvider).nudge(),
    ),
  );
}

/// The Daily OS day-directive service (ADR 0032 phase 3).
final dayAgentDirectiveServiceProvider = Provider<DayAgentDirectiveService>(
  dayAgentDirectiveService,
  name: 'dayAgentDirectiveServiceProvider',
);
DayAgentDirectiveService dayAgentDirectiveService(Ref ref) {
  final notifications = ref.watch(updateNotificationsProvider);
  return DayAgentDirectiveService(
    agentRepository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    domainLogger: ref.watch(domainLoggerProvider),
    onPersistedStateChanged: persistedStateChangedNotifier(notifications),
  );
}

/// The Daily OS durable-knowledge service (ADR 0022).
final dayAgentKnowledgeServiceProvider = Provider<DayAgentKnowledgeService>(
  dayAgentKnowledgeService,
  name: 'dayAgentKnowledgeServiceProvider',
);
DayAgentKnowledgeService dayAgentKnowledgeService(Ref ref) {
  final notifications = ref.watch(updateNotificationsProvider);
  return DayAgentKnowledgeService(
    agentRepository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    domainLogger: ref.watch(domainLoggerProvider),
    onPersistedStateChanged: persistedStateChangedNotifier(notifications),
  );
}

/// The Daily OS week-context service: lookback/lookahead prompt sections and
/// the `write_day_summary` tool backend.
final dayAgentWeekContextServiceProvider = Provider<DayAgentWeekContextService>(
  dayAgentWeekContextService,
  name: 'dayAgentWeekContextServiceProvider',
);
DayAgentWeekContextService dayAgentWeekContextService(Ref ref) {
  final notifications = ref.watch(updateNotificationsProvider);
  return DayAgentWeekContextService(
    agentRepository: ref.watch(agentRepositoryProvider),
    journalDb: ref.watch(journalDbProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    domainLogger: ref.watch(domainLoggerProvider),
    onPersistedStateChanged: persistedStateChangedNotifier(notifications),
  );
}

/// The Daily OS day-agent drafting service.
final dayAgentPlanServiceProvider = Provider<DayAgentPlanService>(
  dayAgentPlanService,
  name: 'dayAgentPlanServiceProvider',
);
DayAgentPlanService dayAgentPlanService(Ref ref) {
  final notifications = ref.watch(updateNotificationsProvider);
  return DayAgentPlanService(
    agentRepository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    journalDb: ref.watch(journalDbProvider),
    domainLogger: ref.watch(domainLoggerProvider),
    taskAgentService: ref.watch(taskAgentServiceProvider),
    onPersistedStateChanged: persistedStateChangedNotifier(notifications),
  );
}

/// The Daily OS Shutdown backend: day facts, reflection, carryover decisions
/// and the tomorrow note.
final dayAgentShutdownServiceProvider = Provider<DayAgentShutdownService>(
  dayAgentShutdownService,
  name: 'dayAgentShutdownServiceProvider',
);
DayAgentShutdownService dayAgentShutdownService(Ref ref) {
  final journalDb = ref.watch(journalDbProvider);
  return DayAgentShutdownService(
    journalDb: journalDb,
    persistenceLogic: ref.read(persistenceLogicProvider),
    dayAgentService: ref.watch(dayAgentServiceProvider),
    planService: ref.watch(dayAgentPlanServiceProvider),
    captureService: ref.watch(dayAgentCaptureServiceProvider),
    agentRepository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    templateService: ref.watch(agentTemplateServiceProvider),
    profileResolver: ProfileResolver(
      aiConfigRepository: ref.watch(aiConfigRepositoryProvider),
      domainLogger: ref.watch(domainLoggerProvider),
    ),
    inferenceRepository: ref.watch(cloudInferenceRepositoryProvider),
    categoryById: cachedCategoryById,
    eventsEnabled: () => journalDb.getConfigFlag(enableEventsFlag),
  );
}

/// Fetch the active Daily OS day agent for date, if one exists.
final FutureProviderFamily<AgentDomainEntity?, DateTime> dayAgentProvider =
    FutureProvider.autoDispose.family<AgentDomainEntity?, DateTime>(
      dayAgent,
      name: 'dayAgentProvider',
    );
Future<AgentDomainEntity?> dayAgent(
  Ref ref,
  DateTime date,
) async {
  final dayId = dayAgentIdForDate(date);
  ref.watch(agentUpdateStreamProvider(dayId));
  final service = ref.watch(dayAgentServiceProvider);
  return service.getDayAgentForDate(date);
}

/// Currently drafted day plan for date, if any.
///
/// Returns the base [AgentDomainEntity] to match the repository surface.
/// Consumers should unwrap via `mapOrNull(dayPlan: (e) => e)` to get the typed
/// [DayPlanEntity] view.
final FutureProviderFamily<AgentDomainEntity?, DateTime>
draftedPlanForDateProvider = FutureProvider.autoDispose
    .family<AgentDomainEntity?, DateTime>(
      draftedPlanForDate,
      name: 'draftedPlanForDateProvider',
    );
Future<AgentDomainEntity?> draftedPlanForDate(
  Ref ref,
  DateTime date,
) async {
  final dayId = dayAgentIdForDate(date);
  final dayAgentService = ref.watch(dayAgentServiceProvider);
  final planService = ref.watch(dayAgentPlanServiceProvider);
  ref.watch(agentUpdateStreamProvider(dayId));

  final agent = await dayAgentService.getDayAgentForDate(date);
  if (agent == null) return null;
  return planService.draftPlanForDay(
    agentId: agent.agentId,
    dayId: dayId,
  );
}

/// Device-local live progress of day-agent wakes and job attempts, shared by
/// the workflow (writer), the processing outbox (job outcomes) and the
/// drafting screen (reader). Kept alive for the app's lifetime: a wake that
/// started before the screen opened must still be readable.
final dayAgentWakeProgressBusProvider = Provider<DayAgentWakeProgressBus>((
  ref,
) {
  final bus = DayAgentWakeProgressBus();
  ref.onDispose(bus.dispose);
  return bus;
}, name: 'dayAgentWakeProgressBusProvider');

/// The live agent status for a day id: the newest wake's progress and the
/// newest durable-job attempt.
final StreamProviderFamily<DayAgentLiveStatus, String>
dayAgentLiveStatusProvider = StreamProvider.autoDispose
    .family<DayAgentLiveStatus, String>(
      (ref, dayId) => ref.watch(dayAgentWakeProgressBusProvider).watch(dayId),
      name: 'dayAgentLiveStatusProvider',
    );
