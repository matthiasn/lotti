import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/agents/model/observation_record.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_chat_context_service.dart';
import 'package:lotti/features/daily_os_next/agents/tools/day_agent_tool_names.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:openai_dart/openai_dart.dart';
import 'package:uuid/uuid.dart';

/// Callback used by [DayAgentStrategy] for non-local tool execution.
typedef DayAgentToolHandler = Future<DayAgentToolResult> Function(
  String toolName,
  Map<String, dynamic> args,
  ConversationManager manager,
);

/// Result returned by day-agent tool handlers.
class DayAgentToolResult {
  /// Creates a tool result.
  const new({
    required this.success,
    required this.output,
  });

  /// Whether the tool executed successfully.
  final bool success;

  /// User/model-visible tool response.
  final String output;
}

/// A day-chat reply as it is drawn: the planner's words, up to
/// [dayChatQuickRepliesMax] replies to tap, and what its wake proposed —
/// plan changes and new tasks — for the user to decide.
typedef DayChatReply = ({
  String text,
  List<String> quickReplies,
  List<String> proposalIds,
});

/// The replies to tap that `reply_to_user` offered in [raw]: its non-blank
/// strings, trimmed, each once, at most [dayChatQuickRepliesMax].
List<String> dayChatQuickReplies(Object? raw) => [
  if (raw is List)
    ...{
      for (final option in raw)
        if (option is String && option.trim().isNotEmpty) option.trim(),
    }.take(dayChatQuickRepliesMax),
];

/// The stored A2UI surface of day-chat reply [replyId]: [text], then what
/// [reply]'s wake proposed and the replies it offers to tap, in the shared
/// agent reply catalog.
Map<String, Object?> dayChatReplySurface(
  String replyId,
  String text,
  DayChatReply reply,
) => AgentReplySurface.compose(
  surfaceId: replyId,
  text: text,
  proposalIds: reply.proposalIds,
  quickReplies: reply.quickReplies,
).message;

/// Drives one day-agent wake's tool-call loop. Routes `record_observations`
/// to local accumulation, forwards state-mutating tools to
/// [executeToolHandler], rejects unknown/invalid calls, and persists every
/// thought/action/tool-result message via [syncService]. Tracks whether the
/// wake produced its required artifact (`draft_day_plan` /
/// `parse_capture_to_items`) so the workflow can detect degenerate runs.
class DayAgentStrategy extends ConversationStrategy {
  /// Creates a strategy for one day-agent wake.
  new({
    required this.syncService,
    required this.agentId,
    required this.threadId,
    required this.runKey,
    required this.executeToolHandler,
    required this.domainLogger,
    this.chat,
  });

  /// Sync-aware write service for persisted conversation messages.
  final AgentSyncService syncService;

  /// Stable agent ID.
  final String agentId;

  /// Wake thread ID.
  final String threadId;

  /// Wake run key.
  final String runKey;

  /// Handler for tools that mutate shared agent state.
  final DayAgentToolHandler executeToolHandler;

  /// Structured logger.
  final DomainLogger domainLogger;

  /// The day chat this wake answers, or null when it answers none. A chat
  /// wake refuses a draft its [DayChatContext.checkDraft] refuses, asks once
  /// for due work a draft lacks, and holds
  /// a reply that follows no plan change once, so a reply cannot announce a
  /// proposal the wake never made.
  final DayChatContext? chat;

  final _observations = <ObservationRecord>[];
  var _didChangePlan = false;
  var _replyHeld = false;
  var _leavingRaised = false;
  var _askedForDueWork = false;
  String? _finalResponse;

  static const _uuid = Uuid();

  /// Returns observations accumulated from `record_observations` calls.
  List<ObservationRecord> extractObservations() =>
      List.unmodifiable(_observations);

  /// Called by the workflow after the conversation loop finishes.
  void recordFinalResponse(String? content) {
    if (content != null && content.isNotEmpty) {
      _finalResponse = content;
    }
  }

  /// Why the chat refuses a plan call, or null: a draft that breaks its rules
  /// ([DayChatContext.checkDraft]), or — each once per wake — a call that
  /// plans past the time the user leaves ([DayChatContext.checkLeaving]) and a
  /// draft without the due work ([DayChatContext.missingDueWork]).
  String? _refusal(String toolName, Map<String, dynamic> args) {
    final chat = this.chat;
    if (chat == null) return null;
    final isDraft = toolName == DayAgentToolNames.draftDayPlan;
    if (!isDraft && toolName != DayAgentToolNames.proposePlanDiff) return null;
    if (isDraft) {
      if (chat.checkDraft(args) case final refusal?) return refusal;
    }
    if (!_leavingRaised) {
      if (chat.checkLeaving(toolName, args) case final refusal?) {
        _leavingRaised = true;
        return refusal;
      }
    }
    return isDraft ? _askForDueWork(args) : null;
  }

  /// Final assistant text response captured for private thought persistence.
  String? get finalResponse => _finalResponse;

  String? _replyToUser;
  List<String> _quickReplies = const [];
  final _proposalIds = <String>[];

  /// The answer to the user's chat turn, from `reply_to_user`, when the
  /// model sent one. The workflow persists it as the chat's reply row.
  String? get replyToUser => _replyToUser;

  /// The chat reply as it is drawn: [replyToUser]'s words, the replies it
  /// offers to tap, and what this wake proposed — null without words.
  DayChatReply? get chatReply => switch (_replyToUser) {
    final text? => (
      text: text,
      quickReplies: _quickReplies,
      proposalIds: List.unmodifiable(_proposalIds),
    ),
    null => null,
  };

  @override
  Future<ConversationAction> processToolCalls({
    required List<ToolCall> toolCalls,
    required ConversationManager manager,
  }) async {
    await _recordAssistantMessage();

    for (var index = 0; index < toolCalls.length; index += 1) {
      final call = toolCalls[index];
      final toolName = call.function.name;
      late final Map<String, dynamic> args;
      try {
        args = _parseToolArguments(call.function.arguments);
      } catch (e) {
        final errorMsg =
            'Error: invalid arguments format — expected a JSON object. '
            'Detail: ${e.runtimeType}';
        manager.addToolResponse(toolCallId: call.id, response: errorMsg);
        await _recordToolResultMessage(
          toolName: toolName,
          errorMessage: errorMsg,
        );
        continue;
      }

      if (toolName == DayAgentToolNames.replyToUser) {
        // Not logged as a generic action: the workflow writes the one reply
        // row the chat shows, under a stable id.
        final message = args['message'];
        final String response;
        if (message is! String || message.trim().isEmpty) {
          response = 'Error: reply_to_user needs a non-empty message.';
        } else if (_replyToUser != null && !_replyHeld) {
          response = 'Error: reply_to_user may be called once per wake.';
        } else if (chat != null && !_didChangePlan && _replyToUser == null) {
          // Held, not refused: a forced last request that is refused would
          // leave the wake with no answer at all.
          _replyToUser = message.trim();
          _quickReplies = dayChatQuickReplies(args['quick_replies']);
          _replyHeld = true;
          response =
              'Reply held: this wake has changed nothing in the plan. If '
              'they asked for a change, make it now with draft_day_plan or '
              'propose_plan_diff, then call reply_to_user again — that '
              'reply replaces this one. If they only asked something, you '
              'are done.';
        } else {
          _replyToUser = message.trim();
          _quickReplies = dayChatQuickReplies(args['quick_replies']);
          _replyHeld = false;
          response = 'Reply delivered.';
        }
        manager.addToolResponse(toolCallId: call.id, response: response);
        continue;
      }

      await _recordActionMessage(toolName: toolName, args: args);

      if (toolName == DayAgentToolNames.recordObservations) {
        await _handleRecordObservations(args, call.id, manager);
        continue;
      }

      if (DayAgentToolNames.isWorkflowHandlerTool(toolName)) {
        late final DayAgentToolResult result;
        if (_refusal(toolName, args) case final refusal?) {
          result = DayAgentToolResult(success: false, output: refusal);
        } else {
          result = await executeToolHandler(toolName, args, manager);
        }
        if (toolName == DayAgentToolNames.proposeTask) {
          if (_outputId(result, 'proposalId') case final id?) {
            _proposalIds.add(id);
          }
        }
        if (toolName == DayAgentToolNames.proposePlanDiff ||
            toolName == DayAgentToolNames.draftDayPlan) {
          if (_outputId(result, 'changeSetId') case final id?) {
            // A second draft replaced the first: the reply shows one.
            if (isPlanDraftId(id)) _proposalIds.removeWhere(isPlanDraftId);
            _proposalIds.add(id);
          }
        }
        if ((toolName == DayAgentToolNames.draftDayPlan ||
                toolName == DayAgentToolNames.proposePlanDiff) &&
            result.success) {
          _didChangePlan = true;
        }
        manager.addToolResponse(toolCallId: call.id, response: result.output);
        await _recordToolResultMessage(
          toolName: toolName,
          errorMessage: result.success ? null : result.output,
        );
        continue;
      }

      final errorMsg = 'Error: unknown tool "$toolName".';
      manager.addToolResponse(toolCallId: call.id, response: errorMsg);
      await _recordToolResultMessage(
        toolName: toolName,
        errorMessage: errorMsg,
      );
    }

    return ConversationAction.continueConversation;
  }

  String? _askForDueWork(Map<String, dynamic> args) {
    if (_askedForDueWork) return null;
    final missing = chat?.missingDueWork(args);
    _askedForDueWork = missing != null;
    return missing;
  }

  /// The id under [key] in a successful tool's JSON output: the task
  /// `propose_task` proposed, the change set `propose_plan_diff` or a chat's
  /// `draft_day_plan` made.
  String? _outputId(DayAgentToolResult result, String key) {
    if (!result.success) return null;
    try {
      return switch (jsonDecode(result.output)) {
        final Map<String, Object?> output => switch (output[key]) {
          final String id when id.isNotEmpty => id,
          _ => null,
        },
        _ => null,
      };
    } on FormatException {
      return null;
    }
  }

  @override
  bool shouldContinue(ConversationManager manager) => manager.canContinue();

  @override
  String? getContinuationPrompt(ConversationManager manager) {
    return 'Continue only if you still need to record observations, schedule '
        'the next wake, or finish capture/reconcile tool work. Otherwise '
        'finish with a brief summary.';
  }

  Future<void> _handleRecordObservations(
    Map<String, dynamic> args,
    String callId,
    ConversationManager manager,
  ) async {
    final (:records, :error) = parseRecordObservations(args);
    if (error != null) {
      await _rejectToolCall(
        callId: callId,
        toolName: DayAgentToolNames.recordObservations,
        errorMsg: error,
        manager: manager,
      );
      return;
    }
    _observations.addAll(records);
    final accepted = records.length;

    final response = 'Recorded $accepted observation(s).';
    manager.addToolResponse(toolCallId: callId, response: response);
    await _recordToolResultMessage(
      toolName: DayAgentToolNames.recordObservations,
    );
  }

  Future<void> _rejectToolCall({
    required String callId,
    required String toolName,
    required String errorMsg,
    required ConversationManager manager,
  }) async {
    manager.addToolResponse(toolCallId: callId, response: errorMsg);
    await _recordToolResultMessage(
      toolName: toolName,
      errorMessage: errorMsg,
    );
  }

  Map<String, dynamic> _parseToolArguments(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const FormatException('Tool arguments must be a JSON object');
    }
    return decoded.cast<String, dynamic>();
  }

  Future<void> _recordAssistantMessage() async {
    try {
      await syncService.upsertEntity(
        AgentDomainEntity.agentMessage(
          id: _uuid.v4(),
          agentId: agentId,
          threadId: threadId,
          kind: AgentMessageKind.thought,
          createdAt: clock.now(),
          vectorClock: null,
          metadata: AgentMessageMetadata(runKey: runKey),
        ),
      );
    } catch (e, s) {
      _logPersistenceError('assistant/thought', e, s);
    }
  }

  Future<void> _recordActionMessage({
    required String toolName,
    required Map<String, dynamic> args,
  }) async {
    try {
      final payloadId = _uuid.v4();
      await syncService.upsertEntity(
        AgentDomainEntity.agentMessagePayload(
          id: payloadId,
          agentId: agentId,
          createdAt: clock.now(),
          vectorClock: null,
          content: args,
        ),
      );
      await syncService.upsertEntity(
        AgentDomainEntity.agentMessage(
          id: _uuid.v4(),
          agentId: agentId,
          threadId: threadId,
          kind: AgentMessageKind.action,
          createdAt: clock.now(),
          vectorClock: null,
          contentEntryId: payloadId,
          metadata: AgentMessageMetadata(
            runKey: runKey,
            toolName: toolName,
          ),
        ),
      );
    } catch (e, s) {
      domainLogger.error(
        LogDomain.agentWorkflow,
        e,
        message:
            'failed to record day-agent action message '
            'for ${DomainLogger.sanitizeId(agentId)}',
        stackTrace: s,
      );
    }
  }

  Future<void> _recordToolResultMessage({
    required String toolName,
    String? errorMessage,
  }) async {
    try {
      await syncService.upsertEntity(
        AgentDomainEntity.agentMessage(
          id: _uuid.v4(),
          agentId: agentId,
          threadId: threadId,
          kind: AgentMessageKind.toolResult,
          createdAt: clock.now(),
          vectorClock: null,
          metadata: AgentMessageMetadata(
            runKey: runKey,
            toolName: toolName,
            errorMessage: errorMessage,
          ),
        ),
      );
    } catch (e, s) {
      _logPersistenceError('tool-result', e, s);
    }
  }

  void _logPersistenceError(String entityKind, Object error, StackTrace stack) {
    domainLogger.error(
      LogDomain.agentWorkflow,
      error,
      message:
          'failed to record day-agent $entityKind message '
          'for agent=${DomainLogger.sanitizeId(agentId)}, '
          'thread=${DomainLogger.sanitizeId(threadId)}, '
          'run=${DomainLogger.sanitizeId(runKey)}',
      stackTrace: stack,
    );
  }
}
