import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/features/design_system/components/lists/grouped_card_row_surface.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_panel_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_week.dart';
import 'package:lotti/features/goals/ui/goal_health_direction.dart';
import 'package:lotti/features/goals/ui/unified/goal_home_words.dart';
import 'package:lotti/features/goals/ui/unified/goal_reading_words.dart';
import 'package:lotti/features/goals/ui/unified/goal_today_block.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_status.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:material_ui/material_ui.dart';

/// One goal on the Goals page, a row of its group's rows card: the title
/// with a chevron, then how its period stands — one slot per time it asks
/// for, filled as they are done, and the count in words ("2 of 3 this
/// week") — then what it asks for today beside the one button that records
/// it, and its next step with the day it is due.
///
/// A goal with several dimensions has no single count: it keeps the status
/// mark and the templated summary in the count's place, and its button opens
/// the Log today sheet.
///
/// [home] is the page's placement of the goal ([goalHomeRow]); without one —
/// the archive — the row only names its goal. The page computes it so the
/// row, its group and the coach's line never disagree.
///
/// The words are one button to assistive tech — title, count, status and
/// next step as one sentence, then today's item — that opens the goal; Done
/// and Undo are buttons of their own beside it, so marking today never opens
/// the page.
class UnifiedGoalRow extends ConsumerWidget {
  const new({
    required this.identity,
    this.home,
    this.today,
    this.primary = false,
    super.key,
  });

  final AgentIdentityEntity identity;
  final GoalHomeRow? home;

  /// The page's day, for wording when the next step is due.
  final DateTime? today;

  /// Whether this row's Done is the page's one filled button.
  final bool primary;

  /// The daily check-in that runs or waits to be confirmed, for a goal with
  /// the check-in panel: the day a take is for, or whose recording to
  /// confirm. Null when neither does.
  ({GoalCheckInMark mark, String label})? _checkInNote(
    BuildContext context,
    WidgetRef ref,
  ) {
    final panel = ref.watch(goalCheckInPanelProvider(identity.agentId));
    if (panel == null) return null;
    final messages = context.messages;
    final today = panel.today.day;
    final take = ref.watch(goalCheckInTakeProvider(identity.agentId));
    if (take != null) {
      return (
        mark: take.paused ? GoalCheckInMark.paused : GoalCheckInMark.recording,
        label:
            (take.paused
            ? messages.goalPanelPausedFor
            : messages.goalPanelRecordingFor)(
              goalPanelDayWord(take.day, today),
              goalPanelWeekday(context, take.day, today),
            ),
      );
    }
    final waiting = panel.waiting.firstOrNull;
    return waiting == null
        ? null
        : (
            mark: GoalCheckInMark.waiting,
            label: messages.goalPanelRecordingWaiting(
              goalPanelDayWord(waiting.day, today),
              goalPanelWeekday(context, waiting.day, today),
            ),
          );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final agentId = identity.agentId;
    final home = this.home;
    final today = this.today;
    final healthAsync = ref.watch(goalAgentHealthProvider(agentId));
    // Stale-while-revalidate: only a RESOLVED health carries a verdict;
    // while loading the row shows no mark rather than a false "No data".
    final health = healthAsync.value;
    final count = home?.count;
    final status = healthAsync.hasValue
        ? unifiedGoalStatusOf(health?.trackStatus)
        : null;
    final hasStanding = health?.reportOneLiner?.trim().isNotEmpty ?? false;
    // Beside a count the mark only speaks up: on track and no data are what
    // the slots already say. Without one it is the row's whole verdict, less
    // a "No data" beside a standing read that plainly contains data.
    final showMark =
        status != null &&
        (count != null
            ? status != UnifiedGoalStatus.onTrack &&
                  status != UnifiedGoalStatus.noData
            : !(status == UnifiedGoalStatus.noData && hasStanding));
    final progress = count != null || health?.spec == null
        ? null
        : ref
              .watch(
                goalAgentProgressViewForSpanProvider(
                  goalHomeProgressRequest(agentId),
                ),
              )
              .value;
    // Beside a count the slots already say what is left to do.
    final recoveryHint = count != null
        ? null
        : goalRecoveryHint(
            messages,
            deficit: health?.deficit,
            progress: progress,
          );
    final readingHint = goalReadingHint(messages, progress);
    final summary = status == null || count != null
        ? null
        : unifiedGoalSummary(
            messages,
            status: status,
            progress: progress,
            oneLiner: health?.reportOneLiner,
          );
    final title = health?.spec?.title ?? identity.displayName;
    final failed = !healthAsync.hasValue && healthAsync.hasError;
    final countLabel = count == null
        ? null
        : goalHomeCountLabel(messages, count);
    // Where the day's habit is a check-in, the goal's own panel records it:
    // a Done here would count a day nothing was said about.
    final hasPanel = ref.watch(goalJournalProvider(agentId)) != null;
    final habitLine = home == null || hasPanel
        ? null
        : goalHomeHabitLine(messages, home);
    final stepLine = home == null || today == null
        ? null
        : goalHomeStepLine(
            messages,
            home,
            today: today,
            locale: Localizations.localeOf(context).toLanguageTag(),
          );
    // Due, the step is ticked here: it stands outside the row's one label
    // so its button can be reached, and the day's list leaves it to this row.
    final dueStep = switch (home) {
      GoalHomeRow(nextStepDue: true, nextStep: final step?)
          when stepLine != null =>
        step,
      _ => null,
    };
    final pending = (health?.pendingProposals ?? 0) > 0;

    final checkIn = _checkInNote(context, ref);

    final caption = <Widget>[
      if (count != null)
        ...goalHomeSlots(
          context,
          count: count,
          // A slot is a count, not a day. Beside the panel's own dashed ring
          // for a recording that waits, a dashed slot would read as that day.
          openToday: !hasPanel && (home?.openHabits.isNotEmpty ?? false),
        ),
      if (showMark)
        UnifiedGoalStatusMark(
          status: status,
          recoveryHint: recoveryHint,
          readingHint: readingHint,
        ),
      if (failed)
        Text(
          messages.goalDetailHealthUnavailable,
          key: const ValueKey('unified-goal-row-health-failed'),
          style: tokens.typography.styles.others.caption.copyWith(
            color: tokens.colors.text.mediumEmphasis,
          ),
        ),
      if (count == null)
        if (health?.direction case final direction?)
          GoalHealthDirectionChip(direction: direction),
      // A pending revision proposal is only approvable from the goal's
      // page — without a list-level signal it stays undiscovered until the
      // user happens to open the goal.
      if (pending) const _PendingProposalChip(),
    ];
    final semanticsLabel = [
      title,
      ?countLabel,
      if (showMark)
        unifiedGoalStatusText(
          messages,
          status,
          recoveryHint: recoveryHint,
          readingHint: readingHint,
        ),
      if (failed) messages.goalDetailHealthUnavailable,
      if (count == null)
        if (health?.direction case final direction?)
          goalHealthDirectionLabel(messages, direction),
      if (pending) messages.goalPendingProposalBadge,
      ?checkIn?.label,
      ?summary,
      if (dueStep == null) ?stepLine,
    ].join(', ');

    final quiet = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    return GroupedCardRowSurface(
      rowKey: ValueKey('unified-goal-row-${identity.agentId}'),
      selected: false,
      hoverColor: tokens.colors.surface.hover,
      selectedColor: tokens.colors.surface.selected,
      padding: EdgeInsets.all(tokens.spacing.cardPadding),
      onTap: () => beamToNamed(goalDetailPath(identity.agentId)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: semanticsLabel,
            button: true,
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: tokens.spacing.step3,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        key: const ValueKey('unified-goal-row-title'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.typography.styles.subtitle.subtitle1
                            .copyWith(color: tokens.colors.text.highEmphasis),
                      ),
                    ),
                    Icon(
                      LottiIcons.chevronRight,
                      size: IconSizes.s,
                      color: tokens.colors.text.lowEmphasis,
                    ),
                  ],
                ),
                if (caption.isNotEmpty) ...[
                  SizedBox(height: tokens.spacing.step2),
                  // A Wrap, like the task and People rows' meta line: what
                  // does not share a line takes the next one whole.
                  Wrap(
                    spacing: tokens.spacing.step3,
                    runSpacing: tokens.spacing.step2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: caption,
                  ),
                ],
                if (checkIn != null) ...[
                  SizedBox(height: tokens.spacing.step2),
                  Row(
                    key: const ValueKey('unified-goal-row-check-in'),
                    spacing: tokens.spacing.step2,
                    children: [
                      GoalCheckInMarkIcon(checkIn.mark, base: IconSizes.m),
                      Expanded(
                        child: Text(
                          checkIn.label,
                          style: tokens.typography.styles.subtitle.subtitle2
                              .copyWith(color: tokens.colors.text.highEmphasis),
                        ),
                      ),
                    ],
                  ),
                ],
                if (summary != null) ...[
                  SizedBox(height: tokens.spacing.step2),
                  Text(
                    summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: quiet,
                  ),
                ],
                if (stepLine != null && dueStep == null) ...[
                  SizedBox(height: tokens.spacing.step2),
                  // Whole, never cut: it is the one thing to do next.
                  Text(
                    stepLine,
                    key: const ValueKey('unified-goal-row-step'),
                    style: quiet,
                  ),
                ],
              ],
            ),
          ),
          if (dueStep != null) ...[
            SizedBox(height: tokens.spacing.step3),
            GoalStepDue(step: dueStep, line: stepLine!),
          ],
          if (home != null && today != null && habitLine != null) ...[
            SizedBox(height: tokens.spacing.step3),
            GoalTodayAction(
              agentId: agentId,
              home: home,
              today: today,
              primary: primary,
            ),
          ],
        ],
      ),
    );
  }
}

/// "Proposal awaiting review" — the list-level surfacing of
/// `health.pendingProposals`. The info-alert wash with its `ink` foreground
/// mirrors the retired agents-list badge: the full hue as caption text fails
/// the 4.5:1 floor over its own wash.
class _PendingProposalChip extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final info = tokens.colors.alert.info;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.step3,
        vertical: tokens.spacing.step1,
      ),
      decoration: BoxDecoration(
        color: info.defaultColor.withValues(alpha: SurfaceAlphas.washChip),
        // Informative, not tappable: the small-chip radius, never the pill.
        borderRadius: BorderRadius.circular(tokens.radii.smallChips),
      ),
      child: Text(
        context.messages.goalPendingProposalBadge,
        style: tokens.typography.styles.others.caption.copyWith(
          color: info.ink,
        ),
      ),
    );
  }
}
