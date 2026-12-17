import 'package:clock/clock.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/goals/logic/goal_promise.dart';
import 'package:lotti/features/goals/repository/goal_repository.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:uuid/uuid.dart';

/// Reads and writes a goal's promise: the habit with a cue that serves it
/// (ADR 0195).
class GoalPromiseService {
  new({
    required this._goals,
    required this._journalDb,
    required this._persistence,
  });

  final GoalRepository _goals;
  final JournalDb _journalDb;
  final PersistenceLogic _persistence;

  static const _uuid = Uuid();

  /// The promise serving [agentId]'s goal, or null without one.
  ///
  /// Read past the private-entry gate: a private goal's promise is private,
  /// and a write that could not see it would make a second one. Whether it
  /// may be shown is the caller's question.
  Future<HabitDefinition?> promiseOf(String agentId) async => goalPromiseOf(
    await _journalDb.getAllHabitDefinitionsAllPrivate(),
    agentId,
  );

  /// How often the promise with [habitId] was kept in the week of now,
  /// private days included, as [promiseOf] includes a private promise.
  Future<GoalPromiseKept> keptOf(String habitId) async {
    final now = clock.now();
    final today = GoalWindow.dayUtc(now);
    final start = const GoalWindow.calendarWeek().periodRange(today).start;
    return goalPromiseKept(
      await _journalDb.getHabitCompletionsByHabitIdIncludingPrivate(
        habitId: habitId,
        rangeStart: DateTime(start.year, start.month, start.day),
        rangeEnd: now,
      ),
      today,
    );
  }

  /// Sets the goal's promise to "when [when], [then]": rewrites the one it
  /// has, else makes one in the goal's category, as private as the goal.
  /// [id] names a new promise, so a retried write makes the same habit.
  /// Null when either part is empty.
  Future<HabitDefinition?> save({
    required String agentId,
    required String when,
    required String then,
    String? id,
  }) async {
    final cue = when.trim();
    final name = then.trim();
    if (cue.isEmpty || name.isEmpty) return null;
    final now = clock.now();
    final existing = await promiseOf(agentId);
    final HabitDefinition promise;
    if (existing != null) {
      promise = existing.copyWith(name: name, cue: cue, updatedAt: now);
    } else {
      final goal = await _goals.getGoalForAgent(agentId);
      promise = HabitDefinition(
        id: id ?? _uuid.v1(),
        createdAt: now,
        updatedAt: now,
        name: name,
        description: '',
        // A promise has no schedule; the type requires one.
        habitSchedule: const HabitSchedule.daily(requiredCompletions: 1),
        vectorClock: null,
        active: true,
        private: goal?.meta.private ?? false,
        categoryId: goal?.meta.categoryId,
        cue: cue,
        goalAgentId: agentId,
      );
    }
    await _persistence.upsertEntityDefinition(promise);
    return promise;
  }

  /// Takes [promise] back, together with any other live promise of the same
  /// goal: one a second device made would otherwise take its place. What
  /// was kept stays in the journal.
  Future<void> remove(HabitDefinition promise) async {
    final now = clock.now();
    final copies = {
      promise.id: promise,
      if (promise.goalAgentId case final agentId?)
        for (final copy in goalPromisesOf(
          await _journalDb.getAllHabitDefinitionsAllPrivate(),
          agentId,
        ))
          copy.id: copy,
    };
    for (final copy in copies.values) {
      await _persistence.upsertEntityDefinition(
        copy.copyWith(deletedAt: now),
      );
    }
  }

  /// The `promise` a wake's FACTS carry, or null without one.
  Future<Map<String, Object?>?> facts(String agentId) async {
    final promise = await promiseOf(agentId);
    if (promise == null) return null;
    return goalPromiseFacts(promise, await keptOf(promise.id));
  }
}
