import 'package:meta/meta.dart';

/// Usage statistics from AI inference responses.
///
/// Contains token counts for tracking API usage and costs.
/// All fields are nullable to support providers that don't report usage.
@immutable
class InferenceUsage {
  const new({
    this.inputTokens,
    this.outputTokens,
    this.thoughtsTokens,
    this.cachedInputTokens,
  });

  /// Empty usage when no data is available
  static const empty = InferenceUsage();

  /// Number of tokens in the input/prompt
  final int? inputTokens;

  /// Number of tokens in the output/response
  final int? outputTokens;

  /// Number of tokens used for thinking/reasoning (Gemini-specific)
  final int? thoughtsTokens;

  /// Input tokens served from cache. Null means missing or incomplete
  /// measurement, while zero is a reported cache miss.
  final int? cachedInputTokens;

  /// Total tokens used (input + output)
  // Read by multiple production inference and attribution paths; retain the
  // explicit suppression for DCM's incomplete cross-library usage graph.
  // ignore: unused-code
  int get totalTokens => (inputTokens ?? 0) + (outputTokens ?? 0);

  /// Whether any usage data is available
  bool get hasData =>
      inputTokens != null ||
      outputTokens != null ||
      thoughtsTokens != null ||
      cachedInputTokens != null;

  /// Sums reported tokens from two distinct calls. A partial cache count
  /// would understate reuse when divided by the combined prompt total.
  /// Individual measurements remain on their respective consumption events.
  InferenceUsage merge(InferenceUsage other) {
    return InferenceUsage(
      inputTokens: _addNullable(inputTokens, other.inputTokens),
      outputTokens: _addNullable(outputTokens, other.outputTokens),
      thoughtsTokens: _addNullable(thoughtsTokens, other.thoughtsTokens),
      cachedInputTokens:
          cachedInputTokens == null || other.cachedInputTokens == null
          ? null
          : cachedInputTokens! + other.cachedInputTokens!,
    );
  }

  /// Each entry is one attempted call, including calls with no usage event.
  /// An absent call (such as a retry that was never needed) contributes no
  /// entry. Never use this for cumulative updates within a single stream.
  static InferenceUsage? sumCalls(Iterable<InferenceUsage?> calls) {
    InferenceUsage? total;
    for (final usage in calls) {
      final current = usage ?? empty;
      total = total?.merge(current) ?? current;
    }
    return (total?.hasData ?? false) ? total : null;
  }

  static int? _addNullable(int? a, int? b) {
    if (a == null && b == null) return null;
    return (a ?? 0) + (b ?? 0);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InferenceUsage &&
          inputTokens == other.inputTokens &&
          outputTokens == other.outputTokens &&
          thoughtsTokens == other.thoughtsTokens &&
          cachedInputTokens == other.cachedInputTokens;

  @override
  int get hashCode => Object.hash(
    inputTokens,
    outputTokens,
    thoughtsTokens,
    cachedInputTokens,
  );

  @override
  String toString() {
    final parts = <String>[];
    if (inputTokens != null) parts.add('input: $inputTokens');
    if (outputTokens != null) parts.add('output: $outputTokens');
    if (thoughtsTokens != null) parts.add('thoughts: $thoughtsTokens');
    if (cachedInputTokens != null) parts.add('cached: $cachedInputTokens');
    return 'InferenceUsage(${parts.join(', ')})';
  }
}
