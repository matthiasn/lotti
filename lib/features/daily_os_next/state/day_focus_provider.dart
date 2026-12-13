import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';

/// The day's one thing: the task that must happen on it, that task as it
/// stands now (null when it no longer resolves), and whether it must stay
/// out of sight: a private task while private entries are hidden, or one
/// outside the categories a lockdown allows.
typedef DayFocus = ({EveningPlanItem item, Task? task, bool hidden});

/// The one thing for the local day `date`, or null when none is set.
///
/// It is the must-do of the day's plan register `evening_plan:<dayId>` (the
/// first of its items), so a must-do the evening planning set for a day
/// reads the same way. Reloads when the planner's register changes, here or
/// through sync, when a task changes, since the task's title and status
/// show with it, and when the private toggle or the lockdown changes, which
/// decide whether it is `hidden`.
final FutureProviderFamily<DayFocus?, DateTime> dayFocusProvider =
    FutureProvider.autoDispose.family<DayFocus?, DateTime>((ref, date) async {
      ref.watch(agentUpdateStreamProvider(dailyOsPlannerAgentId));
      final lockdown = ref.watch(lockdownControllerProvider);
      final sub = ref.read(updateNotificationsProvider).updateStream.listen((
        affectedIds,
      ) {
        if (affectedIds.contains(taskNotification) ||
            affectedIds.contains(privateToggleNotification)) {
          ref.invalidateSelf();
        }
      });
      ref.onDispose(sub.cancel);

      final stored = await ref
          .read(agentRepositoryProvider)
          .getEntity(eveningPlanEntityId(dayAgentIdForDate(date)));
      if (stored is! EveningPlanEntity || stored.deletedAt != null) return null;
      final item = stored.data.mustDo;
      if (item == null) return null;
      final db = ref.read(journalDbProvider);
      final taskId = item.taskId;
      final entity = taskId == null ? null : await db.journalEntityById(taskId);
      final task = entity is Task ? entity : null;
      final hidden =
          (task?.meta.private == true && !await db.getConfigFlag('private')) ||
          !lockdown.allows(task?.meta.categoryId);
      return (item: item, task: task, hidden: hidden);
    });

/// Makes [task] the one thing of the local day [date], or with null clears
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
    setDayFocus(
      repository: ref.read(agentRepositoryProvider),
      syncService: ref.read(agentSyncServiceProvider),
      notifications: ref.read(updateNotificationsProvider),
      date: date,
      task: task,
    );
