import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/features/insights/logic/time_bucketing.dart';
import 'package:lotti/features/insights/model/insights_models.dart';
import 'package:lotti/utils/time_range_utils.dart';

import 'time_bucketing_test_helpers.dart';

void main() {
  group('epochDay / dayStart', () {
    test('round-trips local calendar dates', () {
      final dates = [
        DateTime(2024, 3, 10),
        DateTime(2024, 10, 27),
        DateTime(1969, 12, 31),
        DateTime(2026, 6, 7),
      ];
      for (final date in dates) {
        expect(dayStart(epochDay(date)), date);
      }
    });

    test('all instants of one local day map to the same epoch day', () {
      final midnight = DateTime(2024, 3, 10);
      final lateEvening = DateTime(2024, 3, 10, 23, 59, 59);
      expect(epochDay(midnight), epochDay(lateEvening));
      expect(epochDay(DateTime(2024, 3, 11)), epochDay(midnight) + 1);
    });
  });

  group('nextLocalMidnight', () {
    test('preserves the input timezone flavor — UTC in, UTC out', () {
      final next = nextLocalMidnight(DateTime.utc(2024, 3, 9, 22));
      expect(next.isUtc, isTrue);
      expect(next, DateTime.utc(2024, 3, 10));
      // Local inputs (the only flavor the app produces) stay local.
      expect(nextLocalMidnight(DateTime(2024, 3, 9, 22)).isUtc, isFalse);
    });

    test('lands on the next calendar day across month and year ends', () {
      expect(
        nextLocalMidnight(DateTime(2024, 12, 31, 18)),
        DateTime(2025),
      );
      expect(
        nextLocalMidnight(DateTime(2024, 2, 29, 5)),
        DateTime(2024, 3),
      );
    });
  });

  group('intervalSeconds', () {
    test('merges overlapping and touching intervals', () {
      final merged = mergeOverlappingRanges([
        TimeRange(
          start: DateTime(2024, 3, 1, 10),
          end: DateTime(2024, 3, 1, 11),
        ),
        TimeRange(
          start: DateTime(2024, 3, 1, 10, 30),
          end: DateTime(2024, 3, 1, 12),
        ),
        TimeRange(
          start: DateTime(2024, 3, 1, 12),
          end: DateTime(2024, 3, 1, 13),
        ),
        TimeRange(
          start: DateTime(2024, 3, 1, 15),
          end: DateTime(2024, 3, 1, 16),
        ),
      ]);
      expect(merged, [
        TimeRange(
          start: DateTime(2024, 3, 1, 10),
          end: DateTime(2024, 3, 1, 13),
        ),
        TimeRange(
          start: DateTime(2024, 3, 1, 15),
          end: DateTime(2024, 3, 1, 16),
        ),
      ]);
      expect(intervalSeconds(merged), 4 * 3600);
    });

    test('nested interval does not extend the container', () {
      final merged = mergeOverlappingRanges([
        TimeRange(
          start: DateTime(2024, 3, 1, 10),
          end: DateTime(2024, 3, 1, 11, 30),
        ),
        TimeRange(
          start: DateTime(2024, 3, 1, 10, 30),
          end: DateTime(2024, 3, 1, 11),
        ),
      ]);
      expect(intervalSeconds(merged), 90 * 60);
    });
  });

  group('splitByLocalDay', () {
    // The laws of specs/lean/LottiMerge/DaySplit.lean, against the Dart and
    // this machine's time zone; the generator crosses both March 2024 DST
    // changes.
    glados.Glados(glados.any.entrySpec).test(
      'keeps the duration, stays within local days, and merges back',
      (spec) {
        final segments = splitByLocalDay(spec.start, spec.end);

        expect(
          segments.fold(Duration.zero, (sum, s) => sum + s.duration),
          spec.end.difference(spec.start),
        );
        expect(segments.first.start, spec.start);
        expect(segments.last.end, spec.end);
        for (var i = 0; i < segments.length; i++) {
          final segment = segments[i];
          expect(segment.end.isAfter(segment.start), isTrue);
          expect(
            segment.end.isAfter(nextLocalMidnight(segment.start)),
            isFalse,
            reason: 'a segment must end by the next local midnight',
          );
          if (i > 0) expect(segment.start, segments[i - 1].end);
        }
        expect(mergeOverlappingRanges(segments), [
          TimeRange(start: spec.start, end: spec.end),
        ]);
      },
      tags: 'glados',
    );
  });

  group('bucketize', () {
    test('splits a midnight-crossing entry across both days', () {
      final buckets = bucketize(
        [
          InsightsTimeRow(
            dateFrom: DateTime(2024, 3, 1, 23),
            dateTo: DateTime(2024, 3, 2, 1),
            categoryId: 'work',
          ),
        ],
        windowStartDay: epochDay(DateTime(2024, 3)),
      );
      final day1 = buckets.days[epochDay(DateTime(2024, 3))]!;
      final day2 = buckets.days[epochDay(DateTime(2024, 3, 2))]!;
      expect(day1['work']!.seconds, 3600);
      expect(day2['work']!.seconds, 3600);
    });

    test('clips entries overlapping the window start', () {
      final windowStartDay = epochDay(DateTime(2024, 3, 2));
      final buckets = bucketize(
        [
          InsightsTimeRow(
            dateFrom: DateTime(2024, 3, 1, 22),
            dateTo: DateTime(2024, 3, 2, 2),
            categoryId: 'work',
          ),
        ],
        windowStartDay: windowStartDay,
      );
      expect(buckets.days.keys, [windowStartDay]);
      expect(buckets.days[windowStartDay]!['work']!.seconds, 2 * 3600);
    });

    test('parallel same-category entries union-merge, not double-count', () {
      final buckets = bucketize(
        [
          InsightsTimeRow(
            dateFrom: DateTime(2024, 3, 1, 10),
            dateTo: DateTime(2024, 3, 1, 11, 30),
            categoryId: 'work',
          ),
          InsightsTimeRow(
            dateFrom: DateTime(2024, 3, 1, 10, 30),
            dateTo: DateTime(2024, 3, 1, 11, 15),
            categoryId: 'work',
          ),
        ],
        windowStartDay: epochDay(DateTime(2024, 3)),
      );
      expect(
        buckets.days[epochDay(DateTime(2024, 3))]!['work']!.seconds,
        90 * 60,
      );
    });

    test('different categories are counted independently', () {
      final buckets = bucketize(
        [
          InsightsTimeRow(
            dateFrom: DateTime(2024, 3, 1, 10),
            dateTo: DateTime(2024, 3, 1, 11),
            categoryId: 'work',
          ),
          InsightsTimeRow(
            dateFrom: DateTime(2024, 3, 1, 10),
            dateTo: DateTime(2024, 3, 1, 11),
            categoryId: null,
          ),
        ],
        windowStartDay: epochDay(DateTime(2024, 3)),
      );
      final cells = buckets.days[epochDay(DateTime(2024, 3))]!;
      expect(cells['work']!.seconds, 3600);
      expect(cells[null]!.seconds, 3600);
    });

    test('zero or negative duration rows are dropped', () {
      final buckets = bucketize(
        [
          InsightsTimeRow(
            dateFrom: DateTime(2024, 3, 1, 10),
            dateTo: DateTime(2024, 3, 1, 10),
            categoryId: 'work',
          ),
        ],
        windowStartDay: epochDay(DateTime(2024, 3)),
      );
      expect(buckets.days, isEmpty);
    });
  });

  group('dailyTotals / hourlyTotals', () {
    final buckets = bucketize(
      [
        InsightsTimeRow(
          dateFrom: DateTime(2024, 3, 1, 9, 30),
          dateTo: DateTime(2024, 3, 1, 11, 15),
          categoryId: 'work',
        ),
      ],
      windowStartDay: epochDay(DateTime(2024, 3)),
    );

    test('dailyTotals zero-fills missing days, index-aligned to range', () {
      final range = InsightsRange(
        startDay: epochDay(DateTime(2024, 2, 29)),
        endDayExclusive: epochDay(DateTime(2024, 3, 3)),
      );
      final totals = dailyTotals(buckets, range);
      expect(totals, hasLength(3));
      expect(totals[0], isEmpty);
      expect(totals[1], {'work': 105 * 60});
      expect(totals[2], isEmpty);
    });

    test('hourlyTotals slices merged intervals at hour boundaries', () {
      final hours = hourlyTotals(buckets, epochDay(DateTime(2024, 3)));
      expect(hours, hasLength(24));
      expect(hours[9], {'work': 30 * 60});
      expect(hours[10], {'work': 3600});
      expect(hours[11], {'work': 15 * 60});
      expect(hours[12], isEmpty);
    });
  });

  group('granularityFor / weekStartDay', () {
    InsightsRange rangeOfDays(int days) =>
        InsightsRange(startDay: 19000, endDayExclusive: 19000 + days);

    test('1 day → hour, ≤120 days → day, >120 days → week', () {
      expect(granularityFor(rangeOfDays(1)), InsightsGranularity.hour);
      expect(granularityFor(rangeOfDays(2)), InsightsGranularity.day);
      expect(granularityFor(rangeOfDays(120)), InsightsGranularity.day);
      expect(granularityFor(rangeOfDays(121)), InsightsGranularity.week);
    });

    test('weekStartDay maps every day to its Monday', () {
      // 2024-03-04 was a Monday.
      final monday = epochDay(DateTime(2024, 3, 4));
      for (var offset = 0; offset < 7; offset++) {
        expect(weekStartDay(monday + offset), monday);
      }
      expect(weekStartDay(monday - 1), monday - 7);
    });
  });

  group('buildChartData', () {
    test('ranks series largest-first and rolls overflow into Other', () {
      final day = DateTime(2024, 3);
      final rows = <InsightsTimeRow>[
        for (var c = 0; c < 8; c++)
          InsightsTimeRow(
            dateFrom: DateTime(day.year, day.month, day.day, c),
            // category 0 gets 8h, category 7 gets 1h.
            dateTo: DateTime(day.year, day.month, day.day, c + (8 - c)),
            categoryId: 'cat-$c',
          ),
      ];
      final buckets = bucketize(rows, windowStartDay: epochDay(day));
      final range = InsightsRange(
        startDay: epochDay(day),
        endDayExclusive: epochDay(day) + 7,
      );
      final chart = buildChartData(buckets, range);

      expect(chart.granularity, InsightsGranularity.day);
      expect(chart.seriesKeys, hasLength(kInsightsMaxChartSeries + 1));
      expect(chart.seriesKeys.first, 'cat-0');
      expect(chart.seriesKeys.last, kInsightsOtherCategoryKey);
      // Other = cat-6 (2h) + cat-7 (1h) on day 0.
      expect(chart.values.last[0], 3 * 3600);
      // Total across all series equals the bucketized total.
      final chartTotal = chart.values
          .expand((row) => row)
          .fold<int>(0, (a, b) => a + b);
      expect(chartTotal, 36 * 3600);
    });

    test('time already keyed Other is its own last series, takes no '
        "category's place, and is one with the overflow", () {
      final day = DateTime(2024, 3);
      InsightsTimeRow row(String id, int hour, int hours) => InsightsTimeRow(
        dateFrom: DateTime(2024, 3, 1, hour),
        dateTo: DateTime(2024, 3, 1, hour + hours),
        categoryId: id,
      );
      final range = InsightsRange(
        startDay: epochDay(day),
        endDayExclusive: epochDay(day) + 7,
      );
      InsightsChartData chartOf(List<InsightsTimeRow> rows) => buildChartData(
        bucketize(rows, windowStartDay: epochDay(day)),
        range,
      );

      // Alone with one category: the Other slice keeps its own time.
      final folded = chartOf([
        row(kInsightsOtherCategoryKey, 0, 3),
        row('named', 3, 1),
      ]);
      // Larger than the category, still last, keeping its own time.
      expect(folded.seriesKeys, ['named', kInsightsOtherCategoryKey]);
      expect(folded.values.last[0], 3 * 3600);
      expect(folded.rolledUpCount, 0);

      // As many categories as the cap: every one keeps its series, though
      // Other outweighs them all.
      final full = chartOf([
        row(kInsightsOtherCategoryKey, 0, 9),
        for (var c = 0; c < kInsightsMaxChartSeries; c++)
          row('cat-$c', 9 + c, 1),
      ]);
      expect(full.seriesKeys, hasLength(kInsightsMaxChartSeries + 1));
      expect(full.seriesKeys.toSet(), {
        for (var c = 0; c < kInsightsMaxChartSeries; c++) 'cat-$c',
        kInsightsOtherCategoryKey,
      });
      expect(full.seriesKeys.last, kInsightsOtherCategoryKey);
      expect(full.values.last[0], 9 * 3600);
      expect(full.rolledUpCount, 0);

      // One past the cap: the overflow joins it, in one series, its own
      // time counted once.
      final crowded = chartOf([
        row(kInsightsOtherCategoryKey, 0, 9),
        for (var c = 0; c <= kInsightsMaxChartSeries; c++)
          row('cat-$c', 9 + c, 1),
      ]);
      expect(
        crowded.seriesKeys.where((k) => k == kInsightsOtherCategoryKey),
        hasLength(1),
      );
      expect(crowded.seriesKeys, hasLength(kInsightsMaxChartSeries + 1));
      expect(crowded.seriesKeys.last, kInsightsOtherCategoryKey);
      // 9h of its own and the one category beyond the cap.
      expect(crowded.values.last[0], 10 * 3600);
      expect(crowded.rolledUpCount, 1);
      final total = crowded.values
          .expand((r) => r)
          .fold<int>(0, (a, b) => a + b);
      expect(total, (10 + kInsightsMaxChartSeries) * 3600);
    });

    test('single-day range produces 24 hourly buckets', () {
      final day = DateTime(2024, 3);
      final buckets = bucketize(
        [
          InsightsTimeRow(
            dateFrom: DateTime(2024, 3, 1, 14),
            dateTo: DateTime(2024, 3, 1, 15, 30),
            categoryId: 'work',
          ),
        ],
        windowStartDay: epochDay(day),
      );
      final chart = buildChartData(
        buckets,
        InsightsRange(
          startDay: epochDay(day),
          endDayExclusive: epochDay(day) + 1,
        ),
      );
      expect(chart.granularity, InsightsGranularity.hour);
      expect(chart.bucketStarts, hasLength(24));
      expect(chart.values.single[14], 3600);
      expect(chart.values.single[15], 30 * 60);
    });

    test('long ranges aggregate to Monday-aligned weeks', () {
      // 2024-01-01 was a Monday.
      final start = DateTime(2024);
      final buckets = bucketize(
        [
          InsightsTimeRow(
            dateFrom: DateTime(2024, 1, 2, 10),
            dateTo: DateTime(2024, 1, 2, 12),
            categoryId: 'work',
          ),
          InsightsTimeRow(
            dateFrom: DateTime(2024, 1, 9, 10),
            dateTo: DateTime(2024, 1, 9, 11),
            categoryId: 'work',
          ),
        ],
        windowStartDay: epochDay(start),
      );
      final chart = buildChartData(
        buckets,
        InsightsRange(
          startDay: epochDay(start),
          endDayExclusive: epochDay(start) + 200,
        ),
      );
      expect(chart.granularity, InsightsGranularity.week);
      expect(chart.bucketStarts.first, DateTime(2024));
      expect(chart.values.single[0], 2 * 3600);
      expect(chart.values.single[1], 3600);
    });

    test('empty buckets yield empty chart data', () {
      final chart = buildChartData(
        InsightsDayBuckets.empty,
        const InsightsRange(startDay: 19000, endDayExclusive: 19007),
      );
      expect(chart.isEmpty, isTrue);
      expect(chart.seriesKeys, isEmpty);
      expect(chart.bucketStarts, hasLength(7));
    });

    test(
      'mid-week range edges flag partial weeks and clamp the first label',
      () {
        // 2026-01-01 was a Thursday; "today" mid-range is a Sunday.
        final start = DateTime(2026);
        final buckets = bucketize(
          [
            InsightsTimeRow(
              dateFrom: DateTime(2026, 1, 2, 10),
              dateTo: DateTime(2026, 1, 2, 12),
              categoryId: 'work',
            ),
          ],
          windowStartDay: epochDay(start),
        );
        final chart = buildChartData(
          buckets,
          InsightsRange(
            startDay: epochDay(start),
            // Ends mid-week too (a Monday, exclusive → Sunday last day).
            endDayExclusive: epochDay(DateTime(2026, 6, 8)),
          ),
        );
        expect(chart.granularity, InsightsGranularity.week);
        expect(chart.partialFirstBucket, isTrue);
        expect(chart.partialLastBucket, isFalse);
        // The first label is clamped to the range start, never Dec 2025.
        expect(chart.bucketStarts.first, DateTime(2026));
        // The second bucket starts on the first full week's Monday.
        expect(chart.bucketStarts[1], DateTime(2026, 1, 5));
      },
    );

    test('a truncated final week sets partialLastBucket', () {
      final start = DateTime(2026); // Thursday
      final chart = buildChartData(
        InsightsDayBuckets.empty,
        InsightsRange(
          startDay: epochDay(start),
          // Ends on a Thursday (exclusive) → Wednesday last day, mid-week.
          endDayExclusive: epochDay(DateTime(2026, 6, 4)),
        ),
      );
      expect(chart.partialLastBucket, isTrue);
    });
  });
}
