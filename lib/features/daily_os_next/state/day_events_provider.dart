import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/logic/recorded_time.dart';
import 'package:lotti/features/tasks/state/task_due_day_provider.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/date_utils_extension.dart';

/// How many days back today still shows an event that was not completed.
const int dayEventsLookBackDays = 2;

/// The events of the local day `date`, whatever their status, the first to
/// start first. Today they are followed by those of the
/// [dayEventsLookBackDays] days before that still wait to be completed, which
/// closing their report does (ADR 0218), the latest first.
///
/// Empty while the Events feature is off, as no page opens an event then.
/// Reloads when an event changes, the private flag flips or the day is over.
final FutureProviderFamily<List<JournalEvent>, DateTime> dayEventsProvider =
    FutureProvider.autoDispose.family<List<JournalEvent>, DateTime>((
      ref,
      date,
    ) async {
      final sub = ref.watch(updateNotificationsProvider).updateStream.listen((
        affectedIds,
      ) {
        if (affectedIds.contains(eventNotification) ||
            affectedIds.contains(privateToggleNotification)) {
          ref.invalidateSelf();
        }
      });
      ref.onDispose(sub.cancel);
      final db = ref.watch(journalDbProvider);
      final today = ref.watch(taskDueDayProvider);
      if (!await ref.watch(configFlagProvider(enableEventsFlag).future)) {
        return const [];
      }
      final start = date.dayAtMidnight;
      final isToday = start == today;
      final events = await db.getEventsBetween(
        isToday ? start.addCalendarDays(-dayEventsLookBackDays) : start,
        start.addCalendarDays(1),
      );
      bool isEarlier(JournalEvent event) =>
          event.meta.dateFrom.isBefore(start) &&
          !event.meta.dateTo.isAfter(start);
      return [
        for (final event in events)
          if (!isEarlier(event)) event,
        for (final event in events.reversed)
          if (isEarlier(event) &&
              eventTookPlace(event) &&
              event.data.status != EventStatus.completed)
            event,
      ];
    });
