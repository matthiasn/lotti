import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_assessment_state.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';

/// The active goals (from the Goals feature) as they stand on the local day
/// `date`, grouped by [groupDayGoals]. Lockdown hides goals outside the
/// locked categories, as on the Goals page.
///
/// A day up to today reads the goal's measured state from its progress view,
/// stretched back far enough to reach the day, and the verdict the user
/// recorded for it. A day still ahead has neither, so every goal is open.
///
/// The goal providers reload on agent writes; a habit completion does not
/// reach the progress views, so it invalidates them here, as the Goals page
/// does.
final FutureProviderFamily<DayGoals, DateTime> dayGoalsProvider = FutureProvider
    .autoDispose
    .family<DayGoals, DateTime>((ref, date) async {
      final sub = ref.read(updateNotificationsProvider).updateStream.listen((
        affectedIds,
      ) {
        if (affectedIds.contains(habitCompletionNotification)) {
          ref.invalidate(goalAgentProgressViewForSpanProvider);
        }
      });
      ref.onDispose(sub.cancel);

      final now = clock.now();
      final daysBack = DateTime.utc(
        now.year,
        now.month,
        now.day,
      ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
      final dayKey = DateTime.utc(date.year, date.month, date.day);
      final lockdown = ref.watch(lockdownControllerProvider);
      final identities = await ref.watch(activeGoalAgentsProvider.future);

      final goals = <DayGoal>[];
      for (final identity in identities) {
        if (lockdown.isActive &&
            !identity.allowedCategoryIds.any(lockdown.allows)) {
          continue;
        }
        final agentId = identity.agentId;
        final spec = (await ref.watch(
          goalAgentHealthProvider(agentId).future,
        )).spec;
        final title = spec?.title ?? identity.displayName;
        if (daysBack < 0 || spec == null) {
          goals.add((
            agentId: agentId,
            title: title,
            measured: null,
            verdict: null,
            progress: null,
          ));
          continue;
        }
        final progress = await ref.watch(
          goalAgentProgressViewForSpanProvider((
            agentId: agentId,
            historyDays: math.max(7, daysBack + 1),
          )).future,
        );
        final history = await ref.watch(
          goalAssessmentHistoryProvider(agentId).future,
        );
        goals.add((
          agentId: agentId,
          title: title,
          measured: switch (progress?.compactWindow) {
            final window? => dayMarkStateOn(window, daysBack),
            null => null,
          },
          verdict: latestRatingsByDay(
            history,
            specVersionId: spec.id,
          )[dayKey],
          progress: daysBack == 0 && progress != null
              ? dayGoalProgress(progress)
              : null,
        ));
      }
      return groupDayGoals(goals);
    });
