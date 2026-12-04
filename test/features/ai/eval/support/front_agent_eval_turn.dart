import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/model/inference_usage.dart';
import 'package:lotti/features/ai/repository/cloud_inference_wrapper.dart';
import 'package:lotti/features/front_agent/workflow/front_agent_contract.dart';
import 'package:lotti/features/front_agent/workflow/front_agent_strategy.dart';
import 'package:lotti/features/front_agent/workflow/front_agent_workflow.dart';
import 'package:openai_dart/openai_dart.dart';

/// One front-agent turn as `FrontAgentWorkflow` runs it: the turn sent, her
/// answer taken, then — while a call is left of the three — the instruction
/// to go on that a turn gets when it ended without an answer or a terminal
/// call, or with an invalid dispatch. An eval that skips it scores a model
/// on less than production gives it.
///
/// Returns the provider calls the turn used and the usage of the first send.
/// [exchange], when given, receives the conversation after the system
/// message — every assistant message, tool call and tool reply, also when
/// the turn throws — so an artifact shows why a turn went wrong, such as the
/// error a rejected dispatch was sent back with.
Future<({int providerCalls, InferenceUsage? usage})> runFrontEvalTurn({
  required ConversationRepository conversations,
  required String conversationId,
  required FrontAgentStrategy strategy,
  required String message,
  required String model,
  required AiConfigInferenceProvider provider,
  required CloudInferenceWrapper inferenceRepo,
  required List<ChatCompletionTool> tools,
  List<Map<String, dynamic>>? exchange,
}) async {
  Future<InferenceUsage?> send(String text, int budget) =>
      conversations.sendMessage(
        conversationId: conversationId,
        message: text,
        model: model,
        provider: provider,
        inferenceRepo: inferenceRepo,
        tools: tools,
        temperature: 0,
        strategy: strategy,
        rethrowInferenceErrors: true,
        turnBudget: budget,
      );
  InferenceUsage? usage;
  try {
    usage = await send(message, frontProviderCallsPerTurn);
    final manager = conversations.getConversation(conversationId);
    frontTakeAnswer(strategy, manager);
    int calls() => manager?.turnCount ?? frontProviderCallsPerTurn;
    while (!strategy.hasTerminalOutput && calls() < frontProviderCallsPerTurn) {
      await send(
        frontContinuationInstruction(
          lookups: strategy.lookupCalls,
          answerLookups: strategy.answerLookupCalls,
          rejectedDispatches: strategy.rejectedDispatches,
        ),
        frontProviderCallsPerTurn - calls(),
      );
      frontTakeAnswer(strategy, manager);
    }
  } finally {
    exchange?.addAll(_exchange(conversations.getConversation(conversationId)));
  }
  return (
    providerCalls:
        conversations.getConversation(conversationId)?.turnCount ?? 0,
    usage: usage,
  );
}

/// The conversation after its system message, the first turn's user message
/// included.
List<Map<String, dynamic>> _exchange(ConversationManager? manager) => [
  for (final message in manager?.messages ?? const <ChatCompletionMessage>[])
    if (message.role != ChatCompletionMessageRole.system) message.toJson(),
];

/// Runs [body], and again after a wait that doubles each time, while the
/// provider answers that it is out of capacity (HTTP 429).
Future<void> withCapacityBackoff(Future<void> Function() body) async {
  for (var attempt = 0; ; attempt++) {
    try {
      return await body();
    } catch (error) {
      if (!'$error'.contains('429') || attempt >= 7) rethrow;
      await Future<void>.delayed(Duration(seconds: 2 << attempt));
    }
  }
}
