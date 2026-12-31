import 'package:clock/clock.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/documents/logic/document_passages.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/logic/write_on_stored.dart';

/// The live documents among [linked], oldest first (ties by id), so a new
/// document joins the end of its task's section and none moves.
List<TaskDocumentEntry> liveTaskDocuments(Iterable<JournalEntity> linked) =>
    linked
        .whereType<TaskDocumentEntry>()
        .where((document) => !document.isDeleted)
        .toList()
      ..sort((a, b) {
        final byCreation = a.meta.createdAt.compareTo(b.meta.createdAt);
        return byCreation != 0 ? byCreation : a.id.compareTo(b.id);
      });

/// What [TaskDocumentRepository.writeVersion] came to.
enum TaskDocumentWriteStatus {
  /// The version is stored and the document shows it.
  written,

  /// The document no longer shows the version the write was based on: it
  /// moved on meanwhile, here or on another device. Nothing was changed.
  stale,

  /// There is no such live document.
  missing,

  /// Storing failed. Nothing was changed.
  failed,
}

/// The outcome of [TaskDocumentRepository.writeVersion], with the new
/// `version` when `status` is [TaskDocumentWriteStatus.written].
typedef TaskDocumentWriteResult = ({
  TaskDocumentWriteStatus status,
  TaskDocumentVersionEntry? version,
});

/// The documents of tasks (ADR 0167), the reports about an event (ADR 0217) and
/// the chapters of the months (ADR 0223): creating them, writing their versions,
/// closing, restoring and deleting.
///
/// A document is a [TaskDocumentEntry] linked from its task; its text lives
/// in append-only [TaskDocumentVersionEntry] rows, and the document only
/// names which one it shows. A write here is the user's own or the agent's,
/// each recorded as such; the agent's lands without a confirmation, over the
/// version it read, and the user goes back through the history.
class TaskDocumentRepository {
  new({
    required JournalDb journalDb,
    required PersistenceLogic persistenceLogic,
    required JournalRepository journalRepository,
    this.onHandWritten,
  }) : _db = journalDb,
       _persistence = persistenceLogic,
       _journal = journalRepository;

  final JournalDb _db;
  final PersistenceLogic _persistence;
  final JournalRepository _journal;

  /// Told of every version the user wrote by hand that the document now
  /// shows and that says nothing yet of what its text is — an edit, a first
  /// text, or a restore of a version that had no one-liner. Whoever listens
  /// has the text described ([describe]); nothing here waits for it.
  final void Function(TaskDocumentVersionEntry version)? onHandWritten;

  /// The task that holds document [documentId], or null when no live task
  /// links to it.
  Future<String?> taskIdOf(String documentId) async {
    final holders = await _journal.getLinkedToEntities(linkedTo: documentId);
    return holders
        .whereType<Task>()
        .where((task) => !task.isDeleted)
        .firstOrNull
        ?.id;
  }

  /// The live documents linked from task [taskId], oldest first, so a new
  /// document joins the end of the task's section and none moves.
  Future<List<TaskDocumentEntry>> forTask(String taskId) async =>
      liveTaskDocuments(await _db.getLinkedEntities(taskId));

  /// The documents task [taskId] held and the user deleted, oldest first.
  Future<List<TaskDocumentEntry>> deletedForTask(String taskId) =>
      _db.getDeletedTaskDocuments(taskId);

  /// Document [documentId] as stored now, or null once it is deleted.
  Future<TaskDocumentEntry?> document(String documentId) async {
    final entry = await _db.journalEntityById(documentId);
    return entry is TaskDocumentEntry ? entry : null;
  }

  /// Every live version of document [documentId], newest first.
  Future<List<TaskDocumentVersionEntry>> versions(String documentId) =>
      _db.getTaskDocumentVersions(documentId);

  /// The version [document] shows, or null before its first one.
  Future<TaskDocumentVersionEntry?> currentVersion(
    TaskDocumentEntry document,
  ) async {
    final currentId = document.data.current?.id;
    return currentId == null ? null : version(currentId);
  }

  /// Version [versionId], or null when there is no such version — the
  /// version another was written over, which need not be the one the
  /// document shows now.
  Future<TaskDocumentVersionEntry?> version(String versionId) async {
    final entry = await _db.journalEntityById(versionId);
    return entry is TaskDocumentVersionEntry ? entry : null;
  }

  /// Creates a document titled [title] on [taskId], a task, an event or a month
  /// ([tunnelMonthNotesId]), with no version yet, and returns it; null when none
  /// of them exists by that id or storing failed.
  ///
  /// The document takes its holder's category and private flag, so it syncs,
  /// filters and hides with it. A month has neither.
  ///
  /// [uuidV5Input] derives the document's id, for a creation that must
  /// happen once however often it is applied — a write from task chat
  /// (ADR 0075). The document that id names is returned when it is there
  /// already, and nothing is created; null when it was deleted since.
  Future<TaskDocumentEntry?> create({
    required String taskId,
    required String title,
    String? uuidV5Input,
  }) async {
    if (uuidV5Input != null) {
      final existing = await _byDerivedId(uuidV5Input);
      if (existing != null) {
        return existing is TaskDocumentEntry && !existing.isDeleted
            ? existing
            : null;
      }
    }
    final holder = await _db.journalEntityById(taskId);
    if (holder is! Task &&
        holder is! JournalEvent &&
        !isTunnelMonthNotesId(taskId)) {
      return null;
    }
    final meta = await _persistence.createMetadata(
      categoryId: holder?.meta.categoryId,
      private: holder?.meta.private,
      uuidV5Input: uuidV5Input,
    );
    final document = TaskDocumentEntry(
      meta: meta,
      data: TaskDocumentData(title: title),
    );
    final created = await _persistence.createDbEntity(
      document,
      linkedId: taskId,
      shouldAddGeolocation: false,
      // A deletion that came in since the look above must not be undone.
      precondition: uuidV5Input == null
          ? null
          : () async => await _byDerivedId(uuidV5Input) == null,
    );
    return (created ?? false) ? document : null;
  }

  /// The one report of event [eventId] (ADR 0217), created without a text when
  /// there is none; null when that failed.
  Future<TaskDocumentEntry?> createReport({
    required String eventId,
    required String title,
  }) => _createOnly(_report, eventId, title);

  /// The one chapter of the month [monthId] (ADR 0223), created without a text
  /// when there is none; null when that failed.
  Future<TaskDocumentEntry?> createChapter({
    required String monthId,
    required String title,
  }) => _createOnly(_chapter, monthId, title);

  /// The report about event [eventId], or null when there is none. Also one
  /// that is hidden as private, so not for showing it.
  Future<TaskDocumentEntry?> reportOf(String eventId) async =>
      (await _onlyOf(_report, eventId)).$1;

  /// The chapter of the month [monthId], or null when there is none.
  Future<TaskDocumentEntry?> chapterOf(String monthId) async =>
      (await _onlyOf(_chapter, monthId)).$1;

  static const _report = 'event-report';
  static const _chapter = 'month-chapter';

  /// The one document of its [kind] on [holderId].
  ///
  /// Its id comes from the holder's, so two devices that write it before they
  /// synced write the same one. One that was deleted is not brought back: the
  /// next one has an id of its own, the same on every device again.
  Future<TaskDocumentEntry?> _createOnly(
    String kind,
    String holderId,
    String title,
  ) async {
    final (existing, input) = await _onlyOf(kind, holderId);
    if (existing?.data.current != null) return existing;
    final document =
        existing ??
        await create(taskId: holderId, title: title, uuidV5Input: input);
    if (document == null) return null;
    // Without a link no page finds it, and storing that can fail on its own. It
    // gets no text then, so the next try starts here again.
    if (!await _isLinked(holderId, document.id)) {
      try {
        await _persistence.createLink(fromId: holderId, toId: document.id);
      } on Object {
        return null;
      }
      if (!await _isLinked(holderId, document.id)) return null;
    }
    return document;
  }

  Future<bool> _isLinked(String holderId, String documentId) async =>
      (await _db.linksBetween(
        holderId,
        documentId,
      )).any((link) => link.deletedAt == null && !(link.hidden ?? false));

  /// The document of its [kind] on [holderId] that was not deleted, and what its
  /// id is derived from, or would be.
  Future<(TaskDocumentEntry?, String)> _onlyOf(
    String kind,
    String holderId,
  ) async {
    for (var number = 1; ; number++) {
      final input = '$kind|$holderId|$number';
      final existing = await _byDerivedId(input);
      if (existing == null || !existing.isDeleted) {
        return (existing is TaskDocumentEntry ? existing : null, input);
      }
    }
  }

  /// Writes [markdown] as the next version of document [documentId] and
  /// makes the document show it — but only while the document still shows
  /// [baseVersionId], the version the text was written over (null for a
  /// first version).
  ///
  /// This is the compare-and-set ADR 0167 relies on: a hand edit opened on
  /// v3, or an agent version drafted against v3, never replaces a v4 that
  /// landed meanwhile. A base that no longer matches comes back
  /// [TaskDocumentWriteStatus.stale], with nothing changed. When the
  /// document moves on between storing the version row and pointing the
  /// document at it, the row stays, unshown, in the document's history: a
  /// peer may have written the same derived row and shown it, and a deletion
  /// wins over every copy (#5255).
  ///
  /// [author], the provenance fields and [summary] are stored on the version
  /// as given. [skillId] too; without one the version keeps its base's, so a
  /// document a skill wrote stays that skill's through every later edit, by
  /// hand or by the agent. The summary is not carried: it described the
  /// text before — nor are [oneLiner], [skillRevision], [sources] and
  /// [modelId], which belong to the version they were given for. A version the user wrote that
  /// comes without a one-liner is handed to [onHandWritten] once the
  /// document shows it.
  ///
  /// [title] is the document's title from this version on; a new title alone is
  /// [rename]'s. [passages] and [sourceIds] say what a report rests on;
  /// without them the version keeps those of its base, less the sentences that
  /// [markdown] no longer holds. The agent never writes over a closed
  /// report on its own: [overClosing] is the closing the user asked it to go
  /// past, and one that is not the report's `closing` comes back
  /// [TaskDocumentWriteStatus.stale].
  ///
  /// [uuidV5Input] derives the version's id, so a write from task chat applied
  /// twice — on two devices, or again after a crash — writes one version
  /// (ADR 0075). When the version that id names is there already and the
  /// document shows it, or a later version was written over it, the effect
  /// happened: it comes back [TaskDocumentWriteStatus.written] with nothing
  /// written. When it is there unshown, an earlier attempt stopped short, and
  /// this one points the document at it under the same compare-and-set, over
  /// the base that row was drafted on, not the one this attempt passes. When
  /// it is there deleted, its document was deleted: it comes back
  /// [TaskDocumentWriteStatus.stale].
  Future<TaskDocumentWriteResult> writeVersion({
    required String documentId,
    required String markdown,
    required TaskDocumentAuthor author,
    required String? baseVersionId,
    String? changeSummary,
    String? changeEffectKey,
    String? restoredFromVersionId,
    String? summary,
    String? skillId,
    String? oneLiner,
    String? skillRevision,
    List<String>? sources,
    String? modelId,
    String? title,
    List<DocumentPassage>? passages,
    List<String>? sourceIds,
    TaskDocumentClosing? overClosing,
    String? uuidV5Input,
  }) async {
    TaskDocumentVersionEntry? existing;
    if (uuidV5Input != null) {
      final found = await _byDerivedId(uuidV5Input);
      if (found is TaskDocumentVersionEntry) {
        if (found.isDeleted) return _result(TaskDocumentWriteStatus.stale);
        existing = found;
      }
    }
    final stored = await document(documentId);
    if (stored == null) return _result(TaskDocumentWriteStatus.missing);
    if (existing != null && await _shownOrBuiltOn(stored, existing)) {
      return (status: TaskDocumentWriteStatus.written, version: existing);
    }
    // A stored row was drafted over its own base, whatever base a retry
    // passes: a new document's retry passes what the document shows now.
    final base = existing == null ? baseVersionId : existing.data.baseVersionId;
    bool isClosed(TaskDocumentEntry document) =>
        author == TaskDocumentAuthor.agent &&
        document.data.closing != overClosing;
    if (stored.data.current?.id != base || isClosed(stored)) {
      return _result(TaskDocumentWriteStatus.stale);
    }

    final baseVersion = existing != null || base == null
        ? null
        : await this.version(base);
    final written = baseVersion?.data;
    final kept = passages ?? written?.passages;
    // A new title over the same text.
    final said = baseVersion != null && markdown == written?.markdown
        ? _saidOf(baseVersion, stored)
        : null;
    final version =
        existing ??
        TaskDocumentVersionEntry(
          meta: await _persistence.createMetadata(
            categoryId: stored.meta.categoryId,
            private: stored.meta.private,
            uuidV5Input: uuidV5Input,
          ),
          data: TaskDocumentVersionData(
            documentId: documentId,
            number: (stored.data.current?.number ?? 0) + 1,
            markdown: markdown,
            author: author,
            baseVersionId: baseVersionId,
            changeSummary: changeSummary,
            changeEffectKey: changeEffectKey,
            restoredFromVersionId: restoredFromVersionId,
            summary: summary ?? said?.summary,
            skillId: skillId ?? written?.skillId,
            oneLiner: oneLiner ?? said?.oneLiner,
            skillRevision: skillRevision,
            sources: sources,
            modelId: modelId,
            title: title == stored.data.title ? null : title,
            passages: kept == null ? null : passagesStillIn(markdown, kept),
            sourceIds: sourceIds ?? written?.sourceIds,
          ),
        );
    if (existing == null) {
      final created = await _persistence.createDbEntity(
        version,
        shouldAddGeolocation: false,
      );
      if (!(created ?? false)) return _result(TaskDocumentWriteStatus.failed);
    }

    var movedOn = false;
    final pointed = await writeOnStored(
      journalDb: _db,
      persistenceLogic: _persistence,
      id: documentId,
      // Rebuilt on every version stored meanwhile, so the flag is set on
      // each pass and reflects the last one.
      build: (current) async {
        if (current is! TaskDocumentEntry) {
          movedOn = true;
          return null;
        }
        final shown = current.data.current?.id;
        // A peer that applied the same write may have shown it already.
        movedOn = shown != base && shown != version.id || isClosed(current);
        if (movedOn || shown == version.id) return null;
        return current.copyWith(
          meta: await _persistence.updateMetadata(current.meta),
          data: current.data.copyWith(
            current: version.ref,
            title: version.data.title ?? current.data.title,
          ),
        );
      },
    );

    if (pointed && !movedOn) {
      if (existing == null &&
          author == TaskDocumentAuthor.user &&
          version.data.oneLiner == null &&
          markdown.trim().isNotEmpty) {
        onHandWritten?.call(version);
      }
      return (status: TaskDocumentWriteStatus.written, version: version);
    }
    if (movedOn) return _result(TaskDocumentWriteStatus.stale);
    if (await document(documentId) != null) {
      return _result(TaskDocumentWriteStatus.failed);
    }
    // The document was deleted meanwhile: its versions go with it.
    await _journal.deleteJournalEntity(version.id);
    return _result(TaskDocumentWriteStatus.missing);
  }

  /// Whether [document] shows [version], or a later version was written
  /// over it: either way the write that stored [version] took effect.
  Future<bool> _shownOrBuiltOn(
    TaskDocumentEntry document,
    TaskDocumentVersionEntry version,
  ) async =>
      document.data.current?.id == version.id ||
      (await versions(
        document.id,
      )).any((v) => v.data.baseVersionId == version.id);

  /// Writes the text of older version [versionId] as the next version of
  /// its document, written by the user — the restore keeps history whole
  /// instead of moving the document back. [baseVersionId] is the version
  /// the document showed when the user chose to restore, as for
  /// [writeVersion].
  Future<TaskDocumentWriteResult> restore({
    required String versionId,
    required String? baseVersionId,
  }) async {
    final older = await _db.journalEntityById(versionId);
    if (older is! TaskDocumentVersionEntry) {
      return _result(TaskDocumentWriteStatus.missing);
    }
    final said = _saidOf(older, await document(older.data.documentId));
    return writeVersion(
      documentId: older.data.documentId,
      markdown: older.data.markdown,
      author: TaskDocumentAuthor.user,
      baseVersionId: baseVersionId,
      restoredFromVersionId: older.id,
      summary: said.summary,
      oneLiner: said.oneLiner,
      // What it does not say is said as such, as null keeps what the text it
      // replaces rests on.
      passages: older.data.passages ?? const [],
      sourceIds: older.data.sourceIds ?? const [],
    );
  }

  /// What was said of the text of [version], which holds for the same text in
  /// another one too: by the skill that wrote it, on the version, or of a
  /// hand-written one afterwards, on its [document] while no later version was
  /// described in its place.
  static ({String? summary, String? oneLiner}) _saidOf(
    TaskDocumentVersionEntry version,
    TaskDocumentEntry? document,
  ) {
    final said = document?.data.description;
    final described = said?.versionId == version.id ? said : null;
    return (
      summary: version.data.summary ?? described?.summary,
      oneLiner: version.data.oneLiner ?? described?.oneLiner,
    );
  }

  /// Closes report [documentId] with the version [versionId], the text the user
  /// confirmed: that one can be read as it was from then on, whatever is written
  /// after it. [TaskDocumentWriteStatus.stale] when the report shows another
  /// version by now, as nobody confirmed that one. A report that was changed is
  /// closed again the same way; one that is closed stays as it is.
  Future<TaskDocumentWriteStatus> close({
    required String documentId,
    required String versionId,
  }) async {
    var status = TaskDocumentWriteStatus.missing;
    final stored = await writeOnStored(
      journalDb: _db,
      persistenceLogic: _persistence,
      id: documentId,
      build: (current) async {
        status = switch (current) {
          TaskDocumentEntry() when current.data.current?.id == versionId =>
            TaskDocumentWriteStatus.written,
          TaskDocumentEntry() => TaskDocumentWriteStatus.stale,
          _ => TaskDocumentWriteStatus.missing,
        };
        if (current is! TaskDocumentEntry ||
            current.data.isClosed ||
            status != TaskDocumentWriteStatus.written) {
          return null;
        }
        final now = clock.now().toUtc();
        final last = current.data.closing?.closedAt;
        return current.copyWith(
          meta: await _persistence.updateMetadata(current.meta),
          data: current.data.copyWith(
            closings: [
              ...?current.data.closings,
              TaskDocumentClosing(
                versionId: versionId,
                title: current.data.title,
                // The last one has to stay the last, also where another
                // device's clock is ahead of this one's.
                closedAt: last == null || now.isAfter(last)
                    ? now
                    : last.add(const Duration(milliseconds: 1)),
              ),
            ],
          ),
        );
      },
    );
    return stored || status != TaskDocumentWriteStatus.written
        ? status
        : TaskDocumentWriteStatus.failed;
  }

  /// Records what the text of version [versionId] is — [oneLiner] for the
  /// task's document row, [summary] of the whole — on document [documentId],
  /// while the document still shows that version; the version row is never
  /// changed. Returns whether the document carries it afterwards: false when
  /// the document moved on or is gone, or storing failed.
  ///
  /// The write keeps the row's edit instant. Two devices that changed the
  /// document at once keep the title of the later edit, and a description
  /// that arrives seconds after the save is no edit of the user's: it must
  /// not outrank a rename made on another device in between.
  Future<bool> describe({
    required String documentId,
    required String versionId,
    String? oneLiner,
    String? summary,
  }) async {
    final description = TaskDocumentDescription(
      versionId: versionId,
      oneLiner: oneLiner,
      summary: summary,
    );
    var shown = false;
    final stored = await writeOnStored(
      journalDb: _db,
      persistenceLogic: _persistence,
      id: documentId,
      build: (current) async {
        shown =
            current is TaskDocumentEntry &&
            current.data.current?.id == versionId;
        if (current is! TaskDocumentEntry ||
            !shown ||
            current.data.description == description) {
          return null;
        }
        final meta = await _persistence.updateMetadata(current.meta);
        return current.copyWith(
          meta: meta.copyWith(
            updatedAt: current.meta.updatedAt,
            utcOffset: current.meta.utcOffset,
          ),
          data: current.data.copyWith(description: description),
        );
      },
    );
    return stored && shown;
  }

  /// Renames document [documentId] to [title]. The title is on the document's own
  /// row, built on the stored one, so a version written meanwhile here or on
  /// another device is kept. A report that was closed gets a version for it
  /// instead: there
  /// the history has to hold every change.
  Future<TaskDocumentWriteStatus> rename(
    String documentId,
    String title,
  ) async {
    var found = false;
    // Of the stored row, as a closing can arrive while this one is written.
    TaskDocumentEntry? closed;
    final stored = await writeOnStored(
      journalDb: _db,
      persistenceLogic: _persistence,
      id: documentId,
      build: (current) async {
        found = current is TaskDocumentEntry;
        closed = null;
        if (current is! TaskDocumentEntry || current.data.title == title) {
          return null;
        }
        if (current.data.closings != null) {
          closed = current;
          return null;
        }
        return current.copyWith(
          meta: await _persistence.updateMetadata(current.meta),
          data: current.data.copyWith(title: title),
        );
      },
    );
    if (!found) return TaskDocumentWriteStatus.missing;
    if (closed case final document?) {
      final shown = await currentVersion(document);
      if (shown == null) return TaskDocumentWriteStatus.failed;
      return (await writeVersion(
        documentId: documentId,
        markdown: shown.data.markdown,
        author: TaskDocumentAuthor.user,
        baseVersionId: shown.id,
        title: title,
      )).status;
    }
    return stored
        ? TaskDocumentWriteStatus.written
        : TaskDocumentWriteStatus.failed;
  }

  /// Deletes document [documentId] and every version of it, like any other
  /// entry, so the deletion syncs; returns whether the document was deleted.
  /// Nothing reaches a version once its document is gone, so none is kept.
  Future<bool> delete(String documentId) async {
    for (final version in await versions(documentId)) {
      // With the document gone nobody could try again.
      if (!await _journal.deleteJournalEntity(version.id)) return false;
    }
    return _journal.deleteJournalEntity(documentId);
  }

  /// The entity the id derived from [uuidV5Input] names, deleted or not.
  /// Whether the document [uuidV5Input] derives the id of was created and
  /// deleted since: a write meant to create it must not bring it back.
  Future<bool> derivedDocumentDeleted(String uuidV5Input) async {
    final found = await _byDerivedId(uuidV5Input);
    return found is TaskDocumentEntry && found.isDeleted;
  }

  /// Stores [markdown] as a first version of document [documentId] beside
  /// the first version already there, without changing what the document
  /// shows (ADR 0187).
  ///
  /// Two devices that approve the same proposed document while apart each
  /// write a first draft of one document. The one that syncs in first is
  /// shown; this keeps the other — a different text, paid for — in the
  /// document's history, under the version id [uuidV5Input] derives, so
  /// storing it again stores nothing new. Null when the document is gone, or
  /// the version could not be stored.
  Future<TaskDocumentVersionEntry?> keepFirstDraftInHistory({
    required String documentId,
    required String markdown,
    required String uuidV5Input,
    String? changeEffectKey,
    String? summary,
    String? skillId,
    String? oneLiner,
    String? skillRevision,
    List<String>? sources,
    String? modelId,
  }) async {
    final found = await _byDerivedId(uuidV5Input);
    if (found is TaskDocumentVersionEntry) {
      return found.isDeleted ? null : found;
    }
    final stored = await document(documentId);
    if (stored == null) return null;
    final version = TaskDocumentVersionEntry(
      meta: await _persistence.createMetadata(
        categoryId: stored.meta.categoryId,
        private: stored.meta.private,
        uuidV5Input: uuidV5Input,
      ),
      data: TaskDocumentVersionData(
        documentId: documentId,
        number: 1,
        markdown: markdown,
        author: TaskDocumentAuthor.agent,
        changeEffectKey: changeEffectKey,
        summary: summary,
        skillId: skillId,
        oneLiner: oneLiner,
        skillRevision: skillRevision,
        sources: sources,
        modelId: modelId,
      ),
    );
    final created = await _persistence.createDbEntity(
      version,
      shouldAddGeolocation: false,
    );
    return (created ?? false) ? version : null;
  }

  Future<JournalEntity?> _byDerivedId(String uuidV5Input) async {
    final id = MetadataService.deterministicId(uuidV5Input);
    return (await _db.journalEntityMapForIdsIncludingDeleted([id]))[id];
  }

  static TaskDocumentWriteResult _result(TaskDocumentWriteStatus status) =>
      (status: status, version: null);
}
