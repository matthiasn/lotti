import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';

void main() {
  test('projects only durable user turns and reply_to_user actions while '
      'hiding legacy FACTS rows', () async {
    final repository = MockAgentRepository();
    final now = DateTime(2026, 8, 11, 9);
    AgentMessageEntity message({
      required String id,
      required AgentMessageKind kind,
      required String payloadId,
      String? toolName,
      String? runKey,
    }) => AgentDomainEntity.agentMessage(
      id: id,
      agentId: 'goal-1',
      threadId: 'thread',
      kind: kind,
      createdAt: now.add(Duration(minutes: id == 'user' ? 0 : 1)),
      vectorClock: null,
      contentEntryId: payloadId,
      metadata: AgentMessageMetadata(
        toolName: toolName,
        runKey: runKey,
      ),
    ) as AgentMessageEntity;

    final user = message(
      id: 'user',
      kind: AgentMessageKind.user,
      payloadId: 'payload-user',
    );
    final reply = message(
      id: 'reply',
      kind: AgentMessageKind.action,
      payloadId: 'payload-reply',
      toolName: AgentConversationToolNames.replyToUser,
      runKey: 'reply-run',
    );
    final privateThought = message(
      id: 'thought',
      kind: AgentMessageKind.thought,
      payloadId: 'payload-thought',
    );
    final legacyFacts = message(
      id: 'legacy-facts',
      kind: AgentMessageKind.user,
      payloadId: 'payload-facts',
      runKey: 'automatic-run',
    );
    when(
      () => repository.getEntitiesByAgentId(
        'goal-1',
        type: AgentEntityTypes.agentMessage,
      ),
    ).thenAnswer((_) async => [reply, legacyFacts, privateThought, user]);
    when(() => repository.getEntity('payload-user')).thenAnswer(
      (_) async => AgentDomainEntity.agentMessagePayload(
        id: 'payload-user',
        agentId: 'goal-1',
        createdAt: now,
        vectorClock: null,
        content: const {'text': 'I checked in.'},
      ),
    );
    when(() => repository.getEntity('payload-reply')).thenAnswer(
      (_) async => AgentDomainEntity.agentMessagePayload(
        id: 'payload-reply',
        agentId: 'goal-1',
        createdAt: now,
        vectorClock: null,
        content: {
          'text': 'Noted.',
          'surface': AgentReplySurface.compose(
            surfaceId: 'reply',
            text: 'Noted.',
            quickReplies: const ['Thanks'],
          ).message,
        },
      ),
    );
    final container = ProviderContainer(
      overrides: withServiceOverrides([
        agentRepositoryProvider.overrideWithValue(repository),
        agentUpdateStreamProvider(
          'goal-1',
        ).overrideWith((ref) => const Stream.empty()),
      ]),
    );
    addTearDown(container.dispose);

    final projection = await container.read(
      agentChatProjectionProvider('goal-1').future,
    );

    expect(projection.map((message) => message.text), [
      'I checked in.',
      'Noted.',
    ]);
    expect(projection.map((message) => message.role), [
      AgentChatRole.user,
      AgentChatRole.agent,
    ]);
    expect(projection.map((message) => message.runKey), [null, 'reply-run']);
    // The reply's stored surface comes with it; the user's turn has none.
    expect(projection.map((message) => message.surface?.surfaceId), [
      null,
      'reply',
    ]);
    verifyNever(() => repository.getEntity('payload-thought'));
    verifyNever(() => repository.getEntity('payload-facts'));
  });

  test('caps after hidden rows are removed and keeps the latest 50 visible '
      'turns', () async {
    final repository = MockAgentRepository();
    final now = DateTime.utc(2026, 8, 11, 9);
    final hidden = List.generate(
      55,
      (index) => AgentDomainEntity.agentMessage(
        id: 'hidden-$index',
        agentId: 'goal-1',
        threadId: 'automatic',
        kind: AgentMessageKind.thought,
        createdAt: now.add(Duration(minutes: index)),
        vectorClock: null,
        metadata: const AgentMessageMetadata(runKey: 'automatic'),
      ),
    );
    final visible = List.generate(
      51,
      (index) => AgentDomainEntity.agentMessage(
        id: 'visible-$index',
        agentId: 'goal-1',
        threadId: 'chat',
        kind: AgentMessageKind.user,
        createdAt: now.add(Duration(hours: 2, minutes: index)),
        vectorClock: null,
        contentEntryId: 'payload-$index',
        metadata: const AgentMessageMetadata(),
      ),
    );
    when(
      () => repository.getEntitiesByAgentId(
        'goal-1',
        type: AgentEntityTypes.agentMessage,
      ),
    ).thenAnswer((_) async => [...hidden, ...visible]);
    for (var index = 0; index < visible.length; index++) {
      when(() => repository.getEntity('payload-$index')).thenAnswer(
        (_) async => AgentDomainEntity.agentMessagePayload(
          id: 'payload-$index',
          agentId: 'goal-1',
          createdAt: now,
          vectorClock: null,
          content: {'text': 'Turn $index'},
        ),
      );
    }
    final container = ProviderContainer(
      overrides: withServiceOverrides([
        agentRepositoryProvider.overrideWithValue(repository),
        agentUpdateStreamProvider(
          'goal-1',
        ).overrideWith((ref) => const Stream.empty()),
      ]),
    );
    addTearDown(container.dispose);

    final projection = await container.read(
      agentChatProjectionProvider('goal-1').future,
    );

    expect(projection, hasLength(50));
    expect(projection.first.text, 'Turn 1');
    expect(projection.last.text, 'Turn 50');
    verifyNever(() => repository.getEntity('payload-0'));
    verifyNever(() => repository.getEntity('hidden-0'));
  });
}
