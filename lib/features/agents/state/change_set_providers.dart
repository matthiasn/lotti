import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/features/agents/service/change_dispatch_intents.dart';
import 'package:lotti/features/agents/service/change_set_confirmation_service.dart';
import 'package:lotti/features/agents/service/change_set_notification_service.dart';
import 'package:lotti/features/agents/service/project_proposal_service.dart';
import 'package:lotti/features/agents/service/project_recommendation_service.dart';
import 'package:lotti/features/agents/service/proposed_document_drafts.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/agents/state/project_agent_providers.dart';
import 'package:lotti/features/agents/state/pull_request_link_source_provider.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/agents/tools/event_tool_definitions.dart';
import 'package:lotti/features/agents/tools/project_tool_definitions.dart';
import 'package:lotti/features/agents/workflow/event_tool_dispatcher.dart';
import 'package:lotti/features/agents/workflow/project_tool_dispatcher.dart';
import 'package:lotti/features/agents/workflow/task_document_tool_handler.dart';
import 'package:lotti/features/agents/workflow/task_tool_dispatcher.dart';
import 'package:lotti/features/ai/backfill/inference_backfill_providers.dart';
import 'package:lotti/features/labels/repository/labels_repository.dart';
import 'package:lotti/features/notifications/repository/notification_repository.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:meta/meta.dart';

/// Deduplicates change sets that have identical pending-item fingerprints.
///
/// When two wake cycles race, they may produce genuinely duplicate
/// [ChangeSetEntity] records in the DB. This collapses them at the
/// provider level by fingerprinting each set's pending items (toolName +
/// args) and keeping only the newest set per fingerprint.
@visibleForTesting
List<AgentDomainEntity> deduplicateChangeSets(
  List<AgentDomainEntity> sets,
) {
  if (sets.length <= 1) return sets;

  final seen = <String, AgentDomainEntity>{};

  for (final entity in sets) {
    if (entity is! ChangeSetEntity) {
      seen[entity.id] = entity;
      continue;
    }

    final fingerprint =
        entity.items
            .where((i) => i.status == ChangeItemStatus.pending)
            .map(ChangeItem.fingerprint)
            .toList()
          ..sort();

    // Sets with no pending items are fully resolved — keep each one
    // individually (keyed by entity ID) to avoid collapsing unrelated sets.
    final key = fingerprint.isEmpty ? entity.id : fingerprint.join('|');

    final existing = seen[key];
    if (existing == null) {
      seen[key] = entity;
    } else if (existing is ChangeSetEntity &&
        entity.createdAt.isAfter(existing.createdAt)) {
      seen[key] = entity;
    }
  }

  return seen.values.toList();
}

/// Fetches pending (and partially resolved) change sets for a given project.
final FutureProviderFamily<List<AgentDomainEntity>, String>
projectPendingChangeSetsProvider = FutureProvider.autoDispose
    .family<List<AgentDomainEntity>, String>((ref, projectId) async {
      final agent = await ref.watch(projectAgentProvider(projectId).future);
      final identity = agent?.mapOrNull(agent: (a) => a);
      if (identity == null) return [];

      ref.watch(agentUpdateStreamProvider(identity.agentId));

      final repo = ref.watch(agentRepositoryProvider);
      // Project-targeted change sets still persist their target entity ID in
      // the historical `taskId` field.
      final sets = await repo.getPendingChangeSets(
        identity.agentId,
        taskId: projectId,
      );
      return deduplicateChangeSets(sets);
    });

/// The event agent's proposals for an event, in the task card's shape: the
/// open rows (one per pending item, a repeat of the same proposal shown once)
/// and the resolved ledger for the history band. Empty without an agent.
///
/// The open rows end with the event's backfill suggestions
/// ([inferenceBackfillSuggestionsProvider]) — a photo whose image analysis,
/// or a recording whose transcription or summary, never ran though the
/// category's automation would run it — as the task card's do. They only
/// offer the run: nothing runs until the user confirms one.
///
/// Read from the proposal ledger, as the task and relationship rows are, so
/// the event card renders them with the same `ProposalsSection` and
/// `ProposalRow`. Event-targeted change sets keep their event id in the
/// historical `taskId` field, as project-targeted ones do.
///
/// A person suggestion carries the name it was proposed under, so it is shown
/// only while that person is: a private person's row and history leave the
/// card while private entries are hidden, as they leave the People row. Re-read
/// when private entries are shown or hidden, and when a person is written.
final FutureProviderFamily<UnifiedSuggestionList, String>
eventSuggestionListProvider = FutureProvider.autoDispose
    .family<UnifiedSuggestionList, String>((ref, eventId) async {
      final agent = await ref.watch(eventAgentProvider(eventId).future);
      final identity = agent?.mapOrNull(agent: (a) => a);
      if (identity == null) return const UnifiedSuggestionList.empty();

      ref.watch(agentUpdateStreamProvider(identity.agentId));
      final backfill = ref.watch(inferenceBackfillSuggestionsProvider(eventId));
      final subscription = ref
          .read(updateNotificationsProvider)
          .updateStream
          .listen((affectedIds) {
            if (affectedIds.contains(privateToggleNotification) ||
                affectedIds.contains(relationshipNotification)) {
              ref.invalidateSelf();
            }
          });
      ref.onDispose(subscription.cancel);

      final ledger = await ref
          .watch(agentRepositoryProvider)
          .getProposalLedger(identity.agentId, taskId: eventId);
      final shown = await _shownPeople(ref, ledger);
      bool isShown(String toolName, Map<String, dynamic> args) =>
          toolName != EventAgentToolNames.suggestPerson ||
          shown.contains(args[EventAgentPersonToolArgs.personId]);
      return UnifiedSuggestionList(
        open: [
          ..._openRows(ledger, isShown: isShown),
          for (final candidate in backfill)
            PendingSuggestion.backfill(
              candidate: candidate,
              agentId: identity.agentId,
              taskId: eventId,
              inEvent: true,
            ),
        ],
        activity: [
          for (final entry in ledger.resolved)
            if (isShown(entry.toolName, entry.args)) entry,
        ],
        agentName: identity.displayName,
      );
    });

/// The ids of the people shown on the People page right now (private ones
/// only while private entries are shown), read only when [ledger] holds a
/// person suggestion.
Future<Set<String>> _shownPeople(Ref ref, ProposalLedger ledger) async {
  bool isPerson(String toolName) =>
      toolName == EventAgentToolNames.suggestPerson;
  final hasPerson =
      ledger.pendingSets.any(
        (set) => set.items.any((item) => isPerson(item.toolName)),
      ) ||
      ledger.resolved.any((entry) => isPerson(entry.toolName));
  if (!hasPerson) return const {};
  return {
    for (final person
        in await ref.read(journalRepositoryProvider).getRelationships())
      if (person.meta.deletedAt == null) person.meta.id,
  };
}

/// One row per pending item of [ledger], a repeat of the same proposal shown
/// once.
List<PendingSuggestion> _openRows(
  ProposalLedger ledger, {
  bool Function(String toolName, Map<String, dynamic> args)? isShown,
}) {
  final seen = <String>{};
  final open = <PendingSuggestion>[];
  for (final set in ledger.pendingSets) {
    for (var index = 0; index < set.items.length; index++) {
      final item = set.items[index];
      if (item.status != ChangeItemStatus.pending) continue;
      if (isShown != null && !isShown(item.toolName, item.args)) continue;
      final fingerprint = ChangeItem.fingerprint(item);
      if (!seen.add(fingerprint)) continue;
      open.add(
        PendingSuggestion(
          changeSet: set,
          itemIndex: index,
          item: item,
          fingerprint: fingerprint,
        ),
      );
    }
  }
  return open;
}

/// What an agent proposes about ITSELF (`taskId == agentId`) — the shape
/// self-owned agents (goal agents today) use for a revision, a next step or
/// a habit check-off — in the task card's shape: the open rows and the
/// resolved ledger, so its card draws them with the same `ProposalsSection`
/// and `ProposalRow`.
final FutureProviderFamily<UnifiedSuggestionList, String>
selfTargetedSuggestionListProvider = FutureProvider.autoDispose
    .family<UnifiedSuggestionList, String>((ref, agentId) async {
      ref.watch(agentUpdateStreamProvider(agentId));
      final ledger = await ref
          .watch(agentRepositoryProvider)
          .getProposalLedger(agentId, taskId: agentId);
      return UnifiedSuggestionList(
        open: _openRows(ledger),
        activity: ledger.resolved,
      );
    });

/// Event-scoped confirmation service. Confirmed event-agent proposals
/// (`suggest_follow_up_task`, `suggest_person`) are applied via
/// [EventToolDispatcher]; rejection only records the decision — which is
/// what keeps a dismissed person from being suggested for the event again.
final eventChangeSetConfirmationServiceProvider =
    Provider<ChangeSetConfirmationService>((ref) {
      final logger = ref.watch(domainLoggerProvider);
      return ChangeSetConfirmationService(
        syncService: ref.watch(agentSyncServiceProvider),
        toolDispatcher: EventToolDispatcher(
          journalDb: ref.watch(journalDbProvider),
          journalRepository: ref.watch(journalRepositoryProvider),
          persistenceLogic: ref.read(persistenceLogicProvider),
          entitiesCacheService: getIt<EntitiesCacheService>(),
          domainLogger: logger,
          taskAgentService: ref.watch(taskAgentServiceProvider),
        ).dispatch,
        labelsRepository: ref.watch(labelsRepositoryProvider),
        domainLogger: logger,
        dispatchIntents: ChangeDispatchIntents(
          scope: eventDispatchScope,
          settingsDb: ref.watch(settingsDbProvider),
        ),
      );
    });

/// Service that persists the project agent's "next steps" recommendations as
/// durable [ProjectRecommendationEntity] rows with individual user actions.
///
/// Falls back to a bare [UpdateNotifications] in tests where one isn't
/// registered, so the service can always notify the project detail page.
final projectRecommendationServiceProvider =
    Provider<ProjectRecommendationService>(
      (ref) {
        final notifications =
            ref.watch(maybeUpdateNotificationsProvider) ??
            UpdateNotifications();
        return ProjectRecommendationService(
          syncService: ref.watch(agentSyncServiceProvider),
          notifications: notifications,
          domainLogger: ref.watch(domainLoggerProvider),
          taskDispatcher: (tool, args, projectId) => ProjectToolDispatcher(
            projectRepository: ref.read(projectRepositoryProvider),
            persistenceLogic: ref.read(persistenceLogicProvider),
            entitiesCacheService: getIt<EntitiesCacheService>(),
            journalDb: ref.read(journalDbProvider),
            domainLogger: ref.read(domainLoggerProvider),
            taskAgentService: ref.read(taskAgentServiceProvider),
          ).dispatch(tool, args, projectId),
          taskRemover: projectTaskRemover(ref),
        );
      },
    );

/// Soft-deletes a task and reports whether it is gone: deleted now, or
/// already — `journalEntityById` filters deleted rows, so a null read means
/// the task is gone, which makes an Undo's retry safe after a reopen that
/// failed once the task was removed (ADR 0097).
ProjectTaskRemover projectTaskRemover(Ref ref) =>
    (taskId) async =>
        await ref.read(journalRepositoryProvider).deleteJournalEntity(taskId) ||
        await ref.read(journalDbProvider).journalEntityById(taskId) == null;

/// Decisions on the project agent's proposed changes, with Undo. Kept alive
/// for the session so a confirmed proposal's effect stays undoable across
/// rebuilds of the page that applied it.
final projectProposalServiceProvider = Provider<ProjectProposalService>(
  (ref) => ProjectProposalService(
    confirmation: ref.watch(projectChangeSetConfirmationServiceProvider),
    projectRepository: ref.watch(projectRepositoryProvider),
    taskRemover: projectTaskRemover(ref),
    domainLogger: ref.watch(domainLoggerProvider),
  ),
);

/// The newest run's next steps for a project, in every status the detail
/// band shows, plus when that run was published. Legacy pending batches are
/// upgraded first. Re-evaluates on the agent's update stream, so a decision
/// made on the band arrives here through the service's notification rather
/// than through a manual invalidation.
final FutureProviderFamily<ProjectNextStepsSnapshot, String>
projectNextStepsProvider = FutureProvider.autoDispose
    .family<ProjectNextStepsSnapshot, String>((ref, projectId) async {
      final agent = await ref.watch(projectAgentProvider(projectId).future);
      final identity = agent?.mapOrNull(agent: (a) => a);
      if (identity == null) return const ProjectNextStepsSnapshot.empty();

      ref.watch(agentUpdateStreamProvider(identity.agentId));

      final service = ref.read(projectRecommendationServiceProvider);
      await service.migratePendingBatches(identity.agentId, projectId);
      return service.currentRunSnapshot(identity.agentId, projectId);
    });

/// Provides a [ChangeSetConfirmationService] with all dependencies resolved.
final Provider<ChangeSetConfirmationService>
changeSetConfirmationServiceProvider =
    Provider.autoDispose<ChangeSetConfirmationService>(
      changeSetConfirmationService,
      name: 'changeSetConfirmationServiceProvider',
    );
ChangeSetConfirmationService changeSetConfirmationService(Ref ref) {
  final labelsRepository = ref.watch(labelsRepositoryProvider);
  final logger = ref.watch(domainLoggerProvider);
  final notificationService = getIt.isRegistered<NotificationRepository>()
      ? ChangeSetNotificationService(
          notificationRepository: getIt<NotificationRepository>(),
          agentRepository: ref.watch(agentRepositoryProvider),
          journalDb: ref.watch(journalDbProvider),
        )
      : null;
  return ChangeSetConfirmationService(
    syncService: ref.watch(agentSyncServiceProvider),
    toolDispatcher: taskToolDispatcher(ref).dispatch,
    approvedToolDispatcher: taskToolDispatcher(ref).dispatchApproved,
    labelsRepository: labelsRepository,
    domainLogger: logger,
    onChangeSetResolved: notificationService?.syncAfterUserDecision,
    dispatchIntents: ChangeDispatchIntents(
      scope: taskDispatchScope,
      settingsDb: ref.watch(settingsDbProvider),
    ),
  );
}

/// The [ChangeDispatchIntents] scope of the task agents' confirmations.
const taskDispatchScope = 'task';

/// The [ChangeDispatchIntents] scope of the project agents' confirmations.
const projectDispatchScope = 'project';

/// The [ChangeDispatchIntents] scope of the event agents' confirmations.
const eventDispatchScope = 'event';

/// Shared journal handlers for approved task-agent and task-chat proposals.
TaskToolDispatcher taskToolDispatcher(Ref ref) => TaskToolDispatcher(
  journalDb: ref.watch(journalDbProvider),
  journalRepository: ref.watch(journalRepositoryProvider),
  checklistRepository: ref.watch(checklistRepositoryProvider),
  labelsRepository: ref.watch(labelsRepositoryProvider),
  persistenceLogic: ref.read(persistenceLogicProvider),
  timeService: ref.read(timeServiceProvider),
  domainLogger: ref.watch(domainLoggerProvider),
  taskAgentService: ref.watch(taskAgentServiceProvider),
  projectRepository: ref.watch(projectRepositoryProvider),
  agentRepository: ref.watch(agentRepositoryProvider),
  syncService: ref.watch(agentSyncServiceProvider),
  pullRequestLinks: ref.watch(pullRequestLinkSourceProvider),
  taskDocuments: ref.watch(taskDocumentSourceProvider),
  documentGenerator: ref.watch(taskDocumentGeneratorProvider),
  proposedDocumentDrafts: ref.watch(proposedDocumentDraftsProvider),
);

/// The device-local drafts of proposed documents between their writing
/// call and their storage (ADR 0187).
final proposedDocumentDraftsProvider = Provider<ProposedDocumentDrafts>(
  (ref) => ProposedDocumentDrafts(settingsDb: ref.watch(settingsDbProvider)),
  name: 'proposedDocumentDraftsProvider',
);

/// Whether the writing call of the proposed document whose effect is
/// `effectKey` was interrupted with no text saved — its card then warns
/// that generating again may cost money again.
final FutureProviderFamily<bool, String>
proposedDocumentOutcomeUnknownProvider = FutureProvider.autoDispose
    .family<bool, String>(
      (ref, effectKey) =>
          ref.watch(proposedDocumentDraftsProvider).outcomeUnknown(effectKey),
      name: 'proposedDocumentOutcomeUnknownProvider',
    );

/// Whether the text of the proposed document whose effect is `effectKey` is
/// already written and saved on this device, waiting to be stored: its card
/// then keeps the skill and model it was written with, and Generate stores
/// it without a new writing call.
final FutureProviderFamily<bool, String> proposedDocumentDraftSavedProvider =
    FutureProvider.autoDispose.family<bool, String>(
      (ref, effectKey) async =>
          await ref.watch(proposedDocumentDraftsProvider).read(effectKey) !=
          null,
      name: 'proposedDocumentDraftSavedProvider',
    );

/// The effect keys of the proposed documents whose writing runs in this
/// app now, wherever it was started: at most one call runs per proposal, a
/// review left and opened again included.
class ProposedDocumentsWriting extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  /// Claims [effectKey] for a writing call; false while one runs for it.
  bool begin(String effectKey) {
    if (state.contains(effectKey)) return false;
    state = {...state, effectKey};
    return true;
  }

  /// Releases [effectKey] once its call has settled.
  void end(String effectKey) => state = {...state}..remove(effectKey);
}

final NotifierProvider<ProposedDocumentsWriting, Set<String>>
proposedDocumentsWritingProvider =
    NotifierProvider<ProposedDocumentsWriting, Set<String>>(
      ProposedDocumentsWriting.new,
      name: 'proposedDocumentsWritingProvider',
    );

/// What a proposed document whose item is already claimed still needs.
enum ProposedDocumentRecovery {
  /// Written, decided elsewhere, or writing now: nothing.
  none,

  /// Left unwritten by an app that died in its writing call on this device:
  /// its draft or its attempt record is here, and no document is.
  interrupted,

  /// Interrupted, then dismissed here: its review says so.
  dismissed,
}

/// What the claimed proposed document of `effectKey` still needs. A task
/// chat records no dispatch to resume (its approval is the user's alone), so
/// its review shows an interrupted proposal's card again to finish, or to
/// warn, from the device's record — never starting a call by itself
/// (ADR 0190).
final FutureProviderFamily<ProposedDocumentRecovery, String>
proposedDocumentRecoveryProvider = FutureProvider.autoDispose
    .family<ProposedDocumentRecovery, String>((ref, effectKey) async {
      if (ref.watch(proposedDocumentsWritingProvider).contains(effectKey)) {
        return ProposedDocumentRecovery.none;
      }
      final drafts = ref.watch(proposedDocumentDraftsProvider);
      if (await drafts.dismissed(effectKey)) {
        return ProposedDocumentRecovery.dismissed;
      }
      if (await drafts.read(effectKey) == null &&
          !await drafts.outcomeUnknown(effectKey)) {
        return ProposedDocumentRecovery.none;
      }
      final written = await ChangeEffect(
        key: effectKey,
      ).created(ref.watch(journalDbProvider), taskDocumentEffectRole);
      return written
          ? ProposedDocumentRecovery.none
          : ProposedDocumentRecovery.interrupted;
    }, name: 'proposedDocumentRecoveryProvider');

/// Project-scoped confirmation service for confirmed project-agent proposals.
final projectChangeSetConfirmationServiceProvider =
    Provider<ChangeSetConfirmationService>((ref) {
      final labelsRepository = ref.watch(labelsRepositoryProvider);
      final logger = ref.watch(domainLoggerProvider);
      return ChangeSetConfirmationService(
        syncService: ref.watch(agentSyncServiceProvider),
        toolDispatcher: ProjectToolDispatcher(
          projectRepository: ref.watch(projectRepositoryProvider),
          persistenceLogic: ref.read(persistenceLogicProvider),
          entitiesCacheService: getIt<EntitiesCacheService>(),
          journalDb: ref.watch(journalDbProvider),
          domainLogger: logger,
          taskAgentService: ref.watch(taskAgentServiceProvider),
        ).dispatch,
        labelsRepository: labelsRepository,
        domainLogger: logger,
        dispatchIntents: ChangeDispatchIntents(
          scope: projectDispatchScope,
          settingsDb: ref.watch(settingsDbProvider),
        ),
        onConfirmedDecision:
            ({
              required changeSet,
              required item,
              required decision,
            }) async {
              if (item.toolName != ProjectAgentToolNames.recommendNextSteps) {
                return;
              }

              await ref
                  .read(projectRecommendationServiceProvider)
                  .recordConfirmedRecommendations(
                    changeSet: changeSet,
                    decision: decision,
                  );
            },
      );
    });
