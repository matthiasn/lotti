import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';

/// The tasks that are the due next step of a goal that needs the user on
/// `day`. "Go through goals" offers each as that goal's step, so they are not
/// counted again among the due tasks it ends on.
///
/// Empty for any day but today, and until the goals were read whole. The
/// goals are those under Today in the settled reading
/// ([goalHomeSettledEntriesProvider]) that are still active; each one's step
/// is read from the row as it stands now ([goalHomeRowProvider]). So a task
/// is only left out while a goal offers it.
final ProviderFamily<Set<String>, DateTime> dayGoalStepIdsProvider = Provider
    .autoDispose
    .family<Set<String>, DateTime>((ref, day) {
      final now = ref.watch(habitsNowProvider)();
      if (day.year != now.year ||
          day.month != now.month ||
          day.day != now.day) {
        return const {};
      }
      final home = ref.watch(goalHomeSettledEntriesProvider);
      if (!home.resolved) return const {};
      // The settled reading can still hold a goal that was paused since.
      final active = {
        for (final goal
            in ref.watch(activeGoalAgentsProvider).value ??
                const <AgentIdentityEntity>[])
          goal.agentId,
      };
      return {
        for (final entry in home.entries)
          if (entry.row.group == GoalHomeGroup.today &&
              active.contains(entry.agentId))
            if (ref.watch(goalHomeRowProvider(entry.agentId)).row
                case GoalHomeRow(nextStepDue: true, nextStep: final step?))
              step.meta.id,
      };
    }, name: 'dayGoalStepIdsProvider');

/// How many tasks due on `day` are not done, less the ones that are a goal's
/// step ([dayGoalStepIdsProvider]).
///
/// Null while the due tasks are being read, the first time or again. A
/// task marked done on a goal's row leaves that row before the list of due
/// tasks is read again; counted from the list still held it would be
/// counted as waiting.
final ProviderFamily<int?, DateTime> dayOpenDueCountProvider = Provider
    .autoDispose
    .family<int?, DateTime>((ref, day) {
      final read = ref.watch(dayDueTasksProvider(day));
      if (read.isLoading) return null;
      final due = read.value;
      if (due == null) return 0;
      final asGoalRows = ref.watch(dayGoalStepIdsProvider(day));
      return due.notDone
          .where((task) => !asGoalRows.contains(task.meta.id))
          .length;
    }, name: 'dayOpenDueCountProvider');
