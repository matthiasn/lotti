/// What the planning-chat eval reads back from a run: the tool calls a wake
/// made and the prompts it was sent.
library;

import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/model/inference_usage.dart';
import 'package:lotti/features/ai/repository/inference_repository_interface.dart';
import 'package:meta/meta.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../ai/benchmark/request_prefix.dart';

/// One tool call the model made, in order, including rejected ones.
///
/// Rejections are first-class: the write path throws on a violated hard
/// constraint and hands the message back to the model, which then retries. A
/// plan that only became legal on the fourth attempt is indistinguishable from
/// a first-time-right plan if you look at the persisted result alone, so the
/// rejection text is where guarded constraints are actually scored.
@immutable
class EvalToolCall {
  const new({
    required this.name,
    required this.accepted,
    this.rejectionMessage,
    this.arguments = const {},
  });

  final String name;
  final bool accepted;

  /// The failure text the model received. Null when [accepted].
  final String? rejectionMessage;

  final Map<String, Object?> arguments;
}

/// Reconstructs the ordered tool-call log from the agent messages one wake
/// wrote.
///
/// This is the whole reason the runner exists rather than a loop: the write
/// path rejects an illegal `draft_day_plan` and hands the failure text back to
/// the model, which retries — so the persisted plan is always legal and a plan
/// that only became legal on the third attempt is indistinguishable from a
/// first-time-right one. `DayAgentStrategy` records an `action` message (with
/// the arguments as its payload) before each call and a `toolResult` message
/// after it, carrying the rejection text in `metadata.errorMessage`, so the
/// rejections are recoverable even though nothing else keeps them.
///
/// [entities] must be in write order, which the harness's in-memory store
/// preserves (a Dart map iterates in insertion order, and every message id is
/// a fresh UUID so no write ever re-enters an existing slot).
List<EvalToolCall> evalToolCallsFrom(List<AgentDomainEntity> entities) {
  final payloads = {
    for (final entity in entities.whereType<AgentMessagePayloadEntity>())
      entity.id: entity.content,
  };
  final calls = <EvalToolCall>[];
  AgentMessageEntity? pendingAction;

  void flushPendingAction() {
    final action = pendingAction;
    if (action == null) return;
    // An action with no result means the loop died mid-call. Reporting it as
    // accepted would credit a call that never landed.
    calls.add(
      EvalToolCall(
        name: action.metadata.toolName ?? '',
        accepted: false,
        rejectionMessage: 'no tool result was recorded',
        arguments: payloads[action.contentEntryId] ?? const {},
      ),
    );
    pendingAction = null;
  }

  for (final message in entities.whereType<AgentMessageEntity>()) {
    switch (message.kind) {
      case AgentMessageKind.action:
        // Two actions in a row can only mean the first lost its result.
        flushPendingAction();
        pendingAction = message;
      case AgentMessageKind.toolResult:
        final toolName = message.metadata.toolName ?? '';
        final action = pendingAction;
        // Arguments are only this call's if the pending action is for the same
        // tool. A tool call whose arguments failed to parse records a result
        // with no action at all, so pairing blindly would attach the previous
        // call's arguments to it.
        final arguments = action != null && action.metadata.toolName == toolName
            ? payloads[action.contentEntryId] ?? const {}
            : const <String, dynamic>{};
        if (action != null && action.metadata.toolName != toolName) {
          flushPendingAction();
        }
        pendingAction = null;
        calls.add(
          EvalToolCall(
            name: toolName,
            accepted: message.metadata.errorMessage == null,
            rejectionMessage: message.metadata.errorMessage,
            arguments: arguments,
          ),
        );
      case AgentMessageKind.user:
      case AgentMessageKind.thought:
      case AgentMessageKind.observation:
      case AgentMessageKind.summary:
      case AgentMessageKind.system:
        break;
    }
  }
  flushPendingAction();
  return calls;
}

/// One conversation the model was driven through, as it was sent.
@immutable
class EvalWakeTranscript {
  const new({
    required this.conversationId,
    required this.systemPrompt,
    required this.userMessages,
    this.submissions = const [],
    this.wakeRunKeys = const [],
  });

  final String conversationId;

  /// The system prompt, which is never persisted anywhere else.
  final String? systemPrompt;

  /// User messages sent into this conversation, in order.
  final List<String> userMessages;

  /// Pre-adapter requests at sendMessage, before internal tool turns.
  final List<EvalSubmission> submissions;

  /// Consumption owner for each user message, aligned with [userMessages].
  final List<String?> wakeRunKeys;

  /// More than one message in a single conversation means the workflow sent a
  /// follow-up to force the required tool call.
  bool get forcedRetry => userMessages.length > 1;
}

typedef EvalSubmission = ({
  String model,
  String provider,
  String? agent,
  RequestSnapshot snapshot,
});

class _MutableWake {
  String? systemPrompt;
  final List<String> userMessages = [];
  final List<EvalSubmission> submissions = [];
  final List<String?> wakeRunKeys = [];
}

/// Wraps a [ConversationRepository] to capture the prompts the model was sent.
///
/// The system prompt is never persisted — the workflow builds it and hands it
/// straight to `createConversation` — so reading the agent log back recovers
/// the user message and nothing else. Wrapping also makes the forced-retry
/// path visible, since it shows up as a second `sendMessage`.
class EvalPromptRecorder extends ConversationRepository {
  new(this._inner);

  final ConversationRepository _inner;
  final Map<String, _MutableWake> _byConversation = {};
  final List<String> _order = [];

  /// One transcript per conversation, in the order they were opened.
  List<EvalWakeTranscript> get wakes => List.unmodifiable([
    for (final id in _order)
      EvalWakeTranscript(
        conversationId: id,
        systemPrompt: _byConversation[id]!.systemPrompt,
        userMessages: List.unmodifiable(_byConversation[id]!.userMessages),
        submissions: List.unmodifiable(_byConversation[id]!.submissions),
        wakeRunKeys: List.unmodifiable(_byConversation[id]!.wakeRunKeys),
      ),
  ]);

  @override
  String createConversation({String? systemMessage, int maxTurns = 20}) {
    final id = _inner.createConversation(
      systemMessage: systemMessage,
      maxTurns: maxTurns,
    );
    // Keyed by the id the inner repository chose, so a conversation reusing an
    // id after deletion appends to one transcript rather than silently
    // starting a second.
    _byConversation.putIfAbsent(id, () {
      _order.add(id);
      return _MutableWake();
    }).systemPrompt = systemMessage;
    return id;
  }

  @override
  ConversationManager? getConversation(String conversationId) =>
      _inner.getConversation(conversationId);

  @override
  Future<InferenceUsage?> sendMessage({
    required String conversationId,
    required String message,
    required String model,
    required AiConfigInferenceProvider provider,
    required InferenceRepositoryInterface inferenceRepo,
    List<Tool>? tools,
    ToolChoice? toolChoice,
    double temperature = 0.7,
    ConversationStrategy? strategy,
    String? consumptionAgentId,
    String? consumptionTaskId,
    String? consumptionCategoryId,
    String? consumptionWakeRunKey,
    String? consumptionThreadId,
    bool rethrowInferenceErrors = false,
    int? turnBudget,
  }) {
    final wake = _byConversation[conversationId];
    if (wake != null) {
      final manager = _inner.getConversation(conversationId);
      final history = manager?.getMessagesForRequest();
      final signatures = manager?.thoughtSignatures;
      wake.userMessages.add(message);
      wake.wakeRunKeys.add(consumptionWakeRunKey);
      wake.submissions.add((
        model: model,
        provider: provider.id,
        agent: consumptionAgentId,
        snapshot: RequestSnapshot.fromBody(RequestRoute.logical, {
          'model': model,
          'messages': [
            if (history == null && wake.systemPrompt != null)
              ChatMessage.system(wake.systemPrompt!).toJson(),
            if (history != null)
              for (final m in history) m.toJson(),
            ChatMessage.user(message).toJson(),
          ],
          if (tools != null) 'tools': [for (final tool in tools) tool.toJson()],
          'tool_choice': ?toolChoice?.toJson(),
          if (signatures != null && signatures.isNotEmpty)
            'signatures': signatures,
          'temperature': temperature,
        }),
      ));
    }
    return _inner.sendMessage(
      conversationId: conversationId,
      message: message,
      model: model,
      provider: provider,
      inferenceRepo: inferenceRepo,
      tools: tools,
      toolChoice: toolChoice,
      temperature: temperature,
      strategy: strategy,
      consumptionAgentId: consumptionAgentId,
      consumptionTaskId: consumptionTaskId,
      consumptionCategoryId: consumptionCategoryId,
      consumptionWakeRunKey: consumptionWakeRunKey,
      consumptionThreadId: consumptionThreadId,
      rethrowInferenceErrors: rethrowInferenceErrors,
      turnBudget: turnBudget,
    );
  }

  @override
  void deleteConversation(String conversationId) =>
      _inner.deleteConversation(conversationId);
}
