import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:json_schema_builder/json_schema_builder.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_thread.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/front_agent/ui/a2ui/front_reply_catalog.dart';
import 'package:material_ui/material_ui.dart';

/// Draws the parts of one turn: the chat page decides what each card shows
/// and does, from the plan as it stands. [turn] is the turn's index.
class EveningPlanPartScope extends InheritedWidget {
  const new({
    required this.turn,
    required this.build,
    required super.child,
    super.key,
  });

  final int turn;

  /// Builds a part — `{component, …props}` — of the turn at an index.
  final Widget Function(
    BuildContext context,
    int turn,
    Map<String, Object?> part,
  )
  build;

  static EveningPlanPartScope of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<EveningPlanPartScope>();
    assert(scope != null, 'A planning surface is drawn in a part scope');
    return scope!;
  }

  @override
  bool updateShouldNotify(EveningPlanPartScope oldWidget) =>
      turn != oldWidget.turn || build != oldWidget.build;
}

final _parts = ComponentImplementation(
  name: EveningPlanParts.parts,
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
        KeyedSubtree(key: NodeKey(child.instanceId), child: buildChild(child)),
    ],
  ),
);

/// A part the page draws: its few properties are handed over as they are.
ComponentImplementation _part(
  String name, [
  Map<String, Schema> properties = const {},
]) => ComponentImplementation(
  name: name,
  schema: S.object(properties: properties),
  builder: (context, node, props, _) {
    final scope = EveningPlanPartScope.of(context);
    return KeyedSubtree(
      key: ValueKey('evening_plan_part_${scope.turn}_${node.componentId}'),
      child: scope.build(context, scope.turn, {
        'component': name,
        for (final key in properties.keys) key: props.value(key),
      }),
    );
  },
);

/// The planning chat's A2UI catalog (v1.0). Every part draws the plan as it
/// stands, through [EveningPlanPartScope]; a turn stores only which parts it
/// shows. Quick replies are the front chat's own component, drawn in a
/// [FrontReplyScope] and sent through its quick-reply action.
final CatalogImplementation eveningPlanCatalog = CatalogImplementation(
  id: eveningPlanCatalogId,
  protocolVersion: A2uiProtocolVersion.v1_0,
  components: [
    _parts,
    for (final name in [
      EveningPlanParts.opener,
      EveningPlanParts.leftovers,
      EveningPlanParts.mustDo,
      EveningPlanParts.moreItems,
      EveningPlanParts.startCue,
      EveningPlanParts.review,
      EveningPlanParts.dayShape,
      EveningPlanParts.budget,
      EveningPlanParts.planSoFar,
    ])
      _part(name),
    _part(EveningPlanParts.estimate, {EveningPlanParts.itemProp: S.string()}),
    // A reply to tap is the chat's own, the same in every catalog.
    frontQuickRepliesComponent,
  ],
);
