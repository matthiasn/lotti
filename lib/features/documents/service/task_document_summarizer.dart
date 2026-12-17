import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/services/skill_inference_runner.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/services/domain_logging.dart';

/// Has a version the user wrote by hand described — the one-liner under the
/// document's title and a summary — as a writing skill describes its own
/// text, so the task's document row says what the document holds after a
/// hand edit too.
///
/// The repository hands it each such version
/// ([TaskDocumentRepository.onHandWritten]). The call is the task profile's
/// thinking model reading the title and the text; what it answers is stored
/// on the document ([TaskDocumentRepository.describe]), never on the
/// version.
///
/// Saving a document is not a request for inference, so the call is made
/// only where the user switched automatic inference on for the task's
/// category — the same switch every other unprompted call answers to.
/// Nothing waits for it and nothing fails with it: without that switch or a
/// profile, or when the call fails, the row keeps saying who wrote the
/// version and when.
class TaskDocumentSummarizer {
  new({
    required this._runner,
    required this._repository,
    required this._allowsAutomaticInference,
    required this._resolveProfile,
    required this._logger,
  });

  final SkillInferenceRunner _runner;
  final TaskDocumentRepository _repository;

  /// Whether the category of task `taskId` has automatic inference switched
  /// on, read now. Off, unset or without a category, nothing is sent.
  final Future<bool> Function(String taskId) _allowsAutomaticInference;

  /// The profile that drives task `taskId`, resolved now; null when none
  /// does, and then nothing is sent anywhere.
  final Future<ResolvedProfile?> Function(String taskId) _resolveProfile;
  final DomainLogger _logger;

  /// Describes [version] and stores the answer on its document. Returns
  /// whether the document carries a description of it afterwards. A document
  /// that has moved on is left alone: whether it still shows [version] is
  /// the last thing read before the text is handed over, so a version
  /// replaced while the profile was resolved or the switch asked is not
  /// sent, and it is checked again when the answer is stored. The
  /// category's switch is asked twice: first, so nothing is resolved
  /// without it, and after the profile, so turning it off meanwhile stops
  /// the call.
  Future<bool> summarize(TaskDocumentVersionEntry version) async {
    final documentId = version.data.documentId;
    try {
      final taskId = await _repository.taskIdOf(documentId);
      if (taskId == null) return false;
      if (!await _allowsAutomaticInference(taskId)) return false;
      final profile = await _resolveProfile(taskId);
      if (profile == null) return false;
      // Asked again: the switch may have been turned off while the profile
      // was resolved, and it governs the sending, not the start.
      if (!await _allowsAutomaticInference(taskId)) return false;
      // Read last, with nothing awaited between it and the call.
      final document = await _repository.document(documentId);
      if (document == null ||
          document.isDeleted ||
          document.data.current?.id != version.id) {
        return false;
      }
      final described = await _runner.summarizeTaskDocument(
        profile: profile,
        taskId: taskId,
        title: document.data.title,
        markdown: version.data.markdown,
        output: AiArtifactReference(
          type: AiArtifactType.journalEntry,
          id: version.id,
        ),
      );
      if (described.oneLiner == null && described.summary == null) {
        return false;
      }
      return await _repository.describe(
        documentId: documentId,
        versionId: version.id,
        oneLiner: described.oneLiner,
        summary: described.summary,
      );
    } on Object catch (error, stackTrace) {
      _logger.error(
        LogDomain.ai,
        error,
        stackTrace: stackTrace,
        subDomain: 'TaskDocumentSummarizer',
        message: 'describing a hand-written document version failed',
      );
      return false;
    }
  }
}
