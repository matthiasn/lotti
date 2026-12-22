import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:json_schema_builder/json_schema_builder.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_reply_catalog.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_reply_surfaces.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/cards/ds_rows_card.dart';
import 'package:lotti/features/design_system/components/progress_bars/design_system_progress_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/model/goal_surface.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/goal_day_marks.dart';
import 'package:lotti/features/goals/ui/unified/goal_home_words.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_row.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/widgets/day_indicators/day_mark_strip.dart';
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

  /// Draws the block: for the goal it names, with the words it carries.
  final Widget Function(GoalSurfaceBlock block) build;

  /// What the block says; null when it has nothing to say.
  final String? Function(GoalBlockReading reading, GoalSurfaceBlock block)
  spoken;
}

/// Every goal block there is.
final List<GoalBlock> goalBlocks = [
  GoalBlock(
    name: GoalBlockComponents.today,
    build: (block) => GoalTodayBlock(goalId: block.goalId),
    spoken: (reading, block) => switch (reading.entries.firstWhereOrNull(
      (entry) => entry.agentId == block.goalId,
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
  GoalBlock(
    name: GoalBlockComponents.callout,
    build: (block) => switch (block.text) {
      null => const SizedBox.shrink(),
      final text => GoalCalloutBlock(text: text, tone: block.tone),
    },
    spoken: (_, block) => block.text,
  ),
  GoalBlock(
    name: GoalBlockComponents.progress,
    build: (block) => GoalProgressBlock(goalId: block.goalId),
    spoken: (reading, block) => switch (reading.entries
        .firstWhereOrNull((entry) => entry.agentId == block.goalId)
        ?.row
        .count) {
      null => null,
      final count => goalHomeCountLabel(reading.messages, count),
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
            'text': S.string(description: "A callout's line"),
            // Any string: a tone a later build adds still draws here.
            'tone': S.string(description: "A callout's tone"),
          },
          required: ['goalId'],
        ),
        builder: (context, node, props, _) => switch (props.string('goalId')) {
          null => const SizedBox.shrink(),
          final goalId => block.build((
            component: block.name,
            goalId: goalId,
            text: props.string('text'),
            tone: props.string('tone'),
          )),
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
  for (final shown in goalSurfaceBlocks(surface))
    ?goalBlocks
        .firstWhereOrNull((block) => block.name == shown.component)
        ?.spoken(reading, shown),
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

/// The coach's one line about a read, set off from its words: celebrated,
/// steady, or a nudge ([GoalCalloutTones]). A tone this build does not know
/// reads as steady.
class GoalCalloutBlock extends StatelessWidget {
  const new({required this.text, this.tone, super.key});

  final String text;
  final String? tone;

  @override
  Widget build(BuildContext context) {
    final alert = context.designTokens.colors.alert;
    final (icon, color) = switch (tone) {
      GoalCalloutTones.celebrate => (
        LottiIcons.celebrate,
        alert.success.defaultColor,
      ),
      GoalCalloutTones.nudge => (LottiIcons.tip, alert.warning.defaultColor),
      _ => (LottiIcons.info, alert.info.defaultColor),
    };
    return DesignSystemInlineCallout(
      key: const ValueKey('goal-callout-block'),
      icon: icon,
      tone: color,
      text: text,
    );
  }
}

/// How far a goal's period is: the days of the last week over a bar of its
/// count, both read live, so the block and the page's own count never
/// disagree. Nothing for a goal no single count measures, or one whose
/// progress has not been read.
class GoalProgressBlock extends ConsumerWidget {
  const new({required this.goalId, super.key});

  final String goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final count = ref.watch(goalHomeRowProvider(goalId)).row.count;
    if (count == null || count.target <= 0) return const SizedBox.shrink();
    // Read with `.value`: the week stays drawn while it is read again.
    final progress = ref
        .watch(
          goalAgentProgressViewForSpanProvider(goalHomeProgressRequest(goalId)),
        )
        .value;
    final label = goalHomeCountLabel(context.messages, count);
    return Column(
      key: ValueKey('goal-progress-block-$goalId'),
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.spacing.step3,
      children: [
        if (progress != null)
          // Told by the bar's label; the squares are its picture.
          ExcludeSemantics(
            child: DayMarkStrip(
              marks: goalDayMarks(
                states: progress.compactWindow,
                lastDay: progress.today,
              ),
            ),
          ),
        DesignSystemProgressBar(
          value: (count.done / count.target).clamp(0, 1).toDouble(),
          label: label,
          progressColor: count.done >= count.target
              ? tokens.colors.alert.success.defaultColor
              : null,
        ),
      ],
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
