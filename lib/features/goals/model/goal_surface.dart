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
}

/// The blocks of a surface, in order, as (component, goal id).
typedef GoalSurfaceBlock = ({String component, String goalId});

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
      if (byId[id] case {
        'component': final String component,
        'goalId': final String goalId,
      })
        (component: component, goalId: goalId),
  ];
}
