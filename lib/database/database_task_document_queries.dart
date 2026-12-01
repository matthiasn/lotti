part of 'database.dart';

/// Task document query surface for [JournalDb] (ADR 0167): a document's
/// versions, resolved through the denormalized `subtype` column, which
/// carries the owning document id for `TaskDocumentVersion` rows — the goal
/// snapshot precedent, served by `idx_journal_type_subtype`.
mixin _JournalDbTaskDocumentQueries on _$JournalDb {
  /// Every live version of document [documentId], newest first by
  /// [compareTaskDocumentVersionRefs] — the order the merge picks the
  /// current version by, so the first row is the one a merged document
  /// shows when its versions all synced.
  ///
  /// Not private-filtered: a version is only ever read through its
  /// document, which the private filter has already let through.
  Future<List<TaskDocumentVersionEntry>> getTaskDocumentVersions(
    String documentId,
  ) async {
    final rows =
        await (select(journal)..where(
              (t) =>
                  t.type.equals('TaskDocumentVersion') &
                  t.subtype.equals(documentId) &
                  t.deleted.equals(false),
            ))
            .get();
    return rows.map(fromDbEntity).whereType<TaskDocumentVersionEntry>().toList()
      ..sort((a, b) => compareTaskDocumentVersionRefs(b.ref, a.ref));
  }

  /// The deleted documents task [taskId] linked to, oldest first — what the
  /// task agent is told the user removed, so a request one of them answered
  /// is not written again. A deleted document keeps its link, so it is
  /// found the way the task found it while it was live.
  ///
  /// Not private-filtered: only the agent reads it, as it reads the task.
  Future<List<TaskDocumentEntry>> getDeletedTaskDocuments(
    String taskId,
  ) async {
    final query =
        select(journal).join([
          innerJoin(linkedEntries, linkedEntries.toId.equalsExp(journal.id)),
        ])..where(
          linkedEntries.fromId.equals(taskId) &
              journal.type.equals('TaskDocument') &
              journal.deleted.equals(true),
        );
    final rows = await query.get();
    return rows
        .map((row) => fromDbEntity(row.readTable(journal)))
        .whereType<TaskDocumentEntry>()
        .toList()
      ..sort((a, b) => a.meta.createdAt.compareTo(b.meta.createdAt));
  }
}
