import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/logic/goal_next_step.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/state/goal_task_providers.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/lockdown/domain/lockdown_state.dart';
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
/// `resolved` is false until the goal's health, its tasks — a due next
/// step is something the goal asks for — and, for a goal with a spec, its
/// progress have each been read once; `behind` is the status the row marks
/// "Behind".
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
      final tasksAsync = ref.watch(goalTasksProvider(agentId));
      final behind = health?.trackStatus == GoalTrackStatus.offTrack;
      return (
        behind: behind,
        resolved:
            (healthAsync.hasValue || healthAsync.hasError) &&
            (tasksAsync.hasValue || tasksAsync.hasError) &&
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
            tasksAsync.value ?? const [],
          ).firstOrNull,
        ),
      );
    }, name: 'goalHomeRowProvider');

/// The active goals as they stand today, in the Goals page's order, and
/// whether every one of them has been read once: a line that counts goals
/// waits for `resolved` rather than counting up as they arrive.
typedef GoalHomeEntries = ({List<GoalHomeEntry> entries, bool resolved});

/// Re-reads the goals' progress when a habit is recorded anywhere. A provider
/// of its own, watching nothing: a listener inside a provider that rebuilds
/// is closed from the moment the provider is marked for its rebuild until
/// the rebuild runs, and a completion landing in that gap would be missed.
final Provider<void> _goalProgressFreshProvider = Provider.autoDispose<void>((
  ref,
) {
  ref.listen(
    habitsControllerProvider.select((state) => state.habitCompletions),
    (_, _) => ref.invalidate(goalAgentProgressViewForSpanProvider),
  );
}, name: '_goalProgressFreshProvider');

/// Today's goals for a surface other than the Goals page — the day's
/// briefing. Each goal's place is [goalHomeRowProvider]'s, so no two
/// surfaces disagree about a goal. Lockdown hides goals outside the locked
/// categories, as on the Goals page.
///
/// A habit ticked off anywhere re-reads the goals' progress, as the Goals
/// page does for itself, so a count moves with the button that recorded it.
final Provider<GoalHomeEntries> goalHomeEntriesProvider =
    Provider.autoDispose<GoalHomeEntries>((ref) {
      ref.watch(_goalProgressFreshProvider);
      final agents = ref.watch(activeGoalAgentsProvider);
      final lockdown = ref.watch(lockdownControllerProvider);
      final entries = <GoalHomeEntry>[];
      var resolved = agents.hasValue;
      for (final identity in agents.value ?? const <AgentIdentityEntity>[]) {
        if (lockdown.isActive &&
            !identity.allowedCategoryIds.any(lockdown.allows)) {
          continue;
        }
        final place = ref.watch(goalHomeRowProvider(identity.agentId));
        resolved = resolved && place.resolved;
        entries.add((
          agentId: identity.agentId,
          title:
              ref
                  .watch(goalAgentHealthProvider(identity.agentId))
                  .value
                  ?.spec
                  ?.title ??
              identity.displayName,
          row: place.row,
          behind: place.behind,
        ));
      }
      return (entries: entries, resolved: resolved);
    }, name: 'goalHomeEntriesProvider');

/// Whether the Goals list can group its rows: every goal's place is known, or
/// the goals could not be read, which the list says instead.
final Provider<bool> goalsListReadyProvider = Provider.autoDispose<bool>(
  (ref) => [
    ref.watch(goalHomeEntriesProvider).resolved,
    ref.watch(activeGoalAgentsProvider).hasError,
  ].contains(true),
  name: 'goalsListReadyProvider',
);

/// [goalHomeEntriesProvider] as last read whole, for a surface that shows
/// the goals beside other content: while a goal is read again — a new one
/// arrived, a sync landed — it keeps the last whole reading, so rows stay
/// mounted and a spoken line does not go silent. `resolved` is false only
/// before the first whole reading.
///
/// A reading belongs to the lockdown scope it was made in: when the locked
/// categories change, the kept one is dropped, so a goal lockdown now hides
/// is never shown or spoken from it.
final NotifierProvider<GoalHomeSettledEntries, GoalHomeEntries>
goalHomeSettledEntriesProvider =
    NotifierProvider.autoDispose<GoalHomeSettledEntries, GoalHomeEntries>(
      GoalHomeSettledEntries.new,
      name: 'goalHomeSettledEntriesProvider',
    );

/// Holds the last whole reading behind [goalHomeSettledEntriesProvider].
class GoalHomeSettledEntries extends Notifier<GoalHomeEntries> {
  LockdownState? _scope;
  GoalHomeEntries? _whole;

  @override
  GoalHomeEntries build() {
    final scope = ref.watch(lockdownControllerProvider);
    final next = ref.watch(goalHomeEntriesProvider);
    if (scope != _scope) {
      _scope = scope;
      _whole = null;
    }
    if (next.resolved) _whole = next;
    return _whole ?? next;
  }
}
