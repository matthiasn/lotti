import 'package:lotti/features/ai/model/gemini_tool_call.dart';
import 'package:lotti/features/ai/repository/gemini_inference_payloads.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:openai_dart/openai_dart.dart';

// ---------------------------------------------------------------------------
// OpenAI-compatible response-chunk factories shared by the chat, multiturn
// and image-generation paths of the Gemini repository.
// ---------------------------------------------------------------------------

/// Creates a response chunk containing a thinking block.
CreateChatCompletionStreamResponse createThinkingChunk({
  required String id,
  required int created,
  required String model,
  required String thinking,
}) {
  return CreateChatCompletionStreamResponse(
    id: id,
    created: created,
    model: model,
    choices: [
      ChatCompletionStreamResponseChoice(
        index: 0,
        delta: ChatCompletionStreamResponseDelta(
          content: '<think>\n$thinking\n</think>\n',
        ),
      ),
    ],
  );
}

/// Creates a response chunk containing visible text content.
CreateChatCompletionStreamResponse createTextChunk({
  required String id,
  required int created,
  required String model,
  required String text,
}) {
  return CreateChatCompletionStreamResponse(
    id: id,
    created: created,
    model: model,
    choices: [
      ChatCompletionStreamResponseChoice(
        index: 0,
        delta: ChatCompletionStreamResponseDelta(content: text),
      ),
    ],
  );
}

/// Creates the chunk that says Gemini stopped at its output-token limit
/// (`finishReason: MAX_TOKENS`), as an OpenAI-compatible `length` finish — so
/// a caller that stores the text as a whole can tell it was cut.
CreateChatCompletionStreamResponse createLengthFinishChunk({
  required String id,
  required int created,
  required String model,
}) {
  return CreateChatCompletionStreamResponse(
    id: id,
    created: created,
    model: model,
    choices: const [
      ChatCompletionStreamResponseChoice(
        index: 0,
        delta: ChatCompletionStreamResponseDelta(),
        finishReason: ChatCompletionFinishReason.length,
      ),
    ],
  );
}

/// Whether a Gemini response object says its first candidate was stopped at
/// the output-token limit.
bool geminiCutAtTokenLimit(Map<String, dynamic> response) {
  final candidates = response['candidates'];
  if (candidates is! List || candidates.isEmpty) return false;
  final first = candidates.first;
  return first is Map<String, dynamic> && first['finishReason'] == 'MAX_TOKENS';
}

/// Creates a response chunk containing a tool call.
CreateChatCompletionStreamResponse createToolCallChunk({
  required String id,
  required int created,
  required String model,
  required int index,
  required String toolCallId,
  required String name,
  required String arguments,
}) {
  return CreateChatCompletionStreamResponse(
    id: id,
    created: created,
    model: model,
    choices: [
      ChatCompletionStreamResponseChoice(
        index: 0,
        delta: ChatCompletionStreamResponseDelta(
          toolCalls: [
            ChatCompletionStreamMessageToolCallChunk(
              index: index,
              id: toolCallId,
              function: ChatCompletionStreamMessageFunctionCall(
                name: name,
                arguments: arguments,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Creates a response chunk containing usage statistics.
CreateChatCompletionStreamResponse createUsageChunk({
  required String id,
  required int created,
  required String model,
  int? promptTokens,
  int? completionTokens,
  int? thoughtsTokens,
}) {
  return CreateChatCompletionStreamResponse(
    id: id,
    created: created,
    model: model,
    choices: const [],
    usage: CompletionUsage(
      promptTokens: promptTokens,
      completionTokens: completionTokens,
      totalTokens: (promptTokens ?? 0) + (completionTokens ?? 0),
      completionTokensDetails: thoughtsTokens != null
          ? CompletionTokensDetails(reasoningTokens: thoughtsTokens)
          : null,
    ),
  );
}

/// Captures a thought signature from a Gemini response part if present.
///
/// Logs to [domainLogger] when a signature is captured (sampled, as this runs
/// per tool call) or when the first function call lacks one.
/// Uses [extractThoughtSignature] to extract the signature from the part.
void captureSignatureIfPresent({
  required DomainLogger domainLogger,
  required Map<String, dynamic> part,
  required String toolCallId,
  required String functionName,
  required int toolCallIndex,
  ThoughtSignatureCollector? signatureCollector,
}) {
  final thoughtSignature = extractThoughtSignature(part);
  if (thoughtSignature != null) {
    signatureCollector?.addSignature(toolCallId, thoughtSignature);
    domainLogger.logSampled(
      LogDomain.ai,
      'Captured thought signature for $functionName ($toolCallId), '
      'length=${thoughtSignature.length}',
      sampleKey: 'gemini_thought_signature_captured',
      subDomain: 'GeminiInferenceRepository',
    );
  } else if (toolCallIndex == 0) {
    // First function call without signature - unexpected for Gemini 3
    // but may be normal for Gemini 2.x or non-thinking mode
    domainLogger.log(
      LogDomain.ai,
      'First function call $functionName has no thought signature',
      subDomain: 'GeminiInferenceRepository',
    );
  }
}
