import 'dart:async';

import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_report_section.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/agents/task_chat_line.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/memory/agent_memory_recall.dart';
import 'package:lotti/features/agents/model/agent_report_provenance.dart';
import 'package:lotti/features/agents/model/pull_request_link_source.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/agents/projection/content_digest.dart';
import 'package:lotti/features/agents/projection/decision_events.dart';
import 'package:lotti/features/agents/projection/input_capture.dart';
import 'package:lotti/features/agents/service/agent_log_llm_summarizer.dart';
import 'package:lotti/features/agents/service/agent_template_service.dart';
import 'package:lotti/features/agents/service/change_set_notification_service.dart';
import 'package:lotti/features/agents/service/soul_document_service.dart';
import 'package:lotti/features/agents/service/suggestion_retraction_service.dart';
import 'package:lotti/features/agents/service/task_agent_service.dart';
import 'package:lotti/features/agents/sync/agent_input_capture_service.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/agents/tools/task_agent_staged_tool_exposure.dart';
import 'package:lotti/features/agents/tools/task_agent_tool_gate.dart';
import 'package:lotti/features/agents/util/agent_error_logging.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/agents/workflow/agent_report_embedding.dart';
import 'package:lotti/features/agents/workflow/agent_template_context.dart';
import 'package:lotti/features/agents/workflow/agent_wake_memory.dart';
import 'package:lotti/features/agents/workflow/change_proposal_filter.dart';
import 'package:lotti/features/agents/workflow/change_set_builder.dart';
import 'package:lotti/features/agents/workflow/linked_task_directory.dart';
import 'package:lotti/features/agents/workflow/prompt_fingerprint.dart';
import 'package:lotti/features/agents/workflow/prompt_record.dart';
import 'package:lotti/features/agents/workflow/related_task_lookup.dart';
import 'package:lotti/features/agents/workflow/task_agent_context_builder.dart';
import 'package:lotti/features/agents/workflow/task_agent_evidence_synthesis.dart';
import 'package:lotti/features/agents/workflow/task_agent_prompt_builder.dart';
import 'package:lotti/features/agents/workflow/task_agent_report_editor.dart';
import 'package:lotti/features/agents/workflow/task_agent_report_policy.dart';
import 'package:lotti/features/agents/workflow/task_agent_strategy.dart';
import 'package:lotti/features/agents/workflow/task_document_context.dart';
import 'package:lotti/features/agents/workflow/task_project_options.dart';
import 'package:lotti/features/agents/workflow/task_pull_request_candidates.dart';
import 'package:lotti/features/agents/workflow/task_source_renderer.dart';
import 'package:lotti/features/agents/workflow/task_tool_dispatcher.dart';
import 'package:lotti/features/agents/workflow/task_wake_input_fingerprint.dart';
import 'package:lotti/features/agents/workflow/task_words.dart';
import 'package:lotti/features/agents/workflow/wake_conversation_trace.dart';
import 'package:lotti/features/agents/workflow/wake_output_writer.dart';
import 'package:lotti/features/agents/workflow/wake_result.dart';
import 'package:lotti/features/agents/workflow/wake_token_usage.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/database/embedding_store.dart';
import 'package:lotti/features/ai/model/inference_usage.dart';
import 'package:lotti/features/ai/model/pull_request_context_source.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/on_device_embedding/on_device_embedding_repository.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/ai_input_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_wrapper.dart';
import 'package:lotti/features/ai/repository/related_task_finder.dart';
import 'package:lotti/features/ai/repository/vector_search_repository.dart';
import 'package:lotti/features/ai/service/embedding_processor.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/util/forced_tool_choice.dart';
import 'package:lotti/features/ai/util/image_ai_responses.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/ai/util/profile_resolver.dart';
import 'package:lotti/features/ai_consumption/service/ai_interaction_capture.dart';
import 'package:lotti/features/labels/repository/labels_repository.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/time_service.dart';
import 'package:openai_dart/openai_dart.dart';
import 'package:uuid/uuid.dart';

export 'package:lotti/features/agents/workflow/wake_result.dart';

part 'task_agent_execute.dart';
part 'task_agent_execute_report.dart';
part 'task_agent_execute_setup.dart';
part 'task_agent_persistence_helpers.dart';

/// Assembles context, runs a conversation, and persists results for a single
/// Task Agent wake cycle.
///
/// ## Lifecycle
///
/// 1. Load agent identity, state, current report, and agentJournal observations.
/// 2. Build task context from journal domain via [AiInputRepository].
/// 3. Resolve the agent's template and active version.
/// 4. Resolve an inference profile (or legacy modelId fallback) to a
///    thinking model/provider.
/// 5. Assemble conversation context (system prompt + user message).
/// 6. Create a [ConversationRepository] conversation with tool definitions.
/// 7. Persist the user message as an [AgentMessageKind.user] entity for
///    inspectability (non-fatal if it fails).
/// 8. Invoke the LLM and execute tool calls via [AgentToolExecutor].
/// 9. Optionally revise a new Mistral report under the active report directive
///    through the isolated, validated [TaskAgentReportEditor].
/// 10. Persist per-model token usage and the final assistant response.
/// 11. Extract and persist the accepted report (from `update_report`).
/// 12. Persist new observation notes (agentJournal entries).
/// 13. Persist updated agent state (revision, wake counter, failure count).
/// 14. Clean up the in-memory conversation in a `finally` block.
class TaskAgentWorkflow with AgentErrorLogging {
  new({
    required this.agentRepository,
    required this.conversationRepository,
    required this.aiInputRepository,
    required this.aiConfigRepository,
    required this.journalDb,
    required this.cloudInferenceRepository,
    required this.journalRepository,
    required this.checklistRepository,
    required this.labelsRepository,
    required this.syncService,
    required this.templateService,
    required this.domainLogger,
    this.soulDocumentService,
    this.embeddingStore,
    this.embeddingRepository,
    this.vectorSearch,
    this.taskAgentService,
    this.projectRepository,
    this.pullRequestContextService,
    this.pullRequestLinks,
    this.taskDocuments,
    this.documentSkills,
    this.changeSetNotificationService,
    this.readTaskChat,
    this.inputCaptureService,
    this.logSummarizer,
    this.compactionTailBudgetTokens = 50000,
    this.compactionTailRetainTokens = 20000,
    this.narrowToolSurface = false,
    this.readAppLocale = platformLocale,
  });

  /// The language the app is shown in, for a task without words of the user's.
  final AppLocaleReader readAppLocale;

  /// Advertise only the tools a wake can use, and only when it can use them.
  ///
  /// Off by default: every wake advertises the whole registry on every turn, as
  /// it always has. When on, `TaskAgentWakeFacts` drops tools whose
  /// precondition is absent — no timer running for this task, no checklist
  /// items, no open proposals — and `TaskAgentStagedToolExposure` withholds
  /// `update_report` from the opening turn so the wake does the work before it
  /// reports on it.
  ///
  /// Flagged rather than shipped because the trade is not yet measured: a
  /// report-only wake now needs a second turn to publish, which costs a round
  /// trip on exactly the small models the smaller payload is meant to help.
  final bool narrowToolSurface;

  final AgentRepository agentRepository;

  /// Sync-aware write service. All entity writes go through this so they
  /// are automatically enqueued for cross-device sync.
  final AgentSyncService syncService;
  final ConversationRepository conversationRepository;
  final AiInputRepository aiInputRepository;
  final AiConfigRepository aiConfigRepository;
  final JournalDb journalDb;
  final CloudInferenceRepository cloudInferenceRepository;
  final JournalRepository journalRepository;
  final ChecklistRepository checklistRepository;
  final LabelsRepository labelsRepository;
  final AgentTemplateService templateService;
  final SoulDocumentService? soulDocumentService;

  /// Domain logger for structured, PII-safe logging.
  @override
  final DomainLogger domainLogger;

  @override
  LogDomain get errorLogDomain => LogDomain.agentWorkflow;

  /// Search by meaning over the on-device index, for the related-task tools.
  /// Null where the embedding pipeline did not start; the tools are then not
  /// offered.
  final VectorSearchRepository? vectorSearch;

  /// Optional embedding dependencies. When both are provided, agent reports
  /// are embedded for vector search after persistence. The pipeline is
  /// non-essential — if unavailable, reports are still persisted normally.
  final EmbeddingStore? embeddingStore;
  final OnDeviceEmbeddingRepository? embeddingRepository;

  /// Optional task agent service for auto-assigning agents to follow-up tasks.
  final TaskAgentService? taskAgentService;

  /// Optional project repository for inheriting projects on follow-up tasks.
  final ProjectRepository? projectRepository;

  /// Reads what was said in the task's chats, which is part of its log; null
  /// leaves it out.
  final TaskChatReader? readTaskChat;

  /// Refreshes the task's linked pull requests for the wake's context; null
  /// leaves the `## Pull Requests` section out.
  final PullRequestContextSource? pullRequestContextService;

  /// Lists the task's unlinked pull requests for `get_unlinked_pull_requests`
  /// and links a confirmed `link_pull_request`; null hides both tools.
  final PullRequestLinkSource? pullRequestLinks;

  /// Lists and reads the task's documents for the `## Documents` section and
  /// `read_document`, and validates `write_document_version`; null hides
  /// both document tools.
  final TaskDocumentSource? taskDocuments;

  /// The writing skills the wake lists for `propose_document`; null lists
  /// none.
  final DocumentSkillLibrary? documentSkills;

  /// Optional bridge that keeps task-suggestion notifications aligned with
  /// agent change-set resolution.
  final ChangeSetNotificationService? changeSetNotificationService;

  /// Optional input-capture service (ADR 0020). When present, each wake
  /// snapshots the user-content sources it read (per-source, content-addressed)
  /// into the append-only log, so the agent's inputs become a projection of the
  /// log rather than a live journal read. Null disables capture (unit tests
  /// that don't exercise it); production wires it in `agent_workflow_providers`.
  final AgentInputCaptureService? inputCaptureService;

  /// Optional LLM summarizer used by compaction to distill folded input
  /// sources (ADR 0017), invoked with the wake's resolved model/provider.
  /// Required to actually emit summaries; null leaves emission inert while
  /// reads still assemble the captured event tail.
  final AgentLogLlmSummarizer? logSummarizer;

  /// Token budget for the verbatim uncovered tail before compaction folds its
  /// oldest entries (ADR 0017). This is the *trigger* (high watermark): no
  /// summarization happens while the tail fits it.
  ///
  /// Sized generously (50k) because the tail is append-only and therefore
  /// prefix-cached: warm wakes pay cache-read rates (or, on local inference
  /// with a persistent KV cache, nothing) for the history. The remaining real
  /// costs are the cold prefill on the first wake of a session and attention
  /// quality on very long raw logs — which is why the fold still exists at
  /// all rather than the tail growing without bound. Deployments on
  /// small-context/local models can pass tighter values here.
  final int compactionTailBudgetTokens;

  /// Low watermark for the fold (hysteresis): once
  /// [compactionTailBudgetTokens] is exceeded, the tail is folded down so only
  /// this many tokens of the most recent verbatim entries remain — leaving
  /// `budget - retain` tokens of headroom before the next summarization. Keeps
  /// the summarizer infrequent (one fold per ~30k tokens of NEW activity at
  /// the defaults) and the prompt's summary block stable between folds
  /// (prefix-cache friendly).
  final int compactionTailRetainTokens;

  /// How many resolved proposal verdicts the wake projects into the event
  /// substrate (and the legacy ledger view). Sized far above any realistic
  /// per-task verdict count — each one is a human confirmation click — and
  /// saturation is logged loudly rather than silently truncating.
  static const resolvedDecisionWindow = 500;

  static const _uuid = Uuid();

  /// Prompt/context assembly collaborator. Reads from the injected
  /// repositories and builds the wake's context sections + user message; the
  /// workflow delegates to it (see the `_build*` / `_maintain*` helpers below).
  late final TaskAgentContextBuilder _contextBuilder = TaskAgentContextBuilder(
    agentRepository: agentRepository,
    syncService: syncService,
    aiInputRepository: aiInputRepository,
    journalDb: journalDb,
    logError: logError,
    readAppLocale: readAppLocale,
  );

  /// Execute a full wake cycle for the given agent.
  ///
  /// [agentIdentity] is the agent's identity entity.
  /// [runKey] is the deterministic run key for this wake cycle.
  /// [triggerTokens] is the set of entity IDs that triggered this wake.
  /// [threadId] is the conversation thread ID for this wake.
  ///
  /// Returns the set of mutated entity IDs and their vector clocks, for
  /// self-notification suppression by the orchestrator.
  Future<WakeResult> execute({
    required AgentIdentityEntity agentIdentity,
    required String runKey,
    required Set<String> triggerTokens,
    required String threadId,
  }) => executeImpl(
    agentIdentity: agentIdentity,
    runKey: runKey,
    triggerTokens: triggerTokens,
    threadId: threadId,
  );

  // ── Private helpers ──────────────────────────────────────────────────────

  /// Issues a second, forced inference pass to recover a missing report.
  ///
  /// Weaker local models (e.g. Qwen 3.6 via `mlx-vlm`) routinely stop
  /// generating before emitting the mandatory `update_report` tool call,
  /// which leaves the UI with nothing to display. This helper is invoked
  /// when the main wake loop returns without a published report: it sends
  /// one more `sendMessage` with `toolChoice` pinned to `update_report`
  /// and a blunt reminder message. On OpenAI-compatible endpoints this
  /// guarantees a final tool call; on providers that silently ignore
  /// `toolChoice` (Gemini / Ollama / Mistral sub-repos) the directive
  /// message alone still nudges most models into compliance.
  ///
  /// The tool list is restricted to only the report tool — the forced
  /// `toolChoice` is defense in depth, but on providers that drop the
  /// option the model would otherwise see the full tool surface again and
  /// could issue a duplicate metadata or checklist call. Narrowing the
  /// list guarantees that even a misbehaving provider can only emit the
  /// tool we actually want.
  ///
  /// Any failure inside the retry (network error, parser error on a
  /// truncated response, etc.) is caught and logged — the wake must still
  /// persist observations and metadata work collected in the main pass.
  ///
  /// Returns the retry's token usage (if any) so the caller can merge it
  /// into the wake's accumulated total.
  Future<InferenceUsage?> _forceUpdateReportIfMissing({
    required String conversationId,
    required String modelId,
    required AiConfigInferenceProvider provider,
    required CloudInferenceWrapper inferenceRepo,
    required List<Tool> tools,
    required TaskAgentStrategy strategy,
    required double temperature,
    String? consumptionAgentId,
    String? consumptionTaskId,
    String? consumptionCategoryId,
    String? consumptionWakeRunKey,
    String? consumptionThreadId,
  }) async {
    logInfo(
      'no report published — retrying with forced update_report',
      subDomain: 'execute',
    );
    final forcedToolChoice = forcedToolChoiceFor(
      modelId: modelId,
      toolName: TaskAgentStrategy.reportToolName,
    );
    final reportOnlyTools = tools
        .where((tool) => tool.function.name == TaskAgentStrategy.reportToolName)
        .toList(growable: false);

    try {
      return await conversationRepository.sendMessage(
        conversationId: conversationId,
        message:
            'You did not call `update_report` before stopping. Call it '
            'now. You MUST supply a concise `oneLiner`, a 1-3 sentence '
            '`tldr`, and the full report as `sections`. This is the final '
            'step of the wake and is mandatory — do not respond with '
            'anything else.',
        model: modelId,
        provider: provider,
        inferenceRepo: inferenceRepo,
        tools: reportOnlyTools,
        toolChoice: forcedToolChoice,
        temperature: temperature,
        strategy: strategy,
        consumptionAgentId: consumptionAgentId,
        consumptionTaskId: consumptionTaskId,
        consumptionCategoryId: consumptionCategoryId,
        consumptionWakeRunKey: consumptionWakeRunKey,
        consumptionThreadId: consumptionThreadId,
        rethrowInferenceErrors: true,
        // Its own turn: the wake before it may have used every one.
        turnBudget: 1,
      );
    } catch (e, s) {
      logError(
        'forced update_report retry failed — persisting partial wake',
        error: e,
        stackTrace: s,
      );
      return null;
    }
  }

  // ── Prompt/context delegators ─────────────────────────────────────────────
  // These forward to [_contextBuilder] (or the pure [TaskAgentPromptBuilder]);
  // the execute part keeps calling the private helpers it always has.

  Future<LinkedTaskDirectory> _buildLinkedTasksContext(String taskId) =>
      _contextBuilder.buildLinkedTasksContext(taskId);

  /// The task's pull requests, refreshed for this wake and rendered for the
  /// agent; empty when there are none, or when reading them failed — a wake
  /// never fails for want of them. The refresh runs inside the wake's agent
  /// execution zone, so a changed snapshot it stores notifies the UI only
  /// and cannot wake this agent again.
  Future<String> _buildPullRequestsContext(String taskId) async {
    final service = pullRequestContextService;
    if (service == null) return '';
    try {
      return await service.contextFor(
        taskId,
        audience: PullRequestContextAudience.taskAgent,
      );
    } catch (error, stackTrace) {
      logError(
        'pull request context failed',
        error: error,
        stackTrace: stackTrace,
      );
      return '';
    }
  }

  /// The documents the task held and the user deleted, for the wake's
  /// `## Documents` section only; empty where the documents feature is not
  /// wired or the read failed — the section then lists only the live ones.
  Future<List<TaskDocumentSummary>> _deletedTaskDocuments(
    String taskId,
  ) async {
    final source = taskDocuments;
    if (source == null) return const [];
    try {
      return await source.deletedDocumentsOf(taskId);
    } catch (error, stackTrace) {
      logError(
        'deleted task documents read failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const [];
    }
  }

  /// The task's documents, for the wake's `## Documents` section, the
  /// document tools' gate and the validation of a document write; empty
  /// where the documents feature is not wired or the read failed.
  Future<List<TaskDocumentSummary>> _taskDocumentDirectory(
    String taskId,
  ) async {
    final source = taskDocuments;
    if (source == null) return const [];
    try {
      return await source.documentsOf(taskId);
    } catch (error, stackTrace) {
      logError(
        'task documents read failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const [];
    }
  }

  /// The body of the wake's `## Documents` section: the task's documents
  /// and the ones the user deleted, then the writing skills a proposed
  /// document can be written with. A failed skill read leaves the skills out
  /// for that wake.
  Future<String> _documentsContext(
    List<TaskDocumentSummary> documents,
    List<TaskDocumentSummary> deleted,
  ) async {
    final directory = renderTaskDocumentDirectory(documents, deleted: deleted);
    final library = documentSkills;
    if (taskDocuments == null || library == null) {
      return directory;
    }
    var skills = const <DocumentSkill>[];
    try {
      skills = await library.list();
    } catch (error, stackTrace) {
      logError(
        'document skills read failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
    return [
      directory,
      renderDocumentSkillDirectory(skills),
    ].where((part) => part.isNotEmpty).join('\n\n');
  }

  Future<({List<AttentionRequestEntity> claims, Task? task})>
  _maintainAndLoadAttentionClaims({
    required String agentId,
    required String taskId,
    Task? task,
  }) => _contextBuilder.maintainAndLoadAttentionClaims(
    agentId: agentId,
    taskId: taskId,
    task: task,
  );

  String _buildSystemPrompt(
    AgentTemplateContext ctx, {
    required String modelId,
  }) => TaskAgentPromptBuilder.buildSystemPrompt(
    version: ctx.version,
    soulVersion: ctx.soulVersion,
    modelId: modelId,
  );

  Future<({String text, int? logStart, int? logEnd})> _buildUserMessage({
    required String agentId,
    required bool hasReport,
    required List<RecalledObservation> journalObservations,
    required List<JournalEntity>? linkedEntries,
    required String taskDetails,
    required String projectContextJson,
    required String linkedTasksJson,
    required Set<String> triggerTokens,
    required String taskId,
    ProposalLedger ledger = const ProposalLedger.empty(),
    List<AttentionRequestEntity> attentionClaims = const [],
    Task? task,
    TimeService? timeService,
    String? compactedTaskLog,
    String? categoryKnowledge,
    String? pullRequestsContext,
    String? documentsContext,
    String? peopleContext,
    List<ReportFactDrift> reportFactDrifts = const [],
    List<TaskProjectOption> projectCandidates = const [],
    AgentStateEntity? agentState,
  }) => _contextBuilder.buildUserMessage(
    agentId: agentId,
    hasReport: hasReport,
    journalObservations: journalObservations,
    linkedEntries: linkedEntries,
    taskDetails: taskDetails,
    projectContextJson: projectContextJson,
    linkedTasksJson: linkedTasksJson,
    triggerTokens: triggerTokens,
    taskId: taskId,
    ledger: ledger,
    attentionClaims: attentionClaims,
    task: task,
    timeService: timeService,
    compactedTaskLog: compactedTaskLog,
    categoryKnowledge: categoryKnowledge,
    pullRequestsContext: pullRequestsContext,
    documentsContext: documentsContext,
    peopleContext: peopleContext,
    reportFactDrifts: reportFactDrifts,
    projectCandidates: projectCandidates,
    agentState: agentState,
  );
}
