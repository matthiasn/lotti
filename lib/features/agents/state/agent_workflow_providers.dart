import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/agents/service/agent_log_llm_summarizer.dart';
import 'package:lotti/features/agents/service/change_set_notification_service.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/pull_request_link_source_provider.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/sync/agent_input_capture_service.dart';
import 'package:lotti/features/agents/workflow/event_agent_workflow.dart';
import 'package:lotti/features/agents/workflow/improver_agent_workflow.dart';
import 'package:lotti/features/agents/workflow/project_agent_workflow.dart';
import 'package:lotti/features/agents/workflow/task_agent_workflow.dart';
import 'package:lotti/features/agents/workflow/task_words.dart';
import 'package:lotti/features/agents/workflow/template_evolution_workflow.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/database/embedding_store.dart';
import 'package:lotti/features/ai/on_device_embedding/on_device_embedding_repository.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/ai_input_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/vector_search_repository.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/ai/state/pull_request_context_source_provider.dart';
import 'package:lotti/features/ai/state/task_chat_reader_provider.dart';
import 'package:lotti/features/labels/repository/labels_repository.dart';
import 'package:lotti/features/notifications/repository/notification_repository.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/logic/repositories/task_progress_repository.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/manual_language_controller.dart';
import 'package:lotti/providers/service_providers.dart'
    show domainLoggerProvider, journalDbProvider;
import 'package:lotti/providers/update_notifications_providers.dart';

/// The template evolution workflow with all dependencies resolved.
///
/// Includes the multi-turn session dependencies (AgentTemplateService,
/// AgentSyncService) alongside the legacy single-turn dependencies.
final templateEvolutionWorkflowProvider = Provider<TemplateEvolutionWorkflow>(
  templateEvolutionWorkflow,
  name: 'templateEvolutionWorkflowProvider',
);
TemplateEvolutionWorkflow templateEvolutionWorkflow(Ref ref) {
  final improverService = ref.watch(improverAgentServiceProvider);
  return TemplateEvolutionWorkflow(
    domainLogger: ref.watch(domainLoggerProvider),
    conversationRepository: ref.watch(conversationRepositoryProvider.notifier),
    aiConfigRepository: ref.watch(aiConfigRepositoryProvider),
    cloudInferenceRepository: ref.watch(cloudInferenceRepositoryProvider),
    templateService: ref.watch(agentTemplateServiceProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    soulDocumentService: ref.watch(soulDocumentServiceProvider),
    feedbackService: ref.watch(feedbackExtractionServiceProvider),
    updateNotifications: ref.watch(updateNotificationsProvider),
    onSessionCompleted: (templateId, sessionId) async {
      // Resolve the improver agent for this template and schedule its next
      // ritual. Best-effort: a lookup failure here must not break the
      // approval flow (the callback is already wrapped in try/catch).
      final improver = await improverService.getImproverForTemplate(templateId);
      if (improver != null) {
        await improverService.scheduleNextRitual(improver.agentId);
      }
    },
  );
}

/// The improver agent workflow with all dependencies resolved.
final improverAgentWorkflowProvider = Provider<ImproverAgentWorkflow>(
  improverAgentWorkflow,
  name: 'improverAgentWorkflowProvider',
);
ImproverAgentWorkflow improverAgentWorkflow(Ref ref) {
  return ImproverAgentWorkflow(
    domainLogger: ref.watch(domainLoggerProvider),
    feedbackService: ref.watch(feedbackExtractionServiceProvider),
    evolutionWorkflow: ref.watch(templateEvolutionWorkflowProvider),
    improverService: ref.watch(improverAgentServiceProvider),
    templateService: ref.watch(agentTemplateServiceProvider),
    syncService: ref.watch(agentSyncServiceProvider),
  );
}

/// The task agent workflow with all dependencies resolved.
final taskAgentWorkflowProvider = Provider<TaskAgentWorkflow>(
  taskAgentWorkflow,
  name: 'taskAgentWorkflowProvider',
);

/// The embedding pipeline an agent indexes its report through. Both halves
/// are optional — the pipeline may not be available (e.g. ObjectBox
/// initialization failure), and then reports are simply not indexed.
({EmbeddingStore? store, OnDeviceEmbeddingRepository? repository})
_embeddingPipeline() => (
  store: getIt.isRegistered<EmbeddingStore>() ? getIt<EmbeddingStore>() : null,
  repository: getIt.isRegistered<OnDeviceEmbeddingRepository>()
      ? getIt<OnDeviceEmbeddingRepository>()
      : null,
);

TaskAgentWorkflow taskAgentWorkflow(Ref ref) {
  final (store: embeddingStore, repository: embeddingRepository) =
      _embeddingPipeline();
  final notificationService = getIt.isRegistered<NotificationRepository>()
      ? ChangeSetNotificationService(
          notificationRepository: getIt<NotificationRepository>(),
          agentRepository: ref.watch(agentRepositoryProvider),
          journalDb: ref.watch(journalDbProvider),
        )
      : null;
  return TaskAgentWorkflow(
    agentRepository: ref.watch(agentRepositoryProvider),
    conversationRepository: ref.watch(conversationRepositoryProvider.notifier),
    aiInputRepository: ref.watch(aiInputRepositoryProvider),
    aiConfigRepository: ref.watch(aiConfigRepositoryProvider),
    journalDb: ref.watch(journalDbProvider),
    cloudInferenceRepository: ref.watch(cloudInferenceRepositoryProvider),
    journalRepository: ref.watch(journalRepositoryProvider),
    checklistRepository: ref.watch(checklistRepositoryProvider),
    labelsRepository: ref.watch(labelsRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    templateService: ref.watch(agentTemplateServiceProvider),
    soulDocumentService: ref.watch(soulDocumentServiceProvider),
    domainLogger: ref.watch(domainLoggerProvider),
    embeddingStore: embeddingStore,
    embeddingRepository: embeddingRepository,
    vectorSearch: ref.watch(vectorSearchRepositoryProvider),
    taskAgentService: ref.watch(taskAgentServiceProvider),
    projectRepository: ref.watch(projectRepositoryProvider),
    pullRequestContextService: ref.watch(pullRequestContextSourceProvider),
    pullRequestLinks: ref.watch(pullRequestLinkSourceProvider),
    taskDocuments: ref.watch(taskDocumentSourceProvider),
    documentSkills: ref.watch(documentSkillLibraryProvider),
    readTaskChat: (taskId) => ref.read(taskChatReaderProvider)(taskId),
    changeSetNotificationService: notificationService,
    inputCaptureService: AgentInputCaptureService(
      syncService: ref.watch(agentSyncServiceProvider),
    ),
    logSummarizer: AgentLogLlmSummarizer(
      inferenceRepository: ref.watch(cloudInferenceRepositoryProvider),
    ),
    readAppLocale: () async =>
        (await ref.read(manualLanguageControllerProvider.future))?.locale ??
        await platformLocale(),
  );
}

/// The project agent workflow with all dependencies resolved.
final projectAgentWorkflowProvider = Provider<ProjectAgentWorkflow>(
  projectAgentWorkflow,
  name: 'projectAgentWorkflowProvider',
);
ProjectAgentWorkflow projectAgentWorkflow(Ref ref) {
  final notifications = ref.watch(updateNotificationsProvider);
  return ProjectAgentWorkflow(
    agentRepository: ref.watch(agentRepositoryProvider),
    conversationRepository: ref.watch(conversationRepositoryProvider.notifier),
    aiConfigRepository: ref.watch(aiConfigRepositoryProvider),
    cloudInferenceRepository: ref.watch(cloudInferenceRepositoryProvider),
    journalRepository: ref.watch(journalRepositoryProvider),
    taskProgressRepository: ref.watch(taskProgressRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    templateService: ref.watch(agentTemplateServiceProvider),
    soulDocumentService: ref.watch(soulDocumentServiceProvider),
    domainLogger: ref.watch(domainLoggerProvider),
    onPersistedStateChanged: persistedStateChangedNotifier(notifications),
    inputCaptureService: AgentInputCaptureService(
      syncService: ref.watch(agentSyncServiceProvider),
    ),
    logSummarizer: AgentLogLlmSummarizer(
      inferenceRepository: ref.watch(cloudInferenceRepositoryProvider),
    ),
    armProjectUpdate: armProjectUpdate(ref),
    categoryProfileLookup: ref.watch(categoryProfileLookupProvider),
  );
}

/// The event agent workflow with all dependencies resolved.
///
/// Leaner than the project workflow: v1 events are narrate-only recaps, so
/// there is no input-capture log or compaction summarizer to wire in.
final eventAgentWorkflowProvider = Provider<EventAgentWorkflow>(
  eventAgentWorkflow,
  name: 'eventAgentWorkflowProvider',
);
EventAgentWorkflow eventAgentWorkflow(Ref ref) {
  final notifications = ref.watch(updateNotificationsProvider);
  final embeddingPipeline = _embeddingPipeline();
  return EventAgentWorkflow(
    agentRepository: ref.watch(agentRepositoryProvider),
    conversationRepository: ref.watch(conversationRepositoryProvider.notifier),
    aiConfigRepository: ref.watch(aiConfigRepositoryProvider),
    cloudInferenceRepository: ref.watch(cloudInferenceRepositoryProvider),
    journalRepository: ref.watch(journalRepositoryProvider),
    syncService: ref.watch(agentSyncServiceProvider),
    templateService: ref.watch(agentTemplateServiceProvider),
    soulDocumentService: ref.watch(soulDocumentServiceProvider),
    domainLogger: ref.watch(domainLoggerProvider),
    onPersistedStateChanged: persistedStateChangedNotifier(notifications),
    journalDb: ref.watch(journalDbProvider),
    embeddingStore: embeddingPipeline.store,
    embeddingRepository: embeddingPipeline.repository,
  );
}
