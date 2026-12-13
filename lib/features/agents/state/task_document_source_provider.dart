import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/model/task_document_generator.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';

/// Where the task agent reads a task's documents, and where a version it
/// drafts is written. Null until the composition root
/// wires the documents feature's implementation; agents do not depend on it,
/// and without it the agent is never offered the document tools.
final taskDocumentSourceProvider = Provider<TaskDocumentSource?>(
  (ref) => null,
  name: 'taskDocumentSourceProvider',
);

/// What writes a confirmed `propose_document` (ADR 0187). Null until the
/// composition root wires the documents feature's implementation, as
/// [taskDocumentSourceProvider] is.
final taskDocumentGeneratorProvider = Provider<TaskDocumentGenerator?>(
  (ref) => null,
  name: 'taskDocumentGeneratorProvider',
);

/// The images linked to task `taskId`, which a document's writing call can
/// be shown when its model takes images.
final FutureProviderFamily<List<JournalImage>, String>
taskDocumentImagesProvider = FutureProvider.autoDispose
    .family<List<JournalImage>, String>(
      (ref, taskId) =>
          ref.watch(journalRepositoryProvider).getLinkedImagesForTask(taskId),
      name: 'taskDocumentImagesProvider',
    );
