import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/query/query_chat_store.dart';
import 'package:lotti/features/agents/query/query_journal_crawler.dart';
import 'package:lotti/features/agents/query/query_task_action_planner.dart';
import 'package:lotti/features/agents/service/change_set_confirmation_service.dart';
import 'package:lotti/features/agents/service/suggestion_retraction_service.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/labels/repository/labels_repository.dart';

/// The only bridge from query chat to task mutations. Callers supply identifiers
/// and a human verdict, never executable arguments. Saved reviewed arguments,
/// live chat visibility and task ownership are checked at every dispatch.
class QueryChatActionService {
  new({
    required this.store,
    required this.readContext,
    required this.dispatch,
    required this.labels,
    required this.enabled,
  });

  final QueryChatStore store;
  final QueryActionContextReader readContext;
  final ApprovedTaskToolDispatch dispatch;
  final LabelsRepository labels;
  final bool Function() enabled;
  final _running = <String>{};

  Future<({QueryChatAnswer answer, String taskId, ChangeItem? discusses})>
  _authorize(
    String agentId,
    String chatId,
    String questionId,
  ) async {
    if (!enabled()) throw const QueryScopeUnavailable();
    final chat = (await store.load(
      agentId,
    )).chats.where((c) => c.id == chatId).firstOrNull;
    final answer = chat?.answerFor(questionId)?.data;
    if (chat == null ||
        chat.archived ||
        chat.scope.kind != QueryScopeKind.task ||
        answer is! QueryChatAnswer ||
        answer.proposedActions.isEmpty) {
      throw const QueryScopeUnavailable();
    }
    final current = await store.access.load([
      chat.scope.id,
      ...answer.dependencies.map((s) => s.id),
    ]);
    final home = current.entries[chat.scope.id];
    if (home is! Task ||
        !current.allowsEntry(home) ||
        !current.allowsEvent(answer) ||
        answer.dependencies.any(
          (s) =>
              current.entries[s.id]?.meta.categoryId != s.categoryId ||
              current.entries[s.id]?.meta.deletedAt != null,
        )) {
      throw const QueryScopeUnavailable();
    }
    return (
      answer: answer,
      taskId: chat.scope.id,
      discusses: chat.discusses,
    );
  }

  /// Resolves every pending item of the reviewed set: acceptance confirms
  /// them as one `confirmAll` gesture, dismissal rejects them. Items already
  /// decided one by one keep their verdicts. A set of one item is that item's
  /// own decision, so a lone status change can be accepted here; in a larger
  /// set it waits for [resolveItem]. A proposed document is never written
  /// here: only its own card's Generate starts that call (ADR 0190).
  Future<List<ToolExecutionResult>> resolve({
    required String agentId,
    required String chatId,
    required String questionId,
    required bool approved,
  }) => _exclusive(agentId, chatId, questionId, const [], () async {
    await _authorize(agentId, chatId, questionId);
    final set = await store.decideActions(
      agentId,
      chatId,
      questionId,
      approved: approved,
    );
    if (set == null) {
      if (approved) throw const QueryScopeUnavailable();
      return const <ToolExecutionResult>[];
    }
    final service = _confirmation(agentId, chatId, questionId);
    if (approved) {
      return set.items.length == 1 &&
              set.items.single.toolName != TaskAgentToolNames.proposeDocument
          ? [await service.confirmItem(set, 0)]
          : service.confirmAll(set);
    }
    for (final (index, item) in set.items.indexed) {
      if (item.status == ChangeItemStatus.pending) {
        await service.rejectItem(set, index);
      }
    }
    return const <ToolExecutionResult>[];
  });

  /// Writes the document versions the answer to [questionId] holds, at once
  /// and with no verdict asked (ADR 0167): the request in the chat is what
  /// the user wanted written, and every earlier version stays in the
  /// document's history. Each is applied as its own item, so the rest of the
  /// set still waits for the user. A version that could not be written stays
  /// pending, to be applied from its row. Returns the dispatch results, empty
  /// when the set was dismissed or a decision is already in flight.
  Future<List<ToolExecutionResult>> writeDocuments({
    required String agentId,
    required String chatId,
    required String questionId,
  }) => _exclusive(agentId, chatId, questionId, const [], () async {
    await _authorize(agentId, chatId, questionId);
    final set = await store.openActions(agentId, chatId, questionId);
    if (set == null) return const <ToolExecutionResult>[];
    final service = _confirmation(agentId, chatId, questionId);
    return [
      for (final (index, item) in set.items.indexed)
        if (item.toolName == TaskAgentToolNames.writeDocumentVersion &&
            item.status == ChangeItemStatus.pending)
          await service.confirmItem(set, index),
    ];
  });

  /// Confirms or rejects the single item at [itemIndex] — the per-item
  /// gesture, recorded as [ChecklistApprovalMode.individual]. The rest of the
  /// set stays pending. [choices] are what the user chose on a proposed
  /// document's card. Returns the dispatch result of a confirmation, or null
  /// for a rejection or a decision already in flight. A document written in a
  /// chat about a proposal on the task's card takes that proposal off it.
  Future<ToolExecutionResult?> resolveItem({
    required String agentId,
    required String chatId,
    required String questionId,
    required int itemIndex,
    required bool approved,
    Map<String, dynamic>? choices,
  }) => _exclusive(agentId, chatId, questionId, null, () async {
    final current = await _authorize(agentId, chatId, questionId);
    final set = await store.openActions(agentId, chatId, questionId);
    if (set == null) throw const QueryScopeUnavailable();
    final service = _confirmation(agentId, chatId, questionId);
    if (approved) {
      final result = await service.confirmItem(
        set,
        itemIndex,
        choices: choices,
      );
      if (result.success &&
          current.discusses != null &&
          set.items[itemIndex].toolName == TaskAgentToolNames.proposeDocument) {
        await _withdraw(current.discusses!, agentId, current.taskId);
      }
      return result;
    }
    await service.rejectItem(set, itemIndex);
    return null;
  });

  /// Takes the proposal [item] off the task's card, where it still waits: the
  /// document it asked for has been written from the chat about it.
  Future<void> _withdraw(ChangeItem item, String agentId, String taskId) async {
    final service = SuggestionRetractionService(syncService: store.sync);
    final plan = await service.plan(
      agentId: agentId,
      taskId: taskId,
      requests: [
        RetractionRequest(
          fingerprint: ChangeItem.fingerprint(item),
          reason: 'Talked through in the task chat and written from there.',
        ),
      ],
    );
    await service.applyStaged(plan.staged);
  }

  /// One decision per answer at a time; a concurrent one returns [busy].
  Future<T> _exclusive<T>(
    String agentId,
    String chatId,
    String questionId,
    T busy,
    Future<T> Function() run,
  ) async {
    final key = '$agentId:$chatId:$questionId';
    if (!_running.add(key)) return busy;
    try {
      return await run();
    } finally {
      _running.remove(key);
    }
  }

  /// Both dispatch channels re-check access; the receipt remains separate
  /// from model arguments and is present only for a persisted chat approval.
  ChangeSetConfirmationService _confirmation(
    String agentId,
    String chatId,
    String questionId,
  ) {
    Future<ToolExecutionResult> authorizedDispatch(
      String name,
      Map<String, dynamic> args,
      String taskId, [
      ChecklistItemProvenance? approval,
    ]) async {
      final current = await _authorize(agentId, chatId, questionId);
      if (taskId != current.taskId) throw const QueryScopeUnavailable();
      final context = await readContext(
        taskId,
        current.answer.dependencies.map((s) => s.id),
      );
      // The effect the confirmation names is not a tool argument.
      await QueryTaskActionPlanner.validateItem(
        ChangeItem(
          toolName: name,
          args: ChangeEffect.takeFrom(args).args,
          humanSummary: '',
        ),
        context,
      );
      // Re-check after asynchronous context reads and immediately before
      // the existing handler is allowed to mutate the task.
      await _authorize(agentId, chatId, questionId);
      return dispatch(name, args, taskId, approval);
    }

    return ChangeSetConfirmationService(
      syncService: store.sync,
      labelsRepository: labels,
      toolDispatcher: authorizedDispatch,
      approvedToolDispatcher: authorizedDispatch,
    );
  }
}
