import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/logic/entry_link_creation.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';

/// The tasks that serve a goal (ADR 0194): reads and writes of the goal
/// links from a goal's journal row to its tasks.
///
/// Kept apart from `GoalRepository`, which owns the goal's own rows: a link
/// removal is a synced tombstone and needs [JournalRepository], which that
/// class is built without.
class GoalTaskRepository {
  new({
    required this._journalDb,
    required this._journalRepository,
    required this._persistenceLogic,
  });

  final JournalDb _journalDb;
  final JournalRepository _journalRepository;
  final PersistenceLogic _persistenceLogic;

  /// The ids the goal with journal id [goalId] is linked to, whatever they
  /// are and whether or not [tasksOf] shows them: a private task is linked
  /// while it is hidden, and has to be watched to be seen turning public.
  Future<Set<String>> linkedIds(String goalId) =>
      _journalDb.goalLinkTargets(goalId);

  /// The live tasks serving the goal with journal id [goalId], in no
  /// particular order. Respects the private-entry filter: a display read.
  Future<List<Task>> tasksOf(String goalId) async {
    final entities = await _journalDb.getLiveEntitiesOfTypesByIds(
      await _journalDb.goalLinkTargets(goalId),
      types: const {taskEntityTypeName},
    );
    return entities.whereType<Task>().toList();
  }

  /// The live goals [taskId] serves, sorted by title. Respects the
  /// private-entry filter.
  Future<List<GoalEntry>> goalsOf(String taskId) async {
    final entities = await _journalDb.getLiveEntitiesOfTypesByIds(
      await _journalDb.goalLinkSources(taskId),
      types: const {goalEntityTypeName},
    );
    return entities.whereType<GoalEntry>().toList()..sort(
      (a, b) =>
          a.data.title.toLowerCase().compareTo(b.data.title.toLowerCase()),
    );
  }

  /// Makes [taskId] serve [goalId]. A link removed earlier is revived; one
  /// already there is left alone. Whether it stands.
  Future<bool> link({required String goalId, required String taskId}) async {
    try {
      final written = await _persistenceLogic.createLink(
        fromId: goalId,
        toId: taskId,
        linkType: EntryLinkType.goal,
      );
      // No write also means "already live" — synced in since the caller
      // last looked — which is the link standing, not a failure.
      return written || await _isLinked(goalId: goalId, taskId: taskId);
    } catch (_) {
      // A link write that throws is as refused as one that answers false.
      return false;
    }
  }

  /// Stops [taskId] serving [goalId]; the task itself is untouched. Whether
  /// no live link is left.
  Future<bool> unlink({required String goalId, required String taskId}) async {
    try {
      final goalType = entryLinkTypeDbName(EntryLinkType.goal);
      await _journalRepository.removeTypedLink(
        fromId: goalId,
        toId: taskId,
        linkType: goalType,
      );
      // A goal link an older build stored as a basic one is read as a goal
      // link by its derived id (`JournalDb.goalLinkTargets`), so it is
      // removed by that id too. Other basic links between the two stay.
      final foldedId = entryLinkId(
        fromId: goalId,
        toId: taskId,
        type: goalType,
      );
      final basics = await _journalDb.linksBetween(
        goalId,
        taskId,
        type: entryLinkTypeDbName(EntryLinkType.basic),
      );
      for (final link in basics) {
        if (link.id != foldedId || link.deletedAt != null) continue;
        await _journalRepository.updateLink(
          link.copyWith(deletedAt: DateTime.now(), hidden: true),
        );
      }
      // A removal that was refused — a newer version landed first — leaves
      // the link live, and that is not a success.
      return !await _isLinked(goalId: goalId, taskId: taskId);
    } catch (_) {
      return false;
    }
  }

  Future<bool> _isLinked({
    required String goalId,
    required String taskId,
  }) async => (await _journalDb.goalLinkTargets(goalId)).contains(taskId);

  /// Makes [goalIds] the goals [taskId] serves, writing only the difference
  /// from [currentIds]. Whether every write landed; a failed one leaves the
  /// others in place, and the page re-reads the links either way.
  Future<bool> setGoals({
    required String taskId,
    required Set<String> currentIds,
    required Set<String> goalIds,
  }) async {
    var allLanded = true;
    for (final goalId in goalIds.difference(currentIds)) {
      allLanded &= await link(goalId: goalId, taskId: taskId);
    }
    for (final goalId in currentIds.difference(goalIds)) {
      allLanded &= await unlink(goalId: goalId, taskId: taskId);
    }
    return allLanded;
  }
}

final goalTaskRepositoryProvider = Provider<GoalTaskRepository>(
  (ref) => GoalTaskRepository(
    journalDb: ref.read(journalDbProvider),
    journalRepository: ref.watch(journalRepositoryProvider),
    persistenceLogic: ref.read(persistenceLogicProvider),
  ),
  name: 'goalTaskRepositoryProvider',
);
