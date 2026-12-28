import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:json_schema_builder/json_schema_builder.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_quick_reply_button.dart';
import 'package:lotti/features/design_system/components/cards/ds_rows_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The name of the action a tapped quick reply sends, its words in the
/// action's `context` under `text`.
const agentQuickReplyAction = 'quick_reply';

/// What the chat does for the shared components of one reply: draws the
/// agent's words with its own Markdown, says whether a quick reply can be
/// tapped, and draws a task the turn made. The catalog stays static; what a
/// component shows and what a tap does comes from here.
class AgentReplyScope extends InheritedWidget {
  const new({
    required this.surface,
    required this.prose,
    required super.child,
    this.canReply = true,
    this.showQuickReplies = true,
    this.madeTask,
    this.proposal,
    super.key,
  });

  /// The surface the components are drawn on, for the actions they send.
  final SurfaceModel<ComponentImplementation> surface;

  final Widget Function(String markdown) prose;

  /// Whether a quick reply can be tapped: not while a turn is in flight, and
  /// only under the agent's latest reply.
  final bool canReply;

  /// Whether the quick replies are drawn at all. A host leaves them out of a
  /// reply the user has answered, so the history holds only what was said.
  final bool showQuickReplies;

  /// Draws a task the turn made, by id, as one row of their card; null
  /// draws none.
  final Widget Function(String taskId)? madeTask;

  /// Draws a change the turn proposed, by id, with what decides it; null
  /// draws none.
  final Widget Function(String proposalId)? proposal;

  static AgentReplyScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AgentReplyScope>();
    assert(scope != null, 'A reply surface is drawn in an AgentReplyScope');
    return scope!;
  }

  @override
  bool updateShouldNotify(AgentReplyScope oldWidget) =>
      !identical(surface, oldWidget.surface) ||
      prose != oldWidget.prose ||
      canReply != oldWidget.canReply ||
      showQuickReplies != oldWidget.showQuickReplies ||
      madeTask != oldWidget.madeTask ||
      proposal != oldWidget.proposal;
}

/// The key a component is drawn under: `agent-reply-<surface>-<id>`.
Key agentReplyKey(
  BuildContext context,
  ComponentNode<ComponentImplementation> node,
) => ValueKey(
  'agent-reply-${AgentReplyScope.of(context).surface.id}-'
  '${node.componentId}',
);

final _reply = ComponentImplementation(
  name: AgentReplyComponents.reply,
  schema: S.object(
    properties: {
      'children': Schema.fromMap({
        r'$ref': r'common_types.json#/$defs/ChildList',
      }),
    },
    required: ['children'],
  ),
  builder: (context, node, props, buildChild) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: context.designTokens.spacing.step4,
    children: [
      for (final child in props.children('children'))
        if (child.type != AgentReplyComponents.quickReplies ||
            AgentReplyScope.of(context).showQuickReplies)
          KeyedSubtree(
            key: NodeKey(child.instanceId),
            child: buildChild(child),
          ),
    ],
  ),
);

final _text = ComponentImplementation(
  name: AgentReplyComponents.text,
  schema: S.object(
    properties: {'text': S.string(description: 'The words, as Markdown')},
    required: ['text'],
  ),
  builder: (context, node, props, _) => KeyedSubtree(
    key: agentReplyKey(context, node),
    child: AgentReplyScope.of(context).prose(props.string('text') ?? ''),
  ),
);

final _quickReplies = ComponentImplementation(
  name: AgentReplyComponents.quickReplies,
  schema: S.object(
    properties: {
      'options': S.list(
        description: 'Short replies the user can tap',
        items: S.string(),
      ),
    },
    required: ['options'],
  ),
  builder: (context, node, props, _) {
    final scope = AgentReplyScope.of(context);
    final tokens = context.designTokens;
    final options = props.list('options').whereType<String>().toList();
    // The agent lists the reply it recommends first; that one is highlighted.
    return Column(
      key: agentReplyKey(context, node),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, option) in options.indexed)
          Padding(
            padding: EdgeInsets.only(
              bottom: index == options.length - 1 ? 0 : tokens.spacing.step3,
            ),
            child: AgentQuickReplyButton(
              key: ValueKey('agent-quick-reply-$option'),
              label: option,
              suggested: index == 0,
              onPressed: scope.canReply
                  ? () async => scope.surface.dispatchAction({
                      'name': agentQuickReplyAction,
                      'context': {'text': option},
                    }, node.componentId)
                  : null,
            ),
          ),
      ],
    );
  },
);

final _madeTasks = ComponentImplementation(
  name: AgentReplyComponents.madeTasks,
  schema: S.object(
    properties: {
      'ids': S.list(description: 'The tasks the turn made', items: S.string()),
    },
    required: ['ids'],
  ),
  builder: (context, node, props, _) {
    final draw = AgentReplyScope.of(context).madeTask;
    final ids = props.list('ids').whereType<String>().toList();
    if (draw == null || ids.isEmpty) return const SizedBox.shrink();
    // One card of rows: the turn's tasks read as one list.
    return DsRowsCard(
      key: agentReplyKey(context, node),
      rows: [
        for (final id in ids) KeyedSubtree(key: ValueKey(id), child: draw(id)),
      ],
    );
  },
);

final _proposals = ComponentImplementation(
  name: AgentReplyComponents.proposals,
  schema: S.object(
    properties: {
      'ids': S.list(
        description: 'The changes the turn proposed',
        items: S.string(),
      ),
    },
    required: ['ids'],
  ),
  builder: (context, node, props, _) {
    final draw = AgentReplyScope.of(context).proposal;
    final ids = props.list('ids').whereType<String>().toList();
    if (draw == null || ids.isEmpty) return const SizedBox.shrink();
    return Column(
      key: agentReplyKey(context, node),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.designTokens.spacing.step3,
      children: [
        for (final id in ids) KeyedSubtree(key: ValueKey(id), child: draw(id)),
      ],
    );
  },
);

/// The components every agent chat draws: a catalog of its own adds to
/// them.
final List<ComponentImplementation> agentReplyComponents = [
  _reply,
  _text,
  _quickReplies,
  _madeTasks,
  _proposals,
];

/// The shared reply catalog (v1.0): an agent chat with no components of its
/// own draws its replies from it.
final CatalogImplementation agentReplyCatalog = CatalogImplementation(
  id: agentReplyCatalogId,
  protocolVersion: A2uiProtocolVersion.v1_0,
  components: agentReplyComponents,
);
