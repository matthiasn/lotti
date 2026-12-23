import 'package:clock/clock.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/model/goal_setup_input.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/service/goal_spec_revision_service.dart';
import 'package:lotti/logic/persistence_logic.dart';

/// What came of an accepted habit proposal.
class GoalHabitApplied {
  const new({
    this.habitId,
    this.daysAdded = 0,
    this.refusal,
    this.retryable = true,
  });

  /// The habit the goal now counts; null when nothing was applied.
  final String? habitId;

  /// How many days were marked done. A day that had an outcome keeps it and
  /// is not in this number.
  final int daysAdded;

  /// Why it could not be applied, for the log; null when it was.
  final String? refusal;

  /// Whether accepting again can still succeed.
  final bool retryable;
}

/// Finds the habits a proposal may already mean, and writes a proposal the
/// user accepted: the one path for the guided setup and for what the goal's
/// agent proposes in a run, a check-in or the chat.
class GoalHabitProposalService {
  const new({
    required this._journalDb,
    required this._persistence,
    required this._completions,
    required this._revisions,
  });

  final JournalDb _journalDb;
  final PersistenceLogic _persistence;
  final GoalHabitCompletionService _completions;
  final GoalSpecRevisionService _revisions;

  /// The habits on this device that [title] may already be, each with how
  /// often it was done lately; the one with [habitId], already picked, comes
  /// first whatever its name. Private habits are among them only while
  /// private entries are shown.
  Future<List<GoalHabitMatch>> matches(
    String title, {
    List<String> searchWords = const [],
    String? habitId,
  }) async {
    final now = clock.now();
    final habits = await _journalDb.getAllHabitDefinitions();
    final found = matchGoalHabits(
      title: title,
      searchWords: searchWords,
      habits: habits,
    );
    return Future.wait([
      for (final habit in habits)
        if (habit.id == habitId && !found.any((m) => m.habit.id == habitId))
          _doneLately(habit.id, now).then(
            (done) => GoalHabitMatch(
              habit: habit,
              sameName: false,
              doneLately: done,
            ),
          ),
      for (final match in found)
        _doneLately(match.habit.id, now).then(
          (done) => GoalHabitMatch(
            habit: match.habit,
            sameName: match.sameName,
            doneLately: done,
          ),
        ),
    ]);
  }

  /// Those of the user's habits whose name stands in what they [said], for
  /// the coach to speak of them. Never a private one or a medicine: this
  /// list is made to be sent to a model.
  Future<List<GoalSetupKnownHabit>> spokenOf(String said) async => [
    for (final match in await matches(said))
      if (!match.habit.private && !match.habit.isMedicine)
        (name: match.habit.name, doneLately: match.doneLately),
  ];

  Future<int> _doneLately(String habitId, DateTime now) async {
    final entries = await _journalDb
        .getHabitCompletionsByHabitIdIncludingPrivate(
          habitId: habitId,
          rangeStart: DateTime(
            now.year,
            now.month,
            now.day - goalHabitRecentDays + 1,
          ),
          rangeEnd: now,
        );
    // The newest entry of a day is its outcome, as the habits page reads it.
    final outcomes = <DateTime, HabitCompletionEntry>{};
    for (final entry in entries.whereType<HabitCompletionEntry>()) {
      outcomes.update(
        GoalWindow.dayUtc(entry.meta.dateFrom),
        (other) =>
            entry.meta.updatedAt.isAfter(other.meta.updatedAt) ? entry : other,
        ifAbsent: () => entry,
      );
    }
    return outcomes.values
        .where(
          (entry) => entry.data.completionType == HabitCompletionType.success,
        )
        .length;
  }

  /// [proposal] with the habit of the same name filled in, so accepting it
  /// as it stands makes no second one. A match by a part of the name is only
  /// offered: the user decides.
  Future<GoalHabitProposal> resolved(GoalHabitProposal proposal) async {
    if (proposal.habitId != null) return proposal;
    final same = (await matches(proposal.title))
        .where((match) => match.sameName)
        .firstOrNull;
    return same == null ? proposal : proposal.linkedTo(same.habit.id);
  }

  /// Makes sure the habit [proposal] means exists and is checked off the way
  /// it says, and answers its id. A new one is made under [newHabitId], so
  /// doing this again after a failure finds the same habit. Null when the
  /// habit the user picked is gone.
  Future<String?> ensureHabit(
    GoalHabitProposal proposal, {
    required String newHabitId,
    String? categoryId,
    bool private = false,
  }) async {
    final now = clock.now();
    final id = proposal.habitId ?? newHabitId;
    final existing = await _journalDb.getHabitByIdForIntegrity(id);
    if (existing != null) {
      // Only what the user chose on the proposal: a rule the habit already
      // has is never taken away by a proposal without one.
      // Nor is a medicine ever turned back into an ordinary habit.
      final changed = existing.copyWith(
        autoCompleteRule: proposal.checkedBy ?? existing.autoCompleteRule,
        isMedicine: existing.isMedicine || proposal.isMedicine,
      );
      if (proposal.habitId != null && changed != existing) {
        await _persistence.upsertEntityDefinition(
          changed.copyWith(updatedAt: now),
        );
      }
      return id;
    }
    if (proposal.habitId != null) return null;
    await _persistence.upsertEntityDefinition(
      HabitDefinition(
        id: id,
        name: proposal.title,
        description: '',
        createdAt: now,
        updatedAt: now,
        vectorClock: null,
        habitSchedule: const HabitSchedule.daily(requiredCompletions: 1),
        active: true,
        private: private,
        categoryId: categoryId,
        isMedicine: proposal.isMedicine,
        autoCompleteRule: proposal.checkedBy,
      ),
    );
    return id;
  }

  /// Marks [days] of [habitId] done, each only while it has no outcome, and
  /// answers how many were. Doing it again adds nothing. Throws a
  /// [StateError] when a day could not be written, so the caller tries
  /// again rather than reporting history that is not there.
  Future<int> backfill({
    required String agentId,
    required String habitId,
    required Iterable<DateTime> days,
  }) async {
    var added = 0;
    for (final day in days) {
      // Outside the habit's own start and end nothing can be recorded, now
      // or later.
      if (!await _completions.canRecord(habitId: habitId, day: day)) continue;
      final result = await _completions.markDoneIfOpen(
        agentId: agentId,
        habitId: habitId,
        day: day,
      );
      if (result == GoalHabitWriteResult.failed) {
        throw StateError('A day of the habit was not saved');
      }
      if (result == GoalHabitWriteResult.saved) added++;
    }
    return added;
  }

  /// Writes [proposal] for a goal that exists: the habit, its count in the
  /// goal, and the days already done. Each part is written only where it is
  /// missing, so the same accept, twice or on two devices, leaves one habit
  /// and one check-off a day.
  Future<GoalHabitApplied> apply({
    required String agentId,
    required GoalHabitProposal proposal,
    required String newHabitId,
    String? categoryId,
    bool private = false,
  }) async {
    final habitId = await ensureHabit(
      proposal,
      newHabitId: newHabitId,
      categoryId: categoryId,
      private: private,
    );
    if (habitId == null) {
      // It may not have synced here yet, or was deleted: either way the user
      // can pick again.
      return const GoalHabitApplied(refusal: 'the habit is not on this device');
    }
    final linked = await _revisions.linkHabit(
      agentId: agentId,
      habitId: habitId,
      perWeek: proposal.perWeek,
      rationale: 'The user accepted a habit for this goal.',
    );
    if (linked case GoalSpecRevisionRefused(:final reason, :final retryable)) {
      return GoalHabitApplied(refusal: reason, retryable: retryable);
    }
    return GoalHabitApplied(
      habitId: habitId,
      daysAdded: await backfill(
        agentId: agentId,
        habitId: habitId,
        days: proposal.days,
      ),
    );
  }
}
