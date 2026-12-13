import 'package:lotti/features/ai/model/gemini_tool_call.dart';
import 'package:lotti/features/ai/repository/completion_usage_parser.dart';
import 'package:lotti/features/ai/repository/gemini_inference_payloads.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:openai_dart/openai_dart.dart';

// ---------------------------------------------------------------------------
// OpenAI-compatible response-chunk factories shared by the chat, multiturn
// and image-generation paths of the Gemini repository.
// ---------------------------------------------------------------------------

/// Creates a response chunk containing a thinking block.
ChatStreamEvent createThinkingChunk({
  required String id,
  required int created,
  required String model,
  required String thinking,
}) {
  return ChatStreamEvent(
    id: id,
    created: created,
    model: model,
    choices: [
      ChatStreamChoice(
        index: 0,
        delta: ChatDelta(
          content: '<think>\n$thinking\n</think>\n',
        ),
      ),
    ],
  );
}

/// Creates a response chunk containing visible text content.
ChatStreamEvent createTextChunk({
  required String id,
  required int created,
  required String model,
  required String text,
}) {
  return ChatStreamEvent(
    id: id,
    created: created,
    model: model,
    choices: [
      ChatStreamChoice(
        index: 0,
        delta: ChatDelta(content: text),
      ),
    ],
  );
}

/// Creates the chunk that says Gemini stopped at its output-token limit
/// (`finishReason: MAX_TOKENS`), as an OpenAI-compatible `length` finish — so
/// a caller that stores the text as a whole can tell it was cut.
ChatStreamEvent createLengthFinishChunk({
  required String id,
  required int created,
  required String model,
}) {
  return ChatStreamEvent(
    id: id,
    created: created,
    model: model,
    choices: const [
      ChatStreamChoice(
        index: 0,
        delta: ChatDelta(),
        finishReason: FinishReason.length,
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
ChatStreamEvent createToolCallChunk({
  required String id,
  required int created,
  required String model,
  required int index,
  required String toolCallId,
  required String name,
  required String arguments,
}) {
  return ChatStreamEvent(
    id: id,
    created: created,
    model: model,
    choices: [
      ChatStreamChoice(
        index: 0,
        delta: ChatDelta(
          toolCalls: [
            ToolCallDelta(
              index: index,
              id: toolCallId,
              function: FunctionCallDelta(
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

/// One Gemini response. Counts on successive chunks are cumulative and a
/// later chunk can omit metadata supplied earlier in the response.
class GeminiUsage {
  int? _prompt;
  int? _completion;
  int? _thoughts;
  int? _cached;

  void update(Object? metadata) {
    if (metadata is! Map<String, dynamic>) return;
    if (metadata['promptTokenCount'] case final int n) _prompt = n;
    if (metadata['candidatesTokenCount'] case final int n) _completion = n;
    if (metadata['thoughtsTokenCount'] case final int n) _thoughts = n;
    if (metadata['cachedContentTokenCount'] case final int n) _cached = n;
  }

  /// The buffered fallback is a distinct request, unlike stream snapshots.
  /// If the stream had no accounting at all, forward the fallback verbatim.
  Usage? withFallback(Usage? fallback) {
    final stream = value;
    if (stream == null) return fallback;
    final combined = combineCompletionUsage(stream, fallback)!;
    if (stream.promptTokensDetails?.cachedTokens == null ||
        fallback?.promptTokensDetails?.cachedTokens == null) {
      // Gemini only puts cached tokens in prompt details. A partial count
      // would be misleading alongside the combined prompt denominator.
      return combined.copyWith(promptTokensDetails: null);
    }
    return combined;
  }

  /// Cached tokens are already part of the prompt. Missing cache metadata
  /// remains unknown, even when the SDK requires a numeric prompt total.
  Usage? get value {
    if (_prompt == null &&
        _completion == null &&
        _cached == null &&
        _thoughts == null) {
      return null;
    }
    return Usage(
      promptTokens: _prompt ?? 0,
      completionTokens: _completion,
      totalTokens: (_prompt ?? 0) + (_completion ?? 0),
      promptTokensDetails: _cached == null
          ? null
          : PromptTokensDetails(cachedTokens: _cached),
      completionTokensDetails: _thoughts == null
          ? null
          : CompletionTokensDetails(reasoningTokens: _thoughts),
    );
  }
}

/// Usage is a terminal event without an assistant delta.
ChatStreamEvent createUsageChunk({
  required String id,
  required int created,
  required String model,
  required Usage usage,
}) => ChatStreamEvent(
  id: id,
  created: created,
  model: model,
  choices: const [],
  usage: usage,
);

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
