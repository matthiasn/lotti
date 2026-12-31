import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_report_section.dart';
import 'package:lotti/classes/agents/retired_tool_calls.dart';
import 'package:lotti/classes/directed_relation.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/agents/memory/agent_memory_recall.dart';
import 'package:lotti/features/agents/model/observation_record.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/agents/service/suggestion_retraction_service.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/time_entry_datetime.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/agents/tools/task_agent_staged_tool_exposure.dart';
import 'package:lotti/features/agents/tools/task_project_create_handler.dart';
import 'package:lotti/features/agents/tools/tool_result_pager.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/agents/workflow/change_proposal_filter.dart';
import 'package:lotti/features/agents/workflow/change_set_builder.dart';
import 'package:lotti/features/agents/workflow/related_task_lookup.dart';
import 'package:lotti/features/agents/workflow/task_agent_report_editor.dart';
import 'package:lotti/features/agents/workflow/task_document_context.dart';
import 'package:lotti/features/agents/workflow/task_observation_contract.dart';
import 'package:lotti/features/agents/workflow/task_project_options.dart';
import 'package:lotti/features/agents/workflow/task_pull_request_candidates.dart';
import 'package:lotti/features/agents/workflow/task_words.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:openai_dart/openai_dart.dart';
import 'package:uuid/uuid.dart';

export 'package:lotti/features/agents/model/observation_record.dart'
    show ObservationRecord;

part 'task_agent_change_handlers.dart';
part 'task_agent_document_handlers.dart';
part 'task_agent_language_check.dart';
part 'task_agent_tool_handlers.dart';

/// Callback that resolves a journal entity's category ID from its entity ID.
typedef ResolveCategoryId = Future<String?> Function(String entityId);

/// Callback that reads the current vector clock of a journal entity.
typedef ReadVectorClock = Future<VectorClock?> Function(String entityId);

/// Callback that executes a tool handler and returns a [ToolExecutionResult].
///
/// The callback receives the tool name, decoded arguments map, and the
/// [ConversationManager] (so the handler can add tool responses to the
/// conversation history). It must return a [ToolExecutionResult] with at
/// minimum the [ToolExecutionResult.success] and [ToolExecutionResult.output]
/// fields populated.
typedef ExecuteToolHandler = Future<ToolExecutionResult> Function(
  String toolName,
  Map<String, dynamic> args,
  ConversationManager manager,
);

/// [ConversationStrategy] implementation for the Task Agent.
///
/// Dispatches tool calls to existing journal-domain handlers wrapped by
/// [AgentToolExecutor] for category enforcement, audit logging, and
/// self-notification suppression. Two tools are handled locally:
///
/// - `update_report` — the LLM publishes its report via this tool call;
///   the markdown is accumulated and retrieved via [extractReportContent].
///   The compact subtitle/tagline is retrieved via [extractReportOneLiner].
/// - `record_observations` — private notes for future wakes; accumulated
///   and retrieved via [extractObservations].
/// - `flag_unmet_request` — the agent's "I could not do what you asked",
///   retrieved via [extractUnmetRequestReason]; its details join the
///   observations as a critical grievance.
///
/// Each message (assistant response, tool call, tool result) is persisted to
/// `agent.sqlite` as an [AgentMessageEntity].
///
/// After the conversation completes, callers use [extractReportContent] and
/// [extractObservations] to obtain the LLM's output. The final assistant text
/// response (which may contain `<think>` tags or other reasoning) is captured
/// separately via [recordFinalResponse] and can be persisted as a thought.
class TaskAgentStrategy extends ConversationStrategy {
  new({
    required this.executor,
    required this.syncService,
    required this._domainLogger,
    required this.agentId,
    required this.threadId,
    required this.runKey,
    required this.taskId,
    required this.resolveCategoryId,
    required this.readVectorClock,
    required this.executeToolHandler,
    this.changeSetBuilder,
    this.retractionService,
    this.resolveTaskMetadata,
    this.resolveTaskWords,
    this.relatedTasks,
    this.memoryRecall,
    this.resolveEditableTimeEntryIds,
    this.resolveRunningTimerId,
    this.resolveTimeEntryFields,
    this.resolveLinkableTaskTitle,
    this.resolveExistingTaskRelations,
    this.resolveCategoryProjects,
    this.resolveUnlinkedPullRequests,
    this.refreshLinkedPullRequests,
    this.taskDocuments = const [],
    this.readTaskDocument,
    this.documentSkills,
    this.profile,
    this.flushChangeSet,
    this.stagedToolExposure,
    this.priorObservationTexts = const [],
  });

  /// The texts of the agent's recent observations, which a new note may not
  /// repeat (see `applyTaskObservationContract`).
  final List<String> priorObservationTexts;

  /// The [AgentToolExecutor] that wraps handler calls with enforcement and
  /// audit logging.
  final AgentToolExecutor executor;

  /// Sync-aware write service for persisting messages. All writes go through
  /// this so they are automatically enqueued for cross-device sync.
  final AgentSyncService syncService;

  /// Structured logger for tool-call processing and its failures.
  final DomainLogger _domainLogger;

  /// The agent's stable ID.
  final String agentId;

  /// The conversation thread ID for the current wake.
  final String threadId;

  /// The run key for the current wake cycle.
  final String runKey;

  /// The journal-domain task ID this agent is working on.
  final String taskId;

  /// Resolves a journal entity's category ID.
  final ResolveCategoryId resolveCategoryId;

  /// Reads the current vector clock of a journal entity.
  final ReadVectorClock readVectorClock;

  /// Executes a named tool handler with arguments.
  final ExecuteToolHandler executeToolHandler;

  /// Optional builder for accumulating deferred tool calls into a change set.
  ///
  /// When provided, tools listed in [AgentToolRegistry.deferredTools] are
  /// routed to the builder instead of being executed immediately. The change
  /// set is persisted incrementally via [flushChangeSet], and a final time at
  /// the end of the wake.
  final ChangeSetBuilder? changeSetBuilder;

  /// Persists whatever [changeSetBuilder] has staged so far.
  ///
  /// Called at every turn boundary that queued a proposal, so the user sees
  /// suggestions while the agent is still working instead of waiting for the
  /// report turn, its forced retry and any report-editor pass to finish
  /// first — the wake's remaining round trips are the bulk of its latency.
  /// Left unset by callers that want the end-of-wake write only.
  final Future<void> Function()? flushChangeSet;

  /// Optional service for handling agent-autonomous `retract_suggestions`
  /// tool calls. When omitted, the tool call is rejected with an error
  /// response — retraction is always available to the LLM as part of the
  /// task-agent tool surface, but tests / specialized strategies may elect
  /// to leave the wiring off.
  final SuggestionRetractionService? retractionService;

  /// Optional resolver for the current task metadata. Used to detect and
  /// suppress redundant non-batch tool proposals (e.g. setting priority to
  /// the value it already has), and to record the value a field proposal
  /// was made against (`ChangeItem.base`).
  final ResolveTaskMetadata? resolveTaskMetadata;

  /// Optional resolver for what the user said and wrote for this task. When
  /// provided, a first `set_task_language` that contradicts it is sent back
  /// once, with the text written along with it ([TaskWords.objectionTo]).
  final Future<TaskWords> Function()? resolveTaskWords;

  /// What `find_related_tasks`, `get_task_tldr` and `get_task_report` read,
  /// for this wake: the linked tasks the wake shows, and the search where it
  /// can run. Null leaves all three answering that they are not available.
  final RelatedTaskLookup? relatedTasks;

  /// What `search_memory` reads for this wake: the agent's own log, folded
  /// entries included. Null leaves the tool answering that it is not
  /// available.
  final AgentMemoryRecall? memoryRecall;

  /// Optional resolver for the set of time-entry ids linked to this task,
  /// the running timer's included — the only ids `update_time_entry` may
  /// target. When provided, an `entryId` outside this set is rejected as a
  /// hallucinated id rather than queued as a proposal that could not be
  /// applied. A transient resolver failure keeps the proposal (we cannot prove
  /// the id is fake).
  final Future<Set<String>> Function()? resolveEditableTimeEntryIds;

  /// Optional resolver for the id of the timer currently running for THIS
  /// task, or null when no such timer is running. When provided, an
  /// `update_time_entry` that would move that timer's start or end is
  /// rejected: only its text can change while it runs.
  final Future<String?> Function()? resolveRunningTimerId;

  /// Optional resolver for the fields an `update_time_entry` sets on the
  /// entry with the given id (`timeEntryFields`), or null when it is not a
  /// time entry. When provided, the proposal records the fields it changes
  /// as they are now (`ChangeItem.targetBase`), so a late second
  /// application cannot overwrite an edit made after the first (ADR 0097).
  final Future<Map<String, Object?>?> Function(String entryId)?
  resolveTimeEntryFields;

  /// Optional resolver mapping a task id to its title, or null when the id
  /// does not resolve to a live task. When provided, a `link_task` proposal
  /// naming an unresolvable `targetTaskId` is rejected as a hallucinated id
  /// rather than queued. A transient resolver failure keeps the proposal
  /// (we cannot prove the id is fake).
  final Future<String?> Function(String taskId)? resolveLinkableTaskTitle;

  /// Optional resolver for the canonical `'fromId|toId|DbType'` triples of
  /// every live link touching the current task. When provided, a `link_task`
  /// proposal for a relationship that already exists is suppressed instead of
  /// queued as a no-op the user would have to review.
  final Future<Set<String>> Function()? resolveExistingTaskRelations;

  /// Optional resolver for the projects of the task's category. Backs the
  /// read-only `get_category_projects` tool, and validates `set_task_project`:
  /// a project outside this list is rejected as a hallucinated id, and the
  /// task's current project is suppressed as a no-op. A transient resolver
  /// failure keeps the proposal (we cannot prove the id is fake).
  final Future<List<TaskProjectOption>> Function()? resolveCategoryProjects;

  /// Optional resolver for the task's unlinked pull requests, ranked against
  /// the task. Backs the read-only `get_unlinked_pull_requests` tool and
  /// validates `link_pull_request`: a number outside the listing is rejected
  /// as linked by now, closed or invented. Memoised by the caller, so the
  /// read and the validation ask GitHub once per wake.
  final Future<TaskPullRequestListing> Function()? resolveUnlinkedPullRequests;

  /// Optional reader of the task's linked pull requests, the ones not yet
  /// merged read from GitHub again now. Backs `refresh_pull_requests`.
  final Future<String> Function()? refreshLinkedPullRequests;

  /// The task's documents as the wake listed them in `## Documents`. Validates
  /// `write_document_version`.
  final List<TaskDocumentSummary> taskDocuments;

  /// Reads a document's current text for `read_document`; null where the
  /// documents feature is not wired.
  final Future<TaskDocumentText?> Function(String documentId)? readTaskDocument;

  /// The writing skills `propose_document` names, and whose current
  /// instructions `read_document` returns with a skill-written version.
  final DocumentSkillLibrary? documentSkills;

  /// The inference profile the wake resolved, stamped on a proposed
  /// document so its Generate defaults to that profile's high-end model;
  /// null when none resolved.
  final ResolvedProfile? profile;

  String? _reportContent;
  List<AgentReportSection> _reportSections = const [];
  String? _reportTldr;
  String? _reportOneLiner;
  String? _finalResponse;
  final _observations = <ObservationRecord>[];
  String? _unmetRequestReason;
  final _successfulMutations = <TaskAgentMutationRecord>[];
  TaskMetadataSnapshot? _cachedTaskMetadata;

  /// The languages sent back for contradicting the user's words.
  final _questionedLanguages = <String>{};
  bool _taskMetadataResolved = false;

  /// Tracks deferred tool names that have already been successfully queued
  /// in this wake. Prevents smaller models from burning all turns on a
  /// single tool (e.g. calling `set_task_title` 4 times).
  final _usedDeferredTools = <String>{};

  final _pages = ToolResultPager();

  /// The version each document read in this wake showed (null for one with
  /// no text yet): what a version written afterwards is written over.
  final _readDocumentVersions = <String, String?>{};

  /// The documents this wake wrote a version of, and the new ones it
  /// created, so a repeated call writes nothing twice.
  final _writtenDocuments = <String>{};

  /// Retractions the agent requested via `retract_suggestions` this wake.
  ///
  /// They are validated immediately (so the LLM gets accurate per-entry
  /// feedback) but their persistence is deferred to the end of the wake, after
  /// the last proposal flush — otherwise the suggestion list flashes empty
  /// between a mid-wake retraction write and the proposals that replace it.
  /// Applied by the workflow via [SuggestionRetractionService.applyStaged].
  final _stagedRetractions = <StagedRetraction>[];

  /// Target item keys (`'<changeSetId>:<itemIndex>'`) already staged this wake,
  /// so repeated `retract_suggestions` calls don't stage the same item twice
  /// (nothing is persisted between calls, so the item still reads as pending).
  final _stagedRetractionKeys = <String>{};

  /// Per-turn tool exposure for this wake, or null to advertise one fixed list.
  ///
  /// Opt-in so the shipped behaviour is unchanged until a measurement earns the
  /// switch.
  final TaskAgentStagedToolExposure? stagedToolExposure;

  @override
  List<Tool>? toolsForTurn({
    required int turnIndex,
    required ConversationManager manager,
  }) => stagedToolExposure?.toolsForTurn(turnIndex);

  static const _uuid = Uuid();

  /// Tool name for the report publishing tool.
  static const String reportToolName = TaskAgentToolNames.updateReport;

  /// Tool name for the observation recording tool.
  static const String observationToolName =
      TaskAgentToolNames.recordObservations;

  /// Tool name for the agent's "I could not do what you asked" flag.
  static const String unmetRequestToolName =
      TaskAgentToolNames.flagUnmetRequest;

  /// Tool name for the read-only related-task search.
  static const String findRelatedTasksToolName =
      TaskAgentToolNames.findRelatedTasks;

  /// Tool name for the read-only TL;DR of a linked or found task.
  static const String taskTldrToolName = TaskAgentToolNames.getTaskTldr;

  /// Tool name for the read-only full report of a linked or found task.
  static const String taskReportToolName = TaskAgentToolNames.getTaskReport;

  /// Tool name for the read-only category-projects tool.
  static const String categoryProjectsToolName =
      TaskAgentToolNames.getCategoryProjects;

  /// Tool name for the agent-autonomous retraction tool.
  static const String retractSuggestionsToolName =
      TaskAgentToolNames.retractSuggestions;

  @override
  Future<ConversationAction> processToolCalls({
    required List<ToolCall> toolCalls,
    required ConversationManager manager,
  }) async {
    // Persist the assistant message (the one that requested tool calls).
    await _recordAssistantMessage(toolCalls: toolCalls);

    // Fingerprints, not a count: `addItem` drops an earlier
    // `update_time_entry` proposal for the same entry when a later turn
    // revises it, so a turn that replaces one leaves the length unchanged. A
    // count-based trigger would skip the flush and leave the stale action on
    // screen — confirmable — for the rest of the wake.
    final stagedBeforeTurn = changeSetBuilder?.proposedFingerprints ?? const {};

    final languageObjection = await _objectionToTurn(toolCalls);

    for (final call in toolCalls) {
      final rawToolName = call.function.name;

      Map<String, dynamic> parsedArgs;
      try {
        parsedArgs = parseToolArguments(call.function.arguments);
      } catch (e) {
        final rawBytes = utf8.encode(call.function.arguments).length;
        // Malformed arguments are a routine model hiccup, answered with a
        // rejection below — not an app fault for the error log.
        _domainLogger.log(
          LogDomain.agentWorkflow,
          'Failed to parse tool call arguments for $rawToolName '
          '(rawBytes=$rawBytes, errorType=${e.runtimeType})',
          subDomain: 'TaskAgentStrategy',
          level: InsightLevel.warn,
        );
        final errorMsg =
            'Error: invalid arguments format — expected a JSON object. '
            'Detail: ${e.runtimeType}';
        manager.addToolResponse(toolCallId: call.id, response: errorMsg);
        await _recordToolResultMessage(
          toolName: rawToolName,
          errorMessage: errorMsg,
        );
        continue;
      }

      // Normalise the near-miss tool name and any double-encoded collection
      // argument here, at the single entry point, rather than in the
      // dispatcher alone. Every decision below keys off these two values —
      // deferred routing, single-use bookkeeping, batch explosion, the
      // proposal queued for the user — and an alias that reaches them
      // unresolved is not merely dropped: it misses
      // [AgentToolRegistry.deferredTools], falls through to the executor, and
      // applies a change the user never confirmed. Normalising once here is
      // what makes the alias a true synonym rather than a second, autonomous
      // spelling of a confirmable tool.
      //
      // A retired tool name is rewritten here for the same reason: a model
      // echoing `update_running_timer` from an old open proposal must still
      // land in the change set, never in the executor.
      final resolved = upgradeRetiredTaskAgentToolCall(
        resolveTaskAgentToolAlias(rawToolName),
        decodeStringifiedJsonArguments(parsedArgs),
      );
      final toolName = resolved.toolName;
      final args = wrapFlatCreateTimeEntryCall(toolName, resolved.args);
      if (toolName != rawToolName) {
        _domainLogger.log(
          LogDomain.agentWorkflow,
          'Resolved tool alias $rawToolName -> $toolName',
          subDomain: 'TaskAgentStrategy',
        );
      }

      final argsBytes = utf8.encode(jsonEncode(args)).length;
      _domainLogger.log(
        LogDomain.agentWorkflow,
        'Processing tool call: $toolName ($argsBytes bytes)',
        subDomain: 'TaskAgentStrategy',
      );

      final sentBack = languageObjection?.answerTo(toolName, args);
      if (sentBack != null) {
        await _recordActionMessage(toolName: toolName, args: args);
        manager.addToolResponse(toolCallId: call.id, response: sentBack);
        await _recordToolResultMessage(
          toolName: toolName,
          errorMessage: sentBack,
        );
        continue;
      }

      // Handle update_report and record_observations locally — they don't
      // modify journal entities so they don't need category enforcement,
      // but we still persist audit messages for completeness.
      if (toolName == reportToolName) {
        await _recordActionMessage(toolName: toolName, args: args);
        await _handleUpdateReport(args, call.id, manager);
        continue;
      }
      if (toolName == observationToolName) {
        await _recordActionMessage(toolName: toolName, args: args);
        await _handleRecordObservations(args, call.id, manager);
        continue;
      }
      if (toolName == unmetRequestToolName) {
        await _recordActionMessage(toolName: toolName, args: args);
        await _handleFlagUnmetRequest(args, call.id, manager);
        continue;
      }
      if (toolName == findRelatedTasksToolName) {
        await _recordActionMessage(toolName: toolName, args: args);
        await _handleFindRelatedTasks(args, call.id, manager);
        continue;
      }
      if (toolName == TaskAgentToolNames.searchMemory) {
        await _recordActionMessage(toolName: toolName, args: args);
        await _handleSearchMemory(args, call.id, manager);
        continue;
      }
      if (toolName == taskTldrToolName || toolName == taskReportToolName) {
        await _recordActionMessage(toolName: toolName, args: args);
        await _handleOtherTaskRead(
          args,
          call.id,
          manager,
          fullReport: toolName == taskReportToolName,
        );
        continue;
      }
      if (toolName == categoryProjectsToolName) {
        await _recordActionMessage(toolName: toolName, args: args);
        await _handleCategoryProjects(call.id, manager);
        continue;
      }
      if (toolName == TaskAgentToolNames.getUnlinkedPullRequests ||
          toolName == TaskAgentToolNames.refreshPullRequests) {
        await _recordActionMessage(toolName: toolName, args: args);
        await _handlePullRequestRead(toolName, call.id, manager);
        continue;
      }
      if (toolName == TaskAgentToolNames.readDocument) {
        await _recordActionMessage(toolName: toolName, args: args);
        await _handleReadDocument(args, call.id, manager);
        continue;
      }
      if (toolName == TaskAgentToolNames.writeDocumentVersion) {
        await _handleWriteDocumentVersion(args, call.id, manager);
        continue;
      }
      if (toolName == retractSuggestionsToolName) {
        await _recordActionMessage(toolName: toolName, args: args);
        await _handleRetractSuggestions(args, call.id, manager);
        continue;
      }

      // Initial-title carve-out: when the task has no title yet, apply
      // set_task_title immediately rather than queuing it for user
      // confirmation. The "empty item in the list until I confirm"
      // friction the user sees during dictation goes away, and title
      // renames on existing tasks still flow through the deferred path
      // below (existing redundancy filters in ChangeProposalFilter also
      // still apply once a title is present).
      //
      // The language carve-out mirrors the same logic: the very first
      // `set_task_language` on a task with no language yet is applied
      // immediately, while language changes on tasks that already have
      // one continue to require user confirmation.
      final canUseInitialAutoApply = !_usedDeferredTools.contains(toolName);
      final autoApplyInitial =
          canUseInitialAutoApply &&
          ((toolName == TaskAgentToolNames.setTaskTitle &&
                  await _shouldAutoApplyInitialField((s) => s.title)) ||
              (toolName == TaskAgentToolNames.setTaskLanguage &&
                  await _shouldAutoApplyInitialField((s) => s.languageCode)));
      if (autoApplyInitial) {
        await _recordActionMessage(toolName: toolName, args: args);
        final result = await executor.execute(
          toolName: toolName,
          args: args,
          targetEntityId: taskId,
          resolveCategoryId: resolveCategoryId,
          executeHandler: () => executeToolHandler(toolName, args, manager),
          readVectorClock: readVectorClock,
        );
        // The initial-field shortcut is still an autonomous write. If the
        // category policy blocks it, keep the user path alive by converting
        // the same tool call into the normal confirmable proposal.
        final policyFallbackBuilder = changeSetBuilder;
        if (result.policyDenied &&
            policyFallbackBuilder != null &&
            AgentToolRegistry.deferredTools.contains(toolName)) {
          final csBuilder = policyFallbackBuilder;
          _taskMetadataResolved = false;
          _cachedTaskMetadata = null;
          final itemCountBefore = csBuilder.items.length;
          final response = await _addToChangeSet(csBuilder, toolName, args);
          if (csBuilder.items.length > itemCountBefore) {
            _usedDeferredTools.add(toolName);
            _recordSuccessfulChangeSetMutations(csBuilder, itemCountBefore);
          }
          manager.addToolResponse(toolCallId: call.id, response: response);
          await _recordToolResultMessage(toolName: toolName);
          continue;
        }
        manager.addToolResponse(toolCallId: call.id, response: result.output);
        if (result.success) {
          // The field is now populated. Prevent a repeat call to the
          // same tool in the same wake from auto-applying over it
          // (smaller models frequently emit duplicate tool calls), and
          // invalidate the cached metadata so later redundancy checks
          // see fresh state.
          _usedDeferredTools.add(toolName);
          _taskMetadataResolved = false;
          _cachedTaskMetadata = null;
          _recordSuccessfulMutation(toolName, args);
        }
        continue;
      }

      // Route deferred tools to the change set builder when available.
      final csBuilder = changeSetBuilder;
      if (csBuilder != null &&
          AgentToolRegistry.deferredTools.contains(toolName)) {
        // Reject repeat calls to the same single-use deferred tool name
        // (even with different args); see
        // [AgentToolRegistry.repeatableDeferredTools] for the tools exempt.
        final isSingleUse = !AgentToolRegistry.repeatableDeferredTools.contains(
          toolName,
        );
        if (isSingleUse && _usedDeferredTools.contains(toolName)) {
          await _recordActionMessage(toolName: toolName, args: args);
          final errorResponse =
              'ERROR: $toolName was already called this session. '
              'You MUST NOT call the same tool twice. '
              'Use a DIFFERENT tool, call update_report if the report needs '
              'updating, or finish with a brief plain-text note.';
          manager.addToolResponse(
            toolCallId: call.id,
            response: errorResponse,
          );
          await _recordToolResultMessage(
            toolName: toolName,
            errorMessage: errorResponse,
          );
          continue;
        }

        await _recordActionMessage(toolName: toolName, args: args);
        final itemCountBefore = csBuilder.items.length;
        final response = await _addToChangeSet(csBuilder, toolName, args);
        // Only mark as used when an item was actually queued. If metadata
        // redundancy or dedup skipped it, allow the model to retry with
        // different args.
        if (csBuilder.items.length > itemCountBefore) {
          if (isSingleUse) {
            _usedDeferredTools.add(toolName);
          }
          _recordSuccessfulChangeSetMutations(csBuilder, itemCountBefore);
        }
        manager.addToolResponse(
          toolCallId: call.id,
          response: response,
        );
        continue;
      }

      // Delegate to the executor which handles category enforcement, audit
      // logging, saga tracking, and vector-clock capture.
      final result = await executor.execute(
        toolName: toolName,
        args: args,
        targetEntityId: taskId,
        resolveCategoryId: resolveCategoryId,
        executeHandler: () => executeToolHandler(toolName, args, manager),
        readVectorClock: readVectorClock,
      );

      // Feed the result back to the conversation so the LLM sees it on
      // the next turn.
      manager.addToolResponse(
        toolCallId: call.id,
        response: result.output,
      );
      if (result.success) {
        _recordSuccessfulMutation(toolName, args);
      }
    }

    // Surface whatever this turn proposed before spending another round trip
    // on the report. A failure here is not fatal: the builder only advances
    // its flushed watermark on a successful write, so the items stay staged
    // and the end-of-wake build picks them up.
    final stagedAfterTurn =
        changeSetBuilder?.proposedFingerprints ?? const <String>{};
    if (changeSetBuilder != null &&
        !stagedBeforeTurn.containsAll(stagedAfterTurn)) {
      try {
        await flushChangeSet?.call();
      } catch (e, s) {
        _domainLogger.error(
          LogDomain.agentWorkflow,
          e,
          stackTrace: s,
          subDomain: 'TaskAgentStrategy',
          message:
              'Incremental change-set flush failed; deferring to end of wake',
        );
      }
    }

    // After processing all tool calls, let the conversation loop continue
    // so the LLM can inspect results and either call more tools or produce
    // its final response.
    return ConversationAction.continueConversation;
  }

  @override
  bool shouldContinue(ConversationManager manager) {
    return manager.canContinue();
  }

  @override
  String? getContinuationPrompt(ConversationManager manager) {
    if (_reportContent != null) {
      // Report already submitted — no further turns needed.
      return null;
    }
    // The report is conditional (a projection of the log, not per-wake
    // ceremony): updating it is only warranted on material change. A
    // plain-text reply ends the wake naturally.
    return 'Continue. If you have finished your analysis, call '
        '`update_report` with the full updated report if it would '
        'materially change; otherwise finish with a brief plain-text note '
        'of what you did.';
  }

  /// Called by the workflow after the conversation loop finishes to capture
  /// the assistant's final text response (for thought persistence).
  void recordFinalResponse(String? content) {
    if (content != null && content.isNotEmpty) {
      _finalResponse = content;
    }
  }

  /// Returns the raw final assistant response for thought persistence.
  ///
  /// This may contain `<think>` tags or other reasoning — it is NOT the
  /// report. The report is captured via the `update_report` tool call.
  String? get finalResponse => _finalResponse;

  /// Extracts the report content published via the `update_report` tool call.
  ///
  /// Returns the markdown string, or empty string if the LLM never called
  /// `update_report`.
  String extractReportContent() => _reportContent ?? '';

  /// The sections published via the `update_report` tool call; empty when
  /// the model wrote Markdown or never called it.
  List<AgentReportSection> extractReportSections() => _reportSections;

  /// Extracts the TLDR published via the `update_report` tool call.
  ///
  /// Returns `null` if the LLM did not provide a TLDR.
  String? extractReportTldr() => _reportTldr;

  /// Extracts the compact one-liner published via the `update_report` tool
  /// call.
  ///
  /// Returns `null` if the LLM did not provide a one-liner.
  String? extractReportOneLiner() => _reportOneLiner;

  /// Returns observations accumulated from `record_observations` tool calls.
  ///
  /// The LLM calls the `record_observations` tool during the conversation
  /// to record private notes for future wakes. Each call may contain
  /// multiple observation items (structured or bare strings), all of which
  /// are accumulated here as [ObservationRecord] instances.
  List<ObservationRecord> extractObservations() =>
      List.unmodifiable(_observations);

  /// The reason the agent gave via `flag_unmet_request` in this wake, or
  /// `null` when it raised no flag. The last call of a wake wins.
  String? extractUnmetRequestReason() => _unmetRequestReason;

  /// Returns task mutations that applied or were successfully queued.
  ///
  /// Failed, policy-denied, redundant, and duplicate calls are excluded so a
  /// report editor receives only applied changes and proposals the user will
  /// actually see.
  List<TaskAgentMutationRecord> extractSuccessfulMutations() =>
      List.unmodifiable(_successfulMutations);

  /// Persists a workflow-owned internal result in the wake conversation log.
  ///
  /// This is used for orchestration steps that happen outside the executor's
  /// conversation, such as the isolated report editor. It does not become an
  /// observation, enter future prompts, or appear in the public report.
  Future<void> recordWorkflowResult({
    required String toolName,
    String? errorMessage,
  }) => _recordToolResultMessage(
    toolName: toolName,
    errorMessage: errorMessage,
  );

  /// Returns the retractions staged via `retract_suggestions` during this wake.
  ///
  /// The workflow applies these at the end of the wake (inside the change-set
  /// transaction) so the retraction and the new proposals land in a single
  /// atomic update, never leaving the suggestion list momentarily empty.
  List<StagedRetraction> extractStagedRetractions() =>
      List.unmodifiable(_stagedRetractions);

  // ── Internal handlers ──────────────────────────────────────────────────

  void _recordSuccessfulMutation(
    String toolName,
    Map<String, dynamic> arguments,
  ) {
    _successfulMutations.add((
      toolName: toolName,
      arguments: Map<String, dynamic>.unmodifiable(arguments),
    ));
  }

  void _recordSuccessfulChangeSetMutations(
    ChangeSetBuilder builder,
    int itemCountBefore,
  ) {
    for (final item in builder.items.skip(itemCountBefore)) {
      _recordSuccessfulMutation(item.toolName, item.args);
    }
  }

  /// Parses tool call arguments from raw JSON, with resilience for common
  /// local model quirks (markdown fencing, trailing text, etc.).
  static Map<String, dynamic> parseToolArguments(String raw) {
    // First, try direct parse.
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      throw FormatException(
        'Expected a JSON object, got ${decoded.runtimeType}',
      );
    } on FormatException {
      // Fall through to recovery attempts.
    }

    // Recovery: local models sometimes wrap JSON in markdown code fences
    // or include trailing explanation text. Try to extract the JSON object.
    final trimmed = raw.trim();

    // Strip markdown code fences: ```json\n{...}\n```
    final fencePattern = RegExp(r'```(?:json)?\s*\n?([\s\S]*?)\n?```');
    final fenceMatch = fencePattern.firstMatch(trimmed);
    if (fenceMatch != null) {
      final inner = fenceMatch.group(1)!.trim();
      try {
        final decoded = jsonDecode(inner);
        if (decoded is Map<String, dynamic>) return decoded;
      } on FormatException {
        // Continue to next recovery.
      }
    }

    // Extract the first top-level JSON object by finding balanced braces.
    final braceStart = trimmed.indexOf('{');
    if (braceStart >= 0) {
      var depth = 0;
      var inString = false;
      var escape = false;
      for (var i = braceStart; i < trimmed.length; i++) {
        final c = trimmed[i];
        if (escape) {
          escape = false;
          continue;
        }
        if (c == r'\' && inString) {
          escape = true;
          continue;
        }
        if (c == '"') {
          inString = !inString;
          continue;
        }
        if (!inString) {
          if (c == '{') depth++;
          if (c == '}') {
            depth--;
            if (depth == 0) {
              final candidate = trimmed.substring(braceStart, i + 1);
              try {
                final decoded = jsonDecode(candidate);
                if (decoded is Map<String, dynamic>) return decoded;
              } on FormatException {
                // Candidate wasn't valid JSON; give up.
              }
              break;
            }
          }
        }
      }
    }

    // All recovery attempts failed. Do not include [raw] in the exception:
    // tool arguments may contain user-authored content and exceptions can
    // travel through runtime logs.
    throw const FormatException('Could not extract a JSON object');
  }
}
