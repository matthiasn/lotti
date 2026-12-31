import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/themes/event_status_colors.dart';
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:lotti/widgets/picker/entity_picker_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// How far from its block's day an event is still offered, in days.
const int dayBlockEventReach = 90;

/// Picks the event a planned block should hold time for, out of [events], the
/// nearest to [block] first. Resolves with null when dismissed.
Future<JournalEvent?> showDayBlockEventPicker(
  BuildContext context, {
  required TimeBlock block,
  required List<JournalEvent> events,
}) {
  Duration away(JournalEvent event) =>
      event.meta.dateFrom.difference(block.start).abs();
  final nearest = [...events]..sort((a, b) => away(a).compareTo(away(b)));
  return ModalUtils.showSinglePageModal<JournalEvent>(
    context: context,
    title: context.messages.dailyOsNextBlockLinkEvent,
    padding: EdgeInsets.zero,
    builder: (modalContext) {
      final messages = modalContext.messages;
      final day = DateFormat.MMMEd(
        Localizations.localeOf(modalContext).toString(),
      );
      String titleOf(JournalEvent event) {
        final title = event.data.title.trim();
        return title.isEmpty ? messages.entryTypeLabelJournalEvent : title;
      }

      return EntityPickerSheet(
        mode: PickerMode.single,
        searchHintText: messages.eventsSearchHint,
        emptyMessage: messages.eventsNoResults,
        reserveFooterInset: false,
        entriesBuilder: (query) => [
          for (final event in nearest)
            if (titleOf(event).toLowerCase().contains(query.toLowerCase()))
              PickerItem(
                id: event.meta.id,
                leading: Icon(
                  event.data.status.icon,
                  color: event.data.status.colorForBrightness(
                    Theme.of(modalContext).brightness,
                  ),
                ),
                title: titleOf(event),
                subtitle: [
                  day.format(event.meta.dateFrom.toLocal()),
                  formatClock(modalContext, event.meta.dateFrom.toLocal()),
                  event.data.status.localizedLabel(modalContext),
                ].join(' · '),
              ),
        ],
        onPick: (id) => Navigator.of(
          modalContext,
        ).pop(nearest.firstWhere((event) => event.meta.id == id)),
      );
    },
  );
}

/// The picker the Day surface opens to link a block to an event, over the
/// events within [dayBlockEventReach] days of it.
final dayBlockEventPickerProvider =
    Provider<
      Future<JournalEvent?> Function(BuildContext context, TimeBlock block)
    >(
      (ref) => (context, block) async {
        final day = block.start.dayAtMidnight;
        final events = [
          for (final event
              in await ref
                  .read(journalDbProvider)
                  .getEventsBetween(
                    day.addCalendarDays(-dayBlockEventReach),
                    day.addCalendarDays(dayBlockEventReach + 1),
                  ))
            // The block takes over the title, and the planner reads that.
            if (!event.isHeldFromModels) event,
        ];
        if (!context.mounted) return null;
        return showDayBlockEventPicker(context, block: block, events: events);
      },
      name: 'dayBlockEventPickerProvider',
    );
