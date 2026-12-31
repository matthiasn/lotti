import 'dart:convert';

import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/features/agents/query/query_chat_projection.dart';
import 'package:lotti/features/agents/query/query_journal_crawler.dart';
import 'package:lotti/features/agents/query/query_source_access.dart';
import 'package:lotti/features/agents/query/query_task_action_planner.dart';
import 'package:lotti/features/agents/query/query_text_inference.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';

/// The questions and answers in [history] as a model reads them.
List<Map<String, String>> queryConversation(
  Iterable<AgentQueryChatEventEntity> history,
) => [
  for (final event in history)
    if (event.data case QueryChatQuestion(:final text))
      {'role': 'user', 'text': text}
    else if (event.data case QueryChatAnswer(
      :final text,
      :final proposedActions,
      :final clarification,
    ))
      {
        'role': 'agent',
        'text': proposedActions.isNotEmpty
            ? jsonEncode({
                'proposedActions': proposedActions
                    .map(
                      (item) => {
                        'toolName': item.toolName,
                        'args': QueryTaskActionPlanner.historyArgs(item),
                      },
                    )
                    .toList(),
                'executionStatus':
                    'Not established by a proposal. Check current task state.',
              })
            // A reply may name an option only by its place.
            : [text, ...?clarification?.options.map((o) => '- $o')].join('\n'),
      },
];

/// The most recent turns a request is read with.
List<AgentQueryChatEventEntity> recentQueryTurns(
  List<AgentQueryChatEventEntity> history,
) => history.sublist((history.length - 10).clamp(0, history.length));

/// Turns a request for a change into an answer that asks the user something
/// or proposes changes for review.
class QueryTaskActionAnswerBuilder {
  const new({
    required this.inference,
    required this.access,
    required this.readContext,
  });

  final QueryTextInference inference;
  final QuerySourceAccess access;
  final QueryActionContextReader readContext;

  static QueryClarification? _openQuestion(
    List<AgentQueryChatEventEntity> history,
  ) => history
      .map((event) => event.data)
      .whereType<QueryChatAnswer>()
      .lastOrNull
      ?.clarification;

  /// Whether the last message of [history] is a request by where it stands,
  /// with nothing to find out first: it answers the agent's question, or it
  /// opens a chat about a document already proposed, or it is said in a chat
  /// about a document, where saying something is asking for a change.
  static bool continuesRequest(
    QueryChatHistory chat,
    List<AgentQueryChatEventEntity> history,
  ) =>
      _openQuestion(history) != null ||
      chat.documentId != null ||
      chat.createdDocumentIds.isNotEmpty ||
      (chat.discusses != null &&
          !history.any((event) => event.data is QueryChatAnswer));

  /// The turns the request is read with: the recent ones, and before them
  /// the whole run of the agent's questions, which starts with the request
  /// itself.
  static List<AgentQueryChatEventEntity> _turns(
    List<AgentQueryChatEventEntity> history,
  ) {
    var start = history.length - recentQueryTurns(history).length;
    var asked = history.length;
    for (var i = history.length - 1; i >= 0; i--) {
      final data = history[i].data;
      if (data is QueryChatAnswer) {
        if (data.clarification == null) break;
      } else {
        asked = i;
      }
    }
    if (asked < start) start = asked;
    return history.sublist(start);
  }

  /// Answers [question], the last message of [history], or returns null when
  /// a reply turned out to be about something else.
  Future<QueryChatAnswer?> build({
    required QueryChatHistory chat,
    required AgentQueryChatEventEntity question,
    required List<AgentQueryChatEventEntity> history,
    required Iterable<QuerySourceRef> dependencies,
    required bool private,
    required QueryCancellation cancellation,
  }) async {
    final context = await readContext(
      chat.scope.id,
      dependencies.map((source) => source.id),
    );
    cancellation.check();
    // Once the chat has its own proposal, that one is what is talked about.
    final proposed = history.any(
      (event) => switch (event.data) {
        QueryChatAnswer(:final proposedActions) => proposedActions.any(
          (item) => item.toolName == TaskAgentToolNames.proposeDocument,
        ),
        _ => false,
      },
    );
    final plan = await QueryTaskActionPlanner(inference: inference).plan(
      context: context,
      question: (question.data as QueryChatQuestion).text,
      conversation: queryConversation(_turns(history)),
      replying: _openQuestion(history) != null,
      discussed: proposed || chat.startsDocument ? null : chat.discusses,
      startsDocument: !proposed && chat.startsDocument,
      documentId: chat.aboutDocumentId(
        context.documents?.keys ?? const <String>[],
      ),
      saidHere: {for (final event in chat.events) event.id},
      cancellation: cancellation,
    );
    if (plan.subjectChanged) return null;
    final refs = <String, QuerySourceRef>{
      for (final source in [...dependencies, ...context.dependencies])
        source.id: source,
    };
    final live = await access.load(refs.keys);
    cancellation.check();
    if (!live.allowsContent(refs.values, private: private) ||
        refs.values.any(
          (source) =>
              live.entries[source.id]?.meta.deletedAt != null ||
              live.entries[source.id]?.meta.categoryId != source.categoryId,
        )) {
      throw const QueryScopeUnavailable();
    }
    return QueryChatAnswer(
      questionId: question.id,
      text: plan.text,
      coverage: const QueryCoverage(),
      dependencies: refs.values.toList(),
      private: private,
      proposedActions: plan.items,
      clarification: plan.clarification,
    );
  }
}
