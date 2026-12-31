import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/model/task_document_generator.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/agents/service/proposed_document_drafts.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/agents/workflow/task_document_tool_handler.dart';
import 'package:lotti/features/ai/model/skill_document_draft.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:uuid/uuid.dart';

/// Writes and stores a confirmed `propose_document` on task [taskId]
/// (ADR 0187): the user's Generate is the only thing that starts its
/// writing call.
///
/// The warning is recorded before the call. Once its text is saved in
/// [drafts], retries store that text without another writing call.
///
/// - A saved draft is stored, under the version id derived from the
///   proposal's effect key and the draft's own id.
/// - With none, a written version or a tombstone completes the effect.
///   A synced document shell can still be waiting for its first version.
/// - A dispatch [ChangeEffect.resumed] at start with nothing saved cannot
///   know whether the call ran: it is recorded as such and the proposal goes
///   back to the user, whose Generate may run (and pay for) it again.
/// - Otherwise this is the user's Generate: the call runs, its text is saved,
///   then stored.
///
/// A refused call — a skill or model the user must choose again — sends the
/// proposal back to them as well.
Future<ToolExecutionResult> applyProposedDocument({
  required TaskDocumentSource? source,
  required TaskDocumentGenerator? generator,
  required ProposedDocumentDrafts? drafts,
  required JournalDb journalDb,
  required String taskId,
  required Map<String, dynamic> args,
  required ChangeEffect? effect,
}) async {
  const tool = TaskAgentToolNames.proposeDocument;
  if (source == null || generator == null || drafts == null || effect == null) {
    return const ToolExecutionResult(
      success: false,
      output: 'Error: $tool is not configured.',
      errorMessage: '$tool is not configured',
    );
  }
  String? text(String key) {
    final value = args[key];
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  }

  final newTitle = text('newTitle');
  final request = text('request');
  if (newTitle == null || request == null) {
    return const ToolExecutionResult(
      success: false,
      output: 'Error: "newTitle" and "request" are required.',
      errorMessage: 'Type validation failed for the proposed document',
      nonRetryable: true,
    );
  }

  final key = effect.key;
  final documentId = effect.entityId(taskDocumentEffectRole);
  var draft = await drafts.read(key);
  if (draft == null) {
    final existing = (await journalDb.journalEntityMapForIdsIncludingDeleted(
      [documentId],
    ))[documentId];
    if (existing is TaskDocumentEntry &&
        (existing.isDeleted || existing.data.current != null)) {
      await drafts.clear(key);
      return ToolExecutionResult(
        success: true,
        output: 'Document `$documentId` is already written.',
        mutatedEntityId: documentId,
      );
    }
    if (effect.resumed) {
      await drafts.markOutcomeUnknown(key);
      return const ToolExecutionResult(
        success: false,
        output:
            'Error: the writing call was interrupted before its text was '
            'saved. Generating again may cost money again.',
        errorMessage: 'Proposed document outcome unknown',
      );
    }
    // Reserve the warning before spending money. If the draft write fails
    // (for example on a full disk), even saving a warning could fail then.
    final alreadyUnknown = await drafts.outcomeUnknown(key);
    if (!alreadyUnknown) {
      try {
        await drafts.markOutcomeUnknown(key);
      } on Object catch (error) {
        return ToolExecutionResult(
          success: false,
          output: 'Error: the writing call could not be started safely.',
          errorMessage: 'Proposed document marker failed: ${error.runtimeType}',
        );
      }
    }
    final draftId = const Uuid().v4();
    final TaskDocumentGeneration generation;
    try {
      generation = await generator.generate(
        taskId: taskId,
        skillId: text('skillId'),
        modelId: text('modelId'),
        thinkingMode: GeminiThinkingMode.values
            .asNameMap()[text('thinkingMode')],
        profileId: text('profileId'),
        request: request,
        versionId: MetadataService.deterministicId(
          proposedVersionInput(effect, draftId),
        ),
        sources: switch (args['sources']) {
          final List<dynamic> names => DocumentSource.fromNames(names),
          _ => null,
        },
        imageIds: switch (args['imageIds']) {
          final List<dynamic> ids when ids.isNotEmpty =>
            ids.whereType<String>().toList(),
          _ => null,
        },
      );
    } on Object catch (error) {
      return ToolExecutionResult(
        success: false,
        output: 'Error: the writing call failed.',
        errorMessage: 'Proposed document call failed: ${error.runtimeType}',
      );
    }
    switch (generation) {
      case TaskDocumentGenerationRefused(:final reason):
        // No model ran. Keep a warning from any earlier attempt.
        if (!alreadyUnknown) await drafts.clearOutcomeUnknown(key);
        return ToolExecutionResult(
          success: false,
          output: 'Error: $reason.',
          errorMessage: 'Proposed document refused',
        );
      case TaskDocumentGenerated(
        :final markdown,
        :final summary,
        :final oneLiner,
        :final skillId,
        :final skillRevision,
        :final sources,
        :final modelId,
      ):
        if (markdown.trim().isEmpty) {
          return const ToolExecutionResult(
            success: false,
            output: 'Error: the writing call returned no document text.',
            errorMessage: 'Empty proposed document',
          );
        }
        draft = ProposedDocumentDraft(
          draftId: draftId,
          markdown: markdown,
          summary: summary,
          oneLiner: oneLiner,
          skillId: skillId,
          skillRevision: skillRevision,
          sources: sources,
          modelId: modelId,
        );
        try {
          await drafts.save(key, draft);
        } on Object catch (error) {
          return ToolExecutionResult(
            success: false,
            output: 'Error: the generated draft could not be saved.',
            errorMessage: 'Proposed document save failed: ${error.runtimeType}',
          );
        }
    }
  }

  final outcome = await source.apply(
    taskId: taskId,
    markdown: draft.markdown,
    newTitle: newTitle,
    changeEffectKey: key,
    summary: draft.summary,
    skillId: draft.skillId,
    oneLiner: draft.oneLiner,
    skillRevision: draft.skillRevision,
    sources: draft.sources,
    modelId: draft.modelId,
    documentUuidV5Input: effect.entityInput(taskDocumentEffectRole),
    versionUuidV5Input: proposedVersionInput(effect, draft.draftId),
    firstDraft: true,
  );
  switch (outcome) {
    case TaskDocumentApplied(:final documentId):
      await drafts.clear(key);
      return ToolExecutionResult(
        success: true,
        output: 'Document `$documentId` now shows this version.',
        mutatedEntityId: documentId,
      );
    case TaskDocumentApplyRefused(:final reason, :final permanent):
      // The saved draft stays: a retry stores the same text.
      return ToolExecutionResult(
        success: false,
        output: 'Error: $reason.',
        errorMessage: 'Proposed document refused',
        nonRetryable: permanent,
      );
  }
}

/// The `uuidV5Input` of the version one generation of a proposed document
/// is stored as: the proposal's effect and the draft's own id, so every
/// attempt to store one draft writes one version, and two drafts — two
/// devices, or a retried call — write two (ADR 0187).
String proposedVersionInput(ChangeEffect effect, String draftId) =>
    '${effect.entityInput(taskDocumentVersionEffectRole)}:$draftId';
