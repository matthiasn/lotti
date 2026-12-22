import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_trigger_tokens.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';

enum GoalHabitWriteResult { saved, alreadyRecorded, failed }

/// Records or clears the outcome of a habit watched by a goal agent.
///
/// The service deliberately uses the established habit-completion persistence
/// path, preserving privacy metadata, sync notifications, and reminder
/// scheduling instead of introducing a goal-specific completion record.
class GoalHabitCompletionService {
  const new({
    required this.agentRepository,
    required this.journalDb,
    required this.persistenceLogic,
    required this.orchestrator,
  });

  final AgentRepository agentRepository;
  final JournalDb journalDb;
  final PersistenceLogic persistenceLogic;
  final WakeOrchestrator orchestrator;

  /// Whether [habitDefinition] may receive a completion for the local
  /// calendar [day] as of [now]: the definition is active, the day is not in
  /// the future, and the day lies inside the `activeFrom`/`activeUntil`
  /// window. The single source for goal-surface lifecycle gating — [record]
  /// enforces it, and the unified Goals page uses it to decide which habit
  /// rows are actionable at all, so the two cannot drift.
  static bool isRecordableDay(
    HabitDefinition habitDefinition, {
    required DateTime day,
    required DateTime now,
  }) {
    final selectedDay = DateTime(day.year, day.month, day.day);
    final today = DateTime(now.year, now.month, now.day);
    final activeFrom = habitDefinition.activeFrom;
    final activeUntil = habitDefinition.activeUntil;
    return habitDefinition.active &&
        !selectedDay.isAfter(today) &&
        (activeFrom == null ||
            !selectedDay.isBefore(
              DateTime(activeFrom.year, activeFrom.month, activeFrom.day),
            )) &&
        (activeUntil == null ||
            selectedDay.isBefore(
              DateTime(activeUntil.year, activeUntil.month, activeUntil.day),
            ));
  }

  /// Whether [habitId] can take a completion for [day] at all
  /// ([isRecordableDay]): false also for a habit that no longer exists. What
  /// an accepted proposal asks before it writes, so one that can never
  /// apply is told apart from a write that failed.
  Future<bool> canRecord({
    required String habitId,
    required DateTime day,
  }) async {
    final habitDefinition = await journalDb.getHabitById(habitId);
    return habitDefinition != null &&
        isRecordableDay(habitDefinition, day: day, now: clock.now());
  }

  /// Whether [habitId] is a habit this device holds: one made on another
  /// device may not have synced here yet.
  Future<bool> knowsHabit(String habitId) async =>
      await journalDb.getHabitById(habitId) != null;

  /// A quick action may only fill an open day. Read the winner inside
  /// the insert transaction so a synced decision takes precedence.
  Future<GoalHabitWriteResult> markDoneIfOpen({
    required String agentId,
    required String habitId,
    required DateTime day,
  }) => _recordIfOpen(
    agentId: agentId,
    habitId: habitId,
    day: day,
    outcome: HabitCompletionType.success,
  );

  /// Skips an open day, under the rule of [markDoneIfOpen]: a day that
  /// already has an outcome keeps it, so a skip never replaces a success
  /// that was recorded first.
  Future<GoalHabitWriteResult> skipIfOpen({
    required String agentId,
    required String habitId,
    required DateTime day,
  }) => _recordIfOpen(
    agentId: agentId,
    habitId: habitId,
    day: day,
    outcome: HabitCompletionType.skip,
  );

  Future<GoalHabitWriteResult> _recordIfOpen({
    required String agentId,
    required String habitId,
    required DateTime day,
    required HabitCompletionType outcome,
  }) async {
    var alreadyRecorded = false;
    Future<bool> stillOpen() async {
      // The database range uses instants. Allow for the writer's time zone
      // and then match the recorded calendar day, as the overview does.
      final entries = await journalDb
          .getHabitCompletionsByHabitIdIncludingPrivate(
            habitId: habitId,
            rangeStart: DateTime.utc(day.year, day.month, day.day - 1),
            rangeEnd: DateTime.utc(day.year, day.month, day.day + 2),
          );
      alreadyRecorded = entries.whereType<HabitCompletionEntry>().any(
        (entry) =>
            GoalWindow.dayUtc(entry.meta.dateFrom) == GoalWindow.dayUtc(day) &&
            entry.data.completionType != null &&
            entry.data.completionType != HabitCompletionType.open,
      );
      return !alreadyRecorded;
    }

    final saved = await _record(
      agentId: agentId,
      habitId: habitId,
      day: day,
      outcome: outcome,
      precondition: stillOpen,
    );
    if (alreadyRecorded) return GoalHabitWriteResult.alreadyRecorded;
    return saved ? GoalHabitWriteResult.saved : GoalHabitWriteResult.failed;
  }

  /// Writes [outcome] for the selected local calendar [day].
  ///
  /// Unlike [markDoneIfOpen], explicit corrections can replace an outcome.
  ///
  /// [HabitCompletionType.open] is the goal-details clear command. It appends
  /// a completion whose nullable outcome is empty, preserving the day's older
  /// completion stack while making this latest write resolve to no entry.
  ///
  /// Historical corrections borrow the current wall-clock time while keeping
  /// the selected calendar date. Habit-completion IDs are derived from their
  /// data, so pinning every correction to 23:59:59 made a later switch back to
  /// an earlier outcome collide with the original row and report a failed
  /// save. Write recency still comes from metadata, so the habits read path
  /// correctly resolves the newest correction for that day.
  Future<bool> record({
    required String agentId,
    required String habitId,
    required DateTime day,
    required HabitCompletionType outcome,
  }) => _record(agentId: agentId, habitId: habitId, day: day, outcome: outcome);

  Future<bool> _record({
    required String agentId,
    required String habitId,
    required DateTime day,
    required HabitCompletionType outcome,
    Future<bool> Function()? precondition,
  }) async {
    final identity = await agentRepository.getEntity(agentId);
    if (identity is! AgentIdentityEntity ||
        identity.lifecycle != AgentLifecycle.active) {
      return false;
    }

    final habitDefinition = await journalDb.getHabitById(habitId);
    if (habitDefinition == null) return false;

    final now = clock.now();
    if (!isRecordableDay(habitDefinition, day: day, now: now)) {
      return false;
    }
    final isToday =
        day.year == now.year && day.month == now.month && day.day == now.day;
    final recordedAt = isToday
        ? now
        : DateTime(
            day.year,
            day.month,
            day.day,
            now.hour,
            now.minute,
            now.second,
            now.millisecond,
            now.microsecond,
          );
    final saved = await persistenceLogic.createHabitCompletionEntry(
      data: HabitCompletionData(
        habitId: habitId,
        dateFrom: recordedAt,
        dateTo: recordedAt,
        completionType: outcome == HabitCompletionType.open ? null : outcome,
      ),
      habitDefinition: habitDefinition,
      precondition: precondition,
      comment: '',
    );
    return saved != null;
  }

  /// Requests an immediate fact-grounded standing-report refresh.
  String requestReportRefresh(String agentId) => orchestrator.enqueueManualWake(
    agentId: agentId,
    reason: WakeReason.reanalysis.name,
    triggerTokens: const {goalReportRefreshTriggerToken},
    workspaceKey: goalReportRefreshTriggerToken,
  );
}

final goalHabitCompletionServiceProvider = Provider<GoalHabitCompletionService>(
  (ref) => GoalHabitCompletionService(
    agentRepository: ref.watch(agentRepositoryProvider),
    journalDb: ref.watch(journalDbProvider),
    persistenceLogic: ref.read(persistenceLogicProvider),
    orchestrator: ref.watch(wakeOrchestratorProvider),
  ),
  name: 'goalHabitCompletionServiceProvider',
);
