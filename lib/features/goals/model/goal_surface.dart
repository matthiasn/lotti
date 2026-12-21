import 'package:lotti/features/agents/model/agent_reply_surface.dart';

/// The id of the goal block catalog: what a goal surface is drawn from.
const goalBlockCatalogId = 'https://lotti.app/catalogs/goal_blocks.json';

/// The goal blocks, by the name an A2UI component carries as its
/// `component`. Each takes the goal it is about as `goalId` and reads that
/// goal live, so a surface stores which blocks it shows and never a number.
abstract final class GoalBlockComponents {
  /// One goal as it stands today: its count, what it asks for today beside
  /// the button that records it, and its next step.
  static const today = 'GoalToday';

  /// One short line of the coach's own (`text`) in a `tone`
  /// ([GoalCalloutTones]): the one thing a read is about, set off from the
  /// rest (ADR 0201).
  static const callout = 'GoalCallout';

  /// How far the goal's period is: a bar over its count and the days of the
  /// last week, read live. Nothing for a goal no single count measures.
  static const progress = 'GoalProgress';
}

/// How a [GoalBlockComponents.callout] is meant: what the coach's line is
/// drawn as.
abstract final class GoalCalloutTones {
  /// Something went well and is worth marking.
  static const celebrate = 'celebrate';

  /// Nothing to cheer and nothing to chase: where things stand.
  static const steady = 'steady';

  /// Something is slipping and one thing would help.
  static const nudge = 'nudge';

  static const List<String> values = [celebrate, steady, nudge];
}

/// The blocks of a surface, in order: the component, the goal it is about,
/// and for a callout its words and tone.
typedef GoalSurfaceBlock = ({
  String component,
  String goalId,
  String? text,
  String? tone,
});

/// The id of the surface a goal's read is drawn on.
const goalReportSurfaceId = 'goal_report';

/// The most blocks a goal's read shows above its words.
const goalReportMaxBlocks = 2;

/// The longest a callout's line may be: one line on a phone, never a
/// paragraph in a box.
const goalCalloutMaxLength = 120;

/// The kinds a goal agent names its read's blocks by (`kind` in
/// `update_goal_report.blocks`), each with the component that draws it.
const Map<String, String> goalReportBlockKinds = {
  'callout': GoalBlockComponents.callout,
  'progress': GoalBlockComponents.progress,
};

/// The blocks of `update_goal_report.blocks` as [raw] carries them, for the
/// goal of [goalId], or the error to answer the model with. No `blocks` is
/// no block: the read is then its words alone.
({List<GoalSurfaceBlock> blocks, String? error}) parseGoalReportBlocks(
  Object? raw, {
  required String goalId,
}) {
  if (raw == null) return (blocks: const [], error: null);
  ({List<GoalSurfaceBlock> blocks, String? error}) fail(String error) =>
      (blocks: const [], error: error);
  if (raw is! List || raw.length > goalReportMaxBlocks) {
    return fail('blocks must be a list of at most $goalReportMaxBlocks.');
  }
  final blocks = <GoalSurfaceBlock>[];
  for (final item in raw) {
    final component = item is Map ? goalReportBlockKinds[item['kind']] : null;
    if (item is! Map || component == null) {
      return fail(
        'each block needs a kind: ${goalReportBlockKinds.keys.join(', ')}.',
      );
    }
    if (blocks.any((block) => block.component == component)) {
      return fail('blocks may name each kind once.');
    }
    if (component != GoalBlockComponents.callout) {
      blocks.add((
        component: component,
        goalId: goalId,
        text: null,
        tone: null,
      ));
      continue;
    }
    final text = item['text'];
    final tone = item['tone'];
    if (text is! String ||
        text.trim().isEmpty ||
        text.trim().length > goalCalloutMaxLength) {
      return fail(
        'a callout needs a text of at most $goalCalloutMaxLength '
        'characters: one short line, the rest belongs in the report.',
      );
    }
    if (!GoalCalloutTones.values.contains(tone)) {
      return fail(
        'a callout needs a tone: ${GoalCalloutTones.values.join(', ')}.',
      );
    }
    blocks.add((
      component: component,
      goalId: goalId,
      text: text.trim(),
      tone: tone as String,
    ));
  }
  return (blocks: blocks, error: null);
}

/// The surface that draws a goal's read: its [blocks], in order.
///
/// The agent names the blocks and writes a callout's line; the app composes
/// the surface, so its shape is never the model's to get wrong.
AgentReplySurface goalReportSurface({
  required String surfaceId,
  required List<GoalSurfaceBlock> blocks,
}) => AgentReplySurface({
  'version': agentReplyProtocolVersion,
  'createSurface': {
    'surfaceId': surfaceId,
    'catalogId': goalBlockCatalogId,
    'components': [
      {
        'id': 'root',
        'component': AgentReplyComponents.reply,
        'children': [for (final (index, _) in blocks.indexed) 'block_$index'],
      },
      for (final (index, block) in blocks.indexed)
        {
          'id': 'block_$index',
          'component': block.component,
          'goalId': block.goalId,
          'text': ?block.text,
          'tone': ?block.tone,
        },
    ],
  },
});

/// The surface that shows [goalIds] as they stand today, one block each, in
/// order.
///
/// The app composes it; the blocks are the catalog's, so a surface a model
/// composes later draws and speaks the same way.
AgentReplySurface goalTodaySurface({
  required String surfaceId,
  required List<String> goalIds,
}) => AgentReplySurface({
  'version': agentReplyProtocolVersion,
  'createSurface': {
    'surfaceId': surfaceId,
    'catalogId': goalBlockCatalogId,
    'components': [
      {
        'id': 'root',
        'component': AgentReplyComponents.reply,
        'children': goalIds.map(_blockId).toList(),
      },
      for (final id in goalIds)
        {
          'id': _blockId(id),
          'component': GoalBlockComponents.today,
          'goalId': id,
        },
    ],
  },
});

/// A block's component id, from its goal's: the same goal keeps the same
/// component when the surface changes around it. A2UI takes identifiers
/// only, and a goal's id is a UUID.
String _blockId(String goalId) =>
    'goal_${goalId.replaceAll(RegExp('[^A-Za-z0-9]'), '_')}';

/// The goal blocks [surface] shows, in the order it shows them. A component
/// without a goal is no block.
List<GoalSurfaceBlock> goalSurfaceBlocks(AgentReplySurface surface) {
  final create = surface.message['createSurface'];
  final components = create is Map ? create['components'] : null;
  if (components is! List) return const [];
  final byId = <Object?, Map<Object?, Object?>>{
    for (final component in components.whereType<Map<Object?, Object?>>())
      component['id']: component,
  };
  final children = byId['root']?['children'];
  return [
    for (final id in children is List ? children : const <Object?>[])
      if (byId[id] case final block?)
        if (block case {
          'component': final String component,
          'goalId': final String goalId,
        })
          (
            component: component,
            goalId: goalId,
            text: switch (block['text']) {
              final String text => text,
              _ => null,
            },
            tone: switch (block['tone']) {
              final String tone => tone,
              _ => null,
            },
          ),
  ];
}
