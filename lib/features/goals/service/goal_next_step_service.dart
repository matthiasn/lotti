import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/goals/repository/goal_repository.dart';
import 'package:lotti/features/goals/repository/goal_task_repository.dart';
import 'package:lotti/features/goals/workflow/goal_next_step_proposal.dart';
import 'package:lotti/features/journal/create/create_entry.dart';
import 'package:lotti/logic/services/metadata_service.dart';

/// Makes the tasks that serve a goal (ADR 0194): the one the user adds on
/// the goal page, and the one the goal agent proposed and the user accepted.
class GoalNextStepService {
  new({
    required this._goals,
    required this._goalTasks,
    required this._taskCreator,
    required this._journalDb,
  });

  final GoalRepository _goals;
  final GoalTaskRepository _goalTasks;
  final TaskCreator _taskCreator;
  final JournalDb _journalDb;

  /// The role of the task in its [ChangeEffect]'s derived ids.
  static const _taskRole = 'task';

  /// Creates a task serving [agentId]'s goal, filed in the goal's category
  /// and as private as the goal. Null when the goal has no journal row or
  /// the task could not be written; a task whose link did not land is still
  /// returned — it exists, and the task's Goals row can link it again.
  Future<Task?> add({
    required String agentId,
    String title = '',
    DateTime? due,
    String? uuidV5Input,
  }) async {
    final goal = await _goals.getGoalForAgent(agentId);
    if (goal == null) return null;
    if (uuidV5Input != null) {
      // An earlier try for the same intent made the task and may have
      // failed on its link; a second insert under that id would be refused.
      final existing = await _journalDb.journalEntityById(
        MetadataService.deterministicId(uuidV5Input),
      );
      if (existing is Task && !existing.isDeleted) {
        await _goalTasks.link(goalId: goal.meta.id, taskId: existing.meta.id);
        return existing;
      }
    }
    final task = await _taskCreator.createTask(
      categoryId: goal.meta.categoryId,
      inheritContextFrom: goal.meta.id,
      title: title,
      due: due,
      uuidV5Input: uuidV5Input,
    );
    if (task == null) return null;
    await _goalTasks.link(goalId: goal.meta.id, taskId: task.meta.id);
    return task;
  }

  /// Applies an accepted [proposal]: the id of the task it became, or null
  /// when it could not be made, or was made under a change item without its
  /// link, and accepting may be tried again.
  ///
  /// With an [effect] — a confirmed change item — the task's id is derived
  /// from the item, so the same proposal accepted on two devices makes one
  /// task. When that task is already there its link is written again where
  /// missing; one the user deleted since stays deleted.
  Future<String?> accept({
    required String agentId,
    required GoalNextStepProposal proposal,
    ChangeEffect? effect,
  }) async {
    if (effect != null && await effect.created(_journalDb, _taskRole)) {
      final taskId = effect.entityId(_taskRole);
      final existing = await _journalDb.journalEntityById(taskId);
      if (existing is Task && !existing.isDeleted) {
        final linked = await _goalTasks.link(
          goalId: _goals.goalIdForAgent(agentId),
          taskId: taskId,
        );
        // Without its link the task is outside the goal's next step, and a
        // success here would leave nothing to accept again.
        if (!linked) return null;
      }
      return taskId;
    }
    final task = await add(
      agentId: agentId,
      title: proposal.title,
      due: proposal.due,
      uuidV5Input: effect?.entityInput(_taskRole),
    );
    if (task == null) return null;
    // `add` hands the task back whether or not its link landed. With a
    // change item the task can be found again, so an accept without the
    // link is not done; writing a link that stands changes nothing.
    if (effect != null &&
        !await _goalTasks.link(
          goalId: _goals.goalIdForAgent(agentId),
          taskId: task.meta.id,
        )) {
      return null;
    }
    return task.meta.id;
  }
}
