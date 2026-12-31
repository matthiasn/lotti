import 'package:lotti/features/agents/model/task_document_source.dart';

/// One call of [FakeTaskDocumentSource.apply], as it was made.
typedef TaskDocumentApplyCall = ({
  String taskId,
  String markdown,
  String documentUuidV5Input,
  String versionUuidV5Input,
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
  bool firstDraft,
});

/// A [TaskDocumentSource] that answers what a test sets and records what
/// the agent side asked of it.
class FakeTaskDocumentSource implements TaskDocumentSource {
  /// What [documentsOf] answers.
  List<TaskDocumentSummary> documents = const [];

  /// When set, [documentsOf] throws it instead, as a failed read would.
  Exception? listError;

  /// What [deletedDocumentsOf] answers.
  List<TaskDocumentSummary> deletedDocuments = const [];

  /// When set, [deletedDocumentsOf] throws it instead.
  Exception? deletedListError;

  /// What [read] answers, by document id.
  Map<String, TaskDocumentText> texts = const {};

  /// What [apply] answers.
  TaskDocumentApplyOutcome applyOutcome = const TaskDocumentApplied(
    documentId: 'doc-1',
    versionId: 'version-2',
  );

  /// When set, [apply] throws it after recording the call, as a failed
  /// write would.
  Exception? applyError;

  final List<TaskDocumentApplyCall> applied = [];

  @override
  Future<List<TaskDocumentSummary>> documentsOf(String taskId) async {
    if (listError case final Exception error) throw error;
    return documents;
  }

  @override
  Future<List<TaskDocumentSummary>> deletedDocumentsOf(String taskId) async {
    if (deletedListError case final Exception error) throw error;
    return deletedDocuments;
  }

  @override
  Future<TaskDocumentText?> read({
    required String taskId,
    required String documentId,
  }) async => texts[documentId];

  @override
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
  }) async {
    applied.add((
      taskId: taskId,
      markdown: markdown,
      documentUuidV5Input: documentUuidV5Input,
      versionUuidV5Input: versionUuidV5Input,
      documentId: documentId,
      newTitle: newTitle,
      baseVersionId: baseVersionId,
      changeSummary: changeSummary,
      changeEffectKey: changeEffectKey,
      summary: summary,
      skillId: skillId,
      oneLiner: oneLiner,
      skillRevision: skillRevision,
      sources: sources,
      modelId: modelId,
      firstDraft: firstDraft,
    ));
    if (applyError case final Exception error) throw error;
    return applyOutcome;
  }
}
