import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/service/text_chunker.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:openai_dart/openai_dart.dart';

/// Estimate framed input, including compact JSON, IDs and transcripts with
/// few spaces. The byte floor also catches large blobs after a short header.
int estimateInputTokens(String text) =>
    max(TextChunker.estimateTokens(text), (utf8.encode(text).length + 3) ~/ 4);

/// Estimate the logical request before any provider reshaping. Count tool
/// pairs, framing and signatures without changing the messages being sent.
int estimateConversationInput({
  required List<ChatMessage> messages,
  required List<Tool>? tools,
  required ToolChoice? toolChoice,
  required Map<String, String> signatures,
}) => estimateStructuredTokens(
  jsonEncode({
    'messages': messages,
    'tools': ?tools,
    'tool_choice': ?toolChoice?.toJson(),
    if (signatures.isNotEmpty) 'signatures': signatures,
  }),
);

/// A provider route with a verified shared input and completion window.
class ContextBudget {
  const new({required this.window, this.reserve = 16384})
    : assert(window > 0, 'window must be positive'),
      assert(reserve > 0, 'reserve must be positive');

  final int window;

  /// Allowance for the next answer including reasoning. Without an explicit
  /// limit, leave as much room as the largest day-agent output budget.
  /// Planning headroom does not impose a new provider output cap.
  final int reserve;

  /// Hold back 10% for estimation error and provider-side changes to framing.
  int get margin => (window + 9) ~/ 10;
  int get inputLimit => window - reserve - margin;

  /// Exactly filling the allowance is valid. Never trim a serialized turn.
  int remainingAfter(int input) {
    if (input > inputLimit) throw ContextBudgetExceeded(this, input);
    return inputLimit - input;
  }

  /// Mistral /v1/models max_context_length, checked 2026-12-14. Only
  /// measured IDs on the same endpoint qualify. Moving aliases may drift.
  static ContextBudget? resolve({
    required AiConfigInferenceProvider provider,
    required String model,
    int? completionLimit,
  }) {
    if (!provider.inferenceProviderType.speaksMistral) {
      return null;
    }
    final endpoint =
        ProviderConfig.defaultBaseUrls[InferenceProviderType.mistral];
    // A Lotti account's requests reach that same endpoint through the service.
    if (provider.inferenceProviderType != InferenceProviderType.lotti &&
        provider.baseUrl != endpoint &&
        provider.baseUrl != '$endpoint/') {
      return null;
    }
    final window = switch (model) {
      mistralDeepseekV41Flash1017ModelId ||
      mistralLarge4ModelId ||
      mistral5NanoModelId ||
      mistral5FlashModelId => 1048576,
      'mistral-small-2603' => 262144,
      'ministral-3b-2512' => 131072,
      _ => null,
    };
    if (window == null) return null;
    return completionLimit != null && completionLimit > 0
        ? ContextBudget(window: window, reserve: completionLimit)
        : ContextBudget(window: window);
  }

  /// Keep half the input for the checkpoint, tools, instructions and facts.
  /// Never enlarge the configured tail on a larger model.
  ({int trigger, int retain}) historyLimits(int trigger, int retain) {
    final allowance = inputLimit ~/ 2;
    if (allowance >= trigger || allowance <= 0 || trigger <= retain) {
      return (trigger: trigger, retain: retain);
    }
    return (trigger: allowance, retain: retain * allowance ~/ trigger);
  }
}

/// Output cap supplied by a resolved conversation route, when available.
abstract interface class ConversationOutputLimit {
  int? get completionLimit;
}

/// A local refusal. Never include serialized messages or provider details.
class ContextBudgetExceeded implements Exception {
  const new(this.budget, this.estimatedInput);
  final ContextBudget budget;
  final int estimatedInput;

  @override
  String toString() =>
      'Estimated input $estimatedInput exceeds ${budget.inputLimit} tokens '
      '(capacity=${budget.window} reserve=${budget.reserve} margin=${budget.margin}). '
      'Reduce the input or choose a model with a larger context window.';
}

// The byte floor counts a UUID as nine tokens. On measured Mistral routes a
// compact row with one ID cost up to 41 tokens for 70 bytes. Add 24 per ID.
// Raise three-byte CJK characters to one token even alongside English.
final _uuidPattern = RegExp(
  '[0-9a-fA-F]{8}-(?:[0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}',
);
final _cjkPattern = RegExp(r'[\u3040-\u30ff\u3400-\u9fff\uac00-\ud7af]');

/// Charge dense identifiers and mixed scripts in a framed JSON payload.
int estimateStructuredTokens(String json) {
  final bytes = utf8.encode(json).length;
  final cjk = bytes == json.length ? 0 : _cjkPattern.allMatches(json).length;
  final ids = json.contains('-') ? _uuidPattern.allMatches(json).length : 0;
  return max(
    TextChunker.estimateTokens(json),
    (bytes + cjk + 3) ~/ 4 + 24 * ids,
  );
}

// The pager can be several asynchronous handlers below the loop. Scope the
// allowance to this batch, just like wake cancellation, never across agents.
final _toolBudgetKey = Object();

/// Recount only the appended assistant and results when another page is
/// requested. The next preflight accounts for the actual continuation and
/// tool selection, which are not yet known here.
Future<T> withToolResultBudget<T>({
  required int remaining,
  required Iterable<ChatMessage> Function() round,
  required Future<T> Function() process,
}) {
  int available() {
    // Leave room for the tool envelope and the continuation prompt.
    const framing = 256;
    final appended = estimateStructuredTokens(jsonEncode(round().toList()));
    return max(0, remaining - appended - framing);
  }

  return runZoned(process, zoneValues: {_toolBudgetKey: available});
}

/// A page is also bounded by its existing per-tool ceiling. Its JSON will
/// be escaped once more as the content of a tool message.
int? get remainingToolTokens =>
    (Zone.current[_toolBudgetKey] as int Function()?)?.call();

int estimateToolContent(String text) =>
    estimateStructuredTokens(jsonEncode(text));
