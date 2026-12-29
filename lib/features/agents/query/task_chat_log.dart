import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/agents/task_chat_line.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/query/query_answer_builder.dart';
import 'package:lotti/features/agents/query/query_chat_projection.dart';
import 'package:lotti/features/agents/query/query_source_access.dart';

/// What was said in a task's chats, for everything that reads the task: its
/// agent's log, and the prompts that carry the task (ADR 0237).
///
/// A chat counts exactly when the user can open it: a deleted one is gone,
/// and one that is private or drew on a hidden entry is left out while that
/// entry is.
class TaskChatLog {
  const new({
    required this.repository,
    required this.access,
    required this.enabled,
  });

  final AgentRepository repository;
  final QuerySourceAccess access;

  /// Whether the user has the chat switched on; without it nothing is read.
  final Future<bool> Function() enabled;

  /// The lines of every chat of [taskId], oldest first.
  Future<List<TaskChatLine>> read(String taskId) async {
    if (!await enabled()) return const [];
    final links = await repository.getLinksTo(
      taskId,
      type: AgentLinkTypes.agentTask,
    );
    if (links.isEmpty) return const [];
    final chats =
        QueryChatProjection(
          (await repository.getEntitiesByAgentId(
            links.selectPrimary().fromId,
            type: AgentEntityTypes.queryChatEvent,
          )).whereType<AgentQueryChatEventEntity>(),
        ).chats.where(
          (chat) =>
              chat.scope.kind == QueryScopeKind.task && chat.scope.id == taskId,
        );
    if (chats.isEmpty) return const [];
    final current = await access.load({
      taskId,
      for (final chat in chats)
        for (final event in chat.events)
          for (final source in queryEventDependencies(event.data)) source.id,
    });
    return [
      for (final chat in chats)
        if (current.allowsChat(chat))
          for (final event in chat.events) ?_line(event),
    ]..sort((a, b) {
      final time = a.at.compareTo(b.at);
      return time != 0 ? time : a.id.compareTo(b.id);
    });
  }

  static TaskChatLine? _line(AgentQueryChatEventEntity event) =>
      switch (event.data) {
        QueryChatQuestion(:final text) => TaskChatLine(
          id: event.id,
          at: event.createdAt,
          text: text,
          byUser: true,
        ),
        // The changes are named with the reply: without them a request made
        // in the chat reads as one nobody has taken up.
        QueryChatAnswer(:final text, :final proposedActions) => TaskChatLine(
          id: event.id,
          at: event.createdAt,
          text: proposedActions.isEmpty
              ? text
              : '$text\nProposed in the chat, where the user decides: '
                    '${proposedActions.map((i) => i.humanSummary).join('; ')}',
          byUser: false,
        ),
        _ => null,
      };
}
