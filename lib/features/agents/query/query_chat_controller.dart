import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/query/query_chat_projection.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/query/query_journal_crawler.dart';
import 'package:lotti/features/agents/query/query_text_inference.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/ai/repository/inference_http_exception.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/short_title.dart';

enum QueryTurnStatus { idle, running, failed, unavailable, hidden, cancelled }

class QueryChatLocal {
  const new({
    this.draft = '',
    this.draftPrivate = false,
    this.status = QueryTurnStatus.idle,
    this.checked = 0,
    this.expanded = false,
    this.homeOnly = false,
    this.kind,
    this.answering = false,
    this.requestQuestionId,
    this.provisional,
    this.draftRetracted = false,
  });
  final String draft;
  final bool draftPrivate;
  final QueryTurnStatus status;
  final int checked;
  final bool expanded;
  final bool homeOnly;
  final QuerySourceKind? kind;
  final bool answering;

  /// Ephemeral synthesis only; never persisted before validation.
  final QueryChatAnswer? provisional;
  final bool draftRetracted;

  /// The saved question for the current/last attempt; null before persistence.
  final String? requestQuestionId;

  QueryChatLocal copyWith({
    String? draft,
    bool? draftPrivate,
    QueryTurnStatus? status,
    int? checked,
    bool? expanded,
    bool? homeOnly,
    QuerySourceKind? kind,
    bool clearKind = false,
    bool? answering,
    String? requestQuestionId,
    bool clearRequestQuestion = false,
    QueryChatAnswer? provisional,
    bool clearProvisional = false,
    bool? draftRetracted,
  }) => QueryChatLocal(
    draft: draft ?? this.draft,
    draftPrivate: draftPrivate ?? this.draftPrivate,
    status: status ?? this.status,
    checked: checked ?? this.checked,
    expanded: expanded ?? this.expanded,
    homeOnly: homeOnly ?? this.homeOnly,
    kind: clearKind ? null : kind ?? this.kind,
    answering: answering ?? this.answering,
    provisional: clearProvisional ? null : provisional ?? this.provisional,
    draftRetracted: draftRetracted ?? this.draftRetracted,
    requestQuestionId: clearRequestQuestion
        ? null
        : requestQuestionId ?? this.requestQuestionId,
  );
}

class QueryChatSession {
  const new({this.selectedId, this.chats = const {}});
  final String? selectedId;
  final Map<String, QueryChatLocal> chats;
  QueryChatLocal local(String id) => chats[id] ?? const QueryChatLocal();
}

/// Kept alive so navigating to a source or switching chats preserves drafts
/// and running requests. Each request owns its cancellation token.
final NotifierProviderFamily<
  QueryChatController,
  QueryChatSession,
  QueryChatKey
>
queryChatControllerProvider =
    NotifierProvider.family<
      QueryChatController,
      QueryChatSession,
      QueryChatKey
    >(QueryChatController.new);

class QueryChatController extends Notifier<QueryChatSession> {
  new(this.key);
  final QueryChatKey key;
  final _runs = <String, QueryCancellation>{};
  final _observed = <String>{};
  ProviderSubscription<AsyncValue<QueryChatData>>? _runningHistory;

  /// How long a task's chats must be quiet before its agent is told to read
  /// them: once for an exchange, not after every message.
  static const quietPeriod = Duration(minutes: 1);
  Timer? _quiet;

  @override
  QueryChatSession build() {
    ref
      ..listen(queryChatEnabledProvider, (_, enabled) {
        if (!enabled) _cancelAll();
      })
      ..listen(configFlagProvider('private'), (previous, next) {
        if (previous?.value == true && next.value != true) _cancelAll();
      })
      ..listen(lockdownControllerProvider, (_, _) => _cancelAll())
      ..onDispose(() {
        for (final run in _runs.values) {
          run.cancel();
        }
        _runs.clear();
        _runningHistory?.close();
        _quiet?.cancel();
      });
    return const QueryChatSession();
  }

  /// Only active requests retain a database subscription after navigation.
  /// Drafts can remain in memory without reloading every opened task's history
  /// on each journal notification.
  void _watchRunningHistory() {
    _runningHistory ??= ref.listen(queryChatDataProvider(key), (_, next) {
      final projection = next.value?.projection;
      if (projection == null) {
        if (next.hasError) _cancelAll();
        return;
      }
      for (final entry in state.chats.entries.toList()) {
        final draft = entry.value.provisional;
        if (draft == null) continue;
        final chat = projection.chats
            .where((c) => c.id == entry.key)
            .firstOrNull;
        if (chat == null) {
          _runs.remove(entry.key)?.cancel();
          state = QueryChatSession(
            selectedId: state.selectedId == entry.key ? null : state.selectedId,
            chats: {...state.chats}..remove(entry.key),
          );
          continue;
        }
        if (chat.answerFor(draft.questionId) != null &&
            entry.value.status != QueryTurnStatus.running) {
          _set(entry.key, entry.value.copyWith(clearProvisional: true));
        } else if (_runs[entry.key] case final run?) {
          if (draft.recalledMemoryIds.any(
            (id) => !projection.memories.any((m) => m.id == id),
          )) {
            cancel(entry.key);
          } else {
            unawaited(_recheckProvisional(entry.key, draft, run));
          }
        }
      }
      final live = projection.chats.map((c) => c.id).toSet();
      for (final removed in _observed.difference(live)) {
        _runs.remove(removed)?.cancel();
        final remaining = {...state.chats}..remove(removed);
        state = QueryChatSession(
          selectedId: state.selectedId == removed ? null : state.selectedId,
          chats: remaining,
        );
      }
      _observed
        ..clear()
        ..addAll(live);
      _releaseIdleHistory();
    });
  }

  void _releaseIdleHistory() {
    if (_runs.isNotEmpty ||
        state.chats.values.any((c) => c.provisional != null)) {
      return;
    }
    _runningHistory?.close();
    _runningHistory = null;
    _observed.clear();
  }

  Future<void> _recheckProvisional(
    String id,
    QueryChatAnswer draft,
    QueryCancellation run,
  ) async {
    try {
      final access = await ref
          .read(queryChatStoreProvider)
          .access
          .load(
            draft.dependencies.map((source) => source.id),
          );
      if (!ref.mounted || run.isCancelled || !identical(_runs[id], run)) return;
      final scoped = [
        ...draft.evidence.map((e) => e.source),
        ...draft.coverage.unreadableSources,
        ...draft.dependencies.where(
          // Summary answers have owner dependencies rather than quote cards.
          // Their owners must remain in scope throughout provisional rendering.
          (s) => draft.summaryBased || s.id == key.scope.id,
        ),
      ];
      if (!access.allowsContent(draft.dependencies, private: draft.private) ||
          scoped.any(
            (s) =>
                access.entries[s.id]?.meta.categoryId != s.categoryId ||
                (draft.summaryBased &&
                    access.entries[s.id]?.meta.deletedAt != null),
          ) ||
          // Only the draft's sources were loaded: a home scope is held by
          // its sources above, a scope without one is checked here.
          (!key.scope.hasHome && !access.allowsScope(key.scope))) {
        cancel(id);
      }
    } catch (_) {
      if (ref.mounted && identical(_runs[id], run)) cancel(id);
    }
  }

  /// What is said here is part of the task (ADR 0237). Told as a change to
  /// it, so the agent's own rhythm and its switches decide when it reads; an
  /// app closed meanwhile only leaves it to the agent's next run.
  void _tellAgentWhenQuiet() {
    _quiet?.cancel();
    if (!ref.mounted || key.scope.kind != QueryScopeKind.task) return;
    final notifications = ref.read(updateNotificationsProvider);
    _quiet = Timer(quietPeriod, () {
      if (_runs.isEmpty) notifications.notify({key.scope.id});
    });
  }

  void _set(String id, QueryChatLocal local) {
    if (!ref.mounted) return;
    state = QueryChatSession(
      selectedId: state.selectedId,
      chats: {...state.chats, id: local},
    );
  }

  void _cancelAll() {
    // Publication can finish before its history projection arrives. Those
    // retained drafts still need clearing when access becomes unavailable.
    _runs.keys.toList().forEach(cancel);
    for (final entry in state.chats.entries.toList()) {
      if (entry.value.provisional != null && !_runs.containsKey(entry.key)) {
        _set(entry.key, entry.value.copyWith(clearProvisional: true));
      }
    }
    _releaseIdleHistory();
  }

  void select(String? id) =>
      state = QueryChatSession(selectedId: id, chats: state.chats);

  /// The chat of this scope last spoken in that [matches], among those the
  /// pane would show: one it hides cannot be gone back to.
  Future<QueryChatHistory?> _open(
    bool Function(QueryChatHistory chat) matches,
  ) async {
    final chats = (await ref.read(queryChatStoreProvider).load(key.agentId))
        .chats
        .where(
          (chat) => !chat.archived && chat.scope == key.scope && matches(chat),
        );
    if (!ref.mounted) return null;
    return (await ref.read(querySourceAccessProvider).readable(chats))
        .firstOrNull;
  }

  /// Opens the chat about the proposal [item], or starts it with [message].
  Future<void> discuss(
    ChangeItem item, {
    required String title,
    required String message,
  }) async {
    final fingerprint = ChangeItem.fingerprint(item);
    final open = await _open(
      (chat) =>
          chat.discusses != null &&
          ChangeItem.fingerprint(chat.discusses!) == fingerprint,
    );
    if (!ref.mounted) return;
    if (open != null) return select(open.id);
    final id = await create(title, discusses: item);
    if (ref.mounted) await send(id, text: message);
  }

  /// Opens the chat of document [documentId] — the one it was written from, or
  /// one opened on it since — or starts one called after its [title]. Returns
  /// the chat's id; null when the user has left meanwhile.
  ///
  /// A chat belongs to one document: a second one written in it gets a chat of
  /// its own here. Asked for twice at once, one is started.
  Future<String?> aboutDocument(String documentId, {required String title}) =>
      _openingDocuments[documentId] ??=
          _aboutDocument(
            documentId,
            title,
          ).whenComplete(() {
            // Not returned: it would wait for itself.
            _openingDocuments.remove(documentId);
          });

  final _openingDocuments = <String, Future<String?>>{};

  Future<String?> _aboutDocument(String documentId, String title) async {
    final documents = await ref
        .read(taskDocumentSourceProvider)
        ?.documentsOf(key.scope.id);
    if (!ref.mounted) return null;
    final existing = {...?documents?.map((it) => it.id), documentId};
    final open = await _open(
      (chat) => chat.aboutDocumentId(existing) == documentId,
    );
    if (!ref.mounted) return null;
    if (open == null) return create(title, documentId: documentId);
    select(open.id);
    return open.id;
  }

  /// Opens a chat to have a new document written, called [title] until the user
  /// has said what they need. One that was opened and never used is opened
  /// again; asked for twice at once, one is started.
  Future<void> startDocument({required String title}) =>
      _startingDocument ??= _startDocument(
        title,
      ).whenComplete(() => _startingDocument = null);

  Future<void>? _startingDocument;

  Future<void> _startDocument(String title) async {
    final open = await _open(
      (chat) => chat.startsDocument && chat.questions.isEmpty,
    );
    if (!ref.mounted) return;
    if (open != null) return select(open.id);
    await create(title, discusses: QueryChatHistory.newDocument);
  }

  /// Opens the last chat about the whole task again, or starts one called
  /// [title].
  Future<void> aboutTask({required String title}) async {
    final open = await _open(
      (chat) =>
          chat.documentId == null &&
          !chat.startsDocument &&
          chat.createdDocumentIds.isEmpty,
    );
    if (!ref.mounted) return;
    if (open != null) return select(open.id);
    await create(title);
  }

  Future<String> create(
    String title, {
    bool private = false,
    ChangeItem? discusses,
    String? documentId,
  }) async {
    final authoredPrivate =
        private || ref.read(configFlagProvider('private')).value == true;
    final id = await ref
        .read(queryChatStoreProvider)
        .create(
          key.agentId,
          key.scope,
          title,
          private: authoredPrivate,
          discusses: discusses,
          documentId: documentId,
        );
    if (ref.mounted) select(id);
    return id;
  }

  void updateDraft(String id, String text, {bool? private}) => _set(
    id,
    state
        .local(id)
        .copyWith(
          draft: text,
          draftPrivate:
              private ?? ref.read(configFlagProvider('private')).value ?? false,
        ),
  );

  void narrow(
    String id, {
    bool? homeOnly,
    QuerySourceKind? kind,
    bool clearKind = false,
  }) => _set(
    id,
    state
        .local(id)
        .copyWith(homeOnly: homeOnly, kind: kind, clearKind: clearKind),
  );

  Future<void> rename(String id, String title, {bool private = false}) => ref
      .read(queryChatStoreProvider)
      .rename(
        key.agentId,
        id,
        title,
        private:
            private || ref.read(configFlagProvider('private')).value == true,
      );
  Future<void> archive(String id, {required bool archived}) async {
    await ref
        .read(queryChatStoreProvider)
        .archive(key.agentId, id, archived: archived);
    if (ref.mounted && archived && state.selectedId == id) select(null);
  }

  Future<void> markRead(String id, String throughEventId) => ref
      .read(queryChatStoreProvider)
      .markRead(key.agentId, id, throughEventId);

  Future<void> delete(String id, {required bool forget}) async {
    _runs.remove(id)?.cancel();
    _set(
      id,
      state
          .local(id)
          .copyWith(status: QueryTurnStatus.cancelled, clearProvisional: true),
    );
    _releaseIdleHistory();
    await ref
        .read(queryChatStoreProvider)
        .delete(key.agentId, id, forget: forget);
    _tellAgentWhenQuiet();
    if (!ref.mounted) return;
    final remaining = {...state.chats}..remove(id);
    state = QueryChatSession(
      selectedId: state.selectedId == id ? null : state.selectedId,
      chats: remaining,
    );
  }

  void cancel(String id) {
    _runs[id]?.cancel();
    // Keep the slot occupied until cleanup completes, preventing a retry from
    // racing a cancelled request's terminal event.
    _set(
      id,
      state
          .local(id)
          .copyWith(status: QueryTurnStatus.cancelled, clearProvisional: true),
    );
  }

  /// Sends the draft, or retries [retryQuestionId], or says [text] — a reply
  /// the user tapped — leaving the draft they may be writing as it is.
  Future<void> send(String id, {String? retryQuestionId, String? text}) async {
    if (_runs.containsKey(id)) return;
    final local = state.local(id);
    final message = text ?? local.draft;
    final showPrivate = ref.read(configFlagProvider('private')).value ?? false;
    final private = text == null ? local.draftPrivate : showPrivate;
    if (retryQuestionId == null && message.trim().isEmpty) return;
    if (private && !showPrivate) return;
    final untold = _quiet?.isActive ?? false;
    _quiet?.cancel();
    final cancellation = QueryCancellation();
    _runs[id] = cancellation;
    _set(
      id,
      local.copyWith(
        status: QueryTurnStatus.running,
        checked: 0,
        expanded: false,
        answering: false,
        clearProvisional: true,
        draftRetracted: false,
        requestQuestionId: retryQuestionId,
        clearRequestQuestion: retryQuestionId == null,
      ),
    );
    final store = ref.read(queryChatStoreProvider);
    final logger = ref.read(domainLoggerProvider);
    AgentQueryChatEventEntity? question;
    var stage = 'setup';
    try {
      _watchRunningHistory();
      final builder = await ref.read(queryBuilderFactoryProvider)(
        key.scope,
        key.agentId,
        id,
      );
      cancellation.check();
      stage = 'loadChat';
      var projection = await store.load(key.agentId);
      var chat = projection.chats.where((c) => c.id == id).firstOrNull;
      if (chat == null || chat.archived) throw const QueryScopeUnavailable();
      if (retryQuestionId == null) {
        // Named after what is asked for, not after the button that opened it.
        if (chat.startsDocument && chat.questions.isEmpty) {
          stage = 'nameChat';
          await store.rename(
            key.agentId,
            id,
            shortTitle(message),
            private: private,
          );
        }
        stage = 'saveQuestion';
        question = await store.ask(
          key.agentId,
          id,
          message,
          private: private,
        );
        if (text == null && state.local(id).draft == local.draft) {
          _set(id, state.local(id).copyWith(draft: ''));
        }
      } else {
        question = chat.questions
            .where((q) => q.id == retryQuestionId)
            .firstOrNull;
        if (question == null || chat.answerFor(question.id) != null) {
          _set(id, state.local(id).copyWith(status: QueryTurnStatus.idle));
          return;
        }
      }
      cancellation.check();
      _set(id, state.local(id).copyWith(requestQuestionId: question.id));
      stage = 'readHistory';
      projection = await store.load(key.agentId);
      chat = projection.chats.where((c) => c.id == id).firstOrNull;
      if (chat == null) throw const QueryCancelled();
      stage = 'search';
      final result = await builder.build(
        chat: chat,
        question: question,
        memories: projection.memories,
        cancellation: cancellation,
        homeOnly: local.homeOnly,
        kind: local.kind,
        onSynthesisReady: (answer) {
          cancellation.check();
          _set(id, state.local(id).copyWith(provisional: answer));
        },
        onAnswerText: (text) {
          cancellation.check();
          if (!ref.mounted || !identical(_runs[id], cancellation)) return;
          final current = state.local(id).provisional;
          if (current != null) {
            _set(
              id,
              state
                  .local(id)
                  .copyWith(provisional: current.copyWith(text: text)),
            );
          }
        },
        onAnswering: () {
          if (!cancellation.isCancelled) {
            stage = 'answer';
            _set(id, state.local(id).copyWith(answering: true));
          }
        },
        onProgress: (checked, {required expanded}) {
          if (!cancellation.isCancelled) {
            _set(
              id,
              state.local(id).copyWith(checked: checked, expanded: expanded),
            );
          }
        },
      );
      cancellation.check();
      stage = 'publish';
      final published = await store.publish(key.agentId, id, result);
      if (!published) throw const QueryCancelled();
      // A document version the answer holds is written now, not reviewed
      // (ADR 0167). A failure leaves it pending on its row in the chat, so it
      // never fails the answer that was just saved.
      if (result.answer.proposedActions.any(
        (item) => item.toolName == TaskAgentToolNames.writeDocumentVersion,
      )) {
        try {
          await ref
              .read(queryChatActionServiceProvider)
              .writeDocuments(
                agentId: key.agentId,
                chatId: id,
                questionId: question.id,
              );
        } catch (error, stack) {
          // Errors can carry document text: record only their type.
          logger.error(
            LogDomain.chat,
            error.runtimeType.toString(),
            errorType: error.runtimeType,
            message: 'Writing the document versions of the answer failed',
            subDomain: 'query.send',
            stackTrace: stack,
          );
        }
      }
      if (ref.mounted) {
        final visible = ref
            .read(queryChatDataProvider(key))
            .value
            ?.projection
            .chats
            .where((c) => c.id == id)
            .firstOrNull
            ?.answerFor(question.id);
        _set(
          id,
          state
              .local(id)
              .copyWith(
                status: QueryTurnStatus.idle,
                clearProvisional: visible != null,
              ),
        );
      }
    } catch (error, stack) {
      if (ref.mounted && identical(_runs[id], cancellation)) {
        final local = state.local(id);
        _set(
          id,
          local.copyWith(
            draftRetracted:
                local.provisional?.text.isNotEmpty == true &&
                error is! QueryCancelled &&
                error is! QueryScopeUnavailable,
            clearProvisional: true,
          ),
        );
      }
      if (error is! QueryCancelled &&
          error is! QueryScopeUnavailable &&
          error is! QueryInferenceUnavailable) {
        // Provider errors can contain prompts, responses or credentials.
        // Record only their type, stage and numeric HTTP status, never text.
        final httpStatus = error is InferenceHttpException
            ? error.statusCode
            : null;
        logger.error(
          LogDomain.chat,
          error.runtimeType.toString(),
          errorType: error.runtimeType,
          message:
              'Query failed during $stage'
              '${httpStatus == null ? '' : ' (httpStatus=$httpStatus)'}',
          subDomain: 'query.send',
          stackTrace: stack,
        );
      }
      if (question != null) {
        try {
          await store.fail(
            key.agentId,
            id,
            question.id,
            cancelled: error is QueryCancelled,
          );
        } catch (_) {
          /* The UI still offers retry if persisting the failure fails. */
        }
      }
      if (ref.mounted && identical(_runs[id], cancellation)) {
        _set(
          id,
          state
              .local(id)
              .copyWith(
                status: switch (error) {
                  QueryInferenceUnavailable() => QueryTurnStatus.unavailable,
                  QueryScopeUnavailable() => QueryTurnStatus.hidden,
                  QueryCancelled() => QueryTurnStatus.cancelled,
                  _ => QueryTurnStatus.failed,
                },
              ),
        );
      }
    } finally {
      if (identical(_runs[id], cancellation)) _runs.remove(id);
      _releaseIdleHistory();
      if (question != null || untold) _tellAgentWhenQuiet();
    }
  }
}
