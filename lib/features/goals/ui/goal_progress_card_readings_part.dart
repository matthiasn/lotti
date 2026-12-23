part of 'goal_progress_card.dart';

class _BloodPressureDimensionCard extends StatelessWidget {
  const new({
    required this.metrics,
    required this.today,
    this.scrollGroup,
  });

  final LinkedScrollGroup? scrollGroup;
  final _BloodPressureMetrics metrics;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final number = NumberFormat.decimalPattern(locale);
    final systolic = _metricSummary(metrics.systolic, today: today);
    final diastolic = _metricSummary(metrics.diastolic, today: today);
    final hasData = systolic.hasData && diastolic.hasData;
    final met = hasData && systolic.met && diastolic.met;
    final systolicVerdict =
        metrics.systolic.readingVerdict ?? GoalReadingVerdict.none;
    final diastolicVerdict =
        metrics.diastolic.readingVerdict ?? GoalReadingVerdict.none;
    final onTargetToday =
        systolic.latestOnTargetToday && diastolic.latestOnTargetToday;
    final systolicColor = tokens.colors.alert.error.defaultColor;
    final diastolicColor = tokens.colors.alert.info.defaultColor;
    final range = _metricDateRange([metrics.systolic, metrics.diastolic]);
    final unit = metrics.systolic.unitName?.trim() ?? '';
    final unitSuffix = unit.isEmpty ? '' : ' $unit';
    final yValues = <num>[
      metrics.systolic.target,
      metrics.diastolic.target,
      ...metrics.systolic.days
          .where((day) => day.isObserved)
          .map((day) => day.value),
      ...metrics.diastolic.days
          .where((day) => day.isObserved)
          .map((day) => day.value),
    ];
    final reading = hasData
        ? '${formatGoalAggregate(number, _metricDisplayValue(metrics.systolic, systolic))} / '
              '${formatGoalAggregate(number, _metricDisplayValue(metrics.diastolic, diastolic))}'
              '$unitSuffix'
        : '—';
    final (
      judged,
      verdict,
    ) = goalReadingRank(systolicVerdict) >= goalReadingRank(diastolicVerdict)
        ? (metrics.systolic, systolicVerdict)
        : (metrics.diastolic, diastolicVerdict);
    // The pair rests on no more days than the half with fewer.
    final readingDays = [
      metrics.systolic.readingDays,
      metrics.diastolic.readingDays,
    ].where((days) => days > 0).fold(judged.readingDays, math.min);
    String pair(num upper, num lower) =>
        '${formatGoalAggregate(number, upper, against: metrics.systolic.target)}'
        ' / '
        '${formatGoalAggregate(number, lower, against: metrics.diastolic.target)}';
    final average = _hasAverage(verdict)
        ? pair(systolic.current, diastolic.current)
        : null;
    return DesignSystemSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DimensionHeader(
            kind: GoalDimensionKind.health,
            title: context.messages.dashboardHealthBloodPressure,
            source: context.messages.goalDimensionHealthSource,
            reading: reading,
            met: met,
            hasData: hasData,
            averageReading: average == null
                ? null
                : '$goalAverageSymbol $average',
            averageColor: tokens.colors.text.mediumEmphasis,
            verdict: hasData && !onTargetToday
                ? _readingVerdict(context, judged, verdict)
                : null,
            onTargetToday: onTargetToday,
          ),
          // No data, no plot: an empty frame with a date range under it and
          // nothing between them reads as a chart that failed to draw.
          if (range != null && hasData) ...[
            SizedBox(height: tokens.spacing.step4),
            SizedBox(
              height: tokens.spacing.step13,
              child: TimeSeriesMultiLineChart(
                lineBarsData: [
                  _bloodPressureLine(metrics.systolic, systolicColor),
                  _bloodPressureLine(metrics.diastolic, diastolicColor),
                ],
                rangeStart: range.start,
                rangeEnd: range.end,
                minVal: yValues.reduce(math.min),
                maxVal: yValues.reduce(math.max),
                unit: unit,
                dateOnly: true,
                seriesLabels: [
                  context.messages.dashboardHealthSystolic,
                  context.messages.dashboardHealthDiastolic,
                ],
                horizontalLines: [
                  _targetLine(metrics.systolic.target, systolicColor),
                  _targetLine(metrics.diastolic.target, diastolicColor),
                ],
              ),
            ),
            DashboardChartDateAxis(
              rangeStart: range.start,
              rangeEnd: range.end,
              dateOnly: true,
            ),
            SizedBox(height: tokens.spacing.step3),
            // Two lines, two entries. Each carries its own threshold as a
            // quiet annotation instead of claiming a second swatch of the
            // same hue. Centered: the legend annotates the card, it is not a
            // row in the leading-aligned data stack.
            SizedBox(
              width: double.infinity,
              child: DashboardChartLegend(
                alignment: WrapAlignment.center,
                entries: [
                  DashboardLegendEntry(
                    color: systolicColor,
                    label: context.messages.dashboardHealthSystolic,
                    annotation: _targetAnnotation(context, metrics.systolic),
                  ),
                  DashboardLegendEntry(
                    color: diastolicColor,
                    label: context.messages.dashboardHealthDiastolic,
                    annotation: _targetAnnotation(context, metrics.diastolic),
                  ),
                ],
              ),
            ),
            SizedBox(height: tokens.spacing.step3),
            _DimensionSummaryNote(
              text: _readingSentence(
                context,
                judged,
                verdict: verdict,
                readingDays: readingDays,
                average: pair(systolic.current, diastolic.current),
                target: pair(
                  metrics.systolic.target,
                  metrics.diastolic.target,
                ),
              ),
            ),
          ]
          // See [_MetricDimensionCard]: only the no-data case says something
          // the header's status caption does not.
          else ...[
            SizedBox(height: tokens.spacing.step3),
            _DimensionSummaryNote(
              text: context.messages.goalDimensionNoDataNote,
            ),
          ],
        ],
      ),
    );
  }
}

/// Whether [verdict] stands on an average worth quoting.
bool _hasAverage(GoalReadingVerdict verdict) =>
    verdict == GoalReadingVerdict.onTarget ||
    verdict == GoalReadingVerdict.offTarget;

/// A measurement's own verdict, under its latest reading.
_DimensionVerdict _readingVerdict(
  BuildContext context,
  GoalMetricProgressView metric,
  GoalReadingVerdict verdict,
) {
  final colors = context.designTokens.colors;
  return (
    label: goalReadingLabel(
      context.messages,
      verdict: verdict,
      direction: metric.direction,
    ),
    ink: switch (verdict) {
      GoalReadingVerdict.none ||
      GoalReadingVerdict.few => colors.text.mediumEmphasis,
      GoalReadingVerdict.onTarget => colors.alert.success.ink,
      GoalReadingVerdict.offTarget => colors.alert.warning.ink,
    },
  );
}

/// A measurement in one sentence: its average, the days it rests on and the
/// target — or that there are too few readings for one, or none lately.
String _readingSentence(
  BuildContext context,
  GoalMetricProgressView metric, {
  required GoalReadingVerdict verdict,
  required String average,
  required String target,
  int? readingDays,
}) {
  final messages = context.messages;
  final days = readingDays ?? metric.readingDays;
  final last = metric.latestReading?.recordedAt;
  if (verdict == GoalReadingVerdict.none && last != null) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return messages.goalReadingNone(DateFormat.MMMMd(locale).format(last));
  }
  if (!_hasAverage(verdict)) return messages.goalReadingFew(days);
  final sign = switch (metric.direction) {
    GoalDirection.atLeast => '≥',
    GoalDirection.atMost => '≤',
  };
  final unit = metric.unitName;
  return messages.goalReadingAverage(
    _valueWithUnit(average, unit),
    days,
    '$sign ${_valueWithUnit(target, unit)}',
  );
}
