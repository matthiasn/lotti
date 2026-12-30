import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agenda_filter_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_controller.dart';
import 'package:lotti/features/daily_os_next/state/day_goal_steps_provider.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_goals.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_panel.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/features/design_system/components/buttons/ds_segmented_toggle.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_today_session.dart';
import 'package:lotti/features/goals/ui/pages/goal_today_session_page.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// What the Agenda opens on, in one slim card that scrolls with it: how much
/// of the plan is done and the time spent so far, over the line that draws
/// it; the switch between everything and what is left
/// ([dayAgendaLeftOnlyProvider]); "Go through today" while a goal still needs
/// the user; and the day briefing, which unfolds here ([DayBriefingPanel]).
class DayAgendaSummary extends ConsumerWidget {
  const new({
    required this.draft,
    required this.hasPlan,
    required this.actualBlocks,
    super.key,
  });

  final DraftPlan draft;

  /// Whether the day has a plan; without one [draft] is empty.
  final bool hasPlan;

  /// The day's recorded sessions.
  final List<TimeBlock> actualBlocks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final leftOnly = ref.watch(dayAgendaLeftOnlyProvider);
    final goals = watchDayBriefingGoals(context, ref, draft.dayDate);

    final total = draft.agendaItems.length;
    final done = watchLiveAgendaItems(
      ref,
      draft,
    ).where((item) => item.state == AgendaItemState.done).length;
    final minutes = actualBlocks.totalMinutes;
    final words = [
      if (total > 0)
        if (!leftOnly)
          messages.dailyOsNextAgendaDoneOf(done, total)
        else if (done == total)
          messages.dailyOsNextAgendaPlanDone
        else
          messages.dailyOsNextAgendaLeftOf(total - done, total),
      if (minutes > 0)
        messages.dailyOsNextAgendaSpent(formatMinutesCompact(minutes)),
    ];
    final line = words.isEmpty
        ? null
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: tokens.spacing.step3,
            children: [
              Text.rich(
                TextSpan(
                  text: words.first,
                  children: [
                    for (final more in words.skip(1))
                      TextSpan(
                        text: ' · $more',
                        style: tokens.typography.styles.others.caption.copyWith(
                          color: tokens.colors.text.mediumEmphasis,
                          fontFeatures: dayFigures,
                        ),
                      ),
                  ],
                ),
                key: const Key('daily_os_agenda_summary_line'),
                style: tokens.typography.styles.body.bodySmall.copyWith(
                  fontWeight: tokens.typography.weight.semiBold,
                  color: tokens.colors.text.highEmphasis,
                  fontFeatures: dayFigures,
                ),
              ),
              if (total > 0) DayProgressBar(value: done / total),
            ],
          );
    final wide = isDesktopLayout(context);
    final briefing = DayBriefingButton(draft: draft);
    final controls = Wrap(
      alignment: wide ? WrapAlignment.end : WrapAlignment.start,
      spacing: tokens.spacing.step4,
      runSpacing: tokens.spacing.step3,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DsSegmentedToggle<bool>(
          selected: leftOnly,
          onChanged: (value) =>
              ref.read(dayAgendaLeftOnlyProvider.notifier).leftOnly = value,
          segments: [
            DsSegment(false, messages.dailyOsNextAgendaShowAll),
            DsSegment(true, messages.dailyOsNextAgendaShowLeft),
          ],
        ),
        if (goals != null && goals.resolved)
          GoalTodaySessionButton(
            door: GoalTodayDoor.day,
            entries: goals.entries,
            dueTasks: dayOpenDueCountProvider(draft.dayDate),
          ),
        if (wide) briefing,
      ],
    );
    final open = ref.watch(
      dayBriefingControllerProvider(draft.dayDate).select((s) => s.open),
    );
    final inset = EdgeInsets.symmetric(
      horizontal: DayRowScaffold.inset(context),
      vertical: tokens.spacing.step4,
    );
    return DesignSystemSectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: inset,
            child: wide
                ? Row(
                    spacing: tokens.spacing.step6,
                    children: [
                      // The controls get the wider share: they wrap where
                      // the words would only break.
                      Expanded(
                        flex: 2,
                        child: line ?? const SizedBox.shrink(),
                      ),
                      Expanded(flex: 5, child: controls),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: tokens.spacing.step3,
                    children: [
                      Row(
                        spacing: tokens.spacing.step4,
                        children: [
                          Expanded(child: line ?? const SizedBox.shrink()),
                          briefing,
                        ],
                      ),
                      controls,
                    ],
                  ),
          ),
          if (open) ...[
            const DesignSystemDivider(),
            Padding(
              // Its rows reach the card's edges, as the Agenda's do.
              padding: EdgeInsets.symmetric(vertical: tokens.spacing.step4),
              child: DayBriefingPanel(
                draft: draft,
                hasPlan: hasPlan,
                actualBlocks: actualBlocks,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
