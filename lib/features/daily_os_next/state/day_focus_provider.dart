import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/lockdown/domain/lockdown_state.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';

/// The day's focus: the task that must happen on it, and that task as
/// it stands now (null when it no longer resolves). Whether it may be shown
/// is [dayFocusVisible]'s call, made where it is shown.
typedef DayFocus = ({EveningPlanItem item, Task? task});

/// Whether [focus] may be shown, in the card and in the readout, under the
/// current [lockdown] and private setting ([showPrivate]): not while its
/// task is private and private entries are hidden, nor while a lockdown
/// leaves out its task's category (an unresolved task counts as
/// unassigned, which a lockdown leaves out too).
///
/// Decided by each consumer from the scope it watches now, never carried in
/// [dayFocusProvider]'s value: a reload keeps the previous value on screen,
/// and must not keep its permission to be seen after the scope changed.
bool dayFocusVisible(
  DayFocus focus, {
  required LockdownState lockdown,
  required bool showPrivate,
}) =>
    (showPrivate || focus.task?.meta.private != true) &&
    lockdown.allows(focus.task?.meta.categoryId);

/// The focus for the local day `date`, or null when none is set.
///
/// It is the must-do of the day's plan register `evening_plan:<dayId>` (the
/// first of its items), so a must-do the evening planning set for a day
/// reads the same way. Reloads when the planner's register changes, here or
/// through sync, and when a task changes, since the task's title, status,
/// category and private flag show with it or decide whether it is shown.
final FutureProviderFamily<DayFocus?, DateTime> dayFocusProvider =
    FutureProvider.autoDispose.family<DayFocus?, DateTime>((ref, date) async {
      ref.watch(agentUpdateStreamProvider(dailyOsPlannerAgentId));
      final sub = ref.read(updateNotificationsProvider).updateStream.listen((
        affectedIds,
      ) {
        if (affectedIds.contains(taskNotification)) ref.invalidateSelf();
      });
      ref.onDispose(sub.cancel);

      final stored = await ref
          .read(agentRepositoryProvider)
          .getEntity(eveningPlanEntityId(dayAgentIdForDate(date)));
      if (stored is! EveningPlanEntity || stored.deletedAt != null) return null;
      final item = stored.data.mustDo;
      if (item == null) return null;
      final taskId = item.taskId;
      final entity = taskId == null
          ? null
          : await ref.read(journalDbProvider).journalEntityById(taskId);
      return (item: item, task: entity is Task ? entity : null);
    });

/// Makes [task] the focus of the local day [date], or with null clears
/// it. The task takes the must-do's place at the head of the day's plan
/// register, after which any further items an evening plan left there stay.
/// The must-do is always the first item, so clearing moves those further
/// items to the register's candidates: kept, but none promoted to the one
/// thing. The write is announced under the planner's id, as a
/// synced one is, so [dayFocusProvider] reloads either way.
Future<void> setDayFocus({
  required AgentRepository repository,
  required AgentSyncService syncService,
  required UpdateNotifications notifications,
  required DateTime date,
  required Task? task,
}) async {
  final dayId = dayAgentIdForDate(date);
  final id = eveningPlanEntityId(dayId);
  final stored = await repository.getEntity(id);
  final previous = stored is EveningPlanEntity && stored.deletedAt == null
      ? stored
      : null;
  final now = clock.now();
  final data =
      previous?.data ??
      EveningPlanData(planDate: DateTime(date.year, date.month, date.day));
  await syncService.upsertEntity(
    AgentDomainEntity.eveningPlan(
      id: id,
      agentId: dailyOsPlannerAgentId,
      dayId: dayId,
      data: data.copyWith(
        confirmedAt: now,
        items: [
          if (task != null) ...[
            EveningPlanItem(
              id: task.meta.id,
              title: task.data.title,
              taskId: task.meta.id,
            ),
            ...data.items.skip(1),
          ],
        ],
        candidates: [
          if (task == null) ...data.items.skip(1),
          ...data.candidates,
        ],
      ),
      createdAt: previous?.createdAt ?? now,
      updatedAt: now,
      vectorClock: previous?.vectorClock,
    ),
  );
  notifications.notify({dailyOsPlannerAgentId});
}

/// [setDayFocus] with the app's own repository, sync and notifications.
Future<void> setDayFocusFor(WidgetRef ref, DateTime date, Task? task) =>
    saveDayFocusWith(ref)(date, task);

/// [setDayFocus] bound to the app's repository, sync and notifications,
/// read now: the returned function keeps working after the widget that
/// made it is gone (a pick that resolves after its row was replaced).
Future<void> Function(DateTime date, Task? task) saveDayFocusWith(
  WidgetRef ref,
) {
  final repository = ref.read(agentRepositoryProvider);
  final syncService = ref.read(agentSyncServiceProvider);
  final notifications = ref.read(updateNotificationsProvider);
  return (date, task) => setDayFocus(
    repository: repository,
    syncService: syncService,
    notifications: notifications,
    date: date,
    task: task,
  );
}

/// [dayFocusVisible] under the scope [watch] reads now: the lockdown, and
/// the private setting (hidden until it has loaded).
bool watchDayFocusVisible(
  T Function<T>(ProviderListenable<T> provider) watch,
  DayFocus focus,
) => dayFocusVisible(
  focus,
  lockdown: watch(lockdownControllerProvider),
  showPrivate: watch(configFlagProvider('private')).value ?? false,
);

/// The task id of [date]'s focus while [dayFocusVisible] lets it be seen,
/// else null: what marks its rows on the agenda.
String? watchDayFocusTaskId(
  T Function<T>(ProviderListenable<T> provider) watch,
  DateTime date,
) {
  final focus = watch(dayFocusProvider(date)).value;
  return focus != null && watchDayFocusVisible(watch, focus)
      ? focus.item.taskId
      : null;
}
