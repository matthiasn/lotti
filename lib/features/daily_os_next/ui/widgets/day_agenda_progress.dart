import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agenda_filter_provider.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/plan_view_toggle.dart';
import 'package:lotti/features/design_system/components/buttons/ds_segmented_toggle.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The head of the Agenda's lists: how much of the plan is done and the time
/// spent so far, over the line that draws it, beside the switch between
/// everything and what is left ([dayAgendaLeftOnlyProvider]), which filters
/// every list under it.
class DayAgendaProgress extends ConsumerWidget {
  const new({
    required this.items,
    required this.actualBlocks,
    super.key,
  });

  /// The plan's items as they stand now.
  final List<AgendaItem> items;

  /// The day's recorded sessions.
  final List<TimeBlock> actualBlocks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final leftOnly = ref.watch(dayAgendaLeftOnlyProvider);
    final total = items.length;
    final done = items
        .where((item) => item.state == AgendaItemState.done)
        .length;
    final minutes = actualBlocks.totalMinutes;
    final words = [
      if (total > 0)
        if (leftOnly && done == total)
          messages.dailyOsNextAgendaPlanDone
        else if (leftOnly)
          messages.dailyOsNextAgendaLeftOf(total - done, total)
        else
          messages.dailyOsNextAgendaDoneOf(done, total),
      if (minutes > 0)
        messages.dailyOsNextAgendaSpent(formatMinutesCompact(minutes)),
    ];
    final line = words.isEmpty
        ? null
        : Semantics(
            header: true,
            child: Text.rich(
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
              // The size of the headings of the lists after it.
              style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
          );
    final bar = total > 0 ? DayProgressBar(value: done / total) : null;
    final toggle = DsSegmentedToggle<bool>(
      quiet: true,
      selected: leftOnly,
      onChanged: (value) =>
          ref.read(dayAgendaLeftOnlyProvider.notifier).leftOnly = value,
      segments: [
        DsSegment(false, messages.dailyOsNextAgendaShowAll),
        DsSegment(true, messages.dailyOsNextAgendaShowLeft),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step3,
      children: [
        // Read large, the switch goes under the words and their line, which
        // stay together.
        if (DayRowScaffold.isCramped(context)) ...[
          ?line,
          ?bar,
          Align(
            alignment: AlignmentDirectional.centerStart,
            // Never larger than the page's tabs.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: PlanViewToggle.maxTextScale,
              child: toggle,
            ),
          ),
        ] else ...[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: tokens.spacing.step4,
            runSpacing: tokens.spacing.step3,
            children: [?line, toggle],
          ),
          ?bar,
        ],
      ],
    );
  }
}
