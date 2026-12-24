import 'package:lotti/classes/concurrent_content_key.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/notification_merge.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/vector_clock.dart';

/// The ref a document stores to show a version.
extension TaskDocumentVersionEntryRef on TaskDocumentVersionEntry {
  /// This version as a [TaskDocumentVersionRef]: its id, number and
  /// creation time, what [compareTaskDocumentVersionRefs] orders by.
  TaskDocumentVersionRef get ref => TaskDocumentVersionRef(
    id: meta.id,
    number: data.number,
    createdAt: meta.createdAt,
  );
}

/// Orders two version refs; positive when [a] is the newer version.
///
/// By [TaskDocumentVersionRef.number] first, then by when the version was
/// written, then by id. The id makes the order total: two devices that both
/// write over v3 at once each produce a v4, and every device must still pick
/// the same one. No version (`null`) is older than any.
int compareTaskDocumentVersionRefs(
  TaskDocumentVersionRef? a,
  TaskDocumentVersionRef? b,
) {
  if (a == null || b == null) {
    return (a == null ? 0 : 1) - (b == null ? 0 : 1);
  }
  final byNumber = a.number.compareTo(b.number);
  if (byNumber != 0) return byNumber;
  final byTime = a.createdAt.compareTo(b.createdAt);
  if (byTime != 0) return byTime;
  return a.id.compareTo(b.id);
}

/// The row every device writes for two concurrent versions of one task
/// document, whichever it held first (ADR 0167).
///
/// - The document shows the newer of the two current versions
///   ([compareTaskDocumentVersionRefs]). The other version keeps its own
///   row, so nothing is lost: it stays in the document's history.
/// - The title, and the rest of the row, come from the later edit by the
///   instant `meta.updatedAt` names, ties broken by [concurrentContentKey]
///   ([laterConcurrentEdit]) — never by the clock, which the merge itself
///   joins.
/// - What was said of a hand-written version
///   ([TaskDocumentData.description]) is kept for the version the merged
///   row shows, from whichever side holds it; of two, the greater by its
///   JSON. One of any other version is dropped: nothing shows it. It is
///   written after the version it describes without moving the row's edit
///   instant, so it neither outranks a rename made meanwhile on another
///   device nor is dropped by one.
/// - Every closing ([TaskDocumentData.closings]) of either side stays, in the
///   order of their times. Of two for one version the earlier one does: it was
///   confirmed then.
/// - A deletion on either side survives, at the earlier time: deleting is
///   the user's explicit act, and the versions remain as rows.
/// - The clock is the join of both.
///
/// Each field is the maximum (or join) of one order, so the result depends
/// neither on the order of the arguments nor on the order in which three or
/// more versions arrive, and a merge needs no message back
/// (`specs/lean/LottiMerge/ConcurrentMerge.lean`). Two deletions come here
/// too, and keep the earlier deletion time.
TaskDocumentEntry mergeConcurrentTaskDocumentVersions(
  TaskDocumentEntry a,
  TaskDocumentEntry b,
) {
  final later = laterConcurrentEdit(a, b, _documentContentKey);
  final current =
      compareTaskDocumentVersionRefs(a.data.current, b.data.current) >= 0
      ? a.data.current
      : b.data.current;
  final description = _laterDescription(
    _describing(a, current),
    _describing(b, current),
  );
  return later.copyWith(
    meta: later.meta.copyWith(
      deletedAt: NotificationMerge.earliestNonNull(
        a.meta.deletedAt,
        b.meta.deletedAt,
      ),
      vectorClock: VectorClock.merge(a.meta.vectorClock, b.meta.vectorClock),
    ),
    data: later.data.copyWith(
      current: current,
      description: description,
      closings: _allClosings(a.data.closings, b.data.closings),
    ),
  );
}

/// The row every device writes for two concurrent copies of one task
/// document version (ADR 0167): the same chat write applied on two
/// devices before either synced, both deriving the version's id from it.
///
/// A version's text never changes, so the copies differ only in when each
/// device wrote it, and in deletion. A deleted copy wins over a live one: the
/// only deletion of a version row is its document's own, which every copy
/// must follow. Otherwise the later write by `meta.updatedAt` wins, ties
/// broken by [concurrentContentKey]. Deleted first, then later, is one total
/// order, so the kept copy is the same whichever copies a joined clock has
/// already dropped as dominated (#5255). The clock is the join of both.
///
/// Any order of arguments or arrivals gives the same row. Two deleted copies
/// come here too; the deletion time is the kept copy's own, not joined.
TaskDocumentVersionEntry mergeConcurrentTaskDocumentVersionRows(
  TaskDocumentVersionEntry a,
  TaskDocumentVersionEntry b,
) {
  final kept = a.isDeleted == b.isDeleted
      ? laterConcurrentEdit(a, b, _versionContentKey)
      : (a.isDeleted ? a : b);
  return kept.copyWith(
    meta: kept.meta.copyWith(
      vectorClock: VectorClock.merge(a.meta.vectorClock, b.meta.vectorClock),
    ),
  );
}

/// What [document] says of version [current], or null when it says nothing
/// of that version.
TaskDocumentDescription? _describing(
  TaskDocumentEntry document,
  TaskDocumentVersionRef? current,
) {
  final description = document.data.description;
  return description != null && description.versionId == current?.id
      ? description
      : null;
}

/// Of two descriptions of one version, the one every device keeps: the
/// greater by its JSON, and either over none.
TaskDocumentDescription? _laterDescription(
  TaskDocumentDescription? a,
  TaskDocumentDescription? b,
) {
  if (a == null || b == null) return a ?? b;
  return sortedJsonEncode(a).compareTo(sortedJsonEncode(b)) >= 0 ? a : b;
}

/// The closings of both sides, one for each version, ordered by their time and
/// then by the version.
List<TaskDocumentClosing>? _allClosings(
  List<TaskDocumentClosing>? a,
  List<TaskDocumentClosing>? b,
) {
  if (a == null || b == null) return a ?? b;
  final byVersion = <String, TaskDocumentClosing>{};
  for (final closing in [...a, ...b]) {
    final other = byVersion[closing.versionId];
    if (other == null || _isBefore(closing, other)) {
      byVersion[closing.versionId] = closing;
    }
  }
  return byVersion.values.toList()..sort((a, b) {
    final byTime = a.closedAt.compareTo(b.closedAt);
    return byTime != 0 ? byTime : a.versionId.compareTo(b.versionId);
  });
}

/// By their time, and then by the title, so that every device keeps the same one.
bool _isBefore(TaskDocumentClosing a, TaskDocumentClosing b) {
  final byTime = a.closedAt.compareTo(b.closedAt);
  return byTime != 0 ? byTime < 0 : a.title.compareTo(b.title) < 0;
}

/// Leaves out what [mergeConcurrentTaskDocumentVersions] joins separately.
String _documentContentKey(TaskDocumentEntry e) => concurrentContentKey(
  e,
  metaFields: const {'vectorClock', 'deletedAt'},
  dataFields: const {'current', 'description', 'closings'},
);

String _versionContentKey(TaskDocumentVersionEntry e) =>
    concurrentContentKey(e, metaFields: const {'vectorClock'});
