import 'package:flutter/foundation.dart' show immutable;

/// Represents a time range with a start and end time.
@immutable
class TimeRange {
  const TimeRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  Duration get duration => end.difference(start);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimeRange &&
          runtimeType == other.runtimeType &&
          start == other.start &&
          end == other.end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'TimeRange($start - $end)';
}

/// The union of [ranges]: sorted by start, each non-empty, and each ending
/// strictly before the next starts, holding exactly the instants the input
/// holds. Overlapping and touching ranges merge; empty and inverted ranges
/// hold no time and are dropped.
///
/// Example:
/// ```text
/// Input:   |======| |====|  |======|
///                    |====|
/// Output:  |======| |=========|
/// ```
///
/// Its laws (idempotent, independent of input order and of how the sort
/// orders equal starts, total at most the sum and at least the longest) are
/// proved in `specs/lean/LottiMerge/IntervalUnion.lean`.
List<TimeRange> mergeOverlappingRanges(List<TimeRange> ranges) {
  final sorted = [
    for (final range in ranges)
      if (range.end.isAfter(range.start)) range,
  ]..sort((a, b) => a.start.compareTo(b.start));
  final merged = <TimeRange>[];
  for (final range in sorted) {
    if (merged.isNotEmpty && !range.start.isAfter(merged.last.end)) {
      if (range.end.isAfter(merged.last.end)) {
        merged.last = TimeRange(start: merged.last.start, end: range.end);
      }
    } else {
      merged.add(range);
    }
  }
  return merged;
}

/// Calculates the total duration covered by a list of potentially overlapping
/// time ranges, without double-counting overlapping portions.
///
/// This is the core function for preventing double-counting of overlapping
/// time entries within the same category.
Duration calculateUnionDuration(List<TimeRange> ranges) =>
    mergeOverlappingRanges(ranges).fold(
      Duration.zero,
      (total, range) => total + range.duration,
    );
