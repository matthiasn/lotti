import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart';
import 'package:lotti/features/goals/logic/goal_checkin_panel.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';

/// What came of confirming a check-in: whether it is confirmed, and what the
/// goal's habit answered; null for a goal that counts none.
typedef GoalCheckInConfirmation = ({bool saved, GoalHabitWriteResult? habit});

/// Makes a recording count for a day, takes that back, and moves it to
/// another day (ADR 0251). The entry's own flag is written first and is what
/// decides: a habit that could not be marked leaves a confirmed check-in on a
/// day that still offers Mark done. Undoing and moving are all or nothing: when
/// the habit's day cannot be written, the recording is put back too, so what
/// the user sees is what counts and the same tap tries again.
class GoalCheckInConfirmationService {
  const new({
    required this._journal,
    required this._habits,
    required this._orchestrator,
  });

  final JournalRepository _journal;
  final GoalHabitCompletionService _habits;
  final WakeOrchestrator _orchestrator;

  /// Counts [checkIn], a recording linked to the goal entry [goalId], for the
  /// day it is about.
  Future<GoalCheckInConfirmation> confirm({
    required String agentId,
    required String goalId,
    required GoalJournal journal,
    required GoalAudioCheckIn checkIn,
  }) async {
    var hasWords = false;
    final saved = await _journal.updateAudioData(checkIn.id, (stored) {
      final latest = GoalAudioCheckIn(stored);
      // Moved elsewhere since it was read: the user confirmed another day.
      if (goalDayKey(latest.day) != goalDayKey(checkIn.day)) return null;
      hasWords = latest.transcript != null;
      return stored.data.copyWith(unconfirmed: null);
    }, subDomain: 'confirmGoalCheckIn');
    if (!saved) return (saved: false, habit: null);
    // Without words yet the coach is woken once they are written.
    if (hasWords) {
      _orchestrator.requestContentWake(
        agentId: agentId,
        reason: WakeReason.transcriptionComplete.name,
        triggerTokens: {goalId, checkIn.id},
      );
    }
    return (saved: true, habit: await _mark(agentId, journal, checkIn.day));
  }

  /// Puts [checkIn] back to waiting. [marked] says confirming it had marked
  /// the habit done, which then goes with it unless [dayKeeps] says something
  /// else is said about the day.
  Future<bool> undo({
    required String agentId,
    required GoalJournal journal,
    required GoalAudioCheckIn checkIn,
    required bool marked,
    required bool Function(DateTime day) dayKeeps,
  }) async {
    final saved = await _journal.updateAudioData(
      checkIn.id,
      (stored) => stored.data.copyWith(unconfirmed: true),
      subDomain: 'undoGoalCheckIn',
    );
    if (!saved) return false;
    if (marked &&
        !dayKeeps(checkIn.day) &&
        !await _clear(agentId, journal, checkIn.day)) {
      await _journal.updateAudioData(
        checkIn.id,
        (stored) => stored.data.copyWith(unconfirmed: null),
        subDomain: 'undoGoalCheckIn',
      );
      return false;
    }
    // A waiting recording is no news to the goal, but its minutes are gone.
    _wake(agentId, checkIn);
    return true;
  }

  void _wake(String agentId, GoalAudioCheckIn checkIn) =>
      _orchestrator.requestContentWake(
        agentId: agentId,
        reason: WakeReason.subscription.name,
        triggerTokens: {checkIn.id},
      );

  /// Files [checkIn] under [day]. A confirmed one takes its count along: the
  /// new day counts, and the old one no longer does unless [dayKeeps]
  /// says something else is said about it.
  Future<bool> move({
    required String agentId,
    required GoalJournal journal,
    required GoalAudioCheckIn checkIn,
    required DateTime day,
    required bool Function(DateTime day) dayKeeps,
  }) async {
    var filedThere = false;
    var waits = false;
    // As stored, not as shown: a day may have synced in since.
    var from = checkIn.day;
    final saved = await _journal.setAudioReferencedDay(
      checkIn.id,
      day,
      onlyIf: (stored) {
        waits = isUnconfirmedCheckIn(stored);
        from = GoalAudioCheckIn(stored).day;
        final filed = stored.data.referencedDay;
        filedThere = filed != null && goalDayKey(filed) == goalDayKey(day);
        return !filedThere;
      },
    );
    if (filedThere) return true;
    if (!saved || waits || goalDayKey(from) == goalDayKey(day)) return saved;
    final mark = await _mark(agentId, journal, day);
    if (mark == GoalHabitWriteResult.failed ||
        !(dayKeeps(from) || await _clear(agentId, journal, from))) {
      if (mark == GoalHabitWriteResult.saved) {
        await _clear(agentId, journal, day);
      }
      await _journal.setAudioReferencedDay(checkIn.id, from);
      return false;
    }
    // Asked for, as another recording's write in the same moment may say that
    // nothing here counts.
    _wake(agentId, checkIn);
    return true;
  }

  Future<GoalHabitWriteResult?> _mark(
    String agentId,
    GoalJournal journal,
    DateTime day,
  ) async {
    final habitId = journal.habitId;
    if (habitId == null) return null;
    try {
      return await _habits.markDoneIfOpen(
        agentId: agentId,
        habitId: habitId,
        day: GoalWindow.dayUtc(day),
      );
    } on Object {
      return GoalHabitWriteResult.failed;
    }
  }

  /// Whether the habit's [day] is open again.
  Future<bool> _clear(String agentId, GoalJournal journal, DateTime day) async {
    final habitId = journal.habitId;
    if (habitId == null) return true;
    try {
      return await _habits.record(
        agentId: agentId,
        habitId: habitId,
        day: GoalWindow.dayUtc(day),
        outcome: HabitCompletionType.open,
      );
    } on Object {
      return false;
    }
  }
}

final goalCheckInConfirmationServiceProvider =
    Provider<GoalCheckInConfirmationService>(
      (ref) => GoalCheckInConfirmationService(
        journal: ref.watch(journalRepositoryProvider),
        habits: ref.watch(goalHabitCompletionServiceProvider),
        orchestrator: ref.watch(wakeOrchestratorProvider),
      ),
      name: 'goalCheckInConfirmationServiceProvider',
    );
