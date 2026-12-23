import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_document_data.freezed.dart';
part 'task_document_data.g.dart';

/// Payload of a `JournalEntity.taskDocument`: a markdown document a task
/// holds, linked to that task by an `EntryLink` (ADR 0167). One an event
/// holds is a chapter about it (ADR 0216).
///
/// The text is not stored here. It lives in append-only
/// [TaskDocumentVersionData] rows, and this row only names the [title] and
/// the [current] version. Two concurrent versions of this row merge without
/// a conflict — see `mergeConcurrentTaskDocumentVersions`.
@freezed
abstract class TaskDocumentData with _$TaskDocumentData {
  const factory({
    /// What the document is called on the task, e.g. "Client one-pager".
    required String title,

    /// The version the document shows; null until its first version is
    /// written.
    TaskDocumentVersionRef? current,

    /// What a hand-written version's text is, said after it was written —
    /// the version row itself never changes. It counts only while [current]
    /// is the version it names.
    TaskDocumentDescription? description,

    /// Chapters: the version the user approved, and when. Set once; what is
    /// written afterwards is a version of its own.
    @JsonKey(includeIfNull: false) TaskDocumentSeal? seal,
  }) = _TaskDocumentData;

  factory fromJson(Map<String, dynamic> json) =>
      _$TaskDocumentDataFromJson(json);
}

/// The user's word on a chapter: this text is right, and nothing is missing.
@freezed
abstract class TaskDocumentSeal with _$TaskDocumentSeal {
  const factory({
    /// The version that was sealed.
    required String versionId,
    required DateTime sealedAt,
  }) = _TaskDocumentSeal;

  factory fromJson(Map<String, dynamic> json) =>
      _$TaskDocumentSealFromJson(json);
}

/// A sentence of a chapter that its writer did not take from the user's own
/// typing, and the entries it rests on. One without any is to be looked at by
/// the user, until they say that it is right ([confirmed]).
@freezed
abstract class DocumentPassage with _$DocumentPassage {
  const factory({
    /// The sentence, as it stands in the text.
    required String text,
    @Default(<String>[]) List<String> sourceIds,
    @Default(false) bool confirmed,
  }) = _DocumentPassage;

  factory fromJson(Map<String, dynamic> json) =>
      _$DocumentPassageFromJson(json);
}

/// What the text of one version is, written by a model after the user wrote
/// that version by hand. A version a skill wrote carries its own
/// (`TaskDocumentVersionData.oneLiner` and `summary`); this is the same for
/// a version that had none when it was stored.
@freezed
abstract class TaskDocumentDescription with _$TaskDocumentDescription {
  const factory({
    /// The version described.
    required String versionId,

    /// The text in a sentence or two, for the task's document row.
    String? oneLiner,

    /// What the whole text says, in a sentence or two.
    String? summary,
  }) = _TaskDocumentDescription;

  factory fromJson(Map<String, dynamic> json) =>
      _$TaskDocumentDescriptionFromJson(json);
}

/// Which version a document shows, with what the merge of two concurrent
/// document rows orders by.
///
/// [number] and [createdAt] repeat fields of the version row so that a
/// merge — a pure function over two document rows — never has to read the
/// versions themselves.
@freezed
abstract class TaskDocumentVersionRef with _$TaskDocumentVersionRef {
  const factory({
    /// The id of the `JournalEntity.taskDocumentVersion` row.
    required String id,

    /// The version's number, as shown ("v3").
    required int number,

    /// When the version was written: its `meta.createdAt`.
    required DateTime createdAt,
  }) = _TaskDocumentVersionRef;

  factory fromJson(Map<String, dynamic> json) =>
      _$TaskDocumentVersionRefFromJson(json);
}

/// Who wrote a version.
enum TaskDocumentAuthor {
  /// Written by the user: a hand edit, or a restore of an older version.
  user,

  /// Written by the task's agent, when the user asked for it.
  agent,
}

/// Payload of a `JournalEntity.taskDocumentVersion`: the full text of one
/// version of a document. Written once and never changed (ADR 0167), so two
/// devices can never conflict over it.
@freezed
abstract class TaskDocumentVersionData with _$TaskDocumentVersionData {
  const factory({
    /// The `JournalEntity.taskDocument` this is a version of. Stored as the
    /// row's subtype, so a document's versions are an indexed lookup.
    required String documentId,

    /// One more than the version it was written over. Two devices writing
    /// over the same version at once both get the same number; the merge
    /// still orders them (see [TaskDocumentVersionRef]).
    required int number,

    /// The document's full text, as markdown.
    required String markdown,

    @JsonKey(unknownEnumValue: TaskDocumentAuthor.user)
    required TaskDocumentAuthor author,

    /// The version this one was written over; null for a first version.
    String? baseVersionId,

    /// What changed, in a sentence: the agent's summary of its version, or
    /// empty for a hand edit.
    String? changeSummary,

    /// For an agent version written from task chat, the effect key of the
    /// change item it was applied from (`ChangeItem.effectKeyIn`,
    /// `<changeSetId>:<index>` unless reopened): its provenance, the same on
    /// every device that applied it. Null for one a task agent wake wrote.
    String? changeEffectKey,

    /// For a restore, the older version whose text this repeats.
    String? restoredFromVersionId,

    /// What the whole text is, in a sentence or two, unlike
    /// [changeSummary], which says what changed. Set when a skill wrote the
    /// version; null otherwise.
    String? summary,

    /// The writing skill whose instructions the text follows
    /// (`AiConfigSkill.id`): set on the version a skill wrote and carried to
    /// the agent's revisions of it, so they keep to the same instructions.
    String? skillId,

    /// The text in one sentence, for the task's document row. Set when a
    /// skill wrote the version; null otherwise, like [summary].
    String? oneLiner,

    /// Which text of the skill [skillId] wrote this version: a digest of its
    /// instructions as they were then, so a version written before the user
    /// changed the skill can be told from one written after. Set only on the
    /// version a skill wrote.
    String? skillRevision,

    /// What the writing call read besides the task itself (`DocumentSource`
    /// names: linked tasks, category knowledge, pull requests). Set only on
    /// the version a skill wrote; an unknown name is one a newer client
    /// stored.
    List<String>? sources,

    /// The document's title from this version on, on one that changed it.
    @JsonKey(includeIfNull: false) String? title,

    /// Chapters: the sentences the agent wrote that are still in the text,
    /// with what each rests on. Everything else is the user's own.
    @JsonKey(includeIfNull: false) List<DocumentPassage>? passages,

    /// Chapters: every entry the agent read for the text, used or not.
    @JsonKey(includeIfNull: false) List<String>? sourceIds,
  }) = _TaskDocumentVersionData;

  factory fromJson(Map<String, dynamic> json) =>
      _$TaskDocumentVersionDataFromJson(json);
}
