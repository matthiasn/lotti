import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/logic/goal_next_step.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/state/goal_task_providers.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';

/// The habits a goal surface may record today: inside the locked category
/// when lockdown is on, and past the recording path's own lifecycle gate
/// (`GoalHabitCompletionService.isRecordableDay` — the active flag and the
/// activeFrom/activeUntil window), so no row offers a write the service
/// would refuse.
///
/// Day-derived without a clock of its own: whoever keeps a surface open over
/// midnight invalidates it (the Goals page's midnight timer does).
final Provider<Set<String>> goalRecordableHabitIdsProvider =
    Provider.autoDispose<Set<String>>((ref) {
      final lockdown = ref.watch(lockdownControllerProvider);
      final now = ref.watch(habitsNowProvider)();
      return {
        for (final habit in ref.watch(
          habitsControllerProvider.select((state) => state.habitDefinitions),
        ))
          if (lockdown.allows(habit.categoryId) &&
              GoalHabitCompletionService.isRecordableDay(
                habit,
                day: now,
                now: now,
              ))
            habit.id,
      };
    }, name: 'goalRecordableHabitIdsProvider');

/// A goal's row with what the page around it needs to know about the read.
typedef GoalHomePlace = ({GoalHomeRow row, bool behind, bool resolved});

/// One goal's place today, as the Goals page and the goal's own page show
/// it ([goalHomeRow]): one reading, so the two never disagree.
///
/// `resolved` is false until the goal's health — and, for a goal with a
/// spec, its progress — has been read once; `behind` is the status the row
/// marks "Behind".
final ProviderFamily<GoalHomePlace, String> goalHomeRowProvider = Provider
    .autoDispose
    .family<GoalHomePlace, String>((
      ref,
      agentId,
    ) {
      final healthAsync = ref.watch(goalAgentHealthProvider(agentId));
      final health = healthAsync.value;
      final progressAsync = health?.spec == null
          ? null
          : ref.watch(
              goalAgentProgressViewForSpanProvider(
                goalHomeProgressRequest(agentId),
              ),
            );
      final progress = progressAsync?.value;
      final behind = health?.trackStatus == GoalTrackStatus.offTrack;
      return (
        behind: behind,
        resolved:
            (healthAsync.hasValue || healthAsync.hasError) &&
            (progressAsync == null ||
                progressAsync.hasValue ||
                progressAsync.hasError),
        row: goalHomeRow(
          progress: progress,
          today: GoalWindow.dayUtc(ref.watch(habitsNowProvider)()),
          recordable: ref.watch(goalRecordableHabitIdsProvider),
          behind: behind,
          met:
              health?.trackStatus == GoalTrackStatus.achieved ||
              (progress?.rootSatisfied ?? false),
          nextStep: goalOpenTasks(
            ref.watch(goalTasksProvider(agentId)).value ?? const [],
          ).firstOrNull,
        ),
      );
    }, name: 'goalHomeRowProvider');
