import 'dart:math' as math;

import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_health_data_types.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/goals/evaluation/goal_evaluation.dart';
import 'package:lotti/features/goals/evaluation/goal_signal_window.dart';
import 'package:lotti/logic/signals/signal_day_buckets.dart';

/// Pure fold of a [GoalCriterion] tree over a [GoalSignalWindow].
///
/// This is the deterministic tier of the goal-agent wake architecture
/// (ADR 0054): it runs on every tick, on every device, and costs nothing.
/// The LLM only ever *restates* what this evaluator computed — it never
/// derives progress itself.
class GoalProgressEvaluator {
  const new();

  /// A trend may make an unmet health target on-track only when its fitted
  /// trajectory reaches the threshold within four weeks.
  static const trendProjectionHorizonDays = 28;

  static const _minimumTrendSamples = 4;

  /// The largest ratio an unmet criterion reports: the double just below 1.
  ///
  /// A mean of child ratios can round up to exactly 1.0 (`(1 + (1 - 2^-53))
  /// / 2 == 1.0`), which would read as full attainment for a composite whose
  /// children are not all met. Unmet composites are capped here so that
  /// `ratio == 1` and `satisfied` stay the same statement at every node.
  static const double maxUnmetRatio = 1 - 1 / (1 << 53);

  /// Evaluates [criterion] for the period containing [reference].
  ///
  /// `satisfied` and the per-node results cover the whole tree. Everything
  /// the status is judged on covers [goalActionPart] alone.
  GoalEvaluation evaluate(
    GoalCriterion criterion,
    GoalSignalWindow signals,
    DateTime reference,
  ) {
    final results = <String, GoalCriterionResult>{};
    final root = _node(criterion, signals, reference, results);
    final actions = goalActionPart(criterion);
    final part = _node(actions, signals, reference, {});
    return GoalEvaluation(
      attainment: part.result.ratio,
      satisfied: root.result.satisfied,
      dataCoverage: part.coverage,
      overallCoverage: root.coverage,
      results: results,
      paceFeasible: part.result.paceFeasible,
      deficit: part.result.deficit,
      buffer: part.result.buffer,
      onTrackByTrend: _onTrackByTrend(actions, results),
      pacedAttainment: part.pacedRatio,
      lastChance: part.lastChance,
      quotaLost: part.quotaLost,
    );
  }

  /// Attainment over just the trailing [days] days — the "recovering"
  /// signal: a bad trailing week with on-pace recent days is a turnaround,
  /// not a failure.
  ///
  /// Metric and measurable leaves are re-windowed to `rollingDays(days)`;
  /// habit leaves are excluded (a weekly quota has no meaningful 3-day
  /// slice). Composites fold the included children — mean for allOf and
  /// atLeastCount, max for anyOf. Returns null when the tree contains no
  /// re-windowable leaf. Judges [goalActionPart], like the status it turns.
  double? shortTermAttainment(
    GoalCriterion criterion,
    GoalSignalWindow signals,
    DateTime reference, {
    int days = 3,
  }) => _shortTerm(goalActionPart(criterion), signals, reference, days);

  double? _shortTerm(
    GoalCriterion criterion,
    GoalSignalWindow signals,
    DateTime reference,
    int days,
  ) {
    final window = GoalWindow.rollingDays(count: days);
    switch (criterion) {
      case GoalCriterionUnsupported():
        return null;
      case GoalCriterionMetric(
        :final dataType,
        :final aggregation,
        :final target,
        :final direction,
      ):
        final range = window.periodRange(reference);
        final series = signals.quantitativeInRange(
          dataType,
          range.start,
          range.end,
        );
        return _leafRatio(series, aggregation, target, direction);
      case GoalCriterionMeasurable(
        :final dataTypeId,
        :final aggregation,
        :final target,
        :final direction,
      ):
        final range = window.periodRange(reference);
        final series = signals.measurableInRange(
          dataTypeId,
          range.start,
          range.end,
        );
        return _leafRatio(series, aggregation, target, direction);
      case GoalCriterionCategoryTime(
        :final criterionId,
        :final aggregation,
        :final targetHours,
        :final direction,
      ):
        final range = window.periodRange(reference);
        final series = _zeroFilledCategoryTime(
          signals: signals,
          criterionId: criterionId,
          range: range,
          reference: reference,
        );
        return _leafRatio(
          series,
          aggregation,
          targetHours,
          direction,
          countPositiveValues: true,
        );
      case GoalCriterionLabelTime(
        :final criterionId,
        :final aggregation,
        :final targetHours,
        :final direction,
      ):
        final range = window.periodRange(reference);
        final series = _zeroFilledTime(
          recorded: signals.labelTimeInRange(
            criterionId,
            range.start,
            range.end,
          ),
          range: range,
          reference: reference,
        );
        return _leafRatio(
          series,
          aggregation,
          targetHours,
          direction,
          countPositiveValues: true,
        );
      case GoalCriterionCheckInTime(
        :final aggregation,
        :final targetMinutes,
        :final direction,
      ):
        final range = window.periodRange(reference);
        final series = _zeroFilledTime(
          recorded: signals.checkInTimeInRange(range.start, range.end),
          range: range,
          reference: reference,
        );
        return _leafRatio(
          series,
          aggregation,
          targetMinutes,
          direction,
          countPositiveValues: true,
        );
      case GoalCriterionHabit(
        :final habitId,
        :final window,
        :final targetCount,
      ):
        // Only rolling habit leaves have a meaningful short slice — a
        // calendar-week quota has no 3-day sub-target. A rolling routine with
        // strong recent days but a weak trailing week is a turnaround, so its
        // short slice reads high and routes the policy to `recovering`.
        if (window is! GoalWindowRollingDays) return null;
        final range = GoalWindow.rollingDays(
          count: days,
        ).periodRange(reference);
        final byDay = signals.habitSuccessesInRange(
          habitId,
          range.start,
          range.end,
        );
        final creditable = byDay.values.where((count) => count > 0).length;
        final shortTarget = targetCount * days / window.count;
        return shortTarget <= 0
            ? 1.0
            : math.min(1, creditable / shortTarget).toDouble();
      case GoalCriterionAllOf(:final criteria):
      case GoalCriterionAtLeastCount(:final criteria):
        final values = _shortTermChildren(criteria, signals, reference, days);
        if (values.isEmpty) return null;
        return values.reduce((a, b) => a + b) / values.length;
      case GoalCriterionAnyOf(:final criteria):
        final values = _shortTermChildren(criteria, signals, reference, days);
        if (values.isEmpty) return null;
        return values.reduce(math.max);
    }
  }

  List<double> _shortTermChildren(
    List<GoalCriterion> criteria,
    GoalSignalWindow signals,
    DateTime reference,
    int days,
  ) => [
    for (final child in criteria)
      if (_shortTerm(child, signals, reference, days) case final double value)
        value,
  ];

  _NodeOutcome _node(
    GoalCriterion criterion,
    GoalSignalWindow signals,
    DateTime reference,
    Map<String, GoalCriterionResult> results,
  ) {
    final outcome = switch (criterion) {
      GoalCriterionUnsupported(:final criterionId) => _unsupportedLeaf(
        criterionId,
      ),
      GoalCriterionMetric(
        :final criterionId,
        :final dataType,
        :final window,
        :final aggregation,
        :final target,
        :final direction,
      ) =>
        _metricLeaf(
          criterionId: criterionId,
          series: () {
            final range = window.periodRange(reference);
            return signals.quantitativeInRange(
              dataType,
              range.start,
              range.end,
            );
          }(),
          window: window,
          reference: reference,
          aggregation: aggregation,
          target: target,
          direction: direction,
          projectsHealthTrend: GoalHealthDataTypes.supported.contains(
            dataType,
          ),
        ),
      GoalCriterionMeasurable(
        :final criterionId,
        :final dataTypeId,
        :final window,
        :final aggregation,
        :final target,
        :final direction,
      ) =>
        _metricLeaf(
          criterionId: criterionId,
          series: () {
            final range = window.periodRange(reference);
            return signals.measurableInRange(
              dataTypeId,
              range.start,
              range.end,
            );
          }(),
          window: window,
          reference: reference,
          aggregation: aggregation,
          target: target,
          direction: direction,
        ),
      GoalCriterionCategoryTime(
        :final criterionId,
        :final window,
        :final aggregation,
        :final targetHours,
        :final direction,
      ) =>
        _metricLeaf(
          criterionId: criterionId,
          series: _zeroFilledCategoryTime(
            signals: signals,
            criterionId: criterionId,
            range: window.periodRange(reference),
            reference: reference,
          ),
          window: window,
          reference: reference,
          aggregation: aggregation,
          target: targetHours,
          direction: direction,
          countPositiveValues: true,
        ),
      GoalCriterionLabelTime(
        :final criterionId,
        :final window,
        :final aggregation,
        :final targetHours,
        :final direction,
      ) =>
        _metricLeaf(
          criterionId: criterionId,
          series: _zeroFilledTime(
            recorded: signals.labelTimeInRange(
              criterionId,
              window.periodRange(reference).start,
              window.periodRange(reference).end,
            ),
            range: window.periodRange(reference),
            reference: reference,
          ),
          window: window,
          reference: reference,
          aggregation: aggregation,
          target: targetHours,
          direction: direction,
          countPositiveValues: true,
        ),
      GoalCriterionCheckInTime(
        :final criterionId,
        :final window,
        :final aggregation,
        :final targetMinutes,
        :final direction,
      ) =>
        _metricLeaf(
          criterionId: criterionId,
          series: _zeroFilledTime(
            recorded: signals.checkInTimeInRange(
              window.periodRange(reference).start,
              window.periodRange(reference).end,
            ),
            range: window.periodRange(reference),
            reference: reference,
          ),
          window: window,
          reference: reference,
          aggregation: aggregation,
          target: targetMinutes,
          direction: direction,
          countPositiveValues: true,
          fitsInOneDay: true,
        ),
      GoalCriterionHabit(
        :final criterionId,
        :final habitId,
        :final window,
        :final targetCount,
      ) =>
        _habitLeaf(
          criterionId: criterionId,
          habitId: habitId,
          window: window,
          targetCount: targetCount,
          signals: signals,
          reference: reference,
        ),
      GoalCriterionAllOf(:final criterionId, :final criteria) => _composite(
        criterionId: criterionId,
        criteria: criteria,
        signals: signals,
        reference: reference,
        results: results,
        kind: _CompositeKind.allOf,
      ),
      GoalCriterionAnyOf(:final criterionId, :final criteria) => _composite(
        criterionId: criterionId,
        criteria: criteria,
        signals: signals,
        reference: reference,
        results: results,
        kind: _CompositeKind.anyOf,
      ),
      GoalCriterionAtLeastCount(
        :final criterionId,
        :final criteria,
        :final successes,
      ) =>
        _composite(
          criterionId: criterionId,
          criteria: criteria,
          signals: signals,
          reference: reference,
          results: results,
          kind: _CompositeKind.atLeastCount,
          successes: successes,
        ),
    };
    results[outcome.result.criterionId] = outcome.result;
    return outcome;
  }

  _NodeOutcome _metricLeaf({
    required String criterionId,
    required Map<DateTime, num> series,
    required GoalWindow window,
    required DateTime reference,
    required GoalAggregation aggregation,
    required num target,
    required GoalDirection direction,
    bool countPositiveValues = false,
    bool projectsHealthTrend = false,
    bool fitsInOneDay = false,
  }) {
    final sampleCount = series.length;
    final actual = _aggregate(
      series,
      aggregation,
      countPositiveValues: countPositiveValues,
    );
    final double ratio;
    final bool satisfied;
    if (sampleCount == 0) {
      // No signal at all: never conclude anything (not even "under the cap"
      // for atMost) — coverage below routes this to insufficientData.
      ratio = 0;
      satisfied = false;
    } else {
      (ratio, satisfied) = _compare(actual, target, direction);
    }
    final projectedDaysToTarget =
        !satisfied &&
            projectsHealthTrend &&
            aggregation == GoalAggregation.dailySumThenAverage &&
            window is GoalWindowRollingDays
        ? _projectedDaysToTarget(series, actual, target, direction)
        : null;
    final elapsed = window.elapsedDays(reference);
    final coverage = elapsed == 0
        ? 1.0
        : math.min(1, sampleCount / elapsed).toDouble();
    // A minimum over a calendar period that one day can fill is still open
    // until the period's last day.
    final open =
        fitsInOneDay &&
        !satisfied &&
        direction == GoalDirection.atLeast &&
        aggregation == GoalAggregation.sum &&
        (window is GoalWindowCalendarWeek || window is GoalWindowCalendarMonth);
    return _NodeOutcome(
      pacedRatio: open ? 1 : null,
      lastChance: open && elapsed >= window.lengthInDays(reference),
      result: GoalCriterionResult(
        criterionId: criterionId,
        actual: actual,
        target: target,
        ratio: ratio,
        satisfied: satisfied,
        sampleCount: sampleCount,
        projectedDaysToTarget: projectedDaysToTarget,
      ),
      coverage: coverage,
    );
  }

  int? _projectedDaysToTarget(
    Map<DateTime, num> series,
    num actual,
    num target,
    GoalDirection direction,
  ) {
    if (series.length < _minimumTrendSamples) return null;
    final samples = series.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final firstDay = samples.first.key;
    final xs = [
      for (final sample in samples)
        sample.key.difference(firstDay).inDays.toDouble(),
    ];
    final ys = [for (final sample in samples) sample.value.toDouble()];
    final meanX = xs.reduce((a, b) => a + b) / xs.length;
    final meanY = ys.reduce((a, b) => a + b) / ys.length;
    var covariance = 0.0;
    var variance = 0.0;
    for (var index = 0; index < xs.length; index++) {
      final xDelta = xs[index] - meanX;
      covariance += xDelta * (ys[index] - meanY);
      variance += xDelta * xDelta;
    }
    if (variance == 0) return null;
    final slope = covariance / variance;
    final midpoint = ys.length ~/ 2;
    final earlierMean = ys.take(midpoint).reduce((a, b) => a + b) / midpoint;
    final laterValues = ys.skip(midpoint).toList();
    final laterMean = laterValues.reduce((a, b) => a + b) / laterValues.length;
    final favorable = switch (direction) {
      GoalDirection.atLeast => slope > 0 && laterMean > earlierMean,
      GoalDirection.atMost => slope < 0 && laterMean < earlierMean,
    };
    if (!favorable) return null;

    final aggregateMeetsTarget = switch (direction) {
      GoalDirection.atLeast => actual >= target,
      GoalDirection.atMost => actual <= target,
    };
    if (aggregateMeetsTarget) return 0;
    final days = switch (direction) {
      GoalDirection.atLeast => (target - actual) / slope,
      GoalDirection.atMost => (actual - target) / -slope,
    };
    if (!days.isFinite || days < 0 || days > trendProjectionHorizonDays) {
      return null;
    }
    return days.ceil();
  }

  bool _onTrackByTrend(
    GoalCriterion criterion,
    Map<String, GoalCriterionResult> results,
  ) {
    bool leafOnTrack(String criterionId) {
      final result = results[criterionId];
      return result != null &&
          (result.satisfied || result.projectedDaysToTarget != null);
    }

    return switch (criterion) {
      GoalCriterionUnsupported() => false,
      GoalCriterionMetric(:final criterionId) => leafOnTrack(criterionId),
      GoalCriterionHabit(:final criterionId) ||
      GoalCriterionMeasurable(:final criterionId) ||
      GoalCriterionCategoryTime(
        :final criterionId,
      ) ||
      GoalCriterionLabelTime(
        :final criterionId,
      ) ||
      GoalCriterionCheckInTime(
        :final criterionId,
      ) => results[criterionId]?.satisfied ?? false,
      GoalCriterionAllOf(:final criteria) =>
        criteria.isNotEmpty &&
            criteria.every((child) => _onTrackByTrend(child, results)),
      GoalCriterionAnyOf(:final criteria) => criteria.any(
        (child) => _onTrackByTrend(child, results),
      ),
      GoalCriterionAtLeastCount(:final criteria, :final successes) =>
        criteria.where((child) => _onTrackByTrend(child, results)).length >=
            successes,
    };
  }

  /// Time entries are the user's explicit ledger: within that ledger, no row
  /// for a category/day means zero tracked time, not a broken sensor. Filling
  /// elapsed days makes an at-most-zero curfew evaluable while the UI and
  /// prompts remain honest that only tracked time counts.
  Map<DateTime, num> _zeroFilledCategoryTime({
    required GoalSignalWindow signals,
    required String criterionId,
    required ({DateTime start, DateTime end}) range,
    required DateTime reference,
  }) {
    final today = GoalWindow.dayUtc(reference);
    final end = range.end.isBefore(today) ? range.end : today;
    final recorded = signals.categoryTimeInRange(
      criterionId,
      range.start,
      end,
    );
    return _zeroFilledTime(
      recorded: recorded,
      range: range,
      reference: reference,
    );
  }

  Map<DateTime, num> _zeroFilledTime({
    required Map<DateTime, num> recorded,
    required ({DateTime start, DateTime end}) range,
    required DateTime reference,
  }) {
    final today = GoalWindow.dayUtc(reference);
    final end = range.end.isBefore(today) ? range.end : today;
    return {
      for (
        var day = range.start;
        !day.isAfter(end);
        day = day.add(const Duration(days: 1))
      )
        day: recorded[day] ?? 0,
    };
  }

  _NodeOutcome _habitLeaf({
    required String criterionId,
    required String habitId,
    required GoalWindow window,
    required int targetCount,
    required GoalSignalWindow signals,
    required DateTime reference,
  }) {
    final range = window.periodRange(reference);
    final byDay = signals.habitSuccessesInRange(
      habitId,
      range.start,
      range.end,
    );

    if (window is GoalWindowRollingDays) {
      // The rolling model measures DAYS with a success (at most one per
      // day) — a habit logged twice in a day is still one creditable day.
      final creditable = byDay.values.where((count) => count > 0).length;
      return _rollingHabitLeaf(
        criterionId: criterionId,
        byDay: byDay,
        range: range,
        window: window,
        targetCount: targetCount,
        reference: reference,
        creditable: creditable,
        satisfied: creditable >= targetCount,
        ratio: targetCount <= 0
            ? 1.0
            : math.min(1, creditable / targetCount).toDouble(),
      );
    }

    // Calendar-window habits keep the pre-migration quota semantics: the
    // raw completion count (a habit logged twice today counts twice), and
    // the pace model for feasibility.
    final actual = byDay.values.fold<int>(0, (sum, count) => sum + count);
    final satisfied = actual >= targetCount;
    final ratio = targetCount <= 0
        ? 1.0
        : math.min(1, actual / targetCount).toDouble();
    // Pace: only calendar periods have a fixed end to run out of road
    // against; each remaining day is worth at most one creditable success,
    // and today only counts if it has not already been credited.
    bool? paceFeasible;
    double? pacedRatio;
    var lastChance = false;
    if (!satisfied &&
        (window is GoalWindowCalendarWeek ||
            window is GoalWindowCalendarMonth)) {
      final day = GoalWindow.dayUtc(reference);
      final todayCredited = (byDay[day] ?? 0) > 0;
      final creditableRemaining =
          range.end.difference(day).inDays + (todayCredited ? 0 : 1);
      paceFeasible = targetCount - actual <= creditableRemaining;
      pacedRatio = math.min(1, (actual + creditableRemaining) / targetCount);
      // A quota of every day never had a day to spare, so having none left
      // says nothing.
      lastChance =
          targetCount - actual == creditableRemaining &&
          targetCount < window.lengthInDays(reference);
    }
    return _NodeOutcome(
      pacedRatio: pacedRatio,
      lastChance: lastChance,
      quotaLost: pacedRatio != null && pacedRatio < goalOffTrackThreshold,
      result: GoalCriterionResult(
        criterionId: criterionId,
        actual: actual,
        target: targetCount,
        ratio: ratio,
        satisfied: satisfied,
        sampleCount: byDay.length,
        paceFeasible: paceFeasible,
      ),
      // A habit with no completion is genuinely uncompleted — absence IS
      // signal here, unlike a silent step tracker.
      coverage: 1,
    );
  }

  /// The rolling-window habit leaf: no pace/dead-zone, just a deficit
  /// (days-to-recovery) and, at or above rate, a buffer (days until the
  /// count would drop below target).
  _NodeOutcome _rollingHabitLeaf({
    required String criterionId,
    required Map<DateTime, int> byDay,
    required ({DateTime start, DateTime end}) range,
    required GoalWindowRollingDays window,
    required int targetCount,
    required DateTime reference,
    required int creditable,
    required bool satisfied,
    required double ratio,
  }) {
    final today = GoalWindow.dayUtc(reference);
    bool doneOn(DateTime day) => (byDay[day] ?? 0) > 0;

    // In-window success days, oldest first.
    final successDays = [
      for (var i = 0; i < window.count; i++)
        if (doneOn(range.start.add(Duration(days: i))))
          range.start.add(Duration(days: i)),
    ];

    // Days-to-recovery: the fewest days of perfect adherence to bring the
    // rolling count back to target, SIMULATING the window sliding forward —
    // each future success day also ages the oldest in-window successes out,
    // so a static `target - creditable` understates it when an old success
    // sits at the window's left edge. Adherence starts today while today is
    // still uncredited — completing it is the first day of recovery — and
    // tomorrow otherwise, so after `f` days the window ends on the last of
    // them.
    final firstAdherenceOffset = doneOn(today) ? 1 : 0;
    var deficit = 0;
    if (creditable < targetCount) {
      for (var f = 1; f <= targetCount; f++) {
        final lastAdherenceDay = today.add(
          Duration(days: firstAdherenceOffset + f - 1),
        );
        final windowStart = lastAdherenceDay.subtract(
          Duration(days: window.count - 1),
        );
        final surviving = successDays
            .where((d) => !d.isBefore(windowStart))
            .length;
        if (surviving + f >= targetCount) {
          deficit = f;
          break;
        }
        // target <= window.count guarantees a hit by f == targetCount.
        deficit = f;
      }
    }

    // Buffer: days until the count would drop below target if no new success
    // arrives. The critical success is the `(creditable - target)`-th oldest
    // (0-indexed) — losing everything older than it still leaves `target` in
    // the window. Defined whenever at or above target (slack included), so a
    // goal with extra completions still shows its (larger) buffer.
    int? buffer;
    if (creditable >= targetCount && targetCount > 0) {
      final critical = successDays[creditable - targetCount];
      buffer = critical.difference(range.start).inDays;
    }

    return _NodeOutcome(
      // Every day counts, and today is not over.
      pacedRatio: targetCount >= window.count && !satisfied && !doneOn(today)
          ? math.min(1, (creditable + 1) / targetCount).toDouble()
          : null,
      result: GoalCriterionResult(
        criterionId: criterionId,
        actual: creditable,
        target: targetCount,
        ratio: ratio,
        satisfied: satisfied,
        sampleCount: byDay.length,
        deficit: deficit,
        buffer: buffer,
      ),
      coverage: 1,
    );
  }

  _NodeOutcome _composite({
    required String criterionId,
    required List<GoalCriterion> criteria,
    required GoalSignalWindow signals,
    required DateTime reference,
    required Map<String, GoalCriterionResult> results,
    required _CompositeKind kind,
    int successes = 0,
  }) {
    if (criteria.isEmpty) {
      throw ArgumentError(
        'Composite criterion $criterionId has no children.',
      );
    }
    final children = [
      for (final child in criteria) _node(child, signals, reference, results),
    ];
    final satisfiedCount = children.where((c) => c.result.satisfied).length;
    double fold(Iterable<double> ratios) {
      final sorted = [...ratios]..sort((a, b) => b.compareTo(a));
      final counted = switch (kind) {
        _CompositeKind.allOf => sorted,
        _CompositeKind.anyOf => sorted.take(1),
        _CompositeKind.atLeastCount => sorted.take(math.max(1, successes)),
      };
      return counted.reduce((a, b) => a + b) / counted.length;
    }

    var ratio = fold(children.map((c) => c.result.ratio));
    final bool satisfied;
    final num target;
    final bool? pace;
    switch (kind) {
      case _CompositeKind.allOf:
        satisfied = satisfiedCount == children.length;
        target = children.length;
        pace = _paceAll(children);
      case _CompositeKind.anyOf:
        satisfied = satisfiedCount > 0;
        target = 1;
        // anyOf is atLeastCount(1), pace included.
        pace = _paceAtLeast(children, 1);
      case _CompositeKind.atLeastCount:
        satisfied = satisfiedCount >= successes;
        target = successes;
        pace = _paceAtLeast(children, successes);
    }
    if (!satisfied) ratio = math.min(ratio, maxUnmetRatio);
    // Capped like the ratio: rounding must not turn a near miss into pace.
    var pacedRatio = fold(children.map((c) => c.pacedRatio));
    if (children.where((c) => c.pacedRatio >= 1).length <
        switch (kind) {
          _CompositeKind.allOf => children.length,
          _CompositeKind.anyOf => 1,
          _CompositeKind.atLeastCount => successes,
        }) {
      pacedRatio = math.min(pacedRatio, maxUnmetRatio);
    }
    // Rolling-window routine hints. An `allOf` recovers only when its WORST
    // child recovers (max child deficit), and it holds rate only while EVERY
    // child does — so it loses rate when the first child's buffer runs out
    // (min child buffer, defined only when all children are at/above rate).
    // Only `allOf` of rolling habit leaves carries these; other composites
    // leave them null (the create flow builds routines as `allOf`).
    int? deficit;
    int? buffer;
    if (kind == _CompositeKind.allOf) {
      final childDeficits = [
        for (final c in children)
          if (c.result.deficit case final int d) d,
      ];
      if (childDeficits.isNotEmpty) {
        deficit = childDeficits.reduce(math.max);
      }
      final childBuffers = [for (final c in children) c.result.buffer];
      if (satisfied && childBuffers.every((b) => b != null)) {
        buffer = childBuffers.cast<int>().reduce(math.min);
      }
    }
    return _NodeOutcome(
      pacedRatio: pacedRatio,
      lastChance:
          kind == _CompositeKind.allOf && children.any((c) => c.lastChance),
      quotaLost: children.where((c) => !c.quotaLost).length < target,
      result: GoalCriterionResult(
        criterionId: criterionId,
        actual: satisfiedCount,
        target: target,
        ratio: ratio,
        satisfied: satisfied,
        sampleCount: children.map((c) => c.result.sampleCount).reduce(math.min),
        paceFeasible: pace,
        deficit: deficit,
        buffer: buffer,
      ),
      coverage: children.map((c) => c.coverage).reduce(math.min),
    );
  }

  /// allOf/atLeastCount pace: one infeasible child sinks the composite; a
  /// composite is only affirmatively on pace when some child said so and
  /// none said otherwise.
  bool? _paceAll(List<_NodeOutcome> children) {
    var sawTrue = false;
    for (final child in children) {
      switch (child.result.paceFeasible) {
        case false:
          return false;
        case true:
          sawTrue = true;
        case null:
          break;
      }
    }
    return sawTrue ? true : null;
  }

  /// atLeastCount (and anyOf, its `successes == 1` case) pace: the quota is
  /// dead only when fewer than [successes] children remain *possible*
  /// (satisfied, or not ruled out by their own pace); it is affirmatively on
  /// pace when at least [successes] children are already satisfied or
  /// affirmatively feasible. One impossible child must not sink a "2 of 3"
  /// goal whose other two legs are alive — nor an "either" whose other leg is
  /// already met, or is a metric that can still be.
  bool? _paceAtLeast(List<_NodeOutcome> children, int successes) {
    var possible = 0;
    var viable = 0;
    for (final child in children) {
      final result = child.result;
      if (result.satisfied || result.paceFeasible != false) possible++;
      if (result.satisfied || result.paceFeasible == true) viable++;
    }
    if (possible < successes) return false;
    if (viable >= successes) return true;
    return null;
  }

  /// The canonical aggregate the target is compared against: sums are exact
  /// ([canonicalSignalSum]) and the result is canonical
  /// ([canonicalSignalValue]) — independent of the series' iteration order,
  /// and exact for the decimals people log.
  num _aggregate(
    Map<DateTime, num> series,
    GoalAggregation aggregation, {
    bool countPositiveValues = false,
  }) {
    if (series.isEmpty) return 0;
    final raw = switch (aggregation) {
      GoalAggregation.dailySumThenAverage =>
        canonicalSignalSum(series.values) / series.length,
      GoalAggregation.sum => canonicalSignalSum(series.values),
      GoalAggregation.count =>
        countPositiveValues
            ? series.values.where((value) => value > 0).length
            : series.length,
      GoalAggregation.max => series.values.reduce(math.max),
    };
    return canonicalSignalValue(raw);
  }

  (double, bool) _compare(num actual, num target, GoalDirection direction) {
    switch (direction) {
      case GoalDirection.atLeast:
        final satisfied = actual >= target;
        // A non-positive target has no proportion to report — met or not.
        // A measurable can fall below zero, and "at least 0" missed must not
        // read as fully attained.
        final ratio = target <= 0
            ? (satisfied ? 1.0 : 0.0)
            : math.min(1, actual / target).toDouble();
        return (math.max(0, ratio).toDouble(), satisfied);
      case GoalDirection.atMost:
        if (actual <= target) return (1.0, true);
        final ratio = target <= 0
            ? 0.0
            : math.min(1, target / actual).toDouble();
        return (math.max(0, ratio).toDouble(), false);
    }
  }
}

enum _CompositeKind { allOf, anyOf, atLeastCount }

/// An unknown kind of leaf: nothing this build can measure, so nothing met
/// and no coverage. Phase A never evaluates a goal holding one (see
/// `goalCriterionHasUnsupported`); this keeps read-only previews total.
_NodeOutcome _unsupportedLeaf(String criterionId) => _NodeOutcome(
  result: GoalCriterionResult(
    criterionId: criterionId,
    actual: 0,
    target: 0,
    ratio: 0,
    satisfied: false,
    sampleCount: 0,
  ),
  coverage: 0,
);

class _NodeOutcome {
  new({
    required this.result,
    required this.coverage,
    double? pacedRatio,
    this.lastChance = false,
    this.quotaLost = false,
  }) : pacedRatio = pacedRatio ?? result.ratio;

  final GoalCriterionResult result;
  final double coverage;

  /// This node's part of [GoalEvaluation.pacedAttainment].
  final double pacedRatio;

  /// See [GoalEvaluation.lastChance].
  final bool lastChance;

  /// See [GoalEvaluation.quotaLost].
  final bool quotaLost;
}

/// Leaf ratio for [GoalProgressEvaluator.shortTermAttainment] — same compare
/// semantics as the full evaluation, without result bookkeeping.
double _leafRatio(
  Map<DateTime, num> series,
  GoalAggregation aggregation,
  num target,
  GoalDirection direction, {
  bool countPositiveValues = false,
}) {
  if (series.isEmpty) return 0;
  const evaluator = GoalProgressEvaluator();
  final actual = evaluator._aggregate(
    series,
    aggregation,
    countPositiveValues: countPositiveValues,
  );
  final (ratio, _) = evaluator._compare(actual, target, direction);
  return ratio;
}
