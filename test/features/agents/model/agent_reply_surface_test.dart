import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';

void main() {
  List<Object?> drawn(AgentReplySurface surface) =>
      ((surface.message['createSurface']! as Map)['components']! as List)
          .map((c) => (c as Map)['component'])
          .toList();

  test('composes the words, the made tasks and the quick replies under one '
      'root, in the shared catalog', () {
    final surface = AgentReplySurface.compose(
      surfaceId: 'r1',
      text: 'Filed it.',
      madeTaskIds: const ['t-1'],
      quickReplies: const ['Keep it'],
    );

    final create = surface.message['createSurface']! as Map;
    expect(surface.message['version'], agentReplyProtocolVersion);
    expect(create['catalogId'], agentReplyCatalogId);
    expect(surface.surfaceId, 'r1');
    expect(drawn(surface), [
      AgentReplyComponents.reply,
      AgentReplyComponents.text,
      AgentReplyComponents.madeTasks,
      AgentReplyComponents.quickReplies,
    ]);
    final components = create['components'] as List;
    expect((components.first as Map)['children'], ['c0', 'c1', 'c2']);
    expect((components[2] as Map)['ids'], ['t-1']);
    expect((components[3] as Map)['options'], ['Keep it']);
    expect(surface.hasQuickReplies, isTrue);
    expect(surface.wordsOnly, isFalse);
  });

  test('lists the proposals after the words, and reads back the ids of '
      'either kind', () {
    final surface = AgentReplySurface.compose(
      surfaceId: 'r1',
      text: 'Moved it.',
      proposalIds: const ['cs-1'],
      madeTaskIds: const ['t-1', 't-2'],
    );

    expect(drawn(surface), [
      AgentReplyComponents.reply,
      AgentReplyComponents.text,
      AgentReplyComponents.proposals,
      AgentReplyComponents.madeTasks,
    ]);
    expect(surface.idsOf(AgentReplyComponents.proposals), ['cs-1']);
    expect(surface.idsOf(AgentReplyComponents.madeTasks), ['t-1', 't-2']);
    expect(surface.idsOf(AgentReplyComponents.quickReplies), isEmpty);
  });

  test('leaves out what the turn has none of: words alone need no surface', () {
    final surface = AgentReplySurface.compose(surfaceId: 'r1', text: 'Done.');

    expect(drawn(surface), [
      AgentReplyComponents.reply,
      AgentReplyComponents.text,
    ]);
    expect(surface.wordsOnly, isTrue);
    expect(surface.hasQuickReplies, isFalse);
  });

  test('reads back a stored surface and refuses any other shape', () {
    final stored = AgentReplySurface.compose(
      surfaceId: 'r1',
      text: 'x',
      quickReplies: const ['y'],
    ).message;

    expect(AgentReplySurface.fromJson(stored)?.surfaceId, 'r1');
    expect(AgentReplySurface.fromJson(null), isNull);
    expect(AgentReplySurface.fromJson('surface'), isNull);
    expect(AgentReplySurface.fromJson({...stored, 'version': 1}), isNull);
    expect(
      AgentReplySurface.fromJson({
        'version': '1.0',
        'createSurface': {'surfaceId': 'r1'},
      }),
      isNull,
    );
    expect('${AgentReplySurface.fromJson(stored)}', 'AgentReplySurface(r1)');
  });
}
