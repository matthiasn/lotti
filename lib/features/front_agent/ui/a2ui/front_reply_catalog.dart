import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:json_schema_builder/json_schema_builder.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/front_agent/model/front_cited_answer.dart';
import 'package:lotti/features/front_agent/model/front_closed_task_card.dart';
import 'package:lotti/features/front_agent/model/front_due_section.dart';
import 'package:lotti/features/front_agent/model/front_entity_preview.dart';
import 'package:lotti/features/front_agent/model/front_logged_time_chart.dart';
import 'package:lotti/features/front_agent/model/front_pull_requests.dart';
import 'package:lotti/features/front_agent/model/front_reply_surface.dart';
import 'package:lotti/features/front_agent/model/front_report_quote.dart';
import 'package:lotti/features/front_agent/ui/front_cited_source_row.dart';
import 'package:lotti/features/front_agent/ui/front_door_ways.dart';
import 'package:lotti/features/front_agent/ui/front_entity_preview_card.dart';
import 'package:lotti/features/front_agent/ui/front_logged_time_chart_card.dart';
import 'package:lotti/features/front_agent/ui/front_pull_request_cards.dart';
import 'package:lotti/features/front_agent/ui/front_pull_request_chart_card.dart';
import 'package:lotti/features/front_agent/ui/front_report_sections_card.dart';
import 'package:lotti/features/front_agent/ui/front_task_list.dart';
import 'package:material_ui/material_ui.dart';

/// The name of the action a tapped quick reply sends, its words in the
/// action's `context` under `text`.
const frontQuickReplyAction = 'quick_reply';

/// What the chat does for the components of one reply: draws her words
/// (its own Markdown, with the device's dates), opens a card's entity or a
/// closed task, and says which cards are already shown elsewhere under the
/// reply. The catalog stays static; what a tap does comes from here.
class FrontReplyScope extends InheritedWidget {
  const new({
    required this.surface,
    required this.prose,
    required this.onOpen,
    required this.onOpenTask,
    required super.child,
    this.shownIds = const {},
    this.canReply = true,
    this.onOpenSource,
    super.key,
  });

  /// The surface the components are drawn on, for the actions they send.
  final SurfaceModel<ComponentImplementation> surface;

  final Widget Function(String markdown) prose;
  final ValueChanged<FrontEntityReference> onOpen;
  final ValueChanged<String> onOpenTask;

  /// Entities a door's preview card already shows under this reply: her
  /// lists leave them out.
  final Set<String> shownIds;

  /// Whether a quick reply can be tapped: not while a turn is in flight, and
  /// only under her latest reply.
  final bool canReply;

  /// Opens an entry a journal answer's point rests on; null leaves the
  /// entries unopenable.
  final ValueChanged<FrontCitedSource>? onOpenSource;

  static FrontReplyScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FrontReplyScope>();
    assert(scope != null, 'A reply surface is drawn in a FrontReplyScope');
    return scope!;
  }

  @override
  bool updateShouldNotify(FrontReplyScope oldWidget) =>
      !identical(surface, oldWidget.surface) ||
      prose != oldWidget.prose ||
      onOpen != oldWidget.onOpen ||
      onOpenTask != oldWidget.onOpenTask ||
      canReply != oldWidget.canReply ||
      onOpenSource != oldWidget.onOpenSource ||
      !setEquals(shownIds, oldWidget.shownIds);
}

/// The key a component is drawn under: `front-reply-<surface>-<id>`.
Key _key(BuildContext context, ComponentNode<ComponentImplementation> node) =>
    ValueKey(
      'front-reply-${FrontReplyScope.of(context).surface.id}-'
      '${node.componentId}',
    );

/// The accessibility label she gave a component: never shown or spoken.
final Schema _captionSchema = S.string(
  description: 'A short label for screen readers',
);

/// [child] under [caption] as its screen-reader label, when she gave one.
Widget _captioned(String? caption, Widget child) =>
    caption == null || caption.trim().isEmpty
    ? child
    : Semantics(container: true, label: caption.trim(), child: child);

/// A property the app binds to the surface's data model.
final Schema _bound = CommonSchemasV1.dataBinding;

final _reply = ComponentImplementation(
  name: FrontReplyComponents.reply,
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

final _text = ComponentImplementation(
  name: FrontReplyComponents.text,
  schema: S.object(
    properties: {'text': S.string(description: 'Her words, as Markdown')},
    required: ['text'],
  ),
  builder: (context, node, props, _) => KeyedSubtree(
    key: _key(context, node),
    child: FrontReplyScope.of(context).prose(props.string('text') ?? ''),
  ),
);

final _taskCards = ComponentImplementation(
  name: FrontReplyComponents.taskCards,
  schema: S.object(
    properties: {
      'items': S.list(
        description: 'The tasks and projects, as references',
        items: S.object(
          properties: {
            'kind': S.string(),
            'id': S.string(),
            'title': S.string(),
            'note': S.string(),
          },
          required: ['kind', 'id', 'title'],
        ),
      ),
      'due': _bound,
      'caption': _captionSchema,
    },
    required: ['items'],
  ),
  builder: (context, node, props, _) {
    final scope = FrontReplyScope.of(context);
    final cards = [
      for (final card in FrontEntityReference.listFromJson(props.list('items')))
        if (!scope.shownIds.contains(card.id)) card,
    ];
    if (cards.isEmpty) return const SizedBox.shrink();
    final due = FrontDueSection.fromJson(props.value('due'));
    return _captioned(
      props.string('caption'),
      Column(
        key: _key(context, node),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.designTokens.spacing.step2,
        children: [
          if (due != null) FrontDueSectionLabel(section: due),
          FrontEntityPreviewList(references: cards, onOpen: scope.onOpen),
        ],
      ),
    );
  },
);

final _pullRequestCards = ComponentImplementation(
  name: FrontReplyComponents.pullRequestCards,
  schema: S.object(
    properties: {
      'items': S.list(
        description: 'The pull requests, each with the task holding it',
        items: S.object(
          properties: {'key': S.string(), 'taskId': S.string()},
          required: ['key', 'taskId'],
        ),
      ),
      'caption': _captionSchema,
    },
    required: ['items'],
  ),
  builder: (context, node, props, _) {
    final cards = frontPullRequestCardsFromJson(props.list('items'));
    if (cards.isEmpty) return const SizedBox.shrink();
    return _captioned(
      props.string('caption'),
      FrontPullRequestCards(
        key: _key(context, node),
        cards: cards,
        onOpenTask: FrontReplyScope.of(context).onOpenTask,
      ),
    );
  },
);

/// Report sections she quoted, as the reply reader stored them (`quote`):
/// never her words, so a section is drawn exactly as the agent wrote it.
final _reportSections = ComponentImplementation(
  name: FrontReplyComponents.reportSections,
  schema: S.object(
    properties: {
      'quote': S.object(
        description: 'The task, the report and the sections quoted',
      ),
      'caption': _captionSchema,
    },
    required: ['quote'],
  ),
  builder: (context, node, props, _) {
    final quote = FrontReportQuote.fromJson(props.value('quote'));
    if (quote == null) return const SizedBox.shrink();
    return _captioned(
      props.string('caption'),
      FrontReportSectionsCard(
        key: _key(context, node),
        quote: quote,
        onOpenTask: FrontReplyScope.of(context).onOpenTask,
      ),
    );
  },
);

/// A component drawn from what a lookup made, bound at `data`.
ComponentImplementation _fromLookup(
  String name,
  Widget? Function(BuildContext context, Key key, Object? data) build,
) => ComponentImplementation(
  name: name,
  schema: S.object(
    properties: {'data': _bound, 'caption': _captionSchema},
    required: ['data'],
  ),
  builder: (context, node, props, _) => switch (build(
    context,
    _key(context, node),
    props.value('data'),
  )) {
    null => const SizedBox.shrink(),
    final drawn => _captioned(props.string('caption'), drawn),
  },
);

final ComponentImplementation _closedTasks = _fromLookup(
  FrontReplyComponents.closedTasks,
  (
    context,
    key,
    data,
  ) {
    final tasks = FrontClosedTaskCard.listFromJson(data);
    return tasks.isEmpty
        ? null
        : FrontClosedTaskList(
            key: key,
            tasks: tasks,
            onOpen: FrontReplyScope.of(context).onOpenTask,
          );
  },
);

final ComponentImplementation _loggedTimeChart = _fromLookup(
  FrontReplyComponents.loggedTimeChart,
  (
    context,
    key,
    data,
  ) {
    final chart = FrontLoggedTimeChart.fromJson(data);
    return chart == null
        ? null
        : FrontLoggedTimeChartCard(key: key, chart: chart);
  },
);

final ComponentImplementation _pullRequestChart = _fromLookup(
  FrontReplyComponents.pullRequestChart,
  (
    context,
    key,
    data,
  ) {
    final chart = FrontPullRequestChart.fromJson(data);
    return chart == null
        ? null
        : FrontPullRequestChartCard(key: key, chart: chart);
  },
);

/// A journal answer's points, each followed by the entries it rests on, so
/// a claim and its evidence are read together. Bound at `data` to what the
/// journal search verified; the app composes it, never the model.
final ComponentImplementation _citedPoints = _fromLookup(
  FrontReplyComponents.citedPoints,
  (context, key, data) {
    final points = FrontCitedPoint.listFromJson(data);
    if (points.isEmpty) return null;
    final scope = FrontReplyScope.of(context);
    final tokens = context.designTokens;
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step4,
      children: [
        for (final (index, point) in points.indexed)
          Column(
            key: ValueKey('front-cited-point-$index'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              scope.prose(point.text),
              // Keyed by place: one entry may give a point two passages.
              for (final (row, source) in point.sources.indexed)
                FrontCitedSourceRow(
                  key: ValueKey('front-cited-source-$index-$row'),
                  source: source,
                  onOpen: switch (scope.onOpenSource) {
                    final open? => () => open(source),
                    null => null,
                  },
                ),
            ],
          ),
      ],
    );
  },
);

/// Short replies to tap, each sent as the user's words through the
/// surface's [frontQuickReplyAction]. Shared by every catalog drawn in a
/// chat, so a reply to tap looks and works the same in each.
final ComponentImplementation frontQuickRepliesComponent =
    ComponentImplementation(
      name: FrontReplyComponents.quickReplies,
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
        final scope = FrontReplyScope.of(context);
        final tokens = context.designTokens;
        return Wrap(
          key: _key(context, node),
          spacing: tokens.spacing.step2,
          runSpacing: tokens.spacing.step2,
          children: [
            for (final option in props.list('options').whereType<String>())
              DesignSystemChip(
                key: ValueKey('front-quick-reply-$option'),
                label: option,
                size: DesignSystemChipSize.compactPillTouch,
                outlined: true,
                onPressed: scope.canReply
                    ? () async => scope.surface.dispatchAction({
                        'name': frontQuickReplyAction,
                        'context': {'text': option},
                      }, node.componentId)
                    : null,
              ),
          ],
        );
      },
    );

/// The other ways of an inbox item, in its card: the ways she picked for
/// its words (`ways`, by name), with those the card always offers and the
/// way out, each run by the card ([FrontDoorWaysScope]).
final _inboxWays = ComponentImplementation(
  name: FrontReplyComponents.inboxWays,
  schema: S.object(
    properties: {
      'ways': S.list(
        description: 'The ways picked for the item, by name',
        items: S.string(),
      ),
    },
    required: ['ways'],
  ),
  builder: (context, node, props, _) {
    final scope = FrontDoorWaysScope.of(context);
    return FrontDoorWays(
      index: scope.index,
      ways: scope.waysFor(props.list('ways').whereType<String>().toList()),
      leave: scope.leave,
    );
  },
);

/// Her reply's A2UI catalog (v1.0): the components a reply is drawn from,
/// each built on the chat's own widgets. Their data comes from the surface
/// as stored — the lookups' through its data model — never from the model.
final CatalogImplementation frontReplyCatalog = CatalogImplementation(
  id: frontReplyCatalogId,
  protocolVersion: A2uiProtocolVersion.v1_0,
  components: [
    _reply,
    _text,
    _taskCards,
    _pullRequestCards,
    _closedTasks,
    _loggedTimeChart,
    _pullRequestChart,
    _reportSections,
    frontQuickRepliesComponent,
    _citedPoints,
    _inboxWays,
  ],
);
