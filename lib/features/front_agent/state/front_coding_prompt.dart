import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/agents/workflow/change_set_builder.dart';
import 'package:lotti/features/agents/workflow/proposed_document_handler.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/inference_status_controller.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/front_agent/service/front_filing_service.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/domain_logging.dart';

/// Starts the coding prompt asked for with a task made from the user's
/// words (ADR 0190): a Coding Prompt proposal on the task's card, titled as
/// the task and asking for what the words said, which the user reviews and
/// generates there like any other proposed document.
///
/// A task with no agent has no card to review it on, so its prompt is
/// written at once, with its profile's model, as the New document sheet
/// writes one the user asked for: the user asked for it here. The effect
/// key is the task's, so a second start stores the draft the first saved
/// and never pays for a second call.
Future<void> startFrontCodingPrompt(Ref ref, String taskId) async {
  final journalDb = ref.read(journalDbProvider);
  final task = await journalDb.journalEntityById(taskId);
  final words = await journalDb.journalEntityById(frontTaskWordsId(taskId));
  final request = words?.entryText?.plainText.trim() ?? '';
  if (task is! Task || request.isEmpty) return;
  final args = <String, dynamic>{
    'newTitle': task.data.title,
    'request': request,
    'skillId': skillPromptGenId,
  };

  final agent = await ref
      .read(taskAgentServiceProvider)
      .getTaskAgentForTask(taskId);
  if (agent != null) {
    final sync = ref.read(agentSyncServiceProvider);
    final builder = ChangeSetBuilder(
      agentId: agent.agentId,
      taskId: taskId,
      threadId: 'front-coding-prompt',
      runKey: 'front-coding-prompt:$taskId',
    );
    await builder.addItem(
      toolName: TaskAgentToolNames.proposeDocument,
      args: args,
      humanSummary: 'Write document "${task.data.title}"',
    );
    await builder.build(
      sync,
      existingPendingSets: await sync.repository.getPendingChangeSets(
        agent.agentId,
        taskId: taskId,
      ),
    );
    ref.read(updateNotificationsProvider).notify({agent.agentId});
    return;
  }

  // The task's card says the prompt is being written, then that it failed:
  // the task's Documents can write it again.
  final status = ref.read(
    inferenceStatusControllerProvider((
      id: taskId,
      aiResponseType: AiResponseType.promptGeneration,
    )).notifier,
  )..begin();
  var result = const ToolExecutionResult(success: false, output: '');
  try {
    final profileId = await ref.read(subjectProfileIdProvider(taskId).future);
    result = await applyProposedDocument(
      source: ref.read(taskDocumentSourceProvider),
      generator: ref.read(taskDocumentGeneratorProvider),
      drafts: ref.read(proposedDocumentDraftsProvider),
      journalDb: journalDb,
      taskId: taskId,
      args: {...args, 'profileId': ?profileId},
      effect: ChangeEffect(key: 'front-coding-prompt:$taskId'),
    );
  } finally {
    status.end(result.success ? InferenceStatus.idle : InferenceStatus.error);
  }
  if (!result.success) {
    ref
        .read(domainLoggerProvider)
        .log(
          LogDomain.agentWorkflow,
          'Coding prompt not written for '
          '${DomainLogger.sanitizeId(taskId)}: ${result.errorMessage}',
          subDomain: 'startFrontCodingPrompt',
        );
  }
}
