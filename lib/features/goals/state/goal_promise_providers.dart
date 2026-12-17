import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/goals/logic/goal_promise.dart';
import 'package:lotti/features/goals/service/goal_promise_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/habits/repository/habits_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';

/// Reads and writes goal promises (ADR 0195); null without a journal stack.
final Provider<GoalPromiseService?> goalPromiseServiceProvider =
    Provider<GoalPromiseService?>((ref) {
      final repository = ref.watch(goalRepositoryProvider);
      if (repository == null) return null;
      return GoalPromiseService(
        goals: repository,
        journalDb: ref.read(journalDbProvider),
        persistence: ref.read(persistenceLogicProvider),
      );
    }, name: 'goalPromiseServiceProvider');

/// The promise serving a goal, following every change to the habits.
final StreamProviderFamily<HabitDefinition?, String> goalPromiseProvider =
    StreamProvider.autoDispose.family<HabitDefinition?, String>(
      (ref, agentId) => ref
          .watch(habitsRepositoryProvider)
          .watchHabitDefinitions()
          .map((habits) => goalPromiseOf(habits, agentId)),
      name: 'goalPromiseProvider',
    );

/// How often the promise with this habit id was kept this week, read again
/// whenever a habit is checked off.
final FutureProviderFamily<GoalPromiseKept, HabitDefinition>
goalPromiseKeptProvider = FutureProvider.autoDispose
    .family<GoalPromiseKept, HabitDefinition>((ref, promise) async {
      final sub = ref.read(updateNotificationsProvider).updateStream.listen((
        affectedIds,
      ) {
        if (affectedIds.contains(habitCompletionNotification)) {
          ref.invalidateSelf();
        }
      });
      ref.onDispose(sub.cancel);
      final service = ref.watch(goalPromiseServiceProvider);
      if (service == null) return (thisWeek: 0, today: false);
      return service.keptOf(promise);
    }, name: 'goalPromiseKeptProvider');
