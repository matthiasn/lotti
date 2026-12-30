import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/logic/recorded_time.dart';
import 'package:lotti/features/daily_os_next/state/day_agenda_filter_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_events_provider.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_section_header.dart';
import 'package:lotti/features/design_system/components/cards/ds_rows_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamed;
import 'package:lotti/themes/event_status_colors.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:material_ui/material_ui.dart';

/// The events of [date] as one "Events" group on the agenda, each with its
/// status, and today also the ones of the days before that are still to be
/// completed ([dayEventsProvider]). Completed ones are not folded away: that
/// they are is what the group is there to say. Under "What's left"
/// ([dayAgendaLeftOnlyProvider]) only those still to be completed are shown.
///
/// Renders nothing while the events first load and when there are none, and
/// keeps the shown rows through a reload.
class DayEventsSection extends ConsumerWidget {
  const new({
    required this.date,
    this.plannedEventIds = const {},
    super.key,
  });

  /// The local day whose events are shown.
  final DateTime date;

  /// The events the plan holds time for: its rows show those.
  final Set<String> plannedEventIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The rows kept through a reload can hold private ones: hidden at once.
    final hidesPrivate =
        ref.watch(configFlagProvider(privateFlag)).value == false;
    final events = [
      for (final event
          in ref.watch(dayEventsProvider(date)).value ?? const <JournalEvent>[])
        if ((!hidesPrivate || event.meta.private != true) &&
            !plannedEventIds.contains(event.meta.id))
          event,
    ];
    // One that was called off is not to be completed.
    final toComplete = events.where(eventTookPlace);
    final left = toComplete.where(
      (e) => e.data.status != EventStatus.completed,
    );
    final leftOnly = ref.watch(dayAgendaLeftOnlyProvider);
    final shown = leftOnly ? left.toList() : events;
    if (shown.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const ValueKey('daily_os_agenda_events'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: context.designTokens.spacing.sectionGap),
        DaySectionHeader(
          label: context.messages.navTabTitleEvents,
          summary: toComplete.isEmpty
              ? null
              : leftOnly
              ? context.messages.dailyOsNextAgendaLeftOf(
                  left.length,
                  toComplete.length,
                )
              : context.messages.dailyOsNextAgendaDoneOf(
                  toComplete.length - left.length,
                  toComplete.length,
                ),
        ),
        DsRowsCard(
          rows: [
            for (final event in shown)
              _DayEventRow(
                key: ValueKey(event.meta.id),
                event: event,
                date: date,
              ),
          ],
        ),
      ],
    );
  }
}

/// One event on the shared row grid: its start, its status as icon and words,
/// its title, and the chevron that opens it. One that started on another day
/// names that day.
class _DayEventRow extends StatelessWidget {
  const new({required this.event, required this.date, super.key});

  final JournalEvent event;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final status = event.data.status;
    final start = event.meta.dateFrom.toLocal();
    final title = event.data.title.trim();
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => beamToNamed('/events/${event.meta.id}'),
        child: DayRowScaffold(
          time: formatClock(context, start),
          leading: Icon(
            status.icon,
            size: tokens.typography.size.caption,
            color: status.colorForBrightness(Theme.of(context).brightness),
          ),
          trailing: const DayRowTrailing(icon: LottiIcons.chevronRight),
          below: Text(
            [
              if (start.dayAtMidnight != date.dayAtMidnight)
                DateFormat.EEEE(
                  Localizations.localeOf(context).toString(),
                ).format(start),
              status.localizedLabel(context),
            ].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.styles.others.caption.copyWith(
              color: tokens.colors.text.lowEmphasis,
            ),
          ),
          child: Text(
            title.isEmpty ? messages.entryTypeLabelJournalEvent : title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              fontWeight: tokens.typography.weight.semiBold,
              color: tokens.colors.text.highEmphasis,
            ),
          ),
        ),
      ),
    );
  }
}
