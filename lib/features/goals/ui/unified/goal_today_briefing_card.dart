import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_today_briefing.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_status.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:material_ui/material_ui.dart';

/// The day's briefing across goals: for each, where it stands in its agent's
/// own words and the first thing to do next, the goals behind first.
///
/// Composed, not generated: every line is what that goal's agent already
/// wrote in its standing report — the daily briefing each one writes on the
/// day's first tick — so the card costs no inference of its own. A goal
/// whose agent has not written one yet is simply not listed, and with none
/// the card does not render at all.
///
/// Each goal is a card of its own with its status as a coloured leading edge
/// ([unifiedGoalStatusColor]), so which goals need attention reads down the
/// stack before a word of them does; the status mark on the title's line
/// still says it in words.
class GoalTodayBriefingCard extends ConsumerWidget {
  const new({required this.identities, super.key});

  final List<AgentIdentityEntity> identities;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = goalTodayBriefingItems(
      todayPeriodKey: const GoalWindow.day().periodKey(clock.now()),
      [
        for (final identity in identities)
          if (ref.watch(goalAgentHealthProvider(identity.agentId)).value
              case final health?)
            (
              agentId: identity.agentId,
              title: health.spec?.title ?? identity.displayName,
              status: health.trackStatus,
              specVersionId: health.spec?.id,
              specCreatedAt: health.spec?.createdAt,
              report: switch (ref
                  .watch(agentReportProvider(identity.agentId))
                  .value) {
                final AgentReportEntity report => report,
                _ => null,
              },
            ),
      ],
    );
    if (items.isEmpty) return const SizedBox.shrink();

    final tokens = context.designTokens;
    // The gap below travels with the card: absent, it leaves no hole.
    return Padding(
      key: const ValueKey('goal-today-briefing'),
      padding: EdgeInsets.only(bottom: tokens.spacing.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: tokens.spacing.step2,
              bottom: tokens.spacing.step3,
            ),
            child: Text(
              context.messages.goalTodayBriefingTitle,
              style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
          ),
          // One card per goal, so each reads as a unit of its own rather
          // than a paragraph in a shared block.
          for (final (index, item) in items.indexed) ...[
            if (index > 0) SizedBox(height: tokens.spacing.cardItemSpacing),
            DesignSystemSectionCard(
              accentColor: switch (_statusOf(item)) {
                final status? => unifiedGoalStatusColor(status, tokens.colors),
                null => null,
              },
              child: _BriefingRow(item: item),
            ),
          ],
        ],
      ),
    );
  }
}

/// The status a briefing card shows — as its edge and as its mark — or null
/// when it shows none. A listed goal always has a standing assessment: its
/// briefing is one.
UnifiedGoalStatus? _statusOf(GoalTodayBriefingItem item) =>
    unifiedGoalStatusChip(item.status, hasStandingAssessment: true);

class _BriefingRow extends StatelessWidget {
  const new({required this.item});

  final GoalTodayBriefingItem item;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final status = _statusOf(item);
    return DsQuietInk(
      key: ValueKey('goal-today-briefing-${item.agentId}'),
      borderRadius: BorderRadius.circular(tokens.radii.m),
      onTap: () => beamToNamed(goalDetailPath(item.agentId)),
      builder: (context, highlighted) => Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.spacing.step2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: tokens.spacing.step2,
                runSpacing: tokens.spacing.step1,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                      color: tokens.colors.text.highEmphasis,
                    ),
                  ),
                  if (status != null) UnifiedGoalStatusMark(status: status),
                ],
              ),
            ),
            if (item.read.isNotEmpty) ...[
              SizedBox(height: tokens.spacing.step2),
              // The clipped text stays whole in the tooltip (hover or long
              // press); the Text itself already hands screen readers all of it.
              Tooltip(
                message: item.read,
                excludeFromSemantics: true,
                child: Text(
                  item.read,
                  maxLines: _readMaxLines,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.styles.body.bodySmall.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
              ),
            ],
            if (item.nextStep case final step?) ...[
              SizedBox(height: tokens.spacing.step3),
              _NextStep(step: step),
            ],
          ],
        ),
      ),
    );
  }
}

/// The one line of a briefing to act on: the step itself in the semibold
/// weight, the "Next:" that introduces it in the regular one, so the eye
/// lands on what to do rather than on the label.
///
/// The sentence stays whole and localized (`goalTodayBriefingNext`); only
/// the stretch of it that is the step is set heavier. A translation that
/// inflects the step, so that it no longer appears verbatim, keeps the whole
/// line regular rather than emphasising the wrong words.
class _NextStep extends StatelessWidget {
  const new({required this.step});

  final String step;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final sentence = context.messages.goalTodayBriefingNext(step);
    final style = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.interactive.enabled,
    );
    final start = sentence.indexOf(step);
    return Text.rich(
      TextSpan(
        children: [
          if (start < 0)
            TextSpan(text: sentence)
          else ...[
            TextSpan(text: sentence.substring(0, start)),
            TextSpan(
              text: step,
              style: style.copyWith(
                fontWeight: tokens.typography.weight.semiBold,
              ),
            ),
            TextSpan(text: sentence.substring(start + step.length)),
          ],
        ],
      ),
      maxLines: _readMaxLines,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}

/// Lines of a goal's read or next step the list shows before clipping; the
/// whole text is one tap away on the goal's page.
const _readMaxLines = 3;
