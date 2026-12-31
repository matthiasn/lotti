import 'dart:async';

import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_trigger_tokens.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/service/change_set_confirmation_service.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/agent_runtime_registry.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart'
    show WakeRunCompletion;
import 'package:lotti/features/agents/workflow/wake_result.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/goals/evaluation/goal_signal_reader.dart';
import 'package:lotti/features/goals/logic/goal_briefing_language.dart';
import 'package:lotti/features/goals/logic/goal_charter.dart';
import 'package:lotti/features/goals/logic/goal_work_facts.dart';
import 'package:lotti/features/goals/model/goal_checkin_source.dart';
import 'package:lotti/features/goals/repository/goal_repository.dart';
import 'package:lotti/features/goals/repository/goal_task_repository.dart';
import 'package:lotti/features/goals/runtime/goal_agent_phase_a.dart';
import 'package:lotti/features/goals/runtime/goal_runtime_maintenance.dart';
import 'package:lotti/features/goals/service/goal_agent_service.dart';
import 'package:lotti/features/goals/service/goal_chat_history_service.dart';
import 'package:lotti/features/goals/service/goal_chat_service.dart';
import 'package:lotti/features/goals/service/goal_checkin_compactor.dart';
import 'package:lotti/features/goals/service/goal_checkin_digest_service.dart';
import 'package:lotti/features/goals/service/goal_checkin_notifier.dart';
import 'package:lotti/features/goals/service/goal_follow_service.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/service/goal_mirror_service.dart';
import 'package:lotti/features/goals/service/goal_next_step_service.dart';
import 'package:lotti/features/goals/service/goal_off_track_alert_service.dart';
import 'package:lotti/features/goals/service/goal_spec_revision_service.dart';
import 'package:lotti/features/goals/state/goal_habit_proposal_providers.dart';
import 'package:lotti/features/goals/state/goal_promise_providers.dart';
import 'package:lotti/features/goals/sync/goal_signal_sync_dispatcher.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/features/goals/workflow/goal_agent_workflow.dart';
import 'package:lotti/features/goals/workflow/goal_criterion_names.dart';
import 'package:lotti/features/goals/workflow/goal_question.dart';
import 'package:lotti/features/goals/workflow/goal_tool_dispatcher.dart';
import 'package:lotti/features/journal/create/create_entry.dart';
import 'package:lotti/features/labels/repository/labels_repository.dart';
import 'package:lotti/features/notifications/producer/agent_alert_copy.dart';
import 'package:lotti/features/notifications/repository/notification_repository.dart';
import 'package:lotti/features/nudges/logic/nudge_banner_snooze.dart';
import 'package:lotti/features/nudges/model/nudge_banner_entry.dart';
import 'package:lotti/features/nudges/model/nudge_entity_view.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/repositories/speech_repository.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart' show agentNotification;
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/goal_routes.dart';

/// Goal-agent runtime wiring (the Daily OS plug-in pattern: providers live
/// in the owning feature; `features/agents` never imports goals).

final goalSignalReaderProvider = Provider<GoalSignalReader>(
  (ref) => GoalSignalReader(
    journalDb: ref.watch(journalDbProvider),
    timeService: getIt.isRegistered<TimeService>()
        ? ref.read(timeServiceProvider)
        : null,
  ),
  name: 'goalSignalReaderProvider',
);

/// The OS-alert projection of the goal's slip verdict (ADR 0073) — durable
/// inbox rows first, OS alarms second.
final goalOffTrackAlertServiceProvider = Provider<GoalOffTrackAlertService>(
  (ref) => GoalOffTrackAlertService(
    notificationRepository: getIt<NotificationRepository>(),
    domainLogger: ref.watch(domainLoggerProvider),
  ),
  name: 'goalOffTrackAlertServiceProvider',
);

/// Runs a follow-up of a tick that has already committed: a failure is
/// logged and goes no further, so it cannot fail that tick.
Future<void> _contained(
  Ref ref,
  String what,
  Future<void> Function() body,
) async {
  try {
    await body();
  } catch (error, stackTrace) {
    ref
        .read(domainLoggerProvider)
        .error(
          LogDomain.agentRuntime,
          error,
          message: '$what failed',
          stackTrace: stackTrace,
          subDomain: 'goalFollow',
        );
  }
}

final goalAgentPhaseAProvider = Provider<GoalAgentPhaseA>(
  (ref) => GoalAgentPhaseA(
    repository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    signalReader: ref.watch(goalSignalReaderProvider),
    offTrackAlerts: ref.watch(goalOffTrackAlertServiceProvider),
    // A locally armed escalation must not wait out the hourly poll.
    onEscalationArmed: () =>
        ref.read(scheduledWakeManagerProvider).requestCheck(),
    // New evidence after today's earlier tick dirties the standing report
    // without necessarily transitioning the status — persist the stale
    // watermark so the detail page shows the badge and Update now CTA.
    onReportStale: (agentId) =>
        ref.read(agentServiceProvider).markReportStale(agentId),
    goalEntryIdFor: ref.watch(goalRepositoryProvider)?.goalIdForAgent,
    onReportRefreshNeeded: (agentId) => ref
        .read(goalAgentServiceProvider)
        .scheduleAutomaticReportRefresh(agentId),
    onTodayPortionMet: (agentId) => _contained(
      ref,
      'waking the followers of a goal',
      () => ref.read(goalFollowServiceProvider).wakeFollowers(agentId),
    ),
    onFollowedGoalDone: (agentId, followedAgentId) => _contained(
      ref,
      'reacting to a followed goal',
      () async => ref
          .read(goalFollowedDoneHandlerProvider)
          ?.call(agentId, followedAgentId),
    ),
  ),
  name: 'goalAgentPhaseAProvider',
);

/// Journal-side goal persistence, or null where the journal stack is not
/// registered.
///
/// Nullable on purpose. The agent tier is authoritative for evaluation and
/// must not acquire a hard dependency on journal infrastructure — a goal whose
/// mirror is unavailable is still a working goal, and the startup backfill
/// repairs it. Making this non-null turned every agent-tier test into one that
/// had to stand up `PersistenceLogic` to construct a provider it never used.
final goalRepositoryProvider = Provider<GoalRepository?>((ref) {
  if (!getIt.isRegistered<JournalDb>() ||
      !getIt.isRegistered<PersistenceLogic>() ||
      !getIt.isRegistered<MetadataService>()) {
    return null;
  }
  return GoalRepository(
    journalDb: ref.read(journalDbProvider),
    persistenceLogic: ref.read(persistenceLogicProvider),
    metadataService: getIt<MetadataService>(),
  );
}, name: 'goalRepositoryProvider');

final goalMirrorServiceProvider = Provider<GoalMirrorService?>((ref) {
  final repository = ref.watch(goalRepositoryProvider);
  if (repository == null) return null;
  return GoalMirrorService(
    goalRepository: repository,
    agentRepository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    domainLogger: ref.watch(domainLoggerProvider),
  );
}, name: 'goalMirrorServiceProvider');

final goalAgentServiceProvider = Provider<GoalAgentService>(
  (ref) => GoalAgentService(
    agentService: ref.watch(agentServiceProvider),
    repository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    orchestrator: ref.watch(wakeOrchestratorProvider),
    updateNotifications: ref.read(updateNotificationsProvider),
    goalMirrorService: ref.watch(goalMirrorServiceProvider),
    checkInNotifier: ref.watch(goalCheckInNotifierProvider),
    offTrackAlerts: ref.watch(goalOffTrackAlertServiceProvider),
    goalEntryIdFor: ref.watch(goalRepositoryProvider)?.goalIdForAgent,
    categoryProfileLookup: ref.watch(categoryProfileLookupProvider),
  ),
  name: 'goalAgentServiceProvider',
);

final goalChatHistoryServiceProvider = Provider<GoalChatHistoryService>(
  (ref) => GoalChatHistoryService(ref.watch(agentRepositoryProvider)),
  name: 'goalChatHistoryServiceProvider',
);

final goalChatServiceProvider = Provider<GoalChatService>(
  (ref) => GoalChatService(
    repository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    orchestrator: ref.watch(wakeOrchestratorProvider),
    notifications: ref.watch(updateNotificationsProvider),
    historyService: ref.watch(goalChatHistoryServiceProvider),
  ),
  name: 'goalChatServiceProvider',
);

/// Distills check-ins for the agent.
///
/// Non-null unlike its journal-side siblings: it needs only the inference
/// repository and the agent sync service, both of which are always available
/// where the agent runtime is. Declaring it nullable made every consumer carry
/// an unreachable branch.
final Provider<GoalCheckInCompactor> goalCheckInCompactorProvider =
    Provider<GoalCheckInCompactor>(
      (ref) => GoalCheckInCompactor(
        inferenceRepository: ref.watch(cloudInferenceRepositoryProvider),
        repository: ref.watch(agentRepositoryProvider),
        syncService: ref.watch(agentSyncServiceProvider),
        keepBestMoment: (entryId, quote) =>
            ref.read(speechRepositoryProvider).setBestMoment(entryId, quote),
        domainLogger: ref.watch(domainLoggerProvider),
      ),
      name: 'goalCheckInCompactorProvider',
    );

final Provider<GoalCheckInDigestService> goalCheckInDigestServiceProvider =
    Provider<GoalCheckInDigestService>(
      (ref) => GoalCheckInDigestService(
        inferenceRepository: ref.watch(cloudInferenceRepositoryProvider),
        repository: ref.watch(agentRepositoryProvider),
        syncService: ref.watch(agentSyncServiceProvider),
        domainLogger: ref.watch(domainLoggerProvider),
      ),
      name: 'goalCheckInDigestServiceProvider',
    );

/// Reads a goal's check-ins out of the journal for the headless workflow.
///
/// A function rather than a repository handle, so the agent tier depends on
/// the shape of the data and not on the journal stack.
final Provider<GoalCheckInSourceReader?> goalCheckInSourceReaderProvider =
    Provider<GoalCheckInSourceReader?>((ref) {
      final repository = ref.watch(goalRepositoryProvider);
      if (repository == null) return null;
      return repository.checkInSources;
    }, name: 'goalCheckInSourceReaderProvider');

/// Files a recording under the day its words name, for the wake, null
/// without a journal stack. Only a recording nobody filed (a day the user
/// chose stands), and only while it still holds the words and the day the
/// wake read: one edited while the model ran is left for the next wake.
final Provider<GoalCheckInDayFiler?> goalCheckInDayFilerProvider = Provider((
  ref,
) {
  if (ref.watch(goalRepositoryProvider) == null) return null;
  return (source, day) => ref
      .read(journalRepositoryProvider)
      .setAudioReferencedDay(
        source.entryId,
        day,
        onlyIfUnset: true,
        onlyIf: (stored) =>
            source.sameWordsAndDay(GoalRepository.checkInSourceOf(stored)),
      );
}, name: 'goalCheckInDayFilerProvider');

/// Names for the entities a goal's criteria refer to, from the journal —
/// null without a journal stack, in which case untitled criteria stay
/// unnamed in FACTS rather than the wake failing.
final Provider<GoalCriterionNameReader?> goalCriterionNameReaderProvider =
    Provider<GoalCriterionNameReader?>((ref) {
      final repository = ref.watch(goalRepositoryProvider);
      if (repository == null) return null;
      return repository.criterionNames;
    }, name: 'goalCriterionNameReaderProvider');

/// Reads a goal's charter out of the journal for the headless workflow
/// (ADR 0140) — null without a journal stack, in which case wakes carry no
/// charter rather than failing.
final Provider<GoalCharterReader?> goalCharterReaderProvider =
    Provider<GoalCharterReader?>((ref) {
      final repository = ref.watch(goalRepositoryProvider);
      if (repository == null) return null;
      return repository.charter;
    }, name: 'goalCharterReaderProvider');

/// Reads the language a goal's journal is kept in for the headless workflow —
/// null without a journal stack, in which case wakes fall back on the
/// language the goal's own words are in rather than failing.
final Provider<GoalJournalLanguageReader?> goalJournalLanguageReaderProvider =
    Provider<GoalJournalLanguageReader?>((ref) {
      final repository = ref.watch(goalRepositoryProvider);
      if (repository == null) return null;
      return repository.journalLanguage;
    }, name: 'goalJournalLanguageReaderProvider');

/// Makes the tasks that serve a goal (ADR 0194) — null without a journal
/// stack.
final Provider<GoalNextStepService?> goalNextStepServiceProvider =
    Provider<GoalNextStepService?>((ref) {
      final repository = ref.watch(goalRepositoryProvider);
      if (repository == null) return null;
      return GoalNextStepService(
        goals: repository,
        goalTasks: ref.watch(goalTaskRepositoryProvider),
        taskCreator: ref.watch(taskCreatorProvider),
        journalDb: ref.read(journalDbProvider),
      );
    }, name: 'goalNextStepServiceProvider');

/// Reads the `work` section of a goal's FACTS — the tasks serving it (ADR
/// 0194) — for the headless workflow. Null without a journal stack, in which
/// case wakes carry no `work` section rather than failing.
final Provider<Future<Map<String, Object?>> Function(String agentId)?>
goalWorkReaderProvider = Provider((ref) {
  final repository = ref.watch(goalRepositoryProvider);
  if (repository == null) return null;
  final tasks = ref.watch(goalTaskRepositoryProvider);
  final promises = ref.watch(goalPromiseServiceProvider);
  return (agentId) async => goalWorkFacts(
    await tasks.tasksOf(repository.goalIdForAgent(agentId)),
    promise: await promises?.facts(agentId),
  );
}, name: 'goalWorkReaderProvider');

final goalAgentWorkflowProvider = Provider<GoalAgentWorkflow>(
  (ref) => GoalAgentWorkflow(
    repository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    phaseA: ref.watch(goalAgentPhaseAProvider),
    conversationRepository: ref.watch(conversationRepositoryProvider.notifier),
    cloudInferenceRepository: ref.watch(cloudInferenceRepositoryProvider),
    aiConfigRepository: ref.watch(aiConfigRepositoryProvider),
    chatHistoryService: ref.watch(goalChatHistoryServiceProvider),
    checkInCompactor: ref.watch(goalCheckInCompactorProvider),
    checkInSourceReader: ref.watch(goalCheckInSourceReaderProvider),
    checkInDigestService: ref.watch(goalCheckInDigestServiceProvider),
    criterionNameReader: ref.watch(goalCriterionNameReaderProvider),
    charterReader: ref.watch(goalCharterReaderProvider),
    workReader: ref.watch(goalWorkReaderProvider),
    habitOutcomeReader: ref.watch(goalRepositoryProvider)?.habitOutcomes,
    checkInDayFiler: ref.watch(goalCheckInDayFilerProvider),
    journalLanguageReader: ref.watch(goalJournalLanguageReaderProvider),
    categoryProfileLookup: ref.watch(categoryProfileLookupProvider),
    domainLogger: ref.watch(domainLoggerProvider),
    alertCopy: AgentAlertCopy.fromFlags(
      alerts: ref.watch(goalOffTrackAlertServiceProvider),
      journalDb: ref.watch(journalDbProvider),
      logger: ref.watch(domainLoggerProvider),
    ),
  ),
  name: 'goalAgentWorkflowProvider',
);

/// The goals contribution to `agentWakeRunnersProvider` — merged with the
/// other features' maps in `buildProviderOverrides`. An unmerged map means
/// goal wakes silently fall back to the task-agent workflow, which the
/// bootstrap regression test pins against.
///
/// The router: an escalation token or explicit report-refresh token selects
/// the fact-grounded LLM tier (Phase B); every other wake — cadence, signals,
/// creation — runs the deterministic €0 tier (ADR 0054's two-tier contract).
final goalAgentWakeRunnersProvider = Provider<Map<String, AgentWakeRunner>>(
  (ref) => <String, AgentWakeRunner>{
    AgentKinds.goalAgent:
        ({
          required agentIdentity,
          required runKey,
          required triggerTokens,
          required threadId,
        }) async {
          // Only a wake for a message answers it: the typing device's own,
          // or the one device the recovery lease elected (ADR 0069). Any
          // other goal wake used to answer the oldest pending message too,
          // on every device, so two devices answered the same message.
          final chatMessageId = goalChatMessageIdFromTriggerTokens(
            triggerTokens,
          );
          if (chatMessageId != null) {
            final pending = await ref
                .read(goalChatHistoryServiceProvider)
                .pendingMessageIds(agentIdentity.agentId);
            // Answered already — by an earlier wake here, or by the device
            // whose reply has synced in: nothing to do, and nothing to pay.
            if (!pending.contains(chatMessageId)) {
              return const WakeResult(success: true);
            }
            return ref
                .read(goalAgentWorkflowProvider)
                .executeUserMessage(
                  agentIdentity: agentIdentity,
                  runKey: runKey,
                  triggerTokens: triggerTokens,
                  threadId: threadId,
                  messageId: chatMessageId,
                );
          }
          return goalEscalationPeriodFromTriggerTokens(triggerTokens) != null ||
                  goalReportRefreshRequested(triggerTokens)
              ? ref
                    .read(goalAgentWorkflowProvider)
                    .execute(
                      agentIdentity: agentIdentity,
                      runKey: runKey,
                      triggerTokens: triggerTokens,
                      threadId: threadId,
                    )
              : ref
                    .read(goalAgentPhaseAProvider)
                    .execute(
                      agentIdentity: agentIdentity,
                      runKey: runKey,
                      triggerTokens: triggerTokens,
                      threadId: threadId,
                    );
        },
  },
  name: 'goalAgentWakeRunnersProvider',
);

/// The goals contribution to `agentRuntimeMaintenanceProvider`.
final Provider<GoalCheckInNotifier?> goalCheckInNotifierProvider =
    Provider<GoalCheckInNotifier?>((ref) {
      final repository = ref.watch(goalRepositoryProvider);
      if (repository == null) return null;
      return GoalCheckInNotifier(
        goalRepository: repository,
        agentService: ref.watch(agentServiceProvider),
        updateNotifications: ref.read(updateNotificationsProvider),
        goalTaskIds: ref.read(journalDbProvider).goalLinkTargets,
      );
    }, name: 'goalCheckInNotifierProvider');

final goalRuntimeMaintenanceProvider = Provider<GoalRuntimeMaintenance>(
  (ref) => GoalRuntimeMaintenance(
    agentService: ref.watch(agentServiceProvider),
    repository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    goalAgentService: ref.watch(goalAgentServiceProvider),
    goalChatService: ref.watch(goalChatServiceProvider),
    goalMirrorService: ref.watch(goalMirrorServiceProvider),
    checkInNotifier: ref.watch(goalCheckInNotifierProvider),
    domainLogger: ref.watch(domainLoggerProvider),
    recomputeProgress: (identity) async {
      final runKey = 'goal-startup:${identity.agentId}';
      await ref
          .read(goalAgentPhaseAProvider)
          .execute(
            agentIdentity: identity,
            runKey: runKey,
            triggerTokens: const {},
            threadId: runKey,
          );
      // Phase A writes through the sync service, which notifies no UI.
      ref.read(updateNotificationsProvider).notify({identity.agentId});
    },
  ),
  name: 'goalRuntimeMaintenanceProvider',
);

final goalSignalSyncDispatcherProvider = Provider<GoalSignalSyncDispatcher>(
  (ref) => GoalSignalSyncDispatcher(
    agentService: ref.watch(agentServiceProvider),
    repository: ref.watch(agentRepositoryProvider),
    phaseA: ref.watch(goalAgentPhaseAProvider),
    domainLogger: ref.watch(domainLoggerProvider),
    goalEntryIdFor: ref.watch(goalRepositoryProvider)?.goalIdForAgent,
    onlyUncountedWritten: ref
        .watch(goalRepositoryProvider)
        ?.onlyUncountedWritten,
    // A synced-batch Phase A run persists new attainment without any UI
    // notification — surface it to the health projections.
    onAgentEvaluated: (agentId) =>
        ref.read(updateNotificationsProvider).notify({agentId}),
  ),
  name: 'goalSignalSyncDispatcherProvider',
);

/// Constructed for app lifetime via `ref.listen` in the app shell (the
/// synced-audio listener pattern).
final goalSignalSyncListenerProvider = Provider<GoalSignalSyncListener>(
  (ref) {
    final listener = GoalSignalSyncListener(
      updateNotifications: ref.watch(updateNotificationsProvider),
      dispatcher: ref.watch(goalSignalSyncDispatcherProvider),
      domainLogger: ref.watch(domainLoggerProvider),
    )..start();
    ref.onDispose(listener.dispose);
    return listener;
  },
  name: 'goalSignalSyncListenerProvider',
);

/// Revision minting for accepted `propose_goal_revision_v2` proposals.
final goalSpecRevisionServiceProvider = Provider<GoalSpecRevisionService>(
  (ref) => GoalSpecRevisionService(
    repository: ref.watch(agentRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    goalMirrorService: ref.watch(goalMirrorServiceProvider),
  ),
  name: 'goalSpecRevisionServiceProvider',
);

/// Goal-scoped confirmation service: accepting a revision proposal mints
/// the new spec version and moves the head via [GoalToolDispatcher];
/// rejection only records the decision. After a confirmed revision or habit
/// the runtime re-registers the goal's signal subscriptions — the criteria
/// may now reference different signals.
final goalChangeSetConfirmationServiceProvider =
    Provider<ChangeSetConfirmationService>(
      (ref) => ChangeSetConfirmationService(
        syncService: ref.watch(agentSyncServiceProvider),
        toolDispatcher: GoalToolDispatcher(
          revisionService: ref.watch(goalSpecRevisionServiceProvider),
          nextStepService: ref.watch(goalNextStepServiceProvider),
          habitProposalService: ref.watch(goalHabitProposalServiceProvider),
          goalRepository: ref.watch(goalRepositoryProvider),
          habitCompletionService: ref.watch(goalRepositoryProvider) == null
              ? null
              : ref.watch(goalHabitCompletionServiceProvider),
        ).dispatch,
        labelsRepository: ref.watch(labelsRepositoryProvider),
        domainLogger: ref.watch(domainLoggerProvider),
        onConfirmedDecision:
            ({required changeSet, required item, required decision}) async {
              if (!GoalAgentToolNames.changesSpec(item.toolName)) {
                return;
              }
              final repository = ref.read(agentRepositoryProvider);
              final head = await repository.getEntity(
                goalSpecHeadId(changeSet.agentId),
              );
              final version = head is GoalSpecHeadEntity
                  ? await repository.getEntity(head.versionId)
                  : null;
              if (version is! GoalSpecVersionEntity) {
                // The runtime stays subscribed to the OLD criteria until
                // restart: visible, not silent.
                ref
                    .read(domainLoggerProvider)
                    .error(
                      LogDomain.agentRuntime,
                      StateError(
                        'goal spec unreadable after confirmed revision',
                      ),
                      subDomain: 'goalRevision',
                      message:
                          'signal re-registration skipped for '
                          '${changeSet.agentId}',
                    );
                return;
              }
              ref
                  .read(goalAgentServiceProvider)
                  .refreshAfterRevision(
                    agentId: changeSet.agentId,
                    spec: version,
                  );
              // The revision sweep superseded the old spec's banners, but
              // the banner provider's per-agent stream dependency is
              // registered after an async gap and cannot be relied on —
              // refresh both surfaces explicitly.
              ref
                ..invalidate(activeGoalNudgesProvider)
                ..invalidate(goalNudgeHistoryProvider);
            },
      ),
      name: 'goalChangeSetConfirmationServiceProvider',
    );

/// The active goal agents as [activeGoalNudgesProvider] reads them — id and
/// name, value-equal. [activeGoalAgentsProvider] re-lists on every agent
/// write in the app (task, day and relationship agents included); selecting
/// this keeps such a write from re-running the per-goal reads unless a goal
/// agent came, went or was renamed. A goal agent's own writes still reach
/// the source through its per-agent watch.
class _GoalBannerAgents extends Equatable {
  new(List<AgentIdentityEntity> agents)
    : agents = [
        for (final agent in agents)
          (agentId: agent.agentId, displayName: agent.displayName),
      ];

  final List<({String agentId, String displayName})> agents;

  @override
  List<Object?> get props => [agents];
}

/// The ACTIVE goal banners across all active goal agents, newest first —
/// the goal kind's registered source for the shared banner dock
/// (`nudgeBannerSourcesProvider`, merged in `app_bootstrap.dart`).
///
/// Watches each goal agent's own notification token so its wake writes
/// refresh it, and the set of goal agents through [_GoalBannerAgents];
/// interaction writes go through the sync service (which deliberately
/// does not notify), so the UI handlers invalidate this provider after
/// visibility/rating actions.
final FutureProvider<List<NudgeBannerEntry>> activeGoalNudgesProvider =
    FutureProvider.autoDispose<List<NudgeBannerEntry>>((ref) async {
      // The banner mounts are unconditional on their host pages, so the
      // rollout flag gates HERE: with the unified Goals surface off → no
      // banners, even for ads that synced in from a device that has the
      // feature enabled — a banner tap would target a `/goals` route that
      // NavService normalizes away.
      final unifiedGoalsEnabled =
          ref.watch(configFlagProvider(enableUnifiedGoalsFlag)).value ?? false;
      if (!unifiedGoalsEnabled) return const [];
      // onDispose also runs at invalidation, before Riverpod replaces the ref.
      // Stop this generation immediately, even if an awaited read lands first.
      var disposed = false;
      ref.onDispose(() => disposed = true);
      final lifecycleListener = AppLifecycleListener(
        onResume: () {
          // Resume refreshes identities as well as time-sensitive banners.
          ref
            ..invalidate(activeGoalAgentsProvider)
            ..invalidateSelf();
        },
      );
      ref.onDispose(lifecycleListener.dispose);
      final agents = (await ref.watch(
        activeGoalAgentsProvider.selectAsync(_GoalBannerAgents.new),
      )).agents;
      if (disposed) return const [];
      final repository = ref.watch(agentRepositoryProvider);
      final entries = <NudgeBannerEntry>[];
      final now = clock.now();
      DateTime? nextDeadline;
      void considerDeadline(DateTime? deadline) {
        if (deadline == null || !deadline.isAfter(now)) return;
        if (nextDeadline == null || deadline.isBefore(nextDeadline!)) {
          nextDeadline = deadline;
        }
      }

      for (final identity in agents) {
        ref.watch(agentUpdateStreamProvider(identity.agentId));
        // A banner created under a superseded spec can sync in AFTER the
        // revision sweep ran — its own provenance is the fence (Phase A
        // also sweeps it to `superseded` on the next wake).
        final head = await repository.getEntity(
          goalSpecHeadId(identity.agentId),
        );
        if (disposed) return const [];
        // The head must RESOLVE: a dangling pointer (partial sync) is
        // not a live spec, and a tagged banner validated against it
        // would render with no goal statement behind it.
        final headVersion = head is GoalSpecHeadEntity
            ? await repository.getEntity(head.versionId)
            : null;
        if (disposed) return const [];
        final activeVersionId = headVersion is GoalSpecVersionEntity
            ? headVersion.id
            : null;
        final nudges = (await repository.getEntitiesByAgentId(
          identity.agentId,
          type: AgentEntityTypes.goalNudge,
        )).whereType<GoalNudgeEntity>();
        if (disposed) return const [];
        for (final nudge in nudges) {
          final origin = nudge.provenance['specVersionId'];
          if (nudge.deletedAt != null ||
              nudge.status != NudgeStatus.active ||
              (origin is String &&
                  (activeVersionId == null || origin != activeVersionId))) {
            continue;
          }
          // Staleness ENDS a banner; snoozes and day dismissals only quiet
          // the SHELL dock. Hidden-from-the-bar rows therefore stay in this
          // list — the dock and the shell's reserved lane apply
          // `visibleNudgeBannerEntries` per surface, while the goal detail
          // page keeps the banner and captions it with the return
          // countdown. Deadlines still arm self-invalidation so every
          // surface refreshes when a quiet interval passes.
          considerDeadline(nudge.staleAt);
          if (nudge.staleAt != null && !now.isBefore(nudge.staleAt!)) continue;
          final view = NudgeEntityView.of(nudge)!;
          considerDeadline(nudgeBannerSnoozedUntil(view));
          if (nudgeBannerIsDismissedForDay(view, now)) {
            considerDeadline(nudgeBannerNextLocalMidnight(now));
          }
          entries.add((
            nudge: view,
            subjectTitle: headVersion is GoalSpecVersionEntity
                ? headVersion.title
                : identity.displayName,
            kind: NudgeBannerKind.goal,
            // A question's banner points at the question (ADR 0146): the
            // chat it waits in, not the page about the goal.
            tapRoute: isGoalQuestionNudge(nudge)
                ? goalChatPath(identity.agentId)
                : goalDetailPath(identity.agentId),
          ));
        }
      }
      entries.sort(
        (a, b) => (b.nudge.activatedAt ?? b.nudge.createdAt).compareTo(
          a.nudge.activatedAt ?? a.nudge.createdAt,
        ),
      );
      // The staleness deadline is honoured without an agent notification:
      // `now` was sampled once above, so a banner served before its
      // `staleAt` would otherwise keep rendering until some unrelated
      // event recomputed this provider. Re-evaluate at the earliest
      // deadline still ahead of us. A provider disposed during the reads
      // above never runs onDispose again, so no timer for a dead ref.
      if (nextDeadline != null && ref.mounted) {
        final timer = Timer(
          nextDeadline!.difference(now),
          ref.invalidateSelf,
        );
        ref.onDispose(timer.cancel);
      }
      return entries;
    }, name: 'activeGoalNudgesProvider');

/// The active goal agents, for the settings list and approval surface.
final FutureProvider<List<AgentIdentityEntity>> activeGoalAgentsProvider =
    FutureProvider.autoDispose<List<AgentIdentityEntity>>((ref) async {
      ref.watch(agentUpdateStreamProvider(agentNotification));
      final agents = await ref
          .watch(agentServiceProvider)
          .listAgents(lifecycle: AgentLifecycle.active);
      return [
        for (final identity in agents)
          if (identity.kind == AgentKinds.goalAgent) identity,
      ];
    }, name: 'activeGoalAgentsProvider');

/// Dormant goal agents, retained as the user's completed/archive history.
///
/// Keeping this separate from [activeGoalAgentsProvider] preserves every
/// active-only runtime consumer while giving the unified Goals page an
/// explicit archive doorway instead of making completed goals look deleted.
final FutureProvider<List<AgentIdentityEntity>> dormantGoalAgentsProvider =
    FutureProvider.autoDispose<List<AgentIdentityEntity>>((ref) async {
      ref.watch(agentUpdateStreamProvider(agentNotification));
      final agents = await ref
          .watch(agentServiceProvider)
          .listAgents(lifecycle: AgentLifecycle.dormant);
      return [
        for (final identity in agents)
          if (identity.kind == AgentKinds.goalAgent) identity,
      ];
    }, name: 'dormantGoalAgentsProvider');

/// The goal's PAST ads — every terminal nudge, newest outcome first —
/// for the detail page's durable interaction history (ADR 0055: past
/// ads and their outcomes remain browsable; only `draft`/`ready`
/// pipeline rows and generation failures stay internal).
final FutureProviderFamily<List<GoalNudgeEntity>, String>
goalNudgeHistoryProvider = FutureProvider.autoDispose
    .family<List<GoalNudgeEntity>, String>((ref, agentId) async {
      ref.watch(agentUpdateStreamProvider(agentId));
      final repository = ref.watch(agentRepositoryProvider);
      const shown = {
        NudgeStatus.dismissed,
        NudgeStatus.retired,
        NudgeStatus.expired,
        NudgeStatus.superseded,
      };
      // The timestamp of the CURRENT terminal state: a reactivated row
      // keeps its old retiredAt, so null-coalescing across all stamps
      // would file a re-expired banner under its first retirement.
      // updatedAt is mutable bookkeeping (exposure flushes bump it) and
      // only a legacy fallback.
      DateTime outcomeAt(GoalNudgeEntity n) => switch (n.status) {
        NudgeStatus.dismissed => n.dismissedAt ?? n.updatedAt,
        NudgeStatus.retired => n.retiredAt ?? n.updatedAt,
        NudgeStatus.expired => n.expiredAt ?? n.updatedAt,
        NudgeStatus.superseded => n.supersededAt ?? n.updatedAt,
        _ => n.updatedAt,
      };
      return (await repository.getEntitiesByAgentId(
            agentId,
            type: AgentEntityTypes.goalNudge,
          ))
          .whereType<GoalNudgeEntity>()
          .where((n) => n.deletedAt == null && shown.contains(n.status))
          .toList()
        ..sort((a, b) => outcomeAt(b).compareTo(outcomeAt(a)));
    }, name: 'goalNudgeHistoryProvider');

/// Health-at-a-glance for one goal agent: the latest register verdict,
/// the standing report's one-liner, and whether a revision proposal
/// waits for review.
typedef GoalAgentHealth = ({
  GoalTrackStatus? trackStatus,
  double? attainment,
  String? reportOneLiner,
  int pendingProposals,
  GoalSpecVersionEntity? spec,
  // The direction of travel across the two most recent registers — the
  // list row's arrow. Null until there are two registers to compare.
  GoalHealthDirection? direction,
  // Rolling-window habit goals only (from the latest register): days-to-
  // recovery, and the buffer before the oldest success ages out when at rate.
  // Null for calendar/metric goals and composites.
  int? deficit,
  int? buffer,
});

/// Whether comparing consecutive period registers' attainment is a sound
/// trend signal for [criterion]. Only rolling windows accumulate continuously;
/// day, calendar-week and calendar-month windows reset attainment at each
/// period boundary, so a consecutive-register delta there is a period reset,
/// not a decline. Composites require every child to be sound.
bool _attainmentTrendIsSound(GoalCriterion criterion) => switch (criterion) {
  GoalCriterionUnsupported() => false,
  GoalCriterionMetric(:final window) ||
  GoalCriterionMeasurable(:final window) ||
  GoalCriterionHabit(:final window) ||
  GoalCriterionCategoryTime(:final window) ||
  GoalCriterionLabelTime(:final window) ||
  GoalCriterionCheckInTime(:final window) => window is GoalWindowRollingDays,
  GoalCriterionAllOf(:final criteria) ||
  GoalCriterionAnyOf(:final criteria) ||
  GoalCriterionAtLeastCount(:final criteria) => criteria.every(
    _attainmentTrendIsSound,
  ),
};

final FutureProviderFamily<GoalAgentHealth, String> goalAgentHealthProvider =
    FutureProvider.autoDispose.family<GoalAgentHealth, String>((
      ref,
      agentId,
    ) async {
      ref.watch(agentUpdateStreamProvider(agentId));
      final repository = ref.watch(agentRepositoryProvider);

      final head = await repository.getEntity(goalSpecHeadId(agentId));
      final specEntity = head is GoalSpecHeadEntity
          ? await repository.getEntity(head.versionId)
          : null;
      final spec = specEntity is GoalSpecVersionEntity ? specEntity : null;

      final registers =
          (await repository.getEntitiesByAgentId(
                agentId,
                type: AgentEntityTypes.goalProgress,
              ))
              .whereType<GoalProgressEntity>()
              .where(
                // Only the active spec version's registers count: after a
                // revision is approved, showing the PREVIOUS goal's verdict
                // beside the new statement would misreport health until
                // Phase A writes the first register for the new version.
                // No live spec (partial sync, dangling head) withholds
                // health entirely — stale attainment beside a blank goal
                // statement would misreport worse than an empty card.
                (row) =>
                    row.deletedAt == null &&
                    spec != null &&
                    row.specVersionId == spec.id,
              )
              .toList()
            ..sort((a, b) => b.periodKey.compareTo(a.periodKey));
      final latest = registers.firstOrNull;

      final latestReport = await repository.getLatestReport(
        agentId,
        AgentReportScopes.current,
      );
      // A standing report for a SUPERSEDED spec version must not caption
      // the revised statement. Scoped by the report's own spec-version
      // provenance (clock-skew-proof); reports predating that field fall
      // back to the mint-time comparison.
      final reportSpecId = latestReport?.provenance['specVersionId'];
      final reportMatchesSpec =
          latestReport != null &&
          spec != null &&
          (reportSpecId is String
              ? reportSpecId == spec.id
              : !latestReport.createdAt.isBefore(spec.createdAt));
      final report = reportMatchesSpec ? latestReport : null;

      final pending = await repository.getPendingChangeSets(
        agentId,
        taskId: agentId,
      );

      // Direction: the latest register's attainment against the one before
      // it (registers are the two most-recent non-deleted registers for the
      // ACTIVE spec version, filtered above). A small deadband keeps noise
      // from flickering the arrow; null until there are two to compare.
      //
      // Withheld when EITHER register is insufficient-data (attainment is not
      // judgeable there — a downward arrow beside "Not enough data" would
      // guilt-trip over a gap the policy says must not be judged), and only
      // computed when the goal's windows accumulate continuously. Calendar
      // and day windows RESET attainment each period, so subtracting
      // consecutive registers would emit a false decline at every boundary
      // (a weekly goal finishing at 1.0 then on-pace Monday at 0.33 is not
      // "down"); only rolling windows carry a sound cross-register trend.
      GoalHealthDirection? direction;
      if (registers.length >= 2 &&
          spec != null &&
          _attainmentTrendIsSound(goalActionPart(spec.criteria)) &&
          registers[0].trackStatus != GoalTrackStatus.insufficientData &&
          registers[1].trackStatus != GoalTrackStatus.insufficientData) {
        const deadband = 0.02;
        final delta = registers[0].attainment - registers[1].attainment;
        direction = delta > deadband
            ? GoalHealthDirection.up
            : delta < -deadband
            ? GoalHealthDirection.down
            : GoalHealthDirection.flat;
      }

      return (
        trackStatus: latest?.trackStatus,
        attainment: latest?.attainment,
        reportOneLiner: report?.oneLiner,
        pendingProposals: pending.length,
        spec: spec,
        direction: direction,
        deficit: latest?.deficit,
        buffer: latest?.buffer,
      );
    }, name: 'goalAgentHealthProvider');

/// Whether a REPORT-PRODUCING wake for the agent is executing right now.
///
/// Report wakes run in dedicated workspaces — the manual/automation refresh
/// in [goalReportRefreshTriggerToken] and escalations in per-period
/// `goal-escalation:<period>` workspaces — so this is the running-state the
/// failure line yields to. The agent-wide running flag would blink the line
/// away for every chat reply and Phase A subscription tick.
final StreamProviderFamily<bool, String> goalReportWakeInFlightProvider =
    StreamProvider.autoDispose.family<bool, String>(
      goalReportWakeInFlight,
      name: 'goalReportWakeInFlightProvider',
    );
Stream<bool> goalReportWakeInFlight(Ref ref, String agentId) async* {
  final runner = ref.watch(wakeRunnerProvider);
  bool matches() {
    if (!runner.isRunning(agentId)) return false;
    final workspaceKey = runner.workspaceKeyFor(agentId);
    return workspaceKey == goalReportRefreshTriggerToken ||
        isGoalEscalationWorkspace(workspaceKey);
  }

  yield matches();
  yield* runner.runningAgentIds.map((_) => matches()).distinct();
}

/// The latest decisive outcome of this goal's REPORT-PRODUCING wakes.
///
/// Filters the orchestrator's completion broadcast to this agent's decisive
/// runs ([WakeRunCompletion.isDecisive]: completed, failed, or the executor
/// timeout — a superseded/cancelled abort is bookkeeping for a replaced run
/// and neither surfaces nor clears anything), narrowed to the wakes that can
/// actually change the standing read: explicit report refreshes (the
/// Update-now button, the automation's armed refresh and its deferred
/// coalescing arm) and escalations. Chat runs and the €0 Phase A
/// subscription wakes share the same agent id but never touch the report: a
/// failed chat must not print "Last update failed" on the read card, and
/// the subscription wakes completing every few seconds must not silently
/// clear a refresh failure that is still true. A completed report wake that
/// says it did NOT advance the report (`reportUpdated == false` — e.g.
/// inference finished without publishing) is dropped for the same reason.
///
/// Kept alive for the app session ([Ref.keepAlive]): the broadcast stream
/// does not replay, so an autoDisposing subscription would forget a surfaced
/// failure the moment the watching page navigates away. Outcomes from before
/// an app restart are still not replayed — the durable record is the
/// `wake_run_log` row.
final StreamProviderFamily<WakeRunCompletion, String>
goalReportWakeOutcomeProvider = StreamProvider.autoDispose
    .family<WakeRunCompletion, String>(
      goalReportWakeOutcome,
      name: 'goalReportWakeOutcomeProvider',
    );
Stream<WakeRunCompletion> goalReportWakeOutcome(Ref ref, String agentId) {
  ref.keepAlive();
  final orchestrator = ref.watch(wakeOrchestratorProvider);
  return orchestrator.runCompletions.where(
    (completion) =>
        completion.agentId == agentId &&
        completion.isDecisive &&
        completion.reportUpdated != false &&
        (goalReportRefreshRequested(completion.triggerTokens) ||
            goalDeferredReportRefreshRequested(completion.triggerTokens) ||
            goalEscalationPeriodFromTriggerTokens(completion.triggerTokens) !=
                null),
  );
}
