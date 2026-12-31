import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/agents/agent_db_conversions.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/query/query_answer_builder.dart';
import 'package:lotti/features/agents/query/query_chat_action_service.dart';
import 'package:lotti/features/agents/query/query_chat_model.dart';
import 'package:lotti/features/agents/query/query_chat_projection.dart';
import 'package:lotti/features/agents/query/query_chat_store.dart';
import 'package:lotti/features/agents/query/query_journal_crawler.dart';
import 'package:lotti/features/agents/query/query_source_access.dart';
import 'package:lotti/features/agents/query/query_summary_reader.dart';
import 'package:lotti/features/agents/query/query_task_action_context.dart';
import 'package:lotti/features/agents/query/query_task_action_planner.dart';
import 'package:lotti/features/agents/query/query_text_inference.dart';
import 'package:lotti/features/agents/query/task_chat_log.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/project_agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/vector_search_repository.dart';
import 'package:lotti/features/ai/state/ai_runtime_settings_controller.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/ai_consumption/service/ai_interaction_capture.dart';
import 'package:lotti/features/labels/repository/labels_repository.dart';
import 'package:lotti/features/lockdown/domain/lockdown_state.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/consts.dart';
import 'package:rxdart/rxdart.dart'
    show Rx, StartWithExtension, SwitchMapExtension;

/// Whether the chats of tasks, projects and categories are shown and read.
final queryChatEnabledProvider = Provider<bool>(
  (ref) => ref.watch(configFlagProvider(enableQueryChatFlag)).value ?? false,
);

final querySourceAccessProvider = Provider<QuerySourceAccess>(
  (ref) => QuerySourceAccess(
    journal: ref.watch(journalDbProvider),
    readLockdown: () => ref.read(lockdownControllerProvider),
  ),
);

final queryChatStoreProvider = Provider<QueryChatStore>(
  (ref) => QueryChatStore(
    sync: ref.watch(agentSyncServiceProvider),
    access: ref.watch(querySourceAccessProvider),
  ),
);

/// What was said in a task's chats, for everything that reads the task. Like
/// the rest of what an agent reads, a lockdown of this device's screen does
/// not change it.
final taskChatLogProvider = Provider<TaskChatLog>((ref) {
  final journal = ref.watch(journalDbProvider);
  return TaskChatLog(
    repository: ref.watch(agentRepositoryProvider),
    access: QuerySourceAccess(
      journal: journal,
      readLockdown: () => LockdownState.inactive,
    ),
    enabled: () => journal.getConfigFlag(enableQueryChatFlag),
  );
});

final queryActionContextReaderProvider = Provider<QueryActionContextReader>((
  ref,
) {
  final loader = QueryTaskActionContextLoader(
    access: ref.watch(querySourceAccessProvider),
    documents: ref.watch(taskDocumentSourceProvider),
    readChats: ref.watch(taskChatLogProvider).read,
    readSkills: ref.watch(documentSkillLibraryProvider).list,
  );
  return (taskId, relatedIds) => loader.load(
    taskId,
    relatedIds: relatedIds,
    runningTimerId: ref.read(timeServiceProvider).getCurrent()?.meta.id,
  );
});

final queryChatActionServiceProvider = Provider<QueryChatActionService>(
  (ref) => QueryChatActionService(
    store: ref.watch(queryChatStoreProvider),
    readContext: ref.watch(queryActionContextReaderProvider),
    dispatch: taskToolDispatcher(ref).dispatchApproved,
    labels: ref.watch(labelsRepositoryProvider),
    enabled: () => ref.read(queryChatEnabledProvider),
  ),
);

/// Tracks the actual persisted set, including local and synced approvals.
/// Background wake notifications do not drive chat-owned action state.
final StreamProviderFamily<
  ChangeSetEntity?,
  ({String agentId, String questionId})
>
queryActionChangeSetProvider = StreamProvider.autoDispose
    .family<ChangeSetEntity?, ({String agentId, String questionId})>((
      ref,
      key,
    ) {
      final database = ref.watch(agentDatabaseProvider);
      return database
          .getAgentEntityById('query-chat:${key.questionId}:actions')
          .watchSingleOrNull()
          .map((row) {
            if (row == null) return null;
            final entity = AgentDbConversions.fromEntityRow(row);
            return entity is ChangeSetEntity && entity.agentId == key.agentId
                ? entity
                : null;
          });
    });

class QueryChatTarget {
  const new({
    required this.scope,
    required this.label,
    required this.agent,
    this.categoryId,
    this.categoryLabel,
  });
  final QueryScope scope;
  final String label;
  final AgentIdentityEntity? agent;
  final String? categoryId;
  final String? categoryLabel;
}

/// Reading the query surface reuses its task/project identity. A category's
/// query-only identity is a deterministic singleton with no wake subscription.
final FutureProviderFamily<QueryChatTarget, QueryScope>
queryChatTargetProvider = FutureProvider.autoDispose
    .family<QueryChatTarget, QueryScope>((ref, scope) async {
      ref.watch(lockdownControllerProvider);
      final access = await ref.watch(querySourceAccessProvider).load([
        scope.id,
      ]);
      final home = access.entries[scope.id];
      if (!access.allowsScope(scope)) throw const QueryScopeUnavailable();
      final categoryId = switch (scope.kind) {
        QueryScopeKind.category => scope.id,
        QueryScopeKind.journal || QueryScopeKind.unknown => null,
        QueryScopeKind.task || QueryScopeKind.project => home!.meta.categoryId,
      };
      final category = access.categories[categoryId];
      AgentIdentityEntity? agent;
      String label;
      switch (scope.kind) {
        case QueryScopeKind.task:
          if (home is! Task) throw const QueryScopeUnavailable();
          label = home.data.title;
          agent = (await ref.watch(
            taskAgentProvider(scope.id).future,
          ))?.mapOrNull(agent: (e) => e);
        case QueryScopeKind.project:
          if (home is! ProjectEntry) throw const QueryScopeUnavailable();
          label = home.data.title;
          agent = (await ref.watch(
            projectAgentProvider(scope.id).future,
          ))?.mapOrNull(agent: (e) => e);
        case QueryScopeKind.category:
          label = category!.name;
          final service = ref.watch(agentServiceProvider);
          final id = '${AgentKinds.categoryAgent}:${scope.id}';
          agent =
              await service.getAgent(id) ??
              await service.createAgent(
                kind: AgentKinds.categoryAgent,
                displayName: label,
                agentId: id,
                allowedCategoryIds: {scope.id},
                config: AgentConfig(profileId: category.defaultProfileId),
              );
        case QueryScopeKind.journal || QueryScopeKind.unknown:
          // A journal question is answered headless, in the front agent's
          // thread; no query chat is ever opened on it.
          throw const QueryScopeUnavailable();
      }
      if (agent?.lifecycle == AgentLifecycle.destroyed ||
          agent?.deletedAt != null) {
        agent = null;
      }
      return QueryChatTarget(
        scope: scope,
        label: label,
        agent: agent,
        categoryId: categoryId,
        categoryLabel: category?.name,
      );
    }, retry: (_, _) => null);

typedef QueryBuilderFactory = Future<QueryAnswerBuilder> Function(
  QueryScope scope,
  String agentId,
  String chatId,
);

class QueryInferenceUnavailable implements Exception {
  const new();
}

/// Both question answering and explicit audio enrichment use the same live
/// agent/category profile, including a deliberately disabled configuration.
final FutureProviderFamily<ResolvedProfile?, QueryChatKey>
queryProfileProvider = FutureProvider.autoDispose
    .family<ResolvedProfile?, QueryChatKey>((ref, key) async {
      // Imperative query/audio actions read this future without a widget
      // subscription. Keep the profile and its dependencies alive while
      // database-backed setup resolution crosses frames, then release them.
      final loading = ref.keepAlive();
      try {
        if (key.scope.kind == QueryScopeKind.category) {
          final current = await ref.read(querySourceAccessProvider).load([
            key.scope.id,
          ]);
          if (!current.allowsCategory(key.scope.id)) return null;
          final profileId = current.categories[key.scope.id]?.defaultProfileId;
          return profileId == null
              ? null
              : await ref
                    .read(profileResolverProvider)
                    .resolveByProfileId(profileId);
        }
        if (key.scope.kind == QueryScopeKind.journal) {
          // A journal answer has no owner whose setup it could run on, and no
          // single category: the Settings default answers it, else the
          // built-in model. The asking agent's own setup is for its routing.
          ref.watch(
            defaultInferenceProfileControllerProvider.select(
              (value) => value.value,
            ),
          );
          return (await ref
                  .read(profileResolverProvider)
                  .resolveStandalone(
                    agentConfig: const AgentConfig(),
                    legacyModelId: meliousGlm52ModelId,
                  ))
              .profile;
        }
        return (await ref.watch(
          agentResolvedSetupProvider(key.agentId).future,
        ))?.profile;
      } finally {
        loading.close();
      }
    }, retry: (_, _) => null);

final queryBuilderFactoryProvider = Provider<QueryBuilderFactory>((ref) {
  final access = ref.watch(querySourceAccessProvider);
  final journal = ref.watch(journalDbProvider);
  final cloud = ref.watch(cloudInferenceRepositoryProvider);
  final agents = ref.watch(agentRepositoryProvider);
  final vectorSearch = ref.watch(vectorSearchRepositoryProvider);
  return (scope, agentId, chatId) async {
    final current = await access.load([scope.id]);
    final categoryId = switch (scope.kind) {
      QueryScopeKind.category => scope.id,
      QueryScopeKind.journal || QueryScopeKind.unknown => null,
      QueryScopeKind.task ||
      QueryScopeKind.project => current.entries[scope.id]?.meta.categoryId,
    };
    final profile = await ref.read(
      queryChatProfileProvider((agentId: agentId, scope: scope)).future,
    );
    if (profile == null || profile.chatModelUnavailable) {
      throw const QueryInferenceUnavailable();
    }
    return QueryAnswerBuilder(
      readActionContext: scope.kind == QueryScopeKind.task
          ? ref.read(queryActionContextReaderProvider)
          : null,
      // Journal-wide questions have no home to read reports from: they
      // search the journal itself, across every visible category.
      summaryReader: scope.spansCategories
          ? null
          : QuerySummaryReader(
              journal: journal,
              access: access,
              repository: agents,
            ),
      crawler: QueryJournalCrawler(
        journal: journal,
        access: access,
        search: (words) => getIt<Fts5Db>().matchIds(
          words,
          anyTerm: true,
          prefixLastWord: false,
        ),
        meaning: vectorSearch != null
            ? (query, categoryIds) async => [
                for (final entity in (await vectorSearch.searchRelatedEntries(
                  query: query,
                  categoryIds: categoryIds,
                )).entities)
                  entity.meta.id,
              ]
            : null,
      ),
      access: access,
      inference: QueryTextInference.forProfile(
        cloud: cloud,
        profile: profile,
        agentId: agentId,
        chatId: chatId,
        categoryId: categoryId,
        taskId: scope.kind == QueryScopeKind.task ? scope.id : null,
        capture: getIt.isRegistered<AiInteractionCapture>()
            ? getIt<AiInteractionCapture>()
            : null,
      ),
    );
  };
});

class QueryChatData {
  const new({required this.projection, required this.access});
  final QueryChatProjection projection;
  final QueryAccessSnapshot access;
}

typedef QueryChatKey = ({String agentId, QueryScope scope});

/// Database changes refresh the snapshot without replacing established history
/// with a loading shell. Only the latest read may publish a result or error.
final StreamProviderFamily<QueryChatData, QueryChatKey> queryChatDataProvider =
    StreamProvider.autoDispose.family<QueryChatData, QueryChatKey>((ref, key) {
      final store = ref.watch(queryChatStoreProvider);
      final agentDb = ref.watch(agentDatabaseProvider);
      final journal = ref.watch(journalDbProvider);
      Future<QueryChatData> load() async {
        final projection = await store.load(key.agentId);
        final sources = <String>{
          key.scope.id,
          for (final chat in projection.chats) chat.scope.id,
          for (final row in [
            ...projection.chats.expand((c) => c.events),
            ...projection.memories,
          ])
            ...queryEventDependencies(row.data).map((s) => s.id),
        };
        final access = await store.access.load(sources);
        return QueryChatData(projection: projection, access: access);
      }

      // Keep the existing snapshot visible during a reload. Switching the
      // inner stream detaches both values and errors from a superseded read.
      final lockdownChanges = StreamController<void>(sync: true);
      ref
        ..listen(
          lockdownControllerProvider,
          (_, _) => lockdownChanges.add(null),
        )
        ..onDispose(() => unawaited(lockdownChanges.close()));
      return Rx.merge<void>([
        agentDb.tableUpdates(TableUpdateQuery.onTable(agentDb.agentEntities)),
        journal.tableUpdates(
          TableUpdateQuery.onAllTables([
            journal.journal,
            journal.categoryDefinitions,
            journal.configFlags,
          ]),
        ),
        lockdownChanges.stream,
      ]).startWith(null).switchMap((_) => Stream.fromFuture(load()));
    });

/// Each scope owns its navigation toggle. Disabling the feature closes every
/// open scope without deleting its saved conversations.
final NotifierProviderFamily<QueryPaneOpen, bool, QueryScope>
queryPaneOpenProvider =
    NotifierProvider.family<QueryPaneOpen, bool, QueryScope>(QueryPaneOpen.new);

class QueryPaneOpen extends Notifier<bool> {
  new(this.scope);
  final QueryScope scope;
  @override
  bool build() {
    ref.watch(queryChatEnabledProvider);
    return false;
  }

  bool get open => state;
  set open(bool value) => state = value && ref.read(queryChatEnabledProvider);
}
