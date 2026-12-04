import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/model/inference_usage.dart';
import 'package:lotti/features/ai/repository/cloud_inference_wrapper.dart';
import 'package:lotti/features/front_agent/workflow/front_agent_contract.dart';
import 'package:lotti/features/front_agent/workflow/front_agent_strategy.dart';
import 'package:lotti/features/front_agent/workflow/front_agent_workflow.dart';
import 'package:openai_dart/openai_dart.dart';

/// One front-agent turn as `FrontAgentWorkflow` runs it: the turn sent, her
/// answer taken, then the one repair the three-call budget allows when the
/// turn ended without an answer or a terminal call, or with an invalid
/// dispatch. An eval that skips the repair scores a model on less than
/// production gives it.
///
/// Returns the provider calls the turn used and the usage of the first send.
Future<({int providerCalls, InferenceUsage? usage})> runFrontEvalTurn({
  required ConversationRepository conversations,
  required String conversationId,
  required FrontAgentStrategy strategy,
  required String message,
  required String model,
  required AiConfigInferenceProvider provider,
  required CloudInferenceWrapper inferenceRepo,
  required List<ChatCompletionTool> tools,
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
  final usage = await send(message, frontProviderCallsPerTurn);
  final manager = conversations.getConversation(conversationId);
  frontTakeAnswer(strategy, manager);
  final calls = manager?.turnCount ?? frontProviderCallsPerTurn;
  if (!strategy.hasTerminalOutput && calls < frontProviderCallsPerTurn) {
    await send(
      frontContinuationInstruction(
        answerLookups: strategy.answerLookupCalls,
        rejectedDispatches: strategy.rejectedDispatches,
      ),
      frontProviderCallsPerTurn - calls,
    );
    frontTakeAnswer(strategy, manager);
  }
  return (providerCalls: manager?.turnCount ?? 0, usage: usage);
}
