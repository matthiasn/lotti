import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/goals/logic/goal_promise.dart';
import 'package:lotti/features/goals/service/goal_promise_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/notification_stream.dart';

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

/// The promise serving a goal, following every change to the habits. It is
/// read past the private-entry gate, so its card can tell a promise it may
/// not show from none at all.
final StreamProviderFamily<HabitDefinition?, String> goalPromiseProvider =
    StreamProvider.autoDispose.family<HabitDefinition?, String>((ref, agentId) {
      final service = ref.watch(goalPromiseServiceProvider);
      if (service == null) return Stream.value(null);
      return notificationDrivenItemStream(
        notifications: ref.watch(updateNotificationsProvider),
        notificationKeys: {habitsNotification},
        fetcher: () => service.promiseOf(agentId),
      );
    }, name: 'goalPromiseProvider');

/// How often the promise with this habit id was kept this week, read again
/// whenever a habit is checked off and when the day turns. Keyed by the id,
/// not the definition: rewording a promise must not drop its count.
final FutureProviderFamily<GoalPromiseKept, String> goalPromiseKeptProvider =
    FutureProvider.autoDispose.family<GoalPromiseKept, String>((
      ref,
      habitId,
    ) async {
      final sub = ref.read(updateNotificationsProvider).updateStream.listen((
        affectedIds,
      ) {
        if (affectedIds.contains(habitCompletionNotification)) {
          ref.invalidateSelf();
        }
      });
      ref.onDispose(sub.cancel);
      // "Today" and the week both move at midnight.
      final now = clock.now();
      final midnight = Timer(
        DateTime(now.year, now.month, now.day + 1).difference(now),
        ref.invalidateSelf,
      );
      ref.onDispose(midnight.cancel);
      final service = ref.watch(goalPromiseServiceProvider);
      if (service == null) return (thisWeek: 0, today: false);
      return service.keptOf(habitId);
    }, name: 'goalPromiseKeptProvider');
