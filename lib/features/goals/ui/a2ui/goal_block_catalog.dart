import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:json_schema_builder/json_schema_builder.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_reply_catalog.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_reply_surfaces.dart';
import 'package:lotti/features/design_system/components/cards/ds_rows_card.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/model/goal_surface.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/ui/unified/goal_home_words.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_row.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';

/// What a block's spoken form is worded from: the language, the day, and
/// the goals as they stand on it.
typedef GoalBlockReading = ({
  AppLocalizations messages,
  String locale,
  DateTime today,
  List<GoalHomeEntry> entries,
});

/// One goal block: how it is drawn and what it says aloud.
///
/// Both are one record, so no block can be seen without being heard: the
/// catalog a surface is drawn from and the words read aloud for it are
/// derived from the same list ([goalBlocks]).
class GoalBlock {
  const new({
    required this.name,
    required this.build,
    required this.spoken,
  });

  /// The component name a surface refers to it by.
  final String name;

  /// Draws the block for the goal of the agent with the given id.
  final Widget Function(String goalId) build;

  /// What the block says for that goal; null when it has nothing to say.
  final String? Function(GoalBlockReading reading, String goalId) spoken;
}

/// Every goal block there is.
final List<GoalBlock> goalBlocks = [
  GoalBlock(
    name: GoalBlockComponents.today,
    build: (goalId) => GoalTodayBlock(goalId: goalId),
    spoken: (reading, goalId) => switch (reading.entries.firstWhereOrNull(
      (entry) => entry.agentId == goalId,
    )) {
      null => null,
      final entry => goalTodaySpoken(
        reading.messages,
        entry,
        today: reading.today,
        locale: reading.locale,
      ),
    },
  ),
];

/// The goal block catalog (v1.0): the surface's root, then one component
/// per [goalBlocks] entry, each taking the goal it is about as `goalId`.
final CatalogImplementation goalBlockCatalog = CatalogImplementation(
  id: goalBlockCatalogId,
  protocolVersion: A2uiProtocolVersion.v1_0,
  components: [
    agentReplyComponents.firstWhere(
      (component) => component.name == AgentReplyComponents.reply,
    ),
    for (final block in goalBlocks)
      ComponentImplementation(
        name: block.name,
        schema: S.object(
          properties: {
            'goalId': S.string(description: 'The goal the block is about'),
          },
          required: ['goalId'],
        ),
        builder: (context, node, props, _) => switch (props.string('goalId')) {
          null => const SizedBox.shrink(),
          final goalId => block.build(goalId),
        },
      ),
  ],
);

/// What [surface] says aloud: each of its blocks' spoken form, in the order
/// they are drawn. A block this build does not know says nothing.
String goalSurfaceSpokenText(
  AgentReplySurface surface,
  GoalBlockReading reading,
) => [
  for (final (:component, :goalId) in goalSurfaceBlocks(surface))
    ?goalBlocks
        .firstWhereOrNull((block) => block.name == component)
        ?.spoken(reading, goalId),
].join(' ');

/// Draws a goal [surface] from the [goalBlockCatalog].
///
/// A surface that changes is updated in place, so the blocks it keeps stay
/// mounted.
class GoalSurfaceView extends ConsumerWidget {
  const new({required this.surface, super.key});

  final AgentReplySurface surface;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AgentReplySurfaces(
      catalogs: [goalBlockCatalog],
      surfaces: {surface.surfaceId: surface},
      logger: ref.watch(domainLoggerProvider),
      // No block offers a reply to tap.
      onQuickReply: (_) {},
      child: Builder(
        builder: (context) =>
            switch (AgentReplySurfaces.surfaceOf(context, surface.surfaceId)) {
              null => const SizedBox.shrink(),
              final live => A2uiSurface(key: ObjectKey(live), surface: live),
            },
      ),
    );
  }
}

/// One goal as it stands today — the Goals page's own row in a card of its
/// own, so the block and the page are one drawing of the goal. Nothing for a goal that is no
/// longer active.
class GoalTodayBlock extends ConsumerWidget {
  const new({required this.goalId, super.key});

  final String goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final identity = ref
        .watch(activeGoalAgentsProvider)
        .value
        ?.firstWhereOrNull((identity) => identity.agentId == goalId);
    if (identity == null) return const SizedBox.shrink();
    // Its own card, on the surface the Goals page gives its rows: the block
    // reads as one thing wherever a surface puts it.
    return DsRowsCard(
      key: ValueKey('goal-today-block-$goalId'),
      color: dsCardSurface(context),
      rows: [
        UnifiedGoalRow(
          identity: identity,
          home: ref.watch(goalHomeRowProvider(goalId)).row,
          today: GoalWindow.dayUtc(ref.watch(habitsNowProvider)()),
        ),
      ],
    );
  }
}
