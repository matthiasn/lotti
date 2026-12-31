import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/features/agents/model/task_document_generator.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/model/skill_document_draft.dart';
import 'package:lotti/features/ai/services/skill_inference_runner.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';

/// The documents feature's side of [TaskDocumentGenerator]: a proposed
/// document is written by the skill the user approved, through the same
/// [SkillInferenceRunner] call as a document the agent writes directly
/// (ADR 0185, ADR 0187) — its category policy, usage accounting and
/// attribution included.
class TaskDocumentSkillGenerator implements TaskDocumentGenerator {
  new({
    required this._runner,
    required this._skills,
    required this._resolveProfile,
  });

  final SkillInferenceRunner _runner;
  final DocumentSkillLibrary _skills;

  /// The profile a proposal names, resolved now; the default profile when
  /// it names none.
  final Future<ResolvedProfile?> Function(String? profileId) _resolveProfile;

  @override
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
  }) async {
    if (skillId == null) {
      return const TaskDocumentGenerationRefused('no writing skill is chosen');
    }
    final skill = await _skills.find(skillId);
    if (skill == null) {
      return const TaskDocumentGenerationRefused(
        'the writing skill is no longer available',
      );
    }
    final profile = await _resolveProfile(profileId);
    if (profile == null) {
      return const TaskDocumentGenerationRefused(
        'no inference profile is available to write with',
      );
    }
    final SkillDocumentDraft draft;
    try {
      draft = await _runner.generateTaskDocument(
        // The model the user chose writes this one document; the skill's
        // own setting is unchanged.
        skill: modelId == null
            ? skill.skill
            : skill.skill.copyWith(preferredModelId: modelId),
        profile: profile,
        taskId: taskId,
        request: request,
        output: AiArtifactReference(
          type: AiArtifactType.journalEntry,
          id: versionId,
        ),
        sources: sources,
        imageIds: imageIds,
        thinkingMode: thinkingMode,
      );
    } on DocumentModelUnavailable {
      return const TaskDocumentGenerationRefused(
        'no model is available to write with; choose one',
      );
    }
    return TaskDocumentGenerated(
      markdown: draft.markdown,
      summary: draft.summary,
      oneLiner: draft.oneLiner,
      skillId: skill.id,
      skillRevision: documentSkillRevision(skill.skill),
      sources: [for (final source in draft.sources) source.name],
      modelId: draft.modelId,
    );
  }
}
