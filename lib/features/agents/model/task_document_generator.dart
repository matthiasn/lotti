import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/model/skill_document_draft.dart';

/// What writes a proposed document once the user starts it: the writing
/// skill's own call, outside the agent's wake (ADR 0187). The documents
/// feature implements it; the confirmation of a `propose_document` item
/// reaches it through the task tool dispatcher.
abstract interface class TaskDocumentGenerator {
  /// Writes the document [request] asks for on [taskId], with the skill
  /// [skillId] and, when [modelId] is given, that model for this run only —
  /// else the skill's own model or the high-end model of the profile
  /// [profileId] names. [versionId] is the version the text will be stored
  /// as, so the call's cost is attributed to it. [sources] narrows what the
  /// call reads besides the task; null reads everything the skill reads.
  /// [thinkingMode] is how hard the model thinks for this run, where Lotti
  /// sets that; null keeps the profile's or the model's own level. [imageIds]
  /// are task images the model is shown as well; null shows it none.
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
    Set<DocumentSource>? sources,
    List<String>? imageIds,
    GeminiThinkingMode? thinkingMode,
  });
}

/// The outcome of [TaskDocumentGenerator.generate].
sealed class TaskDocumentGeneration {
  const new();
}

/// The writing call returned a document.
final class TaskDocumentGenerated extends TaskDocumentGeneration {
  const new({
    required this.markdown,
    required this.skillId,
    required this.skillRevision,
    this.summary,
    this.oneLiner,
    this.sources = const [],
    this.modelId,
  });

  /// The finished text, without the summary.
  final String markdown;

  /// The summary the skill's output format asks for, when it gave one.
  final String? summary;

  /// The one sentence the output format asks for, when it gave one.
  final String? oneLiner;

  /// The skill that wrote it, as the version records it: a customization
  /// recorded under its default's id.
  final String skillId;

  /// Which text of that skill wrote it (`documentSkillRevision`).
  final String skillRevision;

  /// The names of the sources the call read besides the task.
  final List<String> sources;

  /// The provider's id of the model that wrote it, for the version to name.
  final String? modelId;
}

/// Nothing was written, for [reason] — a choice the user must make again,
/// or a call that failed. No text came back, so nothing is stored.
final class TaskDocumentGenerationRefused extends TaskDocumentGeneration {
  const new(this.reason);

  /// Why, in English, for the log and the proposal's error.
  final String reason;
}
