part of 'database.dart';

/// Task document query surface for [JournalDb] (ADR 0167): a document's
/// versions, resolved through the denormalized `subtype` column, which
/// carries the owning document id for `TaskDocumentVersion` rows — the goal
/// snapshot precedent, served by `idx_journal_type_subtype`.
mixin _JournalDbTaskDocumentQueries on _$JournalDb, _JournalDbConfigFlags {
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
  /// found the way the task found it while it was live: through a link that
  /// is neither hidden nor removed, and only when the private-entries
  /// setting shows it — the filter `getLinkedEntities` applies to the live
  /// ones, so a document the agent was never shown is never named.
  Future<List<TaskDocumentEntry>> getDeletedTaskDocuments(
    String taskId,
  ) async {
    final privateStatuses = await _visiblePrivateStatuses();
    final query =
        select(journal).join([
          innerJoin(linkedEntries, linkedEntries.toId.equalsExp(journal.id)),
        ])..where(
          linkedEntries.fromId.equals(taskId) &
              linkedEntries.hidden.equals(false) &
              const CustomExpression<String>(
                r"json_extract(linked_entries.serialized, '$.deletedAt')",
              ).isNull() &
              journal.type.equals('TaskDocument') &
              journal.deleted.equals(true) &
              journal.private.isIn(privateStatuses),
        );
    final rows = await query.get();
    return rows
        .map((row) => fromDbEntity(row.readTable(journal)))
        .whereType<TaskDocumentEntry>()
        .toList()
      ..sort((a, b) => a.meta.createdAt.compareTo(b.meta.createdAt));
  }

  /// The entries whose newest document with a text is closed
  /// ([TaskDocumentClosed.isClosed]), which only an event's report and a month's
  /// chapter ever are. An older one can still be there until its deletion has
  /// synced, and is not the one shown.
  ///
  /// Not private-filtered: an event whose report is hidden does have one.
  Future<Set<String>> getHolderIdsOfClosedDocuments() async {
    final query =
        select(journal).join([
          innerJoin(linkedEntries, linkedEntries.toId.equalsExp(journal.id)),
        ])..where(
          linkedEntries.hidden.equals(false) &
              const CustomExpression<String>(
                r"json_extract(linked_entries.serialized, '$.deletedAt')",
              ).isNull() &
              journal.type.equals('TaskDocument') &
              journal.deleted.equals(false),
        );
    // Oldest first, so the newest one of a holder has the last word. Sorted
    // here, as the column only holds seconds.
    final held =
        [
          for (final row in await query.get())
            if (fromDbEntity(row.readTable(journal))
                case final TaskDocumentEntry document
                when document.data.current != null)
              (holderId: row.readTable(linkedEntries).fromId, it: document),
        ]..sort((a, b) {
          final byCreation = a.it.meta.createdAt.compareTo(b.it.meta.createdAt);
          return byCreation != 0 ? byCreation : a.it.id.compareTo(b.it.id);
        });
    final isClosed = {
      for (final (:holderId, :it) in held) holderId: it.data.isClosed,
    };
    return {
      for (final MapEntry(:key, :value) in isClosed.entries)
        if (value) key,
    };
  }
}
