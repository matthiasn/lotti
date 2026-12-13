import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/features/daily_os_next/logic/day_due_tasks.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';

/// The tasks due on the local day `date`, from every category, done or not
/// (rejected ones left out), grouped and sorted by [groupDueTasks].
///
/// Reloads whenever a task changes or the private flag flips, since either
/// can move a task in or out of the day. A reload keeps the shown value
/// until the new one lands.
final FutureProviderFamily<DayDueTasks, DateTime> dayDueTasksProvider =
    FutureProvider.autoDispose.family<DayDueTasks, DateTime>((
      ref,
      date,
    ) async {
      final sub = ref.read(updateNotificationsProvider).updateStream.listen((
        affectedIds,
      ) {
        if (affectedIds.contains(taskNotification) ||
            affectedIds.contains(privateToggleNotification)) {
          ref.invalidateSelf();
        }
      });
      ref.onDispose(sub.cancel);
      final tasks = await ref
          .read(journalDbProvider)
          .getTasksDueOnAnyStatus(date);
      return groupDueTasks(tasks);
    });
