import 'package:collection/collection.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:meta/meta.dart';

/// Aggregated token usage summary for a single model.
///
/// Produced by grouping `WakeTokenUsageEntity` records by `modelId` and
/// summing their token counts.
@immutable
class AgentTokenUsageSummary {
  const new({
    required this.modelId,
    this.inputTokens = 0,
    this.outputTokens = 0,
    this.thoughtsTokens = 0,
    this.cachedInputTokens,
    this.wakeCount = 0,
    int? measuredInputTokens,
  }) : measuredInputTokens =
           measuredInputTokens ?? (cachedInputTokens == null ? 0 : inputTokens);

  factory fromWake(WakeTokenUsageEntity wake) => AgentTokenUsageSummary(
    modelId: wake.modelId,
    inputTokens: wake.inputTokens ?? 0,
    outputTokens: wake.outputTokens ?? 0,
    thoughtsTokens: wake.thoughtsTokens ?? 0,
    cachedInputTokens: wake.cachedInputTokens,
    wakeCount: 1,
  );

  final String modelId;
  final int inputTokens;
  final int outputTokens;
  final int thoughtsTokens;

  /// Sum of reported cache counts, or null if no wake reported one.
  final int? cachedInputTokens;

  /// Input tokens from wakes that reported cache usage, including misses.
  final int measuredInputTokens;
  final int wakeCount;

  /// Total tokens (input + output + thoughts).
  ///
  /// Note: [cachedInputTokens] is a subset of [inputTokens] (the portion
  /// served from cache), so it is not added separately.
  int get totalTokens => inputTokens + outputTokens + thoughtsTokens;

  /// Keep the denominator paired with the measured subset when rolling up
  /// models, threads or historical records with missing cache data.
  AgentTokenUsageSummary plus(AgentTokenUsageSummary other) {
    final cached = cachedInputTokens;
    final next = other.cachedInputTokens;
    return AgentTokenUsageSummary(
      modelId: modelId,
      inputTokens: inputTokens + other.inputTokens,
      outputTokens: outputTokens + other.outputTokens,
      thoughtsTokens: thoughtsTokens + other.thoughtsTokens,
      cachedInputTokens: cached == null ? next : cached + (next ?? 0),
      measuredInputTokens: measuredInputTokens + other.measuredInputTokens,
      wakeCount: wakeCount + other.wakeCount,
    );
  }

  /// Share of measured input served from cache. Clamp inconsistent provider
  /// counts so a hit rate can never exceed 100%.
  double? get cacheHitRate =>
      measuredInputTokens > 0 && cachedInputTokens != null
      ? (cachedInputTokens! / measuredInputTokens).clamp(0.0, 1.0)
      : null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AgentTokenUsageSummary &&
          modelId == other.modelId &&
          inputTokens == other.inputTokens &&
          outputTokens == other.outputTokens &&
          thoughtsTokens == other.thoughtsTokens &&
          cachedInputTokens == other.cachedInputTokens &&
          measuredInputTokens == other.measuredInputTokens &&
          wakeCount == other.wakeCount;

  @override
  int get hashCode => Object.hash(
    modelId,
    inputTokens,
    outputTokens,
    thoughtsTokens,
    cachedInputTokens,
    measuredInputTokens,
    wakeCount,
  );

  @override
  String toString() =>
      'AgentTokenUsageSummary(model: $modelId, in: $inputTokens, '
      'out: $outputTokens, thoughts: $thoughtsTokens, '
      'cached: $cachedInputTokens, wakes: $wakeCount)';
}

/// Per-instance token usage with full per-model breakdown.
///
/// Used by the template stats view to show each instance's contribution
/// to the aggregate token expenditure, with the same per-model detail
/// as the aggregate table.
@immutable
class InstanceTokenBreakdown {
  const new({
    required this.agentId,
    required this.displayName,
    required this.lifecycle,
    required this.summaries,
  });

  final String agentId;
  final String displayName;
  final AgentLifecycle lifecycle;
  final List<AgentTokenUsageSummary> summaries;

  /// Total tokens across all models.
  int get totalTokens =>
      summaries.fold<int>(0, (sum, s) => sum + s.totalTokens);

  static const _listEquality = ListEquality<AgentTokenUsageSummary>();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstanceTokenBreakdown &&
          agentId == other.agentId &&
          displayName == other.displayName &&
          lifecycle == other.lifecycle &&
          _listEquality.equals(summaries, other.summaries);

  @override
  int get hashCode => Object.hash(
    agentId,
    displayName,
    lifecycle,
    _listEquality.hash(summaries),
  );

  @override
  String toString() =>
      'InstanceTokenBreakdown(agent: <redacted>, name: <redacted>, '
      'lifecycle: $lifecycle, totalTokens: $totalTokens)';
}
