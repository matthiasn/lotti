import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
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

/// The open tasks due on the local day `date` or before it — what the
/// day's planner puts in the plan unasked — earliest due first, then by
/// title. Reloads as [dayDueTasksProvider] does.
final FutureProviderFamily<List<Task>, DateTime> dayDueByProvider =
    FutureProvider.autoDispose.family<List<Task>, DateTime>((ref, date) async {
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
          .getTasksDueOnOrBefore(date);
      return tasks.sorted(
        (a, b) => switch (a.data.due!.compareTo(b.data.due!)) {
          0 => a.data.title.compareTo(b.data.title),
          final order => order,
        },
      );
    });
