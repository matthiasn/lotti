import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_trigger_tokens.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_block_actions.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_directive_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_knowledge_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_week_context_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_planner_chat_service.dart';
import 'package:lotti/features/daily_os_next/services/day_recap_keeper.dart';
import 'package:lotti/features/journal/create/create_entry.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';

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

/// The Daily OS day agent's task-corpus service.
final dayAgentCaptureServiceProvider = Provider<DayAgentCaptureService>(
  dayAgentCaptureService,
  name: 'dayAgentCaptureServiceProvider',
);
DayAgentCaptureService dayAgentCaptureService(Ref ref) =>
    DayAgentCaptureService(
      agentRepository: ref.watch(agentRepositoryProvider),
      journalDb: ref.watch(journalDbProvider),
      fts5Db: getIt<Fts5Db>(),
      domainLogger: ref.watch(domainLoggerProvider),
    );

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
    recapKeeper: ref.watch(dayRecapKeeperProvider),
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
    eventFactory: ref.watch(dayAgentEventFactoryProvider),
    onPersistedStateChanged: persistedStateChangedNotifier(notifications),
  );
}

/// Turns a planned block into an event at the block's time, with the category's
/// default event agent started on it as on an event created anywhere else.
final dayAgentEventFactoryProvider = Provider<DayAgentEventFactory>(
  (ref) =>
      ({
        required title,
        required categoryId,
        required start,
        required end,
      }) async {
        final event = await ref
            .read(persistenceLogicProvider)
            .createEventEntry(
              data: EventData(
                title: title,
                stars: 0,
                status: EventStatus.planned,
              ),
              entryText: const EntryText(plainText: ''),
              categoryId: categoryId,
              dateFrom: start,
              dateTo: end,
            );
        if (event != null) {
          await autoAssignCategoryEventAgentWith(
            ref.read(eventAgentServiceProvider),
            event,
            domainLogger: ref.read(domainLoggerProvider),
          );
        }
        return event;
      },
  name: 'dayAgentEventFactoryProvider',
);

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
