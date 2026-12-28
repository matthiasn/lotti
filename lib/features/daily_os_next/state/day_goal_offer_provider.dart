import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_parser.dart';
import 'package:lotti/features/daily_os_next/logic/day_goal_offer.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_missed_work_provider.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';

/// The goal the planner chat offers a place on the local day `date`
/// ([goalOfferFor]), as the Goals page reads the goals; null on any day but
/// today, and while something else waits for the user: work that was missed,
/// or a draft or change to save.
final ProviderFamily<DayGoalOffer?, DateTime> dayGoalOfferProvider = Provider
    .autoDispose
    .family<DayGoalOffer?, DateTime>((ref, date) {
      final now = clock.now();
      final day = localDay(date);
      final today = localDay(now);
      if (day.isBefore(today)) return null;
      // As often as the earliest start that can still be planned moves on.
      final step = advertisedStartGranularity.inMinutes;
      final next = day.isAfter(today)
          ? day
          : DateTime(
              now.year,
              now.month,
              now.day,
              now.hour,
              now.minute - now.minute % step + step,
            );
      final timer = Timer(next.difference(now), ref.invalidateSelf);
      ref.onDispose(timer.cancel);
      if (day.isAfter(today)) return null;

      // Watched before anything returns: the planner reads the same goals
      // when it answers a chat that is open.
      final goals = ref.watch(goalHomeSettledEntriesProvider);
      final plan = ref.watch(currentDraftPlanProvider(date)).value;
      final waiting = ref.watch(pendingPlanDiffsProvider(date)).value;
      final missed = ref.watch(dayMissedWorkProvider(date));
      if (!goals.resolved ||
          plan == null ||
          waiting == null ||
          waiting.isNotEmpty ||
          missed.isNotEmpty) {
        return null;
      }
      return goalOfferFor(
        goalsBehind(goals.entries, today),
        plan,
        from: advertisedPlanningStart(planDate: day, now: now),
      );
    });
