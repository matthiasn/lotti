/// What writes a proposed document once the user starts it: the writing
/// skill's own call, outside the agent's wake (ADR 0187). The documents
/// feature implements it; the confirmation of a `propose_document` item
/// reaches it through the task tool dispatcher.
abstract interface class TaskDocumentGenerator {
  /// Writes the document [request] asks for on [taskId], with the skill
  /// [skillId] and, when [modelId] is given, that model for this run only —
  /// else the skill's own model or the high-end model of the profile
  /// [profileId] names. [versionId] is the version the text will be stored
  /// as, so the call's cost is attributed to it.
  ///
  /// Every choice is checked again here: a skill or model gone since the
  /// user reviewed the proposal refuses, and the proposal goes back to them.
  Future<TaskDocumentGeneration> generate({
    required String taskId,
    required String? skillId,
    required String? modelId,
    required String? profileId,
    required String request,
    required String versionId,
  });
}

/// The outcome of [TaskDocumentGenerator.generate].
sealed class TaskDocumentGeneration {
  const new();
}

/// The writing call returned a document.
final class TaskDocumentGenerated extends TaskDocumentGeneration {
  const new({required this.markdown, required this.skillId, this.summary});

  /// The finished text, without the summary.
  final String markdown;

  /// The summary the skill's output format asks for, when it gave one.
  final String? summary;

  /// The skill that wrote it, as the version records it: a customization
  /// recorded under its default's id.
  final String skillId;
}

/// Nothing was written, for [reason] — a choice the user must make again,
/// or a call that failed. No text came back, so nothing is stored.
final class TaskDocumentGenerationRefused extends TaskDocumentGeneration {
  const new(this.reason);

  /// Why, in English, for the log and the proposal's error.
  final String reason;
}
