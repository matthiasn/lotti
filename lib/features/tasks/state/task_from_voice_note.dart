import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/journal/create/create_entry.dart';
import 'package:lotti/features/tasks/state/task_list_creation_category.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';

/// Turns a voice note nothing holds into a task that holds it, and returns
/// the task, or null when it could not be made. Fills the bell's
/// `voiceNoteTaskMakerProvider` seam.
///
/// The task takes the note's category, else the one the task list was last
/// narrowed to, and the note's privacy; the recording is linked *under* it,
/// as one recorded inside a task is, so the task's agent reads it and the
/// note leaves the bell. The category's agent is assigned before returning,
/// so the task page opens settled.
///
/// A task whose link could not be written is removed again and null is
/// returned: the note stays in the bell, and trying again makes one task,
/// not a second. Should the removal fail too, that is logged and the task is
/// remembered for as long as the app runs: the next attempt for the same
/// note links that task rather than making another.
Future<Task?> Function(JournalAudio note) taskFromVoiceNote(Ref ref) {
  // Tasks made for a note whose link failed and that could not be removed
  // again, by note id: the next attempt for that note links this task
  // instead of making another.
  final halfMade = <String, Task>{};
  return (note) async {
    final logger = ref.read(domainLoggerProvider);
    final agents = ref.read(taskAgentServiceProvider);
    final persistence = ref.read(persistenceLogicProvider);
    final creator = ref.read(taskCreatorProvider);
    final remembered = halfMade[note.meta.id];
    Task? task;
    if (remembered != null) {
      // "Could not be removed" does not prove it is still there: the delete
      // may have landed before it failed, or the user removed the task
      // since. Only a task still stored is linked.
      final stored = await ref
          .read(journalDbProvider)
          .journalEntityById(remembered.meta.id);
      // Forgotten only once that read has answered: should it throw, the
      // next attempt still knows the task.
      halfMade.remove(note.meta.id);
      task = stored is Task ? stored : null;
    }
    if (task == null) {
      final categoryId =
          note.meta.categoryId ??
          await ref.read(taskListCreationCategoryProvider)();
      task = await creator.createTask(
        categoryId: categoryId,
        // Privacy travels with the note without a link from it: the link
        // that matters runs the other way and is written below.
        inheritContextFrom: note.meta.id,
      );
    }
    if (task == null) return null;
    var linked = false;
    try {
      linked = await persistence.createLink(
        fromId: task.meta.id,
        toId: note.meta.id,
      );
    } catch (error, stackTrace) {
      logger.error(
        LogDomain.tasks,
        error,
        stackTrace: stackTrace,
        subDomain: 'voiceNoteInbox',
        message:
            'Linking voice note ${note.meta.id} under task '
            '${task.meta.id} failed',
      );
    }
    if (!linked) {
      // A task without its note is not what was asked for, and the note
      // is still in the bell: trying again would make a second task. So
      // the half-made one is taken back and the attempt reported failed.
      logger.log(
        LogDomain.tasks,
        'Task ${task.meta.id} could not hold voice note ${note.meta.id}; '
        'removing the task',
        subDomain: 'voiceNoteInbox',
        level: InsightLevel.warn,
      );
      var removed = false;
      try {
        removed = await ref
            .read(journalRepositoryProvider)
            .deleteJournalEntity(task.meta.id);
        if (!removed) {
          logger.log(
            LogDomain.tasks,
            'The half-made task ${task.meta.id} could not be removed',
            subDomain: 'voiceNoteInbox',
            level: InsightLevel.warn,
          );
        }
      } catch (error, stackTrace) {
        logger.error(
          LogDomain.tasks,
          error,
          stackTrace: stackTrace,
          subDomain: 'voiceNoteInbox',
          message: 'Removing the half-made task ${task.meta.id} failed',
        );
      }
      // Still there: kept for the next attempt, which links it.
      if (!removed) halfMade[note.meta.id] = task;
      return null;
    }
    await autoAssignCategoryAgentWith(agents, task, domainLogger: logger);
    return task;
  };
}
