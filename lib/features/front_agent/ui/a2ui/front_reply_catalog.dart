import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:json_schema_builder/json_schema_builder.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_reply_catalog.dart';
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

/// What the front chat does for the components of one reply that only its
/// catalog has: opens a card's entity or a closed task, and says which cards
/// are already shown elsewhere under the reply. Her words, the surface and
/// the quick replies come from the [AgentReplyScope] around it.
class FrontReplyScope extends InheritedWidget {
  const new({
    required this.onOpen,
    required this.onOpenTask,
    required super.child,
    this.shownIds = const {},
    this.onOpenSource,
    super.key,
  });

  final ValueChanged<FrontEntityReference> onOpen;
  final ValueChanged<String> onOpenTask;

  /// Entities a door's preview card already shows under this reply: her
  /// lists leave them out.
  final Set<String> shownIds;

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
      onOpen != oldWidget.onOpen ||
      onOpenTask != oldWidget.onOpenTask ||
      onOpenSource != oldWidget.onOpenSource ||
      !setEquals(shownIds, oldWidget.shownIds);
}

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
        key: agentReplyKey(context, node),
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
        key: agentReplyKey(context, node),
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
        key: agentReplyKey(context, node),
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
    agentReplyKey(context, node),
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
    final prose = AgentReplyScope.of(context).prose;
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
              prose(point.text),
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

/// Her reply's A2UI catalog (v1.0): the shared components every agent chat
/// draws, then the front chat's own, each built on the chat's own widgets. Their data comes from the surface
/// as stored — the lookups' through its data model — never from the model.
final CatalogImplementation frontReplyCatalog = CatalogImplementation(
  id: frontReplyCatalogId,
  protocolVersion: A2uiProtocolVersion.v1_0,
  components: [
    ...agentReplyComponents,
    _taskCards,
    _pullRequestCards,
    _closedTasks,
    _loggedTimeChart,
    _pullRequestChart,
    _reportSections,
    _citedPoints,
    _inboxWays,
  ],
);
