import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/memory/agent_memory_recall.dart';
import 'package:lotti/features/agents/model/project_agent_report_contract.dart';
import 'package:lotti/features/agents/projection/input_capture.dart';
import 'package:lotti/features/agents/service/agent_log_llm_summarizer.dart';
import 'package:lotti/features/agents/service/agent_template_service.dart';
import 'package:lotti/features/agents/service/project_recommendation_service.dart';
import 'package:lotti/features/agents/service/soul_document_service.dart';
import 'package:lotti/features/agents/service/suggestion_retraction_service.dart';
import 'package:lotti/features/agents/sync/agent_input_capture_service.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/tools/project_tool_definitions.dart';
import 'package:lotti/features/agents/util/agent_error_logging.dart';
import 'package:lotti/features/agents/util/text_utils.dart';
import 'package:lotti/features/agents/wake/project_update_slots.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/agents/workflow/agent_prompt_cache_key.dart';
import 'package:lotti/features/agents/workflow/agent_template_context.dart';
import 'package:lotti/features/agents/workflow/agent_wake_memory.dart';
import 'package:lotti/features/agents/workflow/carrierless_attribution.dart';
import 'package:lotti/features/agents/workflow/deferred_change_items.dart';
import 'package:lotti/features/agents/workflow/episode_paragraph.dart';
import 'package:lotti/features/agents/workflow/project_agent_context_builder.dart';
import 'package:lotti/features/agents/workflow/project_agent_strategy.dart';
import 'package:lotti/features/agents/workflow/project_proposal_reconciler.dart';
import 'package:lotti/features/agents/workflow/prompt_record.dart';
import 'package:lotti/features/agents/workflow/task_source_renderer.dart';
import 'package:lotti/features/agents/workflow/wake_result.dart';
import 'package:lotti/features/agents/workflow/wake_token_usage.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/helpers/profile_automation_resolver.dart';
import 'package:lotti/features/ai/model/inference_usage.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_wrapper.dart';
import 'package:lotti/features/ai/util/image_ai_responses.dart';
import 'package:lotti/features/ai/util/profile_resolver.dart';
import 'package:lotti/features/ai_consumption/service/ai_attribution_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/repositories/task_progress_repository.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:openai_dart/openai_dart.dart';
import 'package:uuid/uuid.dart';

part 'project_agent_execute.dart';

/// Assembles context, runs a conversation, and persists results for a single
/// Project Agent wake cycle.
///
/// Standalone class (no base class, following the `ImproverAgentWorkflow`
/// pattern). Fetches the project entity + linked tasks, builds a system prompt
/// with project context, runs the conversation, and persists report,
/// observations, and state updates.
class ProjectAgentWorkflow with AgentErrorLogging {
  new({
    required this.agentRepository,
    required this.conversationRepository,
    required this.aiConfigRepository,
    required this.cloudInferenceRepository,
    required this.journalRepository,
    required this.taskProgressRepository,
    required this.syncService,
    required this.templateService,
    required this.domainLogger,
    this.soulDocumentService,
    this.onPersistedStateChanged,
    this.inputCaptureService,
    this.logSummarizer,
    this.armProjectUpdate,
    this.categoryProfileLookup,
    this.compactionTailBudgetTokens = 50000,
    this.compactionTailRetainTokens = 20000,
  });

  final AgentRepository agentRepository;
  final AgentSyncService syncService;
  final ConversationRepository conversationRepository;
  final AiConfigRepository aiConfigRepository;
  final CloudInferenceRepository cloudInferenceRepository;
  final JournalRepository journalRepository;
  final TaskProgressRepository taskProgressRepository;
  final AgentTemplateService templateService;
  final SoulDocumentService? soulDocumentService;
  @override
  final DomainLogger domainLogger;

  @override
  LogDomain get errorLogDomain => LogDomain.agentWorkflow;
  final void Function(String agentId)? onPersistedStateChanged;

  /// Captures the wake's project-linked journal entries into the agent's
  /// append-only log (ADR 0020).
  final AgentInputCaptureService? inputCaptureService;

  /// LLM edge for compaction folds (ADR 0017).
  final AgentLogLlmSummarizer? logSummarizer;

  /// A category's current default profile, so an agent that follows its
  /// category runs on what the category names today.
  final CategoryProfileLookup? categoryProfileLookup;

  /// Arms the agent's next update slot when its report is still stale and
  /// automatic updates are on (`ProjectUpdateCadence.arm`). Called after a
  /// run, successful or not; arming is inert and idempotent.
  final Future<void> Function(String agentId)? armProjectUpdate;

  /// Compaction watermarks — see `TaskAgentWorkflow` for the rationale.
  final int compactionTailBudgetTokens;
  final int compactionTailRetainTokens;

  static const _uuid = Uuid();

  /// Prompt/context assembly collaborator. Reads from the injected
  /// repositories and builds prompt strings / context objects; the workflow
  /// delegates to it (see the `_build*` / `_resolve*` helpers below).
  late final ProjectAgentContextBuilder _contextBuilder =
      ProjectAgentContextBuilder(
        agentRepository: agentRepository,
        journalRepository: journalRepository,
        taskProgressRepository: taskProgressRepository,
        logError: logError,
      );

  /// Execute a full wake cycle for the given project agent.
  Future<WakeResult> execute({
    required AgentIdentityEntity agentIdentity,
    required String runKey,
    required Set<String> triggerTokens,
    required String threadId,
  }) async {
    try {
      return await executeImpl(
        agentIdentity: agentIdentity,
        runKey: runKey,
        triggerTokens: triggerTokens,
        threadId: threadId,
      );
    } catch (error, stackTrace) {
      return _handleWakeFailure(
        agentIdentity: agentIdentity,
        runKey: runKey,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  /// Arms the next update slot, containing a failure: a missed arm delays
  /// the next update, it must not fail the run that already happened.
  Future<void> _armNextUpdate(String agentId) async {
    final arm = armProjectUpdate;
    if (arm == null) return;
    try {
      await arm(agentId);
    } catch (error, stackTrace) {
      logError(
        'failed to arm the next update slot',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Records one failed attempt; the report stays stale, so the next update
  /// slot retries it — once per slot, within the daily budget, never on every
  /// scheduler scan.
  ///
  /// This is shared by inference failures inside [executeImpl] and setup
  /// failures caught by [execute].
  Future<WakeResult> _handleWakeFailure({
    required AgentIdentityEntity agentIdentity,
    required String runKey,
    required Object error,
    required StackTrace stackTrace,
  }) async {
    logError('wake failed', error: error, stackTrace: stackTrace);

    await finalizeCarrierlessAgentAttribution(
      runKey: runKey,
      logger: this,
      status: AiWorkStatus.failed,
      errorCode: error.runtimeType.toString(),
      errorSummary: error.toString(),
    );

    try {
      final failureAt = clock.now();
      var persistedFailure = false;
      await syncService.runInTransaction(() async {
        final latestState = await agentRepository.getAgentState(
          agentIdentity.agentId,
        );
        if (latestState == null) return;
        await syncService.upsertEntity(
          latestState.copyWith(
            updatedAt: failureAt,
            consecutiveFailureCount: latestState.consecutiveFailureCount + 1,
          ),
        );
        persistedFailure = true;
      });
      if (persistedFailure) {
        onPersistedStateChanged?.call(agentIdentity.agentId);
      }
      await _armNextUpdate(agentIdentity.agentId);
    } catch (stateError, stateStackTrace) {
      logError(
        'failed to update failure count',
        error: stateError,
        stackTrace: stateStackTrace,
      );
    }

    return WakeResult.failed(kind: 'Project agent', error: error);
  }

  // ── Prompt/context delegators ─────────────────────────────────────────────
  // These forward to [_contextBuilder]; the execute part keeps calling the
  // private helpers it always has.

  String _buildSystemPrompt(AgentTemplateContext? ctx) =>
      _contextBuilder.buildSystemPrompt(
        version: ctx?.version,
        soulVersion: ctx?.soulVersion,
      );

  ({String text, int? logStart, int? logEnd}) _buildUserMessage({
    required JournalEntity projectEntity,
    required AgentReportEntity? lastReport,
    required List<RecalledObservation> observations,
    required String linkedTasksContext,
    required String finishedContext,
    required Set<String> triggerTokens,
    required ProposalLedger ledger,
    String? compactedLog,
    List<RenderedSource> projectEntries = const [],
  }) => _contextBuilder.buildUserMessage(
    projectEntity: projectEntity,
    lastReport: lastReport,
    observations: observations,
    linkedTasksContext: linkedTasksContext,
    finishedContext: finishedContext,
    triggerTokens: triggerTokens,
    compactedLog: compactedLog,
    projectEntries: projectEntries,
    ledger: ledger,
  );

  /// The journal entries linked straight to [project], rendered as the log
  /// shows them: text, audio transcripts, and each image with its AI
  /// analyses (fetched in bulk, as the task agent does). A private one stays
  /// out of what is written about a project that is not. Null when they could
  /// not be read.
  ///
  /// `complete` is false when the analyses could not be read: the sources
  /// then lack them, which is fine to show but must not be captured — a
  /// capture is a full snapshot, so the missing analyses would be retracted
  /// from the log on a passing read failure.
  Future<({List<RenderedSource> sources, bool complete})?>
  _renderProjectEntries(JournalEntity project) async {
    try {
      final linked = [
        for (final entry in await journalRepository.getLinkedEntities(
          linkedTo: project.meta.id,
        ))
          if ((project.meta.private ?? false) || !(entry.meta.private ?? false))
            entry,
      ];
      var analyses = const <String, List<AiResponseEntry>>{};
      var complete = true;
      try {
        analyses = await fetchAiResponsesForImages(
          getBulkLinkedEntities: journalRepository.getBulkLinkedEntities,
          linkedEntities: linked,
        );
        if (!(project.meta.private ?? false)) {
          analyses = {
            for (final MapEntry(:key, :value) in analyses.entries)
              key: [
                for (final it in value)
                  if (!(it.meta.private ?? false)) it,
              ],
          };
        }
      } catch (e) {
        complete = false;
        logError('failed to fetch image AI responses for capture', error: e);
      }
      return (
        sources: renderTaskSources(linked, aiResponsesByEntryId: analyses),
        complete: complete,
      );
    } catch (e) {
      logError('failed to render project entries', error: e);
      return null;
    }
  }

  /// Whether what the agent remembers of [project], which others may read, can
  /// hold something private, shown right now or hidden: an entry that is linked,
  /// an event of its tasks, somebody who was at one of its events, or anything
  /// it captured before, the analysis of a photo included. What was taken off or
  /// deleted is what it was; once it is purged nothing says so, and it counts
  /// too. So does what cannot be read.
  Future<bool> _mayRememberPrivate(
    String agentId,
    JournalEntity project,
  ) async {
    if (project.meta.private ?? false) return false;
    final read = journalRepository.getJournalEntitiesByIdsIncludingDeleted;
    final links = journalRepository.getLinksIncludingRemoved;
    bool isPrivate(JournalEntity entry) =>
        (entry.meta.private ?? false) || entry.isPurgedTombstone;
    bool anyPrivate(Set<String> ids, List<JournalEntity> entries) =>
        entries.length < ids.length || entries.any(isPrivate);
    try {
      final told = {
        for (final link in await links({project.meta.id}))
          if (link.fromId == project.meta.id)
            link.toId
          else if (link is BasicLink)
            link.fromId,
        for (final link in await agentRepository.getLinksFrom(agentId))
          if (link is MessagePayloadLink) ?link.contentEntryId,
      };
      final entries = await read(told);
      if (anyPrivate(told, entries)) return true;

      final onTasks = {
        for (final link in await links({
          for (final task in entries.whereType<Task>()) task.meta.id,
        }))
          if (link is BasicLink) ...[link.fromId, link.toId],
      };
      // A purged event is a plain entry. A note on a task is not told.
      final onTasksRead = await read(onTasks);
      final events = {
        for (final entry in [...entries, ...onTasksRead])
          if (entry is JournalEvent) entry.meta.id,
      };
      if (onTasksRead.length < onTasks.length ||
          onTasksRead.any(
            (it) =>
                it is JournalEvent && isPrivate(it) ||
                it is JournalEntry && it.isPurgedTombstone,
          )) {
        return true;
      }

      final people = {
        for (final link in await links(events))
          if (link is RelationshipLink) link.fromId,
      };
      return anyPrivate(people, await read(people));
    } catch (e) {
      logError('failed to look for private project entries', error: e);
      return true;
    }
  }

  List<Tool> _buildToolDefinitions({
    required bool hasOpenProposals,
    required bool hasFoldedHistory,
  }) => _contextBuilder.buildToolDefinitions(
    hasOpenProposals: hasOpenProposals,
    hasFoldedHistory: hasFoldedHistory,
  );

  /// Reads every proposal this agent has open on [projectId], plus the recent
  /// verdicts, so the wake can list them in the prompt and refuse to write a
  /// duplicate. A failed read is non-fatal: the wake proceeds without the
  /// guard rather than not running at all.
  Future<ProposalLedger> _loadProposalLedger({
    required String agentId,
    required String projectId,
  }) async {
    try {
      return await agentRepository.getProposalLedger(
        agentId,
        taskId: projectId,
      );
    } catch (error, stackTrace) {
      logError(
        'failed to load the proposal ledger',
        error: error,
        stackTrace: stackTrace,
      );
      return const ProposalLedger.empty();
    }
  }

  /// Builds a user-readable summary for a deferred tool call.
  static String _buildHumanSummary(
    String toolName,
    Map<String, dynamic> args,
  ) {
    switch (toolName) {
      case ProjectAgentToolNames.updateProjectStatus:
        final status = args['status'] ?? 'unknown';
        return 'Update project status to $status';
      case ProjectAgentToolNames.createTask:
        final title = args['title'] ?? 'untitled';
        return 'Create task: $title';
      default:
        return 'Deferred: $toolName';
    }
  }
}
