import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/repository/goal_task_repository.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';

/// The tasks serving a goal agent's goal (ADR 0194), in no particular order.
///
/// Re-read when a link on the goal is written or removed (both notify the
/// goal's id), when one of the linked tasks changes — a finished task moves
/// the next step, and a private one made public has to appear — and when
/// private entries are shown or hidden.
final FutureProviderFamily<List<Task>, String> goalTasksProvider =
    FutureProvider.autoDispose.family<List<Task>, String>((ref, agentId) async {
      final goalId = ref.watch(goalEntryIdProvider(agentId));
      if (goalId == null) return const [];
      var linkedIds = <String>{};
      final subscription = ref
          .read(updateNotificationsProvider)
          .updateStream
          .listen((affectedIds) {
            if (affectedIds.contains(goalId) ||
                affectedIds.contains(privateToggleNotification) ||
                affectedIds.any(linkedIds.contains)) {
              ref.invalidateSelf();
            }
          });
      ref.onDispose(subscription.cancel);
      final repository = ref.watch(goalTaskRepositoryProvider);
      // Every linked id, not only the tasks shown: one the private filter
      // hides now is still the one to watch.
      linkedIds = await repository.linkedIds(goalId);
      return repository.tasksOf(goalId);
    }, name: 'goalTasksProvider');

/// The goals a task serves, by title.
///
/// Re-read when a link to the task is written or removed (both notify the
/// task's id), when any goal is written — a rename, or a goal whose link
/// synced before its row — and when private entries are shown or hidden.
final FutureProviderFamily<List<GoalEntry>, String> goalsOfTaskProvider =
    FutureProvider.autoDispose.family<List<GoalEntry>, String>((
      ref,
      taskId,
    ) async {
      final subscription = ref
          .read(updateNotificationsProvider)
          .updateStream
          .listen((affectedIds) {
            if (affectedIds.contains(taskId) ||
                affectedIds.contains(goalNotification) ||
                affectedIds.contains(privateToggleNotification)) {
              ref.invalidateSelf();
            }
          });
      ref.onDispose(subscription.cancel);
      return ref.watch(goalTaskRepositoryProvider).goalsOf(taskId);
    }, name: 'goalsOfTaskProvider');
