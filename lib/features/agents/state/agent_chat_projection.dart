import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/providers/agent_repository_providers.dart';

enum AgentChatRole { user, agent }

@immutable
class AgentChatMessage {
  const new({
    required this.id,
    required this.role,
    required this.text,
    required this.createdAt,
    this.runKey,
    this.operationId,
    this.surface,
  });

  final String id;
  final AgentChatRole role;
  final String text;
  final DateTime createdAt;

  /// Associates attachments with the durable agent reply that produced them.
  final String? runKey;

  /// What a reply answers: the user turn's id, or a marker of the agent's own
  /// kind of message — a goal agent's question, for one.
  final String? operationId;

  /// What draws an agent reply beyond its words — cards, replies to tap —
  /// where the agent stored one.
  final AgentReplySurface? surface;
}

/// Bounded, durable conversation projection. Model context and private agent
/// messages are deliberately unrelated to this visible history.
final FutureProviderFamily<List<AgentChatMessage>, String>
agentChatProjectionProvider = FutureProvider.autoDispose
    .family<List<AgentChatMessage>, String>(
      agentChatProjection,
      name: 'agentChatProjectionProvider',
    );

Future<List<AgentChatMessage>> agentChatProjection(
  Ref ref,
  String agentId,
) async {
  ref.watch(agentUpdateStreamProvider(agentId));
  return loadAgentChatMessages(ref.watch(agentRepositoryProvider), agentId);
}

/// The visible conversation of [agentId]: the user's turns and the agent's
/// `reply_to_user` answers, oldest first, at most the newest [limit].
///
/// The one reading of an agent chat — the chat view's projection and an
/// agent's own recall of its dialogue both go through it.
Future<List<AgentChatMessage>> loadAgentChatMessages(
  AgentRepository repository,
  String agentId, {
  int limit = 50,
}) async {
  final entities = await repository.getEntitiesByAgentId(
    agentId,
    type: AgentEntityTypes.agentMessage,
  );
  final visible =
      entities
          .whereType<AgentMessageEntity>()
          .where(
            (message) =>
                // Goal chat source turns have no runKey because they exist before
                // the wake. Older automatic goal wakes stored their internal
                // FACTS blob as a user row with a runKey; keep those legacy rows
                // out of visible chat.
                (message.kind == AgentMessageKind.user &&
                    message.metadata.runKey == null) ||
                (message.kind == AgentMessageKind.action &&
                    message.metadata.toolName ==
                        AgentConversationToolNames.replyToUser),
          )
          .toList()
        ..sort((a, b) {
          final byTime = a.createdAt.compareTo(b.createdAt);
          return byTime != 0 ? byTime : a.id.compareTo(b.id);
        });
  final selected = visible.length <= limit
      ? visible
      : visible.sublist(visible.length - limit);
  final projected = <AgentChatMessage>[];
  for (final message in selected) {
    final payloadId = message.contentEntryId;
    if (payloadId == null) continue;
    final payload = await repository.getEntity(payloadId);
    if (payload is! AgentMessagePayloadEntity) continue;
    final text = payload.content['text'];
    if (text is! String || text.trim().isEmpty) continue;
    projected.add(
      AgentChatMessage(
        id: message.id,
        role: message.kind == AgentMessageKind.user
            ? AgentChatRole.user
            : AgentChatRole.agent,
        text: text.trim(),
        createdAt: message.createdAt,
        runKey: message.metadata.runKey,
        operationId: message.metadata.operationId,
        surface: AgentReplySurface.fromJson(payload.content['surface']),
      ),
    );
  }
  return projected;
}
