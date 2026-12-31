/// One document of a task as the task agent sees it: which one, what it is
/// called, and which version it shows — not its text, which is read on
/// request ([TaskDocumentSource.read], ADR 0167 decision 7).
class TaskDocumentSummary {
  const new({
    required this.id,
    required this.title,
    this.versionId,
    this.versionNumber,
    this.writtenAt,
    this.deletedAt,
  });

  final String id;
  final String title;

  /// The version the document shows; both null before its first one.
  final String? versionId;
  final int? versionNumber;

  /// When the version the document shows was written; null before its
  /// first one. Against it the agent tells a request this document already
  /// answered from one made after it.
  final DateTime? writtenAt;

  /// When the user deleted the document; null for one the task still
  /// holds. A deleted document is listed only so a request it answered is
  /// not written again — it can be neither read nor written.
  final DateTime? deletedAt;
}

/// The text of the version a document shows, with what identifies it.
class TaskDocumentText {
  const new({
    required this.summary,
    required this.markdown,
    this.skillId,
  });

  final TaskDocumentSummary summary;

  /// Empty for a document with no version yet.
  final String markdown;

  /// The writing skill the text follows, when a skill wrote the document;
  /// its instructions go along with the text so a revision keeps to them.
  final String? skillId;
}

/// What writing an agent's version of a document came to.
sealed class TaskDocumentApplyOutcome {
  const new();
}

/// The text is the document's current version: written now, or already, by
/// an earlier application of the same write.
class TaskDocumentApplied extends TaskDocumentApplyOutcome {
  const new({
    required this.documentId,
    required this.versionId,
  });

  final String documentId;
  final String versionId;
}

/// Nothing was written. [permanent] when applying again could only fail the
/// same way — the document moved on past the version the text was written
/// against, or was deleted.
class TaskDocumentApplyRefused extends TaskDocumentApplyOutcome {
  const new({
    required this.reason,
    required this.permanent,
  });

  /// For the model and the log, in English.
  final String reason;
  final bool permanent;
}

/// A task's documents, for the task agent: what it may read during a wake,
/// and where a version it writes goes.
///
/// The port the task agent depends on; the documents feature, which ranks
/// above agents, implements it, and the composition root wires it. Unwired,
/// the agent is never offered the document tools.
abstract interface class TaskDocumentSource {
  /// The live documents of [taskId], oldest first.
  Future<List<TaskDocumentSummary>> documentsOf(String taskId);

  /// The documents task [taskId] held and the user deleted, each with when
  /// its last version was written and when it was deleted — for the
  /// wake's `## Documents` section only.
  Future<List<TaskDocumentSummary>> deletedDocumentsOf(String taskId);

  /// The current text of document [documentId] of [taskId]; null when the
  /// task holds no such document.
  Future<TaskDocumentText?> read({
    required String taskId,
    required String documentId,
  });

  /// Writes [markdown] as the next version of document [documentId] of
  /// [taskId] — or, with [newTitle] instead, creates a document with it as
  /// the first version — as the agent's.
  ///
  /// The version is written over [baseVersionId], the one the agent read,
  /// and only while the document still shows it. The two inputs derive the
  /// ids of what this creates, so applying the same write twice writes once
  /// ([TaskDocumentApplied] either way). [summary], [skillId], [oneLiner],
  /// [skillRevision] and [sources] are set on a version a writing skill
  /// drafted; [modelId] on one without a writing call of its own
  /// (`TaskDocumentVersionData.modelId`).
  ///
  /// [firstDraft] marks a proposed document's first draft (ADR 0187): it is
  /// written over nothing, never over what another device stored meanwhile.
  /// When that device's first draft of the same document is there already,
  /// this one joins the document's history beside it, and the document
  /// keeps showing what it shows. A document deleted since is not brought
  /// back.
  Future<TaskDocumentApplyOutcome> apply({
    required String taskId,
    required String markdown,
    required String documentUuidV5Input,
    required String versionUuidV5Input,
    String? documentId,
    String? newTitle,
    String? baseVersionId,
    String? changeSummary,
    String? changeEffectKey,
    String? summary,
    String? skillId,
    String? oneLiner,
    String? skillRevision,
    List<String>? sources,
    String? modelId,
    bool firstDraft = false,
  });
}
